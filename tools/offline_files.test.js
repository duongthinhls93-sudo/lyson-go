const test = require('node:test');
const assert = require('node:assert');
const fs = require('fs');
const os = require('os');
const path = require('path');
const vm = require('node:vm');
const crypto = require('crypto');
const { stamp } = require('./offline_files');
const { moveToRoot, pack } = require('./deploy_hosting');

test('điền danh sách file: đúng nhóm, bỏ file không cần, đổi nội dung thì đổi mã', () => {
  const root = fs.mkdtempSync(path.join(os.tmpdir(), 'offline-'));
  const put = (name, body) => {
    fs.mkdirSync(path.dirname(path.join(root, name)), { recursive: true });
    fs.writeFileSync(path.join(root, name), body);
  };
  fs.copyFileSync(path.join(__dirname, '../web/offline_sw.js'), path.join(root, 'offline_sw.js'));
  put('index.html', 'a');
  put('404.html', 'a');
  put('main.dart.js', 'b');
  put('canvaskit/x.wasm', 'c');
  put('assets/NOTICES', 'd');
  put('assets/assets/audio/a_female.mp3', 'e');
  put('assets/assets/fonts/F.ttf', 'f');
  const first = stamp(root);
  assert.deepEqual(Object.keys(first), [
    'assets/assets/audio/a_female.mp3', 'assets/assets/fonts/F.ttf', 'index.html', 'main.dart.js',
  ]);
  assert.deepEqual(Object.values(first).map((f) => f[2]), [0, 1, 1, 1]);
  const sw = fs.readFileSync(path.join(root, 'offline_sw.js'), 'utf8');
  assert.ok(sw.includes(`const FILES = ${JSON.stringify(first)};`));

  put('main.dart.js', 'b2');
  const second = stamp(root);
  assert.notEqual(second['main.dart.js'][0], first['main.dart.js'][0]);
  assert.equal(second['index.html'][0], first['index.html'][0]);
  fs.rmSync(root, { recursive: true });
});

test('bản ở địa chỉ riêng: đường dẫn gốc là /, mã trang chủ tính lại, bỏ file không cần', () => {
  const root = fs.mkdtempSync(path.join(os.tmpdir(), 'hosting-'));
  const put = (name, body) => {
    fs.mkdirSync(path.dirname(path.join(root, name)), { recursive: true });
    fs.writeFileSync(path.join(root, name), body);
  };
  fs.copyFileSync(path.join(__dirname, '../web/offline_sw.js'), path.join(root, 'offline_sw.js'));
  for (const f of ['index.html', '404.html']) put(f, '<base href="/lyson-go/"><p>a');
  put('canvaskit/x.wasm', 'c');
  put('.nojekyll', '');
  const before = stamp(root)['index.html'][0];
  moveToRoot(root);
  assert.equal(fs.readFileSync(path.join(root, 'index.html'), 'utf8'), '<base href="/"><p>a');
  assert.ok(!fs.readFileSync(path.join(root, 'offline_sw.js'), 'utf8').includes(before));
  const { files, bodies } = pack(root);
  assert.deepEqual(Object.keys(files).sort(), ['/404.html', '/index.html', '/offline_sw.js']);
  assert.ok(Object.values(files).every((h) => bodies.has(h)));
  assert.throws(() => moveToRoot(root), /đường dẫn gốc/); // chạy hai lần thì báo, không đưa bản hỏng lên
  fs.rmSync(root, { recursive: true });
});

test('tải về máy: bản ở địa chỉ riêng lấy file nặng ở kho GitHub, sai bản thì lấy tại chỗ', async () => {
  const hash = (s) => crypto.createHash('sha256').update(s).digest('hex').slice(0, 16);
  const FILES = { 'a.mp3': [hash('nhạc'), 4, 0], 'main.dart.js': [hash('app'), 3, 1] };
  const source = fs.readFileSync(path.join(__dirname, '../web/offline_sw.js'), 'utf8')
    .replace(/^const FILES = .*;$/m, `const FILES = ${JSON.stringify(FILES)};`);
  const store = 'https://duongthinhls93-sudo.github.io/lyson-go/';
  const run = async (scope, body) => {
    const asked = [], saved = new Map();
    const g = {
      URL, Response, crypto: globalThis.crypto, addEventListener() {}, registration: { scope },
      caches: { open: async () => ({ match: async (k) => saved.get(k), put: async (k, v) => saved.set(k, v) }) },
      fetch: async (url) => (asked.push(String(url)), new Response(body(String(url)))),
    };
    g.self = g;
    vm.runInContext(`${source};self.save = save;`, vm.createContext(g));
    await g.save('a.mp3');
    await g.save('main.dart.js');
    await g.save('a.mp3'); // đã có thì không tải lại
    assert.equal(saved.size, 2);
    return asked;
  };
  const right = (u) => (u.endsWith('mp3') ? 'nhạc' : 'app');
  assert.deepEqual(await run('https://moi.vn/', right), [`${store}a.mp3`, 'https://moi.vn/main.dart.js']);
  assert.deepEqual(await run('https://moi.vn/', (u) => (u.startsWith(store) ? 'bản cũ' : right(u))),
    [`${store}a.mp3`, 'https://moi.vn/a.mp3', 'https://moi.vn/main.dart.js']);
  assert.deepEqual(await run(store, right), [`${store}a.mp3`, `${store}main.dart.js`]);
});
