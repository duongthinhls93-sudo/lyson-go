// Trang cảng chập chờn: danh sách chuyến bỗng rỗng rồi lại có. Không được báo nhầm là hết tàu.
const test = require('node:test');
const assert = require('node:assert/strict');
const { buildStatus, holdEmptied, readAnswer, keptDays } = require('./port_status');
const { decideAlert } = require('./push_alert');

const trips = ['08:00', '15:00'].flatMap(depart => [
  { depart, arrive: '', from: 'Sa Kỳ', to: 'Lý Sơn' }, { depart, arrive: '', from: 'Lý Sơn', to: 'Sa Kỳ' },
]);
const days = (...has) => has.map((h, i) => ({ date: `2027-01-0${i + 1}`, display: `0${i + 1}/01/2027`, ferries: h ? trips : [] }));
const BAN = 'THÔNG BÁO Không xuất tàu từ ngày 01/01/2027 đến khi có thông báo mới';

/** Chạy lại các lần kiểm tra như scrape_ferries.js rồi watch_port.js. Trả về các tin đã gửi. */
function replay(checks, notified = { group: 'run', key: 'ok' }) {
  let prev = {}; const sent = []; const levels = [];
  for (const [time, read, text] of checks) {
    const now = `2027-01-01T${time}:00.000Z`, todayIso = '2027-01-01';
    const notices = text ? [{ image: 'a.png', text }] : [];
    const build = d => buildStatus({ days: d, notices, previous: prev, todayIso, now });
    let status = build(read);
    const hold = holdEmptied({ days: read, status, previous: prev, todayIso, now });
    if (hold.held) status = build(hold.days);
    prev = { ...status, empty: hold.empty };
    const vn = new Date(Date.parse(now) + 7 * 3600e3);
    const r = decideAlert(notified, prev, todayIso, vn.getUTCHours(), vn.getUTCMinutes());
    notified = r.notified; levels.push(prev.sea_status.level);
    if (r.alert) sent.push(r.alert);
  }
  return { sent, levels, prev, notified };
}
const all = days(1, 1, 1), none = days(0, 0, 0);

test('chiều 1/1/2027: trang cảng lúc rỗng lúc đủ chuyến thì không gửi tin nào', () => {
  const { sent, levels } = replay([['07:46', all], ['08:09', none], ['08:16', all], ['08:45', none], ['08:57', all]]);
  assert.deepEqual(sent, []);
  assert.deepEqual(new Set(levels), new Set(['ok']));
});

test('rỗng đủ 60 phút và 3 lần liền thì mới báo, đúng một tin', () => {
  const { sent, levels } = replay([['03:00', all], ['03:30', none], ['04:00', none], ['04:30', none], ['05:00', none]]);
  assert.deepEqual(sent.map(a => a.kind), ['no_trips']);
  assert.deepEqual(levels, ['ok', 'ok', 'ok', 'suspended', 'suspended']);
  // Chỉ hai lần thấy, dù cách nhau lâu, vẫn chưa đủ.
  assert.deepEqual(replay([['01:00', all], ['02:00', none], ['06:00', none]]).sent, []);
  // Canh sáng 10 phút một lần: đủ số lần nhưng chưa đủ giờ.
  assert.deepEqual(replay([['01:00', all], ['01:10', none], ['01:20', none], ['01:30', none], ['01:40', none]]).sent, []);
});

test('chỉ một ngày bỗng rỗng cũng giữ lịch cũ của ngày đó', () => {
  const { prev, levels } = replay([['01:00', all], ['01:30', days(0, 1, 1)]]);
  assert.equal(prev.days[0].ferries.length, 4);
  assert.deepEqual(levels, ['ok', 'ok']);
});

test('cảng đăng lệnh cấm thì báo ngay, không chờ', () => {
  const { sent, prev } = replay([['01:00', all], ['01:10', none, BAN]]);
  assert.deepEqual(sent.map(a => a.title), ['Không xuất tàu']);
  assert.equal(prev.empty, null);
});

test('đã báo nhầm mà lịch trở lại: nói rõ, không nêu chuyến đã chạy', () => {
  const back = time => replay([[time, all]], { group: 'stop', key: 'no_trips' }).sent[0];
  assert.equal(back('09:15').title, 'Trang cảng đã có lịch tàu');
  assert.match(back('09:15').body, /^Sa Kỳ → Lý Sơn ngày 02\/01: 08:00, 15:00\. Trước đó trang cảng không hiện chuyến nào\./);
  assert.match(back('05:00').body, /^Sa Kỳ → Lý Sơn hôm nay: 15:00\./);
  assert.match(back('09:15').body_en, /on 2 Jan: 08:00, 15:00/);
});

test('trang cảng hỏi mã xác minh thì là chưa đọc được, không phải hết chuyến', () => {
  const json = data => JSON.stringify({ status: 'success', data });
  assert.equal(readAnswer(json('<div class="trip-card">08:00</div>')), 'trips');
  // Câu thật của trang cảng cho ngày chưa có lịch.
  assert.equal(readAnswer(json('<div class="panel-body text-center">Hiện chưa có chuyến tàu đăng ký khai thác trong ngày bạn chọn.</div>')), 'empty');
  for (const body of ['<style>#captcha-overlay{ position: fixed }</style><div id="captcha-overlay"></div>', '', '{}', json(''), json(null), json('Lỗi')]) {
    assert.equal(readAnswer(body), 'blocked', body);
  }
});

test('không đọc được lịch: giữ lịch cũ, vẫn báo lệnh cấm tàu, không báo chạy lại', () => {
  const todayIso = '2027-01-01', now = '2027-01-01T02:00:00.000Z';
  const ok = { group: 'run', key: 'ok' };
  const check = (previous, notified, text, image = 'b.png') => {
    const s = buildStatus({
      days: keptDays(previous, todayIso), notices: text ? [{ image, text }] : [], previous, todayIso, now, unread: true,
    });
    return { s, ...decideAlert(notified, { ...s, unread_since: now }, todayIso, 9) };
  };
  const before = { days: all };
  const calm = check(before, ok);
  assert.deepEqual([calm.alert, calm.s.sea_status.level, calm.s.days.length], [null, 'ok', 3]);

  const ban = check(before, ok, BAN);
  assert.equal(ban.alert.title, 'Không xuất tàu');
  // Cảng gỡ ảnh mà chưa đọc được lịch: vẫn nhớ lệnh cấm.
  const gone = check({ ...ban.s, days: ban.s.days }, ban.notified);
  assert.deepEqual([gone.alert, gone.s.sea_status.level], [null, 'suspended']);
  // Cảng đăng ảnh chạy lại thì báo ngay.
  assert.equal(check(ban.s, ban.notified, 'THÔNG BÁO Tuyến Sa Kỳ - Lý Sơn Tàu hoạt động trở lại từ ngày 01/01/2027', 'c.png').alert.title, 'Tàu đã chạy lại');

  // Đã báo nhầm "chưa thấy chuyến" rồi bị chặn: không gửi thêm gì từ lịch cũ.
  assert.equal(check({ days: none }, ok).alert, null);
  assert.equal(check(before, { group: 'stop', key: 'no_trips' }).alert, null);
  // Chưa từng đọc được lịch hôm nay thì không có gì để giữ.
  assert.deepEqual(keptDays({ days: [{ date: '2026-12-31', ferries: trips }] }, todayIso), []);
});
