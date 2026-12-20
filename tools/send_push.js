#!/usr/bin/env node
// Gửi thông báo đẩy khi trạng thái tàu đổi (gọi sau scrape_ferries.js).
//
// Cách dùng: node tools/send_push.js <ferries.json cũ> <ferries.json mới>
// Cần biến môi trường FIREBASE_SERVICE_ACCOUNT = nội dung file khoá tài khoản dịch vụ
// Firebase (lưu trong GitHub Secrets, KHÔNG để trong code). Thiếu thì chỉ in ra và bỏ qua.
// Thêm --dry-run để chỉ in nội dung sẽ gửi.

const fs = require('fs');
const crypto = require('crypto');
const { decideAlert } = require('./push_alert');

const PROJECT = 'lyson-go';
const APP_URL = 'https://duongthinhls93-sudo.github.io/lyson-go/';
const TOPIC = 'ferry_alerts';

function readJson(p) {
  try {
    return JSON.parse(fs.readFileSync(p, 'utf8'));
  } catch {
    return null;
  }
}

function vnToday() {
  return new Date(Date.now() + 7 * 3600e3).toISOString().slice(0, 10);
}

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
  return {
    message: {
      ...target,
      notification: { title: alert.title, body: alert.body },
      data: { type: 'ferry_status', kind: alert.kind },
      webpush: {
        notification: { icon: `${APP_URL}icons/Icon-192.png`, tag: 'ferry-status', renotify: true },
        fcm_options: { link: `${APP_URL}#/ferry` },
      },
      android: { priority: 'high', notification: { tag: 'ferry-status' } },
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

async function main() {
  const args = process.argv.slice(2);
  const dryRun = args.includes('--dry-run');
  const check = args.includes('--check');
  const test = args.includes('--test');

  if (check || test) {
    // --check: thử quyền gửi mà KHÔNG gửi thật. --test: gửi thật một thông báo thử.
    const raw = process.env.FIREBASE_SERVICE_ACCOUNT;
    if (!raw) throw new Error('Chưa có FIREBASE_SERVICE_ACCOUNT trong GitHub Secrets');
    const sa = JSON.parse(raw);
    console.log(`Khoá thuộc dự án: ${sa.project_id}`);
    const token = await accessToken(sa);
    console.log('Lấy quyền gửi: OK');
    const devices = await listTokens(token);
    console.log(`Số máy đã bật thông báo: ${devices.length}`);
    const sample = {
      kind: 'test',
      title: 'Thử thông báo Lý Sơn Go',
      body: 'Nếu bạn thấy tin này, thông báo tàu đã hoạt động.',
    };
    console.log(`Kiểm tra gửi theo chủ đề (không gửi thật): ${await send(token, sample, { topic: TOPIC }, true)}`);
    if (test) {
      let ok = 0;
      for (const d of devices) if ((await send(token, sample, { token: d.token })) === 'ok') ok++;
      console.log(`Đã gửi thông báo thử tới ${ok}/${devices.length} máy.`);
    }
    return;
  }

  const [prevPath, nextPath] = args.filter(a => !a.startsWith('--'));
  const alert = decideAlert(readJson(prevPath), readJson(nextPath), vnToday());
  if (!alert) {
    console.log('Trạng thái tàu không đổi: không gửi thông báo.');
    return;
  }
  console.log(`Thông báo: ${alert.title} — ${alert.body}`);
  if (dryRun) return;

  const raw = process.env.FIREBASE_SERVICE_ACCOUNT;
  if (!raw) {
    console.log('Chưa cấu hình FIREBASE_SERVICE_ACCOUNT trong GitHub Secrets: bỏ qua gửi.');
    return;
  }
  const sa = JSON.parse(raw);
  const token = await accessToken(sa);

  // Gửi theo chủ đề (cho app Android sau này) và tới từng máy đã đăng ký trên web.
  console.log(`Gửi theo chủ đề ${TOPIC}: ${await send(token, alert, { topic: TOPIC })}`);
  const devices = await listTokens(token);
  let ok = 0;
  let removed = 0;
  let failed = 0;
  for (let i = 0; i < devices.length; i += 10) {
    await Promise.all(
      devices.slice(i, i + 10).map(async d => {
        const r = await send(token, alert, { token: d.token });
        if (r === 'ok') ok++;
        else if (r === 'gone') {
          removed++;
          await fetch(`https://firestore.googleapis.com/v1/${d.doc}`, {
            method: 'DELETE',
            headers: { Authorization: `Bearer ${token}` },
          });
        } else failed++;
      })
    );
  }
  console.log(`Đã gửi tới ${ok}/${devices.length} máy, xoá ${removed} mã hết hạn, lỗi ${failed}.`);
}

if (require.main === module) {
  main().catch(err => {
    // Lỗi gửi thông báo không được làm hỏng việc cập nhật lịch tàu.
    console.error('Gửi thông báo lỗi:', err.message);
    // Chế độ kiểm tra thì báo lỗi rõ; khi chạy thường không làm hỏng việc cập nhật lịch.
    process.exitCode = process.argv.includes('--check') || process.argv.includes('--test') ? 1 : 0;
  });
}

module.exports = { signJwt, buildMessage };
