// Chạy: node --test tools/outbox.test.js
const test = require('node:test');
const assert = require('node:assert');
const crypto = require('crypto');
const { action, main } = require('./outbox');
const { ferryPushOn } = require('./send_push');

const NOON = Date.UTC(2027, 0, 2, 5); // 12:00 giờ Việt Nam
const NIGHT = Date.UTC(2027, 0, 2, 16, 30); // 23:30
const mail = (o = {}) => ({ to: 'all', title: '', body: 'Mai tàu chạy lại', state: 'waiting', created_at: new Date(NOON - 60e3).toISOString(), ...o });

test('tin nào gửi, tin nào chờ, tin nào bỏ', () => {
  assert.equal(action(mail(), NOON), 'send');
  assert.equal(action(mail({ created_at: new Date(NIGHT).toISOString() }), NIGHT), 'hold');
  assert.equal(action(mail({ to: 'me', created_at: new Date(NIGHT).toISOString() }), NIGHT), 'send');
  assert.equal(action(mail({ created_at: new Date(NOON - 15 * 3600e3).toISOString() }), NOON), 'expired');
  assert.equal(action(mail({ created_at: 'hỏng' }), NOON), 'expired');
  assert.equal(action(mail({ state: 'sending' }), NOON), 'stuck');
  assert.equal(action(mail({ state: 'sent' }), NOON), 'skip');
});

const key = crypto.generateKeyPairSync('rsa', { modulusLength: 2048 }).privateKey.export({ type: 'pkcs8', format: 'pem' });
const text = o => Object.fromEntries(Object.entries(o).map(([k, v]) => [k, { stringValue: `${v}` }]));

/** Máy chủ giả. [cancel]: chủ app huỷ tin đúng lúc máy chủ sắp gửi. */
function server(docs, { cancel = false } = {}) {
  const s = { docs: new Map(Object.entries(docs)), sent: [], log: [] };
  const reply = (status, body) => ({ ok: status < 400, status, json: async () => body });
  s.fetch = async (url, o = {}) => {
    if (url.startsWith('https://oauth2.')) return reply(200, { access_token: 've' });
    assert.equal(o.headers.Authorization, 'Bearer ve');
    if (url.startsWith('https://fcm.')) return s.sent.push(JSON.parse(o.body).message), reply(200, {});
    const u = new URL(url);
    const path = decodeURIComponent(u.pathname).split('/documents/')[1];
    if (o.method === 'PATCH') {
      assert.equal(u.searchParams.get('currentDocument.exists'), 'true');
      if (cancel) s.docs.delete(path);
      if (!s.docs.has(path)) return reply(404, {});
      const fields = JSON.parse(o.body).fields;
      assert.deepEqual(u.searchParams.getAll('updateMask.fieldPaths'), Object.keys(fields));
      Object.assign(s.docs.get(path), Object.fromEntries(Object.entries(fields).map(([k, v]) => [k, v.stringValue])));
      return reply(200, {});
    }
    if (path.includes('/')) return s.docs.has(path) ? reply(200, { fields: text(s.docs.get(path)) }) : reply(404, {});
    return reply(200, {
      documents: [...s.docs].filter(([k]) => k.startsWith(`${path}/`)).map(([k, v]) => ({ name: `projects/lyson-go/databases/(default)/documents/${k}`, fields: text(v) })),
    });
  };
  return s;
}

async function run(s, job) {
  const old = [global.fetch, console.log, process.env.FIREBASE_SERVICE_ACCOUNT];
  process.env.FIREBASE_SERVICE_ACCOUNT = JSON.stringify({ client_email: 'a@b', private_key: key });
  global.fetch = s.fetch;
  console.log = line => s.log.push(line);
  try {
    return await job();
  } finally {
    [global.fetch, console.log] = old;
    if (old[2] === undefined) delete process.env.FIREBASE_SERVICE_ACCOUNT;
  }
}
const phones = { 'push_tokens/k1': { token: 'k1' }, 'push_tokens/k2': { token: 'k2' }, 'owner_devices/chu': { token: 'chu' } };

test('tin gửi mọi khách tới đủ máy một lần, ghi kết quả, nhật ký không lộ nội dung', async () => {
  const s = server({ ...phones, 'outbox/m1': mail({ title: 'Tàu chạy lại' }) });
  await run(s, () => main(NOON));
  await run(s, () => main(NOON));
  assert.deepEqual(s.sent.map(m => m.token).sort(), ['k1', 'k2']);
  assert.equal(s.sent[0].notification.title, 'Lý Sơn Go · Tàu chạy lại');
  const m = s.docs.get('outbox/m1');
  assert.deepEqual([m.state, m.reached, m.devices], ['sent', '2', '2']);
  assert.doesNotMatch(s.log.join('\n'), /Mai tàu|k1|k2/);
});

test('tin thử chỉ về máy chủ app; máy chủ app chưa bật thì báo chưa gửi được', async () => {
  const s = server({ ...phones, 'outbox/m1': mail({ to: 'me' }) });
  await run(s, () => main(NOON));
  assert.deepEqual(s.sent.map(m => m.token), ['chu']);
  const none = server({ 'push_tokens/k1': { token: 'k1' }, 'outbox/m1': mail({ to: 'me' }) });
  await run(none, () => main(NOON));
  assert.equal(none.sent.length, 0);
  assert.deepEqual([none.docs.get('outbox/m1').state, none.docs.get('outbox/m1').devices], ['failed', '0']);
});

test('tin vừa huỷ, tin hỏng giữa chừng, tin ban đêm: không gửi', async () => {
  const gone = server({ ...phones, 'outbox/m1': mail() }, { cancel: true });
  await run(gone, () => main(NOON));
  assert.equal(gone.sent.length, 0);
  assert.equal(gone.docs.has('outbox/m1'), false);
  const stuck = server({ ...phones, 'outbox/m1': mail({ state: 'sending' }) });
  await run(stuck, () => main(NOON));
  assert.equal(stuck.sent.length, 0);
  assert.equal(stuck.docs.get('outbox/m1').state, 'failed');
  const night = server({ ...phones, 'outbox/m1': mail({ created_at: new Date(NIGHT).toISOString() }) });
  await run(night, () => main(NIGHT));
  assert.equal(night.sent.length, 0);
  assert.equal(night.docs.get('outbox/m1').state, 'waiting');
});

test('công tắc tin tàu tự động: chỉ tắt khi chủ app tắt, không đọc được thì vẫn gửi', async () => {
  const on = docs => run(server(docs), () => ferryPushOn('ve'));
  assert.equal(await on({}), true);
  assert.equal(await on({ 'settings/app': { switches: 'forecast:on' } }), true);
  assert.equal(await on({ 'settings/app': { switches: 'forecast:on,ferry_push:off' } }), false);
  const sea = switches => run(server({ 'settings/app': { switches } }), () => ferryPushOn('ve', 'sea'));
  assert.equal(await sea('ferry_push:off'), true);
  assert.equal(await sea('sea_push:off'), false);
  assert.equal(await sea('forecast:off,sea_push:on'), false, 'tắt dự báo thì thôi cả tin dự báo');
  assert.equal(await run({ fetch: async () => { throw new Error('mất mạng'); }, log: [] }, () => ferryPushOn('ve')), true);
});
