// Chạy: node --test tools/partner_alert.test.js
const test = require('node:test');
const assert = require('node:assert');
const crypto = require('crypto');
const { compose, decide, isNight, main, check } = require('./partner_alert');
const { buildMessage } = require('./send_push');

const DB = 'projects/lyson-go/databases/(default)/documents';
const NOON = Date.UTC(2026, 11, 24, 5); // 12:00 giờ Việt Nam
const key = crypto.generateKeyPairSync('rsa', { modulusLength: 2048 }).privateKey.export({ type: 'pkcs8', format: 'pem' });
const strings = o => ({ fields: Object.fromEntries(Object.entries(o).map(([k, v]) => [k, { stringValue: v }])) });

/** Máy chủ giả: dữ liệu Firestore và danh sách tin đã tới từng máy. */
function fakeServer({ devices = ['may-1'], broken = {} } = {}) {
  const docs = new Map(devices.map(t => [`owner_devices/${t}`, { token: t, platform: 'web' }]));
  const s = { docs, sent: [], log: [], saveFails: false };
  const reply = (status, body) => ({ ok: status < 400, status, json: async () => body });
  s.fetch = async (url, o = {}) => {
    if (url.startsWith('https://oauth2.')) return reply(200, { access_token: 've' });
    assert.equal(o.headers.Authorization, 'Bearer ve');
    if (url.startsWith('https://fcm.')) {
      const { message } = JSON.parse(o.body);
      const why = broken[message.token];
      if (why) return reply(why === 'NOT_FOUND' ? 404 : 503, { error: { status: why } });
      s.sent.push(message);
      return reply(200, {});
    }
    const u = new URL(url);
    const path = decodeURIComponent(u.pathname).split('/documents/')[1];
    if (o.method === 'DELETE') return docs.delete(path), reply(200, {});
    if (o.method === 'PATCH') {
      if (s.saveFails) return reply(503, {});
      docs.set(path, Object.fromEntries(Object.entries(JSON.parse(o.body).fields).map(([k, v]) => [k, v.stringValue])));
      return reply(200, {});
    }
    if (path.includes('/')) return docs.has(path) ? reply(200, strings(docs.get(path))) : reply(404, {});
    const only = u.searchParams.getAll('mask.fieldPaths');
    assert.ok(only.length, 'phải nói rõ cần mục nào');
    return reply(200, {
      documents: [...docs].filter(([k]) => k.startsWith(`${path}/`)).map(([k, v]) => ({
        name: `${DB}/${k}`,
        ...strings(Object.fromEntries(Object.entries(v).filter(([f]) => only.includes(f)))),
      })),
    });
  };
  s.ask = (uid, name, at, category = 'stay') => docs.set(`partner_requests/${uid}`, {
    place: '', name, category, area: 'An Hải', phone: '0912 345 678', email: `${uid}@vidu.vn`, created_at: at,
  });
  s.run = async (now = NOON, job = main) => {
    const real = { fetch: global.fetch, log: console.log, sa: process.env.FIREBASE_SERVICE_ACCOUNT };
    global.fetch = s.fetch;
    console.log = (...a) => s.log.push(a.join(' '));
    process.env.FIREBASE_SERVICE_ACCOUNT = JSON.stringify({ client_email: 'a@b.c', private_key: key });
    const before = s.sent.length;
    try {
      await job(now);
    } finally {
      global.fetch = real.fetch;
      console.log = real.log;
      if (real.sa === undefined) delete process.env.FIREBASE_SERVICE_ACCOUNT;
      else process.env.FIREBASE_SERVICE_ACCOUNT = real.sa;
    }
    return s.sent.slice(before).map(m => `${m.notification.title}: ${m.notification.body}`);
  };
  return s;
}

test('mỗi yêu cầu chỉ báo một lần, gửi lại yêu cầu khác thì báo tiếp', async () => {
  const s = fakeServer();
  assert.deepEqual(await s.run(), []);
  s.ask('u1', 'Nhà  Lan\n', '2026-12-24T04:00:00Z');
  assert.deepEqual(await s.run(), ['Lý Sơn Go · Có cơ sở gửi yêu cầu: Nhà Lan (lưu trú). Bấm để duyệt.']);
  assert.deepEqual(await s.run(), []);
  s.ask('u2', 'Quán Bé', '2026-12-24T04:30:00Z', 'eat');
  s.ask('u3', 'Tour Tám', '2026-12-24T04:20:00Z', 'tour');
  // Yêu cầu cũ còn chờ thì không nhắc lại; cái gửi trước đứng trước.
  assert.deepEqual(await s.run(), ['Lý Sơn Go · Có 2 cơ sở gửi yêu cầu: Tour Tám, Quán Bé. Bấm để duyệt.']);
  s.docs.delete('partner_requests/u1');
  assert.deepEqual(await s.run(), []);
  s.ask('u1', 'Nhà Lan', '2026-12-24T06:00:00Z');
  assert.equal((await s.run()).length, 1);
});

test('ban đêm để tới 7 giờ sáng mới báo', async () => {
  const at = (h, m = 0) => Date.UTC(2026, 11, 24, h - 7, m);
  assert.deepEqual([0, 6, 7, 21, 22, 23].map(isNight), [true, true, false, false, true, true]);
  const s = fakeServer();
  s.ask('u1', 'Nhà Lan', 'x');
  assert.deepEqual([await s.run(at(22)), await s.run(at(6, 59))], [[], []]);
  assert.equal((await s.run(at(7))).length, 1);
});

test('gửi hỏng thì lần sau gửi lại; máy đã gỡ app thì bỏ khỏi danh sách', async () => {
  const broken = { 'may-1': 'UNAVAILABLE', 'may-2': 'NOT_FOUND' };
  const s = fakeServer({ devices: ['may-1', 'may-2'], broken });
  s.ask('u1', 'Nhà Lan', 'x');
  assert.deepEqual(await s.run(), []);
  assert.deepEqual([...s.docs.keys()].filter(k => k.startsWith('owner_devices')), ['owner_devices/may-1']);
  delete broken['may-1'];
  assert.equal((await s.run()).length, 1);
  assert.equal((await s.run()).length, 0);
});

test('không ghi được sổ thì không gửi, để khỏi báo lặp mỗi 30 phút', async () => {
  const s = fakeServer();
  s.ask('u1', 'Nhà Lan', 'x');
  s.saveFails = true;
  await assert.rejects(s.run(), /Không ghi được sổ/);
  assert.equal(s.sent.length, 0);
});

test('chưa máy nào bật thì thôi, bật rồi mới báo yêu cầu đang chờ', async () => {
  const s = fakeServer({ devices: [] });
  s.ask('u1', 'Nhà Lan', 'x');
  assert.deepEqual(await s.run(), []);
  s.docs.set('owner_devices/may-9', { token: 'may-9' });
  assert.equal((await s.run()).length, 1);
});

test('nhật ký công khai không lộ tên, số điện thoại, email, mã máy, mã tài khoản', async () => {
  const s = fakeServer({ devices: ['ma-may-bi-mat', 'may-hong'], broken: { 'may-hong': 'UNAVAILABLE' } });
  s.ask('uid-bi-mat', 'Nhà Lan', 'x');
  await s.run();
  await s.run();
  const log = s.log.join('\n');
  assert.match(log, /Đang chờ duyệt: 1, chưa báo: 1/);
  assert.doesNotMatch(log, /Lan|0912|vidu|bi-mat|may-hong/);
  // Số điện thoại và email cũng không đi theo tin.
  assert.doesNotMatch(JSON.stringify(s.sent), /0912|vidu/);
});

test('--check chỉ thử quyền: không gửi tin, không ghi là đã báo', async () => {
  const s = fakeServer();
  s.ask('u1', 'Nhà Lan', 'x');
  assert.deepEqual(await s.run(NOON, check), []);
  assert.match(s.log.join(), /Máy của chủ app: 1, yêu cầu đang chờ: 1/);
  assert.equal((await s.run()).length, 1);
  await s.run(NOON, check);
  assert.equal((await s.run()).length, 0);
  s.saveFails = true;
  await assert.rejects(s.run(NOON, check), /Không ghi được sổ/);
});

test('khoá hỏng thì báo lỗi mà không in đoạn khoá nào', async () => {
  const old = process.env.FIREBASE_SERVICE_ACCOUNT;
  process.env.FIREBASE_SERVICE_ACCOUNT = 'KHOA-BI-MAT{';
  try {
    await assert.rejects(main(NOON), e => !/BI-MAT/.test(e.message) && /không đúng dạng/.test(e.message));
  } finally {
    if (old === undefined) delete process.env.FIREBASE_SERVICE_ACCOUNT;
    else process.env.FIREBASE_SERVICE_ACCOUNT = old;
  }
});

test('nhiều yêu cầu thì gọn lại, bấm vào mở trang duyệt', () => {
  const many = ['A', 'B', 'C', 'D', 'E'].map((name, i) => ({ doc: `x/u${i}`, name, category: 'lạ', created_at: `${i}` }));
  const alert = compose(decide(many, {}).fresh);
  assert.equal(alert.body, 'A, B, C và 2 nơi khác. Bấm để duyệt.');
  assert.match(compose([many[0]]).body, /^A\. Bấm để duyệt\.$/);
  const m = buildMessage(alert, { token: 'x' }).message;
  assert.deepEqual([m.data.type, m.webpush.notification.tag], ['partner_request', 'partner-request']);
  assert.match(m.webpush.fcm_options.link, /#\/admin\/partners$/);
});

test('nói rõ là tiệm thuốc tây hay cây xăng', async () => {
  const s = fakeServer();
  s.ask('u1', 'Tiệm Thử', '2026-12-29T04:00:00Z', 'pharmacy');
  assert.deepEqual(await s.run(), ['Lý Sơn Go · Có cơ sở gửi yêu cầu: Tiệm Thử (tiệm thuốc tây). Bấm để duyệt.']);
  s.ask('u2', 'Trạm Thử', '2026-12-29T04:30:00Z', 'fuel');
  assert.deepEqual(await s.run(), ['Lý Sơn Go · Có cơ sở gửi yêu cầu: Trạm Thử (cây xăng). Bấm để duyệt.']);
});
