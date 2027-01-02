// Chạy: node --test tools/push_alert.test.js
const test = require('node:test');
const assert = require('node:assert');
const crypto = require('crypto');
const { decideAlert } = require('./push_alert');
const fs = require('fs');
const path = require('path');
const { signJwt, buildMessage, ownMessage, deviceLine, saveLiveSchedule } = require('./send_push');
const { buildStatus } = require('./port_status');
const { inWatchWindow, noticeMark, noticeChanged, portEvery, portDue, nextTick, WATCH_FROM, WATCH_END } = require('./watch_port');

const trips = [
  { depart: '15:00', from: 'Sa Kỳ', to: 'Lý Sơn' },
  { depart: '08:00', from: 'Sa Kỳ', to: 'Lý Sơn' },
  { depart: '08:00', from: 'Lý Sơn', to: 'Sa Kỳ' },
];
const day = (d, ferries = []) => ({ date: `2026-12-${d}`, display: `${d}/12/2026`, ferries });
const notice = (image, text) => ({ image, text });
const BAN = d => `THÔNG BÁO Tuyến Sa Kỳ - Lý Sơn Ngày ${d}/12/2026 KHÔNG XUẤT TÀU Cho đến khi có thông báo mới.`;
// Chữ OCR từ ảnh thật cảng đăng chiều 22/12/2026.
const REAL_RESUME =
  '4 Ñ#TnönGø BÁO =\n` Sa Kỳ - Lý Sơn\n\nDự kiến tàu hoạt động trở lại vào\n\nngày 23/12/2026\n\n' +
  'Kính mong Quý hành khách, doanh nghiệp và các đơn vị liên quan\nquan tâm, theo dõi các thông báo tiếp theo.\n';

/** Chạy lần lượt các lần kiểm tra như thật, trả về danh sách tin đã gửi. */
function replay(steps, notified = { group: 'run', key: 'ok' }) {
  let prev = {};
  const out = [];
  for (const { d, hour = 9, notices = [], days, fail } of steps) {
    const s = buildStatus({ days, notices, previous: prev, todayIso: `2026-12-${d}`, now: `t${d}` });
    prev = s;
    const r = decideAlert(notified, s, `2026-12-${d}`, hour);
    if (r.alert) {
      // Tin nào cũng phải có bản tiếng Anh đầy đủ.
      const en = `${r.alert.title_en} ${r.alert.body_en}`.replace(/Sa Kỳ|Lý Sơn/g, '');
      assert.doesNotMatch(en, /undefined|NaN|[ăâđêôơưàáảãạ]|\d\/\d/i);
      assert.match(r.alert.body_en, /Please check with Sa Kỳ port\.$/);
      // Tiêu đề ngắn để điện thoại không cắt mất ý chính. Tin phải nói rõ là tàu của cảng nào.
      const { notification: n, data } = buildMessage(r.alert, {}).message;
      for (const t of [n.title, data.title_en]) assert.ok(t.startsWith('Lý Sơn Go · ') && t.length <= 42, t);
      // Nội dung đọc được ngay trên màn hình khoá: không năm, không câu thừa.
      for (const t of [n.body, data.body_en]) assert.ok(t.length <= 130 && !/20\d\d/.test(t), t);
      assert.match(n.body, /Cần kiểm tra lại với cảng Sa Kỳ\.$/);
    }
    if (r.alert) out.push({ d, hour, ...r.alert });
    if (!(r.alert && fail)) notified = r.notified;
  }
  return out;
}

test('chuỗi thật 21–23/12: báo cấm từng ngày, báo dự kiến chạy lại, rồi báo có tàu', () => {
  const sent = replay([
    { d: 21, hour: 5, notices: [notice('a', BAN(21))], days: [day(21), day(22), day(23, trips)] },
    { d: 21, hour: 16, notices: [notice('a', BAN(21))], days: [day(21), day(22), day(23, trips)] },
    { d: 22, hour: 6, notices: [notice('b', BAN(22))], days: [day(22), day(23, trips), day(24, trips)] },
    { d: 22, hour: 14, notices: [notice('c', REAL_RESUME)], days: [day(22), day(23, trips), day(24, trips)] },
    { d: 22, hour: 20, notices: [notice('c', REAL_RESUME)], days: [day(22), day(23, trips), day(24, trips)] },
    { d: 23, hour: 4, notices: [notice('c', REAL_RESUME)], days: [day(23, trips), day(24, trips)] },
    { d: 23, hour: 6, notices: [notice('c', REAL_RESUME)], days: [day(23, trips), day(24, trips)] },
    { d: 23, hour: 9, notices: [notice('c', REAL_RESUME)], days: [day(23, trips), day(24, trips)] },
  ]);
  assert.deepEqual(sent.map(a => [a.d, a.hour, a.title]), [
    [21, 5, 'Không xuất tàu'],
    [22, 6, 'Không xuất tàu'],
    [22, 14, 'Dự kiến có tàu ngày 23/12'],
    [23, 6, 'Hôm nay có lịch tàu'],
  ]);
  assert.equal(
    sent[2].body,
    'Đây mới là dự kiến. Cần kiểm tra lại với cảng Sa Kỳ.'
  );
  assert.equal(sent[0].body, 'Từ 21/12 đến khi có thông báo mới. Cần kiểm tra lại với cảng Sa Kỳ.');
  assert.equal(sent[3].body, 'Sa Kỳ → Lý Sơn: 08:00, 15:00. Cảng chưa xác nhận chạy lại. Cần kiểm tra lại với cảng Sa Kỳ.');
  assert.deepEqual(sent.map(a => a.title_en), [
    'No ferries',
    'No ferries',
    'Ferries expected on 23 Dec',
    'Ferries listed for today',
  ]);
  assert.match(sent[3].body_en, /08:00, 15:00\. Not yet confirmed/);
});

test('cảng đổi ngày dự kiến: báo lại ngày mới', () => {
  const later = REAL_RESUME.replace('23/12/2026', '24/12/2026');
  const days = [day(22), day(23, trips), day(24, trips)];
  const sent = replay(
    [REAL_RESUME, later, later].map((t, i) => ({ d: 22, hour: 14, notices: [notice(`p${i}`, t)], days })),
    { group: 'stop', key: 'ban|2026-12-22|' }
  );
  assert.deepEqual(sent.map(a => a.title.slice(-5)), ['23/12', '24/12']);
});

test('ảnh cấm tàu có ghi ngày dự kiến: báo cấm kèm ngày dự kiến', () => {
  const text = 'KHÔNG XUẤT TÀU. Dự kiến tàu hoạt động trở lại vào ngày 24/12/2026';
  const sent = replay([{ d: 22, notices: [notice('q', text)], days: [day(22), day(23)] }]);
  assert.equal(sent.length, 1);
  assert.equal(sent[0].title, 'Không xuất tàu');
  assert.match(sent[0].body, /Dự kiến có tàu 24\/12\. Cần/);
  assert.match(sent[0].body_en, /Ferries expected on 24 Dec\. Please/);
});

test('dự kiến chạy lại nhưng 5 giờ sáng cảng cấm tiếp: báo cấm, không báo có tàu', () => {
  const sent = replay(
    [
      { d: 23, hour: 4, notices: [notice('c', REAL_RESUME)], days: [day(23, trips)] },
      { d: 23, hour: 5, notices: [notice('d', BAN(23))], days: [day(23, trips)] },
      { d: 23, hour: 6, notices: [notice('d', BAN(23))], days: [day(23, trips)] },
    ],
    { group: 'run', key: 'resume|2026-12-23' }
  );
  assert.deepEqual(sent.map(a => [a.hour, a.kind]), [[5, 'ban']]);
});

test('cảng thông báo chắc chắn chạy lại hôm nay: báo ngay, không chờ 5 giờ', () => {
  const sent = replay(
    [{ d: 23, hour: 4, notices: [notice('e', 'Tàu hoạt động trở lại từ ngày 23/12/2026')], days: [day(23, trips)] }],
    { group: 'stop', key: 'ban|2026-12-22|' }
  );
  assert.deepEqual(sent.map(a => a.title), ['Tàu đã chạy lại']);
});

test('chuỗi thật sáng 29/12: có lịch thì báo lúc 5 giờ, cảng xác nhận 6:45 thì báo ngay, không báo lặp', () => {
  const confirm = notice('e', 'Tàu hoạt động trở lại từ ngày 29/12/2026');
  const days = [day(29, trips), day(30, trips)];
  const steps = [
    { d: 29, hour: 3, days }, { d: 29, hour: 4, days }, { d: 29, hour: 5, days }, { d: 29, hour: 6, days },
    { d: 29, hour: 6, notices: [confirm], days }, { d: 29, hour: 7, notices: [confirm], days }, { d: 29, hour: 12, days },
    { d: 30, hour: 6, notices: [confirm], days: [day(30, trips)] },
  ];
  const sent = replay(steps, { group: 'stop', key: 'ban|2026-12-28||2026-12-29' });
  assert.deepEqual(sent.map(a => [a.d, a.hour, a.title]), [
    [29, 5, 'Hôm nay có lịch tàu'],
    [29, 6, 'Tàu đã chạy lại'],
  ]);
  assert.equal(sent[1].body, 'Sa Kỳ → Lý Sơn hôm nay: 08:00, 15:00. Cần kiểm tra lại với cảng Sa Kỳ.');
});

test('đã báo có lịch mà cảng cấm lại: báo cấm ngay', () => {
  const days = [day(29, trips)];
  const sent = replay(
    [{ d: 29, hour: 5, days }, { d: 29, hour: 6, notices: [notice('d', BAN(29))], days }],
    { group: 'stop', key: 'ban|2026-12-28||2026-12-29' }
  );
  assert.deepEqual(sent.map(a => a.title), ['Hôm nay có lịch tàu', 'Không xuất tàu']);
});

test('hôm sau cảng mới đăng ảnh chạy lại: không báo lại chuyện cũ', () => {
  const sent = replay(
    [{ d: 29, hour: 5, days: [day(29, trips), day(30, trips)] },
      { d: 30, hour: 6, notices: [notice('e', 'Tàu hoạt động trở lại từ ngày 29/12/2026')], days: [day(30, trips)] }],
    { group: 'stop', key: 'ban|2026-12-28|' }
  );
  assert.equal(sent.length, 1);
});

test('gửi lỗi thì lần sau gửi lại', () => {
  const step = { d: 21, notices: [notice('a', BAN(21))], days: [day(21)] };
  assert.equal(replay([{ ...step, fail: true }, step, step]).length, 2);
});

test('cảng đăng lại cùng nội dung bằng ảnh khác: không báo lặp', () => {
  const days = [day(21)];
  assert.equal(replay([{ d: 21, notices: [notice('a', BAN(21))], days }, { d: 21, notices: [notice('z', BAN(21))], days }]).length, 1);
});

test('ảnh mới chưa đọc được: giữ lệnh cấm, không báo chạy lại', () => {
  const sent = replay([
    { d: 22, notices: [notice('b', BAN(22))], days: [day(22), day(23, trips)] },
    { d: 23, notices: [notice('x', null)], days: [day(23, trips)] },
  ]);
  assert.deepEqual(sent.map(a => a.kind), ['ban']);
});

test('lệnh cấm bắt đầu ngày sau: báo "sắp ngừng chạy"', () => {
  const sent = replay([{ d: 20, notices: [notice('a', BAN(21))], days: [day(20, trips), day(21)] }]);
  assert.equal(sent[0].title, 'Tàu sắp ngừng chạy');
});

test('hết chuyến mà cảng không thông báo gì: không gửi tin nào', () => {
  const none = { d: 20, days: [day(20), day(21)] };
  const sent = replay([none, none, { d: 21, days: [day(21, trips)] }]);
  assert.deepEqual(sent, []);
});

test('ngày thường không gửi gì; tháng sau ảnh "chạy lại" cũ còn treo cũng không báo', () => {
  const old = [notice('c', REAL_RESUME)];
  assert.deepEqual(replay([
    { d: 26, notices: old, days: [day(26, trips)] },
    { d: 27, notices: old, days: [day(27), day(28, trips)] },
    { d: 28, notices: old, days: [day(28, trips)] },
  ]), []);
});

test('hôm nay còn chờ: app hiện "chưa xuất tàu" và ngày dự kiến', () => {
  const s = buildStatus({
    days: [day(22), day(23, trips)], notices: [notice('c', REAL_RESUME)],
    previous: {}, todayIso: '2026-12-22', now: 't',
  });
  assert.equal(s.sea_status.level, 'suspended');
  assert.equal(s.sea_status.resume_estimate, 'Ngày 23/12/2026');
  assert.equal(s.days[0].suspended, true);
  assert.equal(s.days[1].suspended, undefined);
});

const vn = hm => Date.parse(`2027-01-05T${hm}:00+07:00`);

test('nhịp đọc trang cảng: 4–8 giờ 10 phút, 8–16 giờ 30 phút, sau 16 giờ 2 tiếng', () => {
  const at = h => portEvery(h * 60);
  assert.deepEqual([3.9, 4, 7.9, 8, 15.9, 16, 23, 0].map(at), [120, 10, 10, 30, 30, 120, 120, 120]);
  // Cả ngày máy chủ được gọi 30 phút một lần, từ 7:15 tới 23:45; chỉ những giờ này mới vào trang cảng.
  let last = vn('07:50');
  const read = [];
  for (let t = vn('08:15'); t <= vn('23:45'); t += 30 * 60e3) {
    if (!portDue({ checked_at: new Date(last).toISOString() }, t)) continue;
    read.push(new Date(t + 7 * 3600e3).toISOString().slice(11, 16));
    last = t;
  }
  assert.equal(read.filter(t => t < '16:00').length, 16);
  assert.deepEqual(read.filter(t => t >= '16:00'), ['17:45', '19:45', '21:45', '23:45']);
  assert.equal(portDue({}, vn('20:00')), true);
});

test('canh sáng: từ 4:00 cứ 10 phút một lượt, hết 8:00 thì nghỉ', () => {
  const ticks = [];
  for (let m = 3 * 60 + 46, n; (n = nextTick(m)) != null; ) ticks.push((m += n));
  assert.equal(ticks[0], 4 * 60);
  assert.equal(ticks.length, 24);
  assert.equal(ticks.at(-1), 7 * 60 + 50);
  assert.equal(nextTick(9 * 60), null);
  // Trang cảng đòi mã: 30 phút mới hỏi lại lịch, nhưng cảng đổi ảnh thông báo thì đọc ngay.
  const blocked = { checked_at: new Date(vn('05:00')).toISOString(), unread_since: 'x', port_notices: [{ image: 'https://cangsaky.com.vn/a.png' }] };
  assert.equal(portDue(blocked, vn('05:10')), false);
  assert.equal(portDue(blocked, vn('05:30')), true);
  assert.equal(portDue({ ...blocked, unread_since: null }, vn('05:10')), true);
  assert.deepEqual(['/a.png', '/b.png', '', '/a.png /b.png', null].map(m => noticeChanged(m, blocked)), [false, true, true, true, false]);
  assert.equal(noticeChanged('', { port_notices: [] }), false);
});

test('canh sáng sớm: không quá giờ cho phép, luôn lấy bản main mới nhất', () => {
  assert.deepEqual([179, 180, 285, 405, 479, 480].map(inWatchWindow), [false, true, true, true, true, false]);
  const yml = fs.readFileSync(path.join(__dirname, '../.github/workflows/update-ferries.yml'), 'utf8');
  assert.ok(WATCH_END - WATCH_FROM + 25 <= Number(yml.match(/timeout-minutes: (\d+)/)[1]));
  // Thiếu dòng này thì lượt xếp hàng chờ dùng dữ liệu cũ và gửi lặp tin đã gửi (sáng 28 và 29/12/2026).
  assert.match(yml, /actions\/checkout@v\d+\s+with:[^-]*?\n\s+ref: main\n/);
});

test('xem nhanh trang cảng: lấy đúng ảnh trong cửa sổ thông báo', () => {
  const page = popup => `<img src="/uploads/banners/taxi.png"><span class="cal-video-49"></span>${popup}<script></script><img src="/khac.png">`;
  const box = imgs => `<div class="modal fade" id="modal_popup"><div class="modal-body">${imgs}</div></div>`;
  assert.equal(noticeMark(page(box('<a href=""><img src="/uploads/banners/9285.png" /></a>'))), '/uploads/banners/9285.png');
  assert.equal(noticeMark(page(box('<img alt="" src="/b.png"><img src="/a.png">'))), '/a.png /b.png');
  assert.equal(noticeMark(page(box(''))), '');
  assert.equal(noticeMark(page('')), '');
  assert.equal(noticeMark('<title>Just a moment...</title>'), null);
});

test('ghi lịch mới lên Firebase: chỉ thêm mục port, không đụng bản tin của quản trị', async t => {
  const { privateKey } = crypto.generateKeyPairSync('rsa', { modulusLength: 2048 });
  const calls = [];
  t.mock.method(globalThis, 'fetch', async (url, opts) => {
    calls.push([url, opts]);
    return { ok: true, status: 200, json: async () => ({ access_token: 'q' }) };
  });
  assert.equal(await saveLiveSchedule({}), false);
  process.env.FIREBASE_SERVICE_ACCOUNT = JSON.stringify({
    client_email: 'x@lyson-go.iam.gserviceaccount.com', private_key: privateKey.export({ type: 'pkcs8', format: 'pem' }),
  });
  t.after(() => delete process.env.FIREBASE_SERVICE_ACCOUNT);
  assert.equal(await saveLiveSchedule({ scraped_at: 't', days: [], notified: { key: 'ok' }, port_notices: [1] }), true);
  const [url, { method, body }] = calls.at(-1);
  assert.match(url, /\/documents\/status\/sea\?updateMask\.fieldPaths=port$/);
  assert.equal(method, 'PATCH');
  assert.deepEqual(JSON.parse(JSON.parse(body).fields.port.stringValue), { scraped_at: 't', days: [] });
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
  assert.equal(m.notification.title, 'Lý Sơn Go · T');
  assert.match(m.webpush.notification.icon, /\/icons\/Icon-192\.png$/);
  assert.match(m.webpush.notification.badge, /\/icons\/badge-96\.png$/);
  assert.deepEqual(m.data, { type: 'ferry_status', kind: 'ban' });
  const en = buildMessage({ title: 'T', body: 'B', title_en: 'E', body_en: 'F', kind: 'ban' }, {}).message;
  // Câu chính luôn là tiếng Việt: máy chưa cập nhật app vẫn hiện đúng.
  assert.deepEqual([en.notification.title, en.data.title_en, en.data.body_en], ['Lý Sơn Go · T', 'Lý Sơn Go · E', 'F']);
  assert.equal(m.webpush.headers.Urgency, 'high');
  assert.equal(m.webpush.fcm_options.link, 'https://lyson-go.web.app/#/ferry');
});

test('tin chủ app tự viết: giữ nguyên chữ, không đè lên tin tàu', () => {
  const m = buildMessage(ownMessage({ inputs: { message: ' Chào cả nhà ' } }), { token: 'x' }).message;
  assert.deepStrictEqual(m.notification, { title: 'Lý Sơn Go', body: 'Chào cả nhà' });
  assert.notStrictEqual(m.webpush.notification.tag, 'ferry-status');
  assert.strictEqual(m.data.type, 'app_message');
  assert.throws(() => ownMessage({ inputs: { message: ' ' } }), /Chưa nhập/);
  assert.throws(() => ownMessage({ inputs: { message: 'a'.repeat(201) } }), /200/);
  const ferry = buildMessage({ kind: 'ban', title: 'a', body: 'b' }, { token: 'x' }).message;
  assert.strictEqual(ferry.webpush.notification.tag, 'ferry-status');
  assert.match(ferry.webpush.fcm_options.link, /#\/ferry$/);
});

const CHANGE = d => `ĐIỀU CHỈNH LỊCH TÀU. Do ảnh hưởng của thời tiết, lịch tàu tuyến Sa Kỳ - Lý Sơn ngày ${d}/12/2026 ` +
  'được điều chỉnh và tổ chức 02 chuyến buổi sáng: Lý Sơn - Sa Kỳ 08:00, Sa Kỳ - Lý Sơn 09:00';
const two = [{ depart: '08:00', from: 'Lý Sơn', to: 'Sa Kỳ' }, { depart: '09:00', from: 'Sa Kỳ', to: 'Lý Sơn' }];

test('cảng đổi lịch: báo một lần, qua ngày đó không báo "chạy lại"', () => {
  const on24 = { d: 24, hour: 13, notices: [notice('n', CHANGE(25))], days: [day(24, trips), day(25, two)] };
  const sent = replay([
    on24, on24,
    { ...on24, notices: [notice('n2', CHANGE(25))] },
    { d: 25, hour: 5, notices: [notice('n', CHANGE(25))], days: [day(25, two), day(26, trips)] },
    { d: 26, hour: 9, days: [day(26, trips)] },
    { d: 27, hour: 9, notices: [notice('n3', CHANGE(28))], days: [day(27, trips), day(28, two)] },
  ]);
  assert.deepEqual(sent.map(a => [a.d, a.kind, a.title]), [
    [24, 'change', 'Đổi lịch tàu ngày 25/12'],
    [27, 'change', 'Đổi lịch tàu ngày 28/12'],
  ]);
  assert.equal(sent[0].body, 'Do thời tiết, ngày 25/12 có 2 chuyến: 08:00 Lý Sơn → Sa Kỳ, 09:00 Sa Kỳ → Lý Sơn. Cần kiểm tra lại với cảng Sa Kỳ.');
  assert.equal(sent[0].title_en, 'Ferry times changed for 25 Dec');
});

test('đổi lịch rồi cấm tàu đúng ngày đó: báo cấm, có tàu lại thì báo', () => {
  const sent = replay([
    { d: 24, hour: 13, notices: [notice('n', CHANGE(25))], days: [day(24, trips), day(25, two)] },
    { d: 25, hour: 5, notices: [notice('b', BAN(25))], days: [day(25, two)] },
    { d: 25, hour: 9, notices: [notice('b', BAN(25))], days: [day(25)] },
    { d: 26, hour: 9, days: [day(26, trips)] },
  ]);
  assert.deepEqual(sent.map(a => a.kind), ['change', 'ban', 'resume']);
});

test('đang ngừng tàu mà cảng đăng lịch điều chỉnh cho ngày mai: báo sắp chạy lại, không báo lặp', () => {
  const sent = replay([
    { d: 24, notices: [notice('b', BAN(24))], days: [day(24), day(25)] },
    { d: 24, hour: 14, notices: [notice('n', CHANGE(25))], days: [day(24), day(25, two)] },
    { d: 24, hour: 15, notices: [notice('n', CHANGE(25))], days: [day(24), day(25, two)] },
    { d: 25, hour: 7, notices: [notice('n', CHANGE(25))], days: [day(25, two)] },
    { d: 25, hour: 8, notices: [notice('n', CHANGE(25))], days: [day(25, two)] },
  ]);
  assert.deepEqual(sent.map(a => [a.d, a.hour, a.kind]), [[24, 9, 'ban'], [24, 14, 'resume'], [25, 7, 'resume']]);
});

test('kết quả gửi từng máy: chỉ nói đăng ký bao lâu, không lộ mã máy', () => {
  const now = Date.parse('2026-12-28T04:00:00Z');
  const line = (updated_at, result) => deviceLine({ token: 'ma-bi-mat', doc: 'push_tokens/ma-bi-mat', updated_at }, result, now);
  assert.equal(line('2026-12-28T03:55:00Z', 'ok'), '- Máy đăng ký 5 phút trước: nhận được');
  assert.equal(line('2026-12-20T04:00:00Z', 'gone'), '- Máy đăng ký 8 ngày trước: mã hết hạn (đã gỡ app hoặc tắt thông báo)');
  assert.equal(line('', 'UNAVAILABLE'), '- Máy đăng ký không rõ lúc nào: lỗi UNAVAILABLE');
  assert.ok(!line('2026-12-28T00:00:00Z', 'ok').includes('ma-bi-mat'));
});
