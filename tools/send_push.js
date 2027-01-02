#!/usr/bin/env node
// Gửi thông báo đẩy tới các máy đã bật. watch_port.js gọi sendAlert() khi có tin mới.
//
// Chạy tay: node tools/send_push.js --check | --test | --message
// Cần biến môi trường FIREBASE_SERVICE_ACCOUNT = nội dung file khoá tài khoản dịch vụ
// Firebase (lưu trong GitHub Secrets, KHÔNG để trong code). Thiếu thì chỉ in ra và bỏ qua.
// --check: thử quyền gửi mà KHÔNG gửi thật. --test: gửi thật một thông báo thử.
// --message: gửi thật nội dung chủ app tự viết ở ô "message" khi chạy workflow.

const crypto = require('crypto');
const fs = require('fs');
const path = require('path');

const PROJECT = 'lyson-go';
const APP_URL = 'https://lyson-go.web.app/';
const TOPIC = 'ferry_alerts';

// Tên app đứng đầu mọi tin để khách nhận ra ngay, kể cả khi điện thoại ghi tên trình duyệt ở dòng trên.
// Tiêu đề phải ngắn, vì điện thoại cắt bớt phần dài hơn khoảng 40 chữ.
const APP_NAME = 'Lý Sơn Go';
const named = title => (title === APP_NAME ? title : `${APP_NAME} · ${title}`);

// Mỗi loại tin có nhãn riêng để không đè lên nhau trên máy, và mở đúng trang khi bấm.
const FERRY = { type: 'ferry_status', tag: 'ferry-status', page: '#/ferry' };
const KINDS = {
  // Dự báo có thể cấm tàu. Nhãn riêng, để không đè lên tin thật của cảng.
  sea: { type: 'sea_forecast', tag: 'sea-forecast', page: '#/ferry' },
  message: { type: 'app_message', tag: 'app-message', page: '' },
  partner: { type: 'partner_request', tag: 'partner-request', page: '#/admin/partners' },
};

const b64url = buf =>
  Buffer.from(buf).toString('base64').replace(/=+$/, '').replace(/\+/g, '-').replace(/\//g, '_');

/** Tạo JWT ký bằng khoá riêng của tài khoản dịch vụ (RS256). */
function signJwt(sa, scope, nowSec = Math.floor(Date.now() / 1000)) {
  const header = b64url(JSON.stringify({ alg: 'RS256', typ: 'JWT' }));
  const claims = b64url(
    JSON.stringify({
      iss: sa.client_email,
      scope,
      aud: sa.token_uri || 'https://oauth2.googleapis.com/token',
      iat: nowSec,
      exp: nowSec + 3600,
    })
  );
  const signer = crypto.createSign('RSA-SHA256');
  signer.update(`${header}.${claims}`);
  return `${header}.${claims}.${b64url(signer.sign(sa.private_key))}`;
}

/**
 * Khoá tài khoản dịch vụ trong GitHub Secrets, null nếu chưa có. Khoá hỏng thì không in lỗi gốc
 * của JSON.parse, vì câu đó có thể kèm một đoạn khoá mà nhật ký chạy là công khai.
 */
function serviceAccount() {
  const raw = process.env.FIREBASE_SERVICE_ACCOUNT;
  if (!raw) return null;
  try {
    return JSON.parse(raw);
  } catch {
    throw new Error('FIREBASE_SERVICE_ACCOUNT không đúng dạng JSON');
  }
}

const PUSH_SCOPE = 'https://www.googleapis.com/auth/firebase.messaging https://www.googleapis.com/auth/datastore';

async function accessToken(sa, scope = PUSH_SCOPE) {
  const jwt = signJwt(sa, scope);
  const resp = await fetch(sa.token_uri || 'https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: `grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Ajwt-bearer&assertion=${jwt}`,
  });
  const body = await resp.json();
  if (!resp.ok) throw new Error(`Không lấy được quyền gửi: ${body.error || resp.status}`);
  return body.access_token;
}

const FS_BASE = `https://firestore.googleapis.com/v1/projects/${PROJECT}/databases/(default)/documents`;

/**
 * Đọc hết một danh sách trên Firestore, chỉ lấy các mục cần (kiểu chữ).
 * @returns {Promise<{doc: string}[]>} mỗi dòng có các mục đã xin và địa chỉ tài liệu.
 */
async function listDocs(token, collection, fields) {
  const out = [];
  let pageToken = '';
  do {
    const query = new URLSearchParams([
      ['pageSize', '300'],
      ...fields.map(f => ['mask.fieldPaths', f]),
      ...(pageToken ? [['pageToken', pageToken]] : []),
    ]);
    const resp = await fetch(`${FS_BASE}/${collection}?${query}`, { headers: { Authorization: `Bearer ${token}` } });
    const body = await resp.json();
    if (!resp.ok) throw new Error(`Không đọc được ${collection}: ${(body.error && body.error.status) || resp.status}`);
    for (const d of body.documents || []) {
      const row = { doc: d.name };
      for (const f of fields) row[f] = (d.fields && d.fields[f] && d.fields[f].stringValue) || '';
      out.push(row);
    }
    pageToken = body.nextPageToken || '';
  } while (pageToken);
  return out;
}

/** Các máy trong một danh sách nhận tin: push_tokens (khách) hoặc owner_devices (chủ app). */
const listTokens = async (token, collection = 'push_tokens') =>
  (await listDocs(token, collection, ['token', 'updated_at'])).filter(d => d.token);

function buildMessage(alert, target) {
  const { type, tag, page } = KINDS[alert.kind] || FERRY;
  return {
    message: {
      ...target,
      notification: { title: named(alert.title), body: alert.body },
      // Bản tiếng Anh đi kèm: máy nào đang dùng tiếng Anh thì tự thay chữ (web/push_language.js).
      data: {
        type,
        kind: alert.kind,
        ...(alert.title_en && alert.body_en ? { title_en: named(alert.title_en), body_en: alert.body_en } : {}),
      },
      webpush: {
        // Urgency high: máy đang ngủ lúc sáng sớm vẫn nhận ngay. Tin cũ quá 12 giờ thì bỏ.
        headers: { Urgency: 'high', TTL: '43200' },
        // icon: logo màu trong tin. badge: hình một màu trên thanh trạng thái Android, thay cho hình của Chrome.
        notification: {
          icon: `${APP_URL}icons/Icon-192.png`,
          badge: `${APP_URL}icons/badge-96.png`,
          tag,
          renotify: true,
        },
        fcm_options: { link: APP_URL + page },
      },
      android: { priority: 'high', notification: { tag } },
      apns: { payload: { aps: { sound: 'default' } } },
    },
  };
}

async function send(token, alert, target, validateOnly = false) {
  const resp = await fetch(`https://fcm.googleapis.com/v1/projects/${PROJECT}/messages:send`, {
    method: 'POST',
    headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ ...buildMessage(alert, target), validate_only: validateOnly }),
  });
  if (resp.ok) return 'ok';
  const body = await resp.json().catch(() => ({}));
  const status = (body.error && body.error.status) || String(resp.status);
  const detail = JSON.stringify((body.error && body.error.details) || '');
  // Mã của máy đã hết hạn / gỡ app: xoá khỏi danh sách.
  if (status === 'NOT_FOUND' || detail.includes('UNREGISTERED') || detail.includes('INVALID_ARGUMENT')) {
    return 'gone';
  }
  return status;
}

/** Gửi một tin tới từng máy, mỗi lượt 10 máy. Máy đã gỡ app thì xoá khỏi danh sách. */
async function sendToAll(token, alert, devices) {
  const n = { ok: 0, removed: 0, failed: 0 };
  for (let i = 0; i < devices.length; i += 10) {
    await Promise.all(
      devices.slice(i, i + 10).map(async d => {
        const r = await send(token, alert, { token: d.token }).catch(e => e.message);
        if (r === 'ok') n.ok++;
        else if (r === 'gone') {
          n.removed++;
          await fetch(`https://firestore.googleapis.com/v1/${d.doc}`, {
            method: 'DELETE',
            headers: { Authorization: `Bearer ${token}` },
          }).catch(() => {});
        } else n.failed++;
      })
    );
  }
  console.log(`Đã gửi tới ${n.ok}/${devices.length} máy, xoá ${n.removed} mã hết hạn, lỗi ${n.failed}.`);
  return n;
}

/**
 * Chủ app có đang bật loại tin này không (trang quản trị, mục Bật tắt tính năng).
 * Không đọc được thì coi là bật, để không lỡ tin ngừng tàu.
 */
async function ferryPushOn(token, kind) {
  try {
    const resp = await fetch(`${FS_BASE}/settings/app`, { headers: { Authorization: `Bearer ${token}` } });
    if (!resp.ok) return true;
    const { fields } = await resp.json();
    const off = String(fields.switches.stringValue).split(',');
    return !(kind === 'sea' ? ['sea_push:off', 'forecast:off'] : ['ferry_push:off']).some(s => off.includes(s));
  } catch {
    return true;
  }
}

/**
 * Gửi một tin tàu tới mọi máy đã bật thông báo.
 * @returns {Promise<boolean>} true nếu đã gửi xong; false hoặc lỗi thì lần sau gửi lại.
 */
async function sendAlert(alert) {
  const sa = serviceAccount();
  if (!sa) {
    console.log('Chưa cấu hình FIREBASE_SERVICE_ACCOUNT trong GitHub Secrets: chưa gửi.');
    return false;
  }
  const token = await accessToken(sa);
  if (!(await ferryPushOn(token, alert.kind))) {
    // Coi như đã báo, để lúc bật lại không gửi dồn tin cũ.
    console.log('Chủ app đang tắt loại tin này: không gửi.');
    return true;
  }
  const devices = await listTokens(token);
  // Gửi theo chủ đề (cho app Android sau này) và tới từng máy đã đăng ký trên web.
  console.log(`Gửi theo chủ đề ${TOPIC}: ${await send(token, alert, { topic: TOPIC })}`);
  const { ok, failed } = await sendToAll(token, alert, devices);
  // Có máy nhận được thì coi là đã báo, để những máy đó không bị báo lặp.
  return ok > 0 || failed === 0;
}

/**
 * Ghi lịch tàu vừa đọc vào mục "port" của status/sea trên Firestore, để người bấm thông báo thấy ngay.
 * App vốn đã đọc tài liệu này (bản tin của quản trị) và chọn bản lịch mới hơn. Các mục của quản trị giữ nguyên.
 * @returns {Promise<boolean>} false nếu chưa có khoá.
 */
async function saveLiveSchedule(data) {
  const sa = serviceAccount();
  if (!sa) return false;
  const { notified, sea_told, port_notices, empty, unread_since, checked_at, ...schedule } = data;
  const resp = await fetch(`${FS_BASE}/status/sea?updateMask.fieldPaths=port`, {
    method: 'PATCH',
    headers: { Authorization: `Bearer ${await accessToken(sa)}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ fields: { port: { stringValue: JSON.stringify(schedule) } } }),
  });
  if (!resp.ok) throw new Error(`mã ${resp.status}`);
  return true;
}

/**
 * Tin chủ app tự viết. Đọc thẳng từ file sự kiện của GitHub, không qua biến môi trường,
 * vì nhật ký chạy là công khai và sẽ in biến môi trường ra.
 */
function ownMessage(event) {
  const body = String((event && event.inputs && event.inputs.message) || '').trim();
  if (!body) throw new Error('Chưa nhập nội dung tin');
  if (body.length > 200) throw new Error('Tin dài quá 200 ký tự');
  return { kind: 'message', title: APP_NAME, body };
}

/** Kết quả từng máy, chỉ ghi máy đăng ký đã bao lâu. Nhật ký là công khai nên không in mã máy. */
function deviceLine(device, result, now = Date.now()) {
  const minutes = Math.round((now - Date.parse(device.updated_at)) / 60000);
  const age = !Number.isFinite(minutes) ? 'không rõ lúc nào'
    : minutes < 120 ? `${Math.max(minutes, 0)} phút trước`
    : minutes < 2880 ? `${Math.round(minutes / 60)} giờ trước`
    : `${Math.round(minutes / 1440)} ngày trước`;
  const state = { ok: 'nhận được', gone: 'mã hết hạn (đã gỡ app hoặc tắt thông báo)' }[result] || `lỗi ${result}`;
  return `- Máy đăng ký ${age}: ${state}`;
}

async function main() {
  const own = process.argv.includes('--message');
  const test = own || process.argv.includes('--test');
  if (!test && !process.argv.includes('--check')) throw new Error('Dùng --check, --test hoặc --message');
  const sa = serviceAccount();
  if (!sa) throw new Error('Chưa có FIREBASE_SERVICE_ACCOUNT trong GitHub Secrets');
  console.log(`Khoá thuộc dự án: ${sa.project_id}`);
  const token = await accessToken(sa);
  console.log('Lấy quyền gửi: OK');
  const devices = await listTokens(token);
  console.log(`Số máy đã bật thông báo: ${devices.length}`);
  const sample = own ? ownMessage(JSON.parse(fs.readFileSync(process.env.GITHUB_EVENT_PATH, 'utf8'))) : {
    kind: 'test',
    title: 'Thử thông báo',
    body: 'Nếu bạn thấy tin này, thông báo tàu đã hoạt động.',
    title_en: 'Test alert',
    body_en: 'If you can see this, ferry alerts are working.',
  };
  console.log(`Kiểm tra gửi theo chủ đề (không gửi thật): ${await send(token, sample, { topic: TOPIC }, true)}`);
  if (!test) {
    const schedule = JSON.parse(fs.readFileSync(path.join(__dirname, '..', 'assets', 'data', 'ferries.json'), 'utf8'));
    console.log(`Ghi lịch tàu lên Firebase: ${await saveLiveSchedule(schedule).then(() => 'ok', e => e.message)}`);
  }
  // --check hỏi máy chủ xem từng máy còn nhận được không, không máy nào hiện tin.
  let ok = 0;
  for (const d of devices) {
    const result = await send(token, sample, { token: d.token }, !test);
    if (result === 'ok') ok++;
    console.log(deviceLine(d, result));
  }
  if (test) {
    console.log(`Đã gửi ${own ? 'tin tự viết' : 'thông báo thử'} tới ${ok}/${devices.length} máy.`);
  }
}

if (require.main === module) {
  main().catch(err => {
    console.error('Gửi thông báo lỗi:', err.message);
    process.exitCode = 1;
  });
}

module.exports = { APP_NAME, ferryPushOn, FS_BASE, serviceAccount, signJwt, accessToken, listDocs, listTokens, buildMessage, sendToAll, ownMessage, deviceLine, sendAlert, saveLiveSchedule };
