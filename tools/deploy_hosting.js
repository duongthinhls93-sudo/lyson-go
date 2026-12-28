#!/usr/bin/env node
// Đưa bản web lên địa chỉ riêng của app: https://lyson-go.web.app (Firebase Hosting, gói miễn phí).
// Chạy trong GitHub Actions (deploy-hosting.yml), nơi có khoá FIREBASE_SERVICE_ACCOUNT.
//
//   node tools/deploy_hosting.js --check     chỉ thử quyền, không đưa gì lên
//   node tools/deploy_hosting.js <thư mục>   đưa cả thư mục lên, dùng bản đã có ở nhánh gh-pages
//
// Nhật ký chạy là CÔNG KHAI: chỉ in số lượng và mã trả lời.

const crypto = require('crypto');
const fs = require('fs');
const path = require('path');
const zlib = require('zlib');
const { serviceAccount, accessToken } = require('./send_push');
const { stamp } = require('./offline_files');

const API = 'https://firebasehosting.googleapis.com/v1beta1';
const SITE = 'sites/lyson-go';
const HOME = 'https://lyson-go.web.app/';
/** Giữ vài bản cũ để quay lại được, bỏ bớt cho khỏi đầy chỗ chứa miễn phí. */
const KEEP_VERSIONS = 3;

const CONFIG = {
  headers: [
    { glob: '**', headers: { 'Cache-Control': 'max-age=600' } },
    // Khung app: luôn hỏi lại máy chủ, để có bản mới là thấy ngay.
    { glob: '**/*.@(html|js|json)', headers: { 'Cache-Control': 'no-cache' } },
  ],
};

/** App nằm ở gốc địa chỉ mới, không nằm trong thư mục /lyson-go/ như ở GitHub Pages. */
function moveToRoot(dir) {
  for (const name of ['index.html', '404.html']) {
    const file = path.join(dir, name);
    const html = fs.readFileSync(file, 'utf8');
    if (html.split('<base href="/lyson-go/">').length !== 2) throw new Error(`${name}: không thấy đường dẫn gốc`);
    fs.writeFileSync(file, html.replace('<base href="/lyson-go/">', '<base href="/">'));
  }
  stamp(dir); // index.html đổi nên phải tính lại mã nội dung cho phần dùng khi mất mạng.
}

/** {đường dẫn: mã của bản nén} và {mã: bản nén}, đúng cách Firebase Hosting đòi. */
function pack(dir) {
  const files = {};
  const bodies = new Map();
  for (const entry of fs.readdirSync(dir, { recursive: true, withFileTypes: true })) {
    if (!entry.isFile()) continue;
    const full = path.join(entry.parentPath || entry.path, entry.name);
    const name = path.relative(dir, full).split(path.sep).join('/');
    // canvaskit: app dùng bộ vẽ HTML nên không cần.
    if (name.split('/').some(p => p.startsWith('.')) || name.startsWith('canvaskit/')) continue;
    const body = zlib.gzipSync(fs.readFileSync(full), { level: 9 });
    const hash = crypto.createHash('sha256').update(body).digest('hex');
    files[`/${name}`] = hash;
    bodies.set(hash, body);
  }
  return { files, bodies };
}

function client(token) {
  return async (method, where, body) => {
    const resp = await fetch(where.startsWith('https://') ? where : `${API}/${where}`, {
      method,
      headers: {
        Authorization: `Bearer ${token}`,
        'Content-Type': Buffer.isBuffer(body) ? 'application/octet-stream' : 'application/json',
      },
      ...(body ? { body: Buffer.isBuffer(body) ? body : JSON.stringify(body) } : {}),
    });
    const text = await resp.text();
    if (resp.ok) return text.startsWith('{') ? JSON.parse(text) : {};
    let status = resp.status;
    try {
      status = JSON.parse(text).error.status || status;
    } catch {}
    throw new Error(`${method} ${where.replace(/^https:.*/, 'gửi file')}: ${status}`);
  };
}

async function check(call) {
  const { releases = [] } = await call('GET', `${SITE}/releases?pageSize=5`);
  console.log(`Đọc được trang trên Firebase Hosting. Số lần đã đưa lên trước đây: ${releases.length}.`);
}

/** Mở thử địa chỉ thật như khách: vài file chính phải đúng từng chữ với bản vừa đưa lên. */
async function verify(dir) {
  const names = ['index.html', 'main.dart.js', 'offline_sw.js', 'firebase-messaging-sw.js', 'icons/badge-96.png'];
  let wrong = names;
  for (let i = 0; i < 6 && wrong.length; i++) {
    if (i) await new Promise(r => setTimeout(r, 5000));
    const same = await Promise.all(
      wrong.map(async n => {
        const r = await fetch(`${HOME}${n === 'index.html' ? '' : n}`, { cache: 'no-store' }).catch(() => null);
        return !!r && r.ok && Buffer.from(await r.arrayBuffer()).equals(fs.readFileSync(path.join(dir, n)));
      })
    );
    wrong = wrong.filter((_, k) => !same[k]);
  }
  if (wrong.length) throw new Error(`Địa chỉ mới chưa trả đúng bản: ${wrong.join(', ')}`);
  console.log(`Mở thử ${HOME}: đúng bản vừa đưa lên.`);
}

async function deploy(call, dir) {
  moveToRoot(dir);
  const { files, bodies } = pack(dir);
  const version = await call('POST', `${SITE}/versions`, { config: CONFIG });
  const names = Object.keys(files);
  const wanted = new Set();
  let uploadUrl = '';
  for (let i = 0; i < names.length; i += 1000) {
    const part = Object.fromEntries(names.slice(i, i + 1000).map(n => [n, files[n]]));
    const r = await call('POST', `${version.name}:populateFiles`, { files: part });
    (r.uploadRequiredHashes || []).forEach(h => wanted.add(h));
    uploadUrl = r.uploadUrl || uploadUrl;
  }
  const queue = [...wanted];
  const total = queue.length;
  await Promise.all(
    Array.from({ length: 8 }, async () => {
      while (queue.length) {
        const hash = queue.pop();
        await call('POST', `${uploadUrl}/${hash}`, bodies.get(hash));
      }
    })
  );
  await call('PATCH', `${version.name}?updateMask=status`, { status: 'FINALIZED' });
  await call('POST', `${SITE}/releases?versionName=${encodeURIComponent(version.name)}`);
  console.log(`Đã đưa lên ${names.length} file, trong đó ${total} file mới.`);

  await verify(dir);

  const { versions = [] } = await call('GET', `${SITE}/versions?pageSize=50&filter=${encodeURIComponent('status="FINALIZED"')}`);
  const old = versions
    .filter(v => v.name !== version.name)
    .sort((a, b) => (a.createTime < b.createTime ? 1 : -1))
    .slice(KEEP_VERSIONS - 1);
  for (const v of old) await call('DELETE', v.name).catch(e => console.log(`Chưa bỏ được một bản cũ: ${e.message}`));
}

async function main(arg) {
  if (!arg) throw new Error('Dùng --check hoặc tên thư mục');
  const sa = serviceAccount();
  if (!sa) throw new Error('Chưa có FIREBASE_SERVICE_ACCOUNT trong GitHub Secrets');
  const call = client(await accessToken(sa, 'https://www.googleapis.com/auth/firebase.hosting'));
  return arg === '--check' ? check(call) : deploy(call, arg);
}

if (require.main === module) {
  main(process.argv[2]).catch(err => {
    console.error('Đưa lên Firebase Hosting lỗi:', err.message);
    process.exitCode = 1;
  });
}

module.exports = { main, moveToRoot, pack, CONFIG, KEEP_VERSIONS };
