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

const PROJECT = 'lyson-go';
const APP_URL = 'https://duongthinhls93-sudo.github.io/lyson-go/';
const TOPIC = 'ferry_alerts';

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

async function accessToken(sa) {
  const jwt = signJwt(
    sa,
    'https://www.googleapis.com/auth/firebase.messaging https://www.googleapis.com/auth/datastore'
  );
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

async function listTokens(token) {
  const out = [];
  let pageToken = '';
  do {
    const url = `${FS_BASE}/push_tokens?pageSize=300${pageToken ? `&pageToken=${pageToken}` : ''}`;
    const resp = await fetch(url, { headers: { Authorization: `Bearer ${token}` } });
    const body = await resp.json();
    if (!resp.ok) throw new Error(`Không đọc được danh sách đăng ký: ${JSON.stringify(body.error || resp.status)}`);
    for (const d of body.documents || []) {
      const t = d.fields && d.fields.token && d.fields.token.stringValue;
      if (t) out.push({ token: t, doc: d.name });
    }
    pageToken = body.nextPageToken || '';
  } while (pageToken);
  return out;
}

function buildMessage(alert, target) {
  // Tin riêng của chủ app không được đè lên tin tàu đang hiện trên máy.
  const own = alert.kind === 'message';
  const tag = own ? 'app-message' : 'ferry-status';
  return {
    message: {
      ...target,
      notification: { title: alert.title, body: alert.body },
      // Bản tiếng Anh đi kèm: máy nào đang dùng tiếng Anh thì tự thay chữ (web/push_language.js).
      data: {
        type: own ? 'app_message' : 'ferry_status',
        kind: alert.kind,
        ...(alert.title_en && alert.body_en ? { title_en: alert.title_en, body_en: alert.body_en } : {}),
      },
      webpush: {
        // Urgency high: máy đang ngủ lúc sáng sớm vẫn nhận ngay. Tin cũ quá 12 giờ thì bỏ.
        headers: { Urgency: 'high', TTL: '43200' },
        notification: { icon: `${APP_URL}icons/Icon-192.png`, tag, renotify: true },
        fcm_options: { link: own ? APP_URL : `${APP_URL}#/ferry` },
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

/**
 * Gửi một tin tới mọi máy đã bật thông báo.
 * @returns {Promise<boolean>} true nếu đã gửi xong; false hoặc lỗi thì lần sau gửi lại.
 */
async function sendAlert(alert) {
  const raw = process.env.FIREBASE_SERVICE_ACCOUNT;
  if (!raw) {
    console.log('Chưa cấu hình FIREBASE_SERVICE_ACCOUNT trong GitHub Secrets: chưa gửi.');
    return false;
  }
  const token = await accessToken(JSON.parse(raw));
  const devices = await listTokens(token);
  // Gửi theo chủ đề (cho app Android sau này) và tới từng máy đã đăng ký trên web.
  console.log(`Gửi theo chủ đề ${TOPIC}: ${await send(token, alert, { topic: TOPIC })}`);
  let ok = 0;
  let removed = 0;
  let failed = 0;
  for (let i = 0; i < devices.length; i += 10) {
    await Promise.all(
      devices.slice(i, i + 10).map(async d => {
        const r = await send(token, alert, { token: d.token }).catch(e => e.message);
        if (r === 'ok') ok++;
        else if (r === 'gone') {
          removed++;
          await fetch(`https://firestore.googleapis.com/v1/${d.doc}`, {
            method: 'DELETE',
            headers: { Authorization: `Bearer ${token}` },
          }).catch(() => {});
        } else failed++;
      })
    );
  }
  console.log(`Đã gửi tới ${ok}/${devices.length} máy, xoá ${removed} mã hết hạn, lỗi ${failed}.`);
  // Có máy nhận được thì coi là đã báo, để những máy đó không bị báo lặp.
  return ok > 0 || failed === 0;
}

/**
 * Tin chủ app tự viết. Đọc thẳng từ file sự kiện của GitHub, không qua biến môi trường,
 * vì nhật ký chạy là công khai và sẽ in biến môi trường ra.
 */
function ownMessage(event) {
  const body = String((event && event.inputs && event.inputs.message) || '').trim();
  if (!body) throw new Error('Chưa nhập nội dung tin');
  if (body.length > 200) throw new Error('Tin dài quá 200 ký tự');
  return { kind: 'message', title: 'Lý Sơn Go', body };
}

async function main() {
  const own = process.argv.includes('--message');
  const test = own || process.argv.includes('--test');
  if (!test && !process.argv.includes('--check')) throw new Error('Dùng --check, --test hoặc --message');
  const raw = process.env.FIREBASE_SERVICE_ACCOUNT;
  if (!raw) throw new Error('Chưa có FIREBASE_SERVICE_ACCOUNT trong GitHub Secrets');
  const sa = JSON.parse(raw);
  console.log(`Khoá thuộc dự án: ${sa.project_id}`);
  const token = await accessToken(sa);
  console.log('Lấy quyền gửi: OK');
  const devices = await listTokens(token);
  console.log(`Số máy đã bật thông báo: ${devices.length}`);
  const sample = own ? ownMessage(JSON.parse(fs.readFileSync(process.env.GITHUB_EVENT_PATH, 'utf8'))) : {
    kind: 'test',
    title: 'Thử thông báo Lý Sơn Go',
    body: 'Nếu bạn thấy tin này, thông báo tàu đã hoạt động.',
    title_en: 'Lý Sơn Go test alert',
    body_en: 'If you can see this, ferry alerts are working.',
  };
  console.log(`Kiểm tra gửi theo chủ đề (không gửi thật): ${await send(token, sample, { topic: TOPIC }, true)}`);
  if (test) {
    let ok = 0;
    for (const d of devices) if ((await send(token, sample, { token: d.token })) === 'ok') ok++;
    console.log(`Đã gửi ${own ? 'tin tự viết' : 'thông báo thử'} tới ${ok}/${devices.length} máy.`);
  }
}

if (require.main === module) {
  main().catch(err => {
    console.error('Gửi thông báo lỗi:', err.message);
    process.exitCode = 1;
  });
}

module.exports = { signJwt, buildMessage, ownMessage, sendAlert };
