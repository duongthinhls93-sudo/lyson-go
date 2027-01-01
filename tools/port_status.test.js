// Trang cảng chập chờn: danh sách chuyến bỗng rỗng rồi lại có. Không được báo nhầm là hết tàu.
const test = require('node:test');
const assert = require('node:assert/strict');
const { buildStatus, holdEmptied } = require('./port_status');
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
