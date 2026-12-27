// Điền danh sách file vào offline_sw.js sau khi build web, để app dùng được khi mất mạng.
// Chạy SAU khi thư mục đã đủ file: node tools/offline_files.js <thư mục web>
const fs = require('fs');
const path = require('path');
const crypto = require('crypto');

// Không cần khi chạy app: bộ vẽ CanvasKit (app dùng bộ vẽ HTML), giấy phép, trang 404,
// và các file chạy nền tự quản lý.
const SKIP = [
  /^\./, /^canvaskit\//, /(^|\/)(NOTICES|LICENSE|VERSION)$/, /^404\.html$/, /\.map$/,
  /^offline_sw\.js$/, /^flutter_service_worker\.js$/, /^firebase-messaging-sw\.js$/, /^flutter\.js$/,
];
// Khung app: tự lưu ngay lần mở đầu. Phần còn lại lưu khi xem tới hoặc khi bấm "Tải về máy".
const SHELL = [
  /^[^/]+\.(html|js|json|png)$/, /^firebase\//, /^pano\//, /^icons\/(splash\.webp|Icon-192\.png)$/,
  /^assets\/[^/]+\.(json|bin|frag)$/, /^assets\/(assets\/)?fonts\//, /^assets\/packages\//, /^assets\/shaders\//,
  /^assets\/assets\/data\//,
];

function listFiles(root) {
  const files = {};
  for (const entry of fs.readdirSync(root, { recursive: true, withFileTypes: true })) {
    if (!entry.isFile()) continue;
    const full = path.join(entry.parentPath || entry.path, entry.name);
    const name = path.relative(root, full).split(path.sep).join('/');
    if (name.startsWith('.git/') || SKIP.some((r) => r.test(name))) continue;
    const body = fs.readFileSync(full);
    const hash = crypto.createHash('sha256').update(body).digest('hex').slice(0, 16);
    files[name] = [hash, body.length, SHELL.some((r) => r.test(name)) ? 1 : 0];
  }
  return Object.fromEntries(Object.entries(files).sort(([a], [b]) => (a < b ? -1 : 1)));
}

function stamp(root) {
  const files = listFiles(root);
  const sw = path.join(root, 'offline_sw.js');
  const line = /^const FILES = .*;$/m;
  const source = fs.readFileSync(sw, 'utf8');
  if (!line.test(source)) throw new Error('offline_sw.js thiếu dòng "const FILES"');
  fs.writeFileSync(sw, source.replace(line, () => `const FILES = ${JSON.stringify(files)};`));
  return files;
}

module.exports = { listFiles, stamp };

if (require.main === module) {
  const files = stamp(process.argv[2]);
  const mb = (list) => (list.reduce((n, f) => n + f[1], 0) / 1e6).toFixed(1) + ' MB';
  const all = Object.values(files);
  console.log(`${all.length} file, khung app ${mb(all.filter((f) => f[2]))}, tải thêm ${mb(all.filter((f) => !f[2]))}`);
}
