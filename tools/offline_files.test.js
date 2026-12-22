const test = require('node:test');
const assert = require('node:assert');
const fs = require('fs');
const os = require('os');
const path = require('path');
const { stamp } = require('./offline_files');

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
