// Kiểm tra tin báo trước "có thể cấm tàu" theo dự báo sóng.
const test = require('node:test');
const assert = require('node:assert');
const { seaDays, decideSea } = require('./sea_alert');
const { buildMessage } = require('./send_push');

const day = (date, ...waves) => ({ date, waves });
const TODAY = '2027-01-02';
// Số thật sáng 2/1/2027.
const real = [day(TODAY, 2.2, 1.8, 1.9), day('2027-01-03', 3.0, 2.4, 2.5), day('2027-01-04', 2.2, 1.9, 1.8), day('2027-01-05', 1.8, 1.5, 1.4)];
const decide = (told, days = real, schedule = {}, today = TODAY, hour = 9, limit) => decideSea(told, days, schedule, today, hour, limit);

test('nói rõ ngày, mức sóng, và đây chưa phải thông báo của cảng', () => {
  const { alert, told } = decide(null);
  assert.equal(alert.title, 'Có thể cấm tàu ngày 03/01');
  assert.equal(alert.body, 'Dự báo sóng cao 3,0 m. Đây chưa phải thông báo của cảng Sa Kỳ. Hỏi cảng: 0255 3626 431.');
  assert.equal(alert.title_en, 'Ferries may stop on 3 Jan');
  assert.match(alert.body_en, /Waves up to 3\.0 m.*not a notice from Sa Kỳ port/);
  assert.deepEqual(told, { dates: ['2027-01-03'], on: TODAY });
  const m = buildMessage(alert, { token: 'x' }).message;
  assert.equal(m.notification.title, 'Lý Sơn Go · Có thể cấm tàu ngày 03/01');
  assert.ok(m.notification.title.length <= 40);
  assert.equal(m.webpush.notification.tag, 'sea-forecast', 'không đè lên tin thật của cảng');
  assert.equal(m.data.type, 'sea_forecast');
  assert.match(m.webpush.fcm_options.link, /#\/ferry$/);
});

test('không báo lặp; có thêm ngày mới thì hôm sau báo, mỗi ngày nhiều nhất một tin', () => {
  const { told } = decide(null);
  assert.equal(decide(told).alert, null);
  const more = [...real.slice(1, 2), day('2027-01-04', 2.6, 2.3, 2.2), day('2027-01-05', 2.4, 2.1, 2.1)];
  assert.equal(decide(told, more).alert, null, 'hôm nay đã gửi một tin');
  const next = decide(told, more, {}, '2027-01-03');
  assert.equal(next.alert.title, 'Có thể cấm tàu 04/01 – 05/01');
  assert.equal(next.alert.title_en, 'Ferries may stop 4 Jan – 5 Jan');
  assert.deepEqual(next.told.dates, ['2027-01-03', '2027-01-04', '2027-01-05']);
  assert.equal(decide(next.told, more, {}, '2027-01-04').alert, null, 'ngày 5 đã báo rồi');
  const gap = decide(null, [day('2027-01-03', 3, 3, 3), day('2027-01-05', 3, 3, 3)]);
  assert.equal(gap.alert.title, 'Có thể cấm tàu 03/01, 05/01');
});

test('ban đêm, hôm nay, ngày quá xa, hoặc mới một nguồn thấy thì không báo', () => {
  assert.equal(decide(null, real, {}, TODAY, 5).alert, null);
  assert.equal(decide(null, real, {}, TODAY, 22).alert, null);
  assert.equal(decide(null, [day(TODAY, 3, 3, 3), day('2027-01-06', 3, 3, 3), day('2027-01-04', 3, 1.9, 3)]).alert, null);
  assert.equal(decide(null, []).alert, null);
  assert.equal(decide(null, real, {}, TODAY, 9, 3.5).alert, null, 'theo mức chủ app đặt');
});

test('cảng đã báo không xuất tàu ngày đó thì không đoán nữa', () => {
  const ban = (from, until) => ({ port_ban: { kind: 'ban', from, until } });
  assert.equal(decide(null, real, ban('2027-01-03', '2027-01-03')).alert, null);
  assert.equal(decide(null, real, ban('2027-01-01', null)).alert, null);
  assert.ok(decide(null, real, ban('2027-01-01', '2027-01-02')).alert);
});

test('đọc số Open-Meteo: chỉ ban ngày, thiếu ECMWF hoặc thiếu giờ thì bỏ', () => {
  const time = [], a = [], b = [];
  for (let h = 0; h < 48; h++) {
    const hour = h % 24, d = h < 24 ? '2027-01-03' : '2027-01-04';
    time.push(`${d}T${String(hour).padStart(2, '0')}:00`);
    a.push(h >= 30 ? null : hour < 5 || hour > 18 ? 9 : 2 + hour / 100);
    b.push(1.5);
  }
  assert.deepEqual(seaDays({ hourly: { time, wave_height_ecmwf_wam025: a, wave_height_gwam: b } }), [day('2027-01-03', 2.18, 1.5)]);
  assert.deepEqual(seaDays({ hourly: { time, wave_height_gwam: b } }), []);
});
