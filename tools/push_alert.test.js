// Chạy: node --test tools/push_alert.test.js
const test = require('node:test');
const assert = require('node:assert');
const crypto = require('crypto');
const { decideAlert } = require('./push_alert');
const { signJwt, buildMessage } = require('./send_push');

const ok = {
  sea_status: { level: 'ok' },
  port_ban: null,
  days: [
    {
      date: '2026-12-23',
      ferries: [
        { depart: '15:00', from: 'Sa Kỳ', to: 'Lý Sơn' },
        { depart: '08:00', from: 'Sa Kỳ', to: 'Lý Sơn' },
        { depart: '08:00', from: 'Lý Sơn', to: 'Sa Kỳ' },
      ],
    },
  ],
};
const ban = {
  sea_status: { level: 'suspended' },
  port_ban: {
    kind: 'ban',
    image: 'https://cangsaky.com.vn/uploads/banners/a.png',
    from: '2026-12-20',
    until: null,
    summary: 'Cảng Sa Kỳ thông báo không xuất tàu từ ngày 20/12/2026, cho đến khi có thông báo mới',
  },
  days: [],
};
const noTrips = { sea_status: { level: 'suspended' }, port_ban: null, days: [] };

test('cảng đăng lệnh cấm mới: gửi', () => {
  const a = decideAlert(ok, ban, '2026-12-20');
  assert.equal(a.kind, 'ban');
  assert.equal(a.title, 'Tàu Sa Kỳ – Lý Sơn: không xuất tàu');
  assert.match(a.body, /không xuất tàu từ ngày 20\/12\/2026.*Cần kiểm tra lại với cảng Sa Kỳ/);
});

test('lệnh cấm vẫn như cũ: không gửi lại', () => {
  assert.equal(decideAlert(ban, { ...ban }, '2026-12-21'), null);
});

test('lệnh cấm bắt đầu ngày sau: báo "sắp ngừng chạy"', () => {
  const later = { ...ban, sea_status: { level: 'warning' } };
  assert.equal(decideAlert(ok, later, '2026-12-19').title, 'Tàu Sa Kỳ – Lý Sơn sắp ngừng chạy');
});

test('tàu chạy lại: gửi kèm giờ tàu hôm nay', () => {
  const a = decideAlert(ban, ok, '2026-12-23');
  assert.equal(a.kind, 'resume');
  assert.match(a.body, /Sa Kỳ → Lý Sơn hôm nay: 08:00, 15:00\./);
});

test('hết chuyến (không có ảnh thông báo): gửi; lần sau không lặp', () => {
  assert.equal(decideAlert(ok, noTrips, '2026-12-20').kind, 'no_trips');
  assert.equal(decideAlert(noTrips, noTrips, '2026-12-20'), null);
});

test('cảnh báo thường (chưa có chuyến hôm nay) không gửi', () => {
  const warn = { sea_status: { level: 'warning' }, port_ban: null, days: [] };
  assert.equal(decideAlert(ok, warn, '2026-12-20'), null);
  assert.equal(decideAlert(warn, ok, '2026-12-20'), null);
});

test('JWT ký đúng bằng khoá tài khoản dịch vụ', () => {
  const { privateKey, publicKey } = crypto.generateKeyPairSync('rsa', { modulusLength: 2048 });
  const sa = {
    client_email: 'x@lyson-go.iam.gserviceaccount.com',
    private_key: privateKey.export({ type: 'pkcs8', format: 'pem' }),
    token_uri: 'https://oauth2.googleapis.com/token',
  };
  const jwt = signJwt(sa, 'scope-a', 1000);
  const [h, c, s] = jwt.split('.');
  const claims = JSON.parse(Buffer.from(c, 'base64url').toString());
  assert.equal(claims.iss, sa.client_email);
  assert.equal(claims.exp, 4600);
  const v = crypto.createVerify('RSA-SHA256');
  v.update(`${h}.${c}`);
  assert.ok(v.verify(publicKey, Buffer.from(s, 'base64url')));
});

test('nội dung gửi tới FCM', () => {
  const m = buildMessage({ title: 'T', body: 'B', kind: 'ban' }, { token: 'abc' }).message;
  assert.equal(m.token, 'abc');
  assert.equal(m.notification.title, 'T');
  assert.equal(m.webpush.fcm_options.link, 'https://duongthinhls93-sudo.github.io/lyson-go/#/ferry');
});
