// Chạy: node --test tools/
const test = require('node:test');
const assert = require('node:assert');
const { analyzeNotice, banCovers, decideBan } = require('./port_notice');

// Chữ đọc được (OCR) từ thông báo thật của cảng ngày 20/12/2026.
const REAL_NOTICE = `\\ "THÔNG BÁO
Tuyến Sa Kỳ - Lý Sơn
Ngày 20/12/2026

KHÔNG XUẤT TÀU

Cho đến khi có thông báo mới.

Kính mong Quý hành khách, doanh nghiệp và các đơn vị liên quan
quan tâm, theo dõi các thông báo tiếp theo.`;

test('thông báo thật "Không xuất tàu" ngày 20/12/2026', () => {
  const n = analyzeNotice(REAL_NOTICE, '2026-12-20');
  assert.equal(n.kind, 'ban');
  assert.equal(n.from, '2026-12-20');
  assert.equal(n.until, null);
  assert.equal(n.untilFurtherNotice, true);
  assert.match(n.summary, /không xuất tàu từ ngày 20\/12\/2026, cho đến khi có thông báo mới/);
  assert.equal(banCovers(n, '2026-12-20', '2026-12-20'), true);
  assert.equal(banCovers(n, '2026-12-22', '2026-12-20'), true);
  assert.equal(banCovers(n, '2026-12-19', '2026-12-19'), false);
});

test('mọi tình huống đều có bản tiếng Anh, ngày viết bằng chữ tháng', () => {
  const { buildStatus } = require('./port_status');
  const viet = /[ăâđêôơưĂÂĐÊÔƠƯ]|[àáảãạèéẻẽẹìíỉĩịòóỏõọùúủũụýỷỹỵ]/i;
  const trip = { from: 'Sa Kỳ', to: 'Lý Sơn', depart: '09:00' };
  const run = (text, { today = '2026-12-23', trips = [trip], later = [trip], previous = {} } = {}) => buildStatus({
    days: [{ date: today, display: 'x', ferries: trips }, { date: '2026-12-24', display: 'y', ferries: later }],
    notices: text === undefined ? [] : [{ image: 'a.png', text }], previous, todayIso: today, now: 't',
  });
  const prevBan = { ...analyzeNotice(REAL_NOTICE, '2026-12-20'), image: 'b.png' };
  const all = {
    ban: run(REAL_NOTICE),
    remembered: run(undefined, { trips: [], previous: { port_ban: prevBan } }),
    dated: run('Tuyến Sa Kỳ - Lý Sơn KHÔNG XUẤT TÀU từ ngày 23/12/2026 đến hết ngày 24/12/2026'),
    later: run('Tuyến Sa Kỳ - Lý Sơn KHÔNG XUẤT TÀU từ ngày 24/12/2026'),
    back: run('Ngày 23/12/2026 HOẠT ĐỘNG TRỞ LẠI'),
    waiting: run('HOẠT ĐỘNG TRỞ LẠI từ ngày 24/12/2026', { trips: [] }),
    unread: run(null),
    ok: run(undefined),
    none: run(undefined, { trips: [], later: [] }),
    today: run(undefined, { trips: [] }),
  };
  for (const [name, { sea_status: s, days }] of Object.entries(all)) {
    assert.ok(s.message_en && s.detail_en, name);
    assert.equal(!!s.resume_estimate, !!s.resume_estimate_en, name);
    for (const t of [s.message_en, s.detail_en, s.resume_estimate_en || '']) {
      assert.doesNotMatch(t.replace(/Sa Kỳ|Lý Sơn/g, ''), viet, name);
      assert.doesNotMatch(t, /undefined|NaN|\d\/\d/, name);
    }
    for (const d of days) assert.equal(!!d.note, !!d.note_en, name);
  }
  assert.match(all.ban.sea_status.detail_en, /not running from 20 Dec 2026, until further notice/);
  assert.equal(all.dated.sea_status.resume_estimate_en, 'After 24 Dec 2026');
  assert.equal(all.waiting.sea_status.level, 'suspended');
  assert.match(all.remembered.sea_status.detail_en, /has not posted a restart notice/);
});

test('OCR mất dấu vẫn nhận ra', () => {
  const n = analyzeNotice('THONG BAO Ngay 05/01/2027 KHONG XUAT TAU', '2027-01-04');
  assert.equal(n.kind, 'ban');
  assert.equal(n.from, '2027-01-05');
  assert.equal(banCovers(n, '2027-01-04', '2027-01-04'), false);
  assert.equal(banCovers(n, '2027-01-05', '2027-01-04'), true);
});

test('tạm dừng có ngày kết thúc', () => {
  const n = analyzeNotice('Tạm dừng hoạt động tuyến Sa Kỳ - Lý Sơn từ ngày 21/12/2026 đến hết ngày 22/12/2026', '2026-12-20');
  assert.equal(n.kind, 'ban');
  assert.equal(n.from, '2026-12-21');
  assert.equal(n.until, '2026-12-22');
  assert.equal(banCovers(n, '2026-12-20', '2026-12-20'), false);
  assert.equal(banCovers(n, '2026-12-22', '2026-12-20'), true);
  assert.equal(banCovers(n, '2026-12-23', '2026-12-20'), false);
});

test('thông báo chạy lại không bị hiểu là cấm', () => {
  const n = analyzeNotice('Sau thời gian tạm dừng, các tàu hoạt động trở lại từ ngày 23/12/2026', '2026-12-22');
  assert.equal(n.kind, 'resume');
  assert.equal(n.from, '2026-12-23');
});

test('quảng cáo, tin khác', () => {
  const n = analyzeNotice('Nhiệt liệt chào mừng Tuần văn hóa - Đại đoàn kết toàn dân tộc 24-11', '2026-12-20');
  assert.equal(n.kind, 'other');
});

test('nhớ lệnh cấm khi cảng gỡ ảnh mà chưa có chuyến', () => {
  const prevBan = { ...analyzeNotice(REAL_NOTICE, '2026-12-20'), image: 'a.png', first_seen: 't0' };
  const base = { shownBan: null, shownResume: null, prevBan, todayIso: '2026-12-21', now: 't1' };

  // Ảnh bị gỡ, hôm nay vẫn 0 chuyến: vẫn cấm.
  assert.equal(decideBan({ ...base, hasTripsToday: false }).source, 'remembered');
  // Trang cảng đăng chuyến trở lại: hết cấm.
  assert.equal(decideBan({ ...base, hasTripsToday: true }).ban, null);
  // Cảng đăng thông báo chạy lại: hết cấm.
  const resume = analyzeNotice('Tàu hoạt động trở lại từ ngày 21/12/2026', '2026-12-21');
  assert.equal(decideBan({ ...base, hasTripsToday: false, shownResume: resume }).ban, null);
  // Lệnh cấm có ngày kết thúc đã qua: hết cấm.
  const ended = { ...prevBan, until: '2026-12-20', untilFurtherNotice: false };
  assert.equal(decideBan({ ...base, prevBan: ended, hasTripsToday: false }).ban, null);
  // Cùng ảnh vẫn đang đăng: giữ thời điểm thấy lần đầu.
  const again = decideBan({ ...base, shownBan: { ...prevBan }, hasTripsToday: false });
  assert.equal(again.source, 'shown');
  assert.equal(again.ban.first_seen, 't0');
});

test('các cách ghi "chạy lại" và "dự kiến"', () => {
  for (const t of ['Tàu xuất bến bình thường từ ngày 23/12/2026', 'Tuyến tiếp tục hoạt động từ 23/12/2026', 'Tàu chạy lại ngày 23/12/2026']) {
    const n = analyzeNotice(t, '2026-12-22');
    assert.equal(n.kind, 'resume', t);
    assert.equal(n.from, '2026-12-23', t);
    assert.equal(n.expected, false, t);
  }
  assert.equal(analyzeNotice('Ngày 22/12/2026. Dự kiến tàu hoạt động trở lại vào ngày 24/12/2026', '2026-12-22').from, '2026-12-24');
});

test('ảnh nói "không xuất tàu" thì luôn là cấm, dù có nhắc chuyện chạy lại', () => {
  for (const t of [
    'Ngày 23/12/2026 KHÔNG XUẤT TÀU. Khi tàu hoạt động trở lại cảng sẽ thông báo',
    'Tàu chưa hoạt động trở lại trong ngày 23/12/2026',
  ]) assert.equal(analyzeNotice(t, '2026-12-22').kind, 'ban', t);
});

test('trang đăng cả ảnh cấm cũ và ảnh chạy lại: theo tin áp dụng muộn hơn', () => {
  const ban = d => ({ ...analyzeNotice(`Ngày ${d}/12/2026 KHÔNG XUẤT TÀU`, '2026-12-22'), image: 'b' });
  const res = d => ({ ...analyzeNotice(`Tàu hoạt động trở lại từ ngày ${d}/12/2026`, '2026-12-22'), image: 'r' });
  const base = { prevBan: null, hasTripsToday: false, todayIso: '2026-12-22', now: 't' };
  assert.equal(decideBan({ ...base, shownBan: ban(22), shownResume: res(23) }).ban, null);
  assert.equal(decideBan({ ...base, shownBan: ban(24), shownResume: res(23) }).ban.from, '2026-12-24');
});

test('đọc ngày dự kiến ở nhiều cách ghi', () => {
  for (const t of ['Dự kiến xuất tàu vào ngày 24/12/2026', 'Dự kiến ngày 24/12/2026 tàu hoạt động trở lại', 'Ngày 23/12/2026: dự kiến có tàu ngày 24/12/2026']) {
    const n = analyzeNotice(t, '2026-12-22');
    assert.deepEqual([n.kind, n.from, n.expected], ['resume', '2026-12-24', true], t);
  }
  const no = analyzeNotice('Dự kiến không xuất tàu ngày 24/12/2026', '2026-12-22');
  assert.deepEqual([no.kind, no.from, no.expectedDate], ['ban', '2026-12-24', undefined]);
});

test('không đọc được dòng chính: cảnh báo chứ không báo có tàu bình thường', () => {
  const { buildStatus } = require('./port_status');
  // Chữ máy đọc sai từ thông báo thật ngày 23/12/2026.
  const garbled = `~ÁÝ#TnônG / BÁO)_\n\nNgày 23/12/2026\nTuyến Sa Kỳ - Lý Sơn\n\n@) DI1A" TP hÔ NI” ThBÀ TAI\n\nKính mong Quý hành khách, doanh nghiệp và các đơn vị liên quan`;
  const run = (text, todayIso = '2026-12-23', previous = {}) => buildStatus({
    days: [{ date: todayIso, display: 'x', ferries: [{ from: 'Sa Kỳ', to: 'Lý Sơn', depart: '09:00' }] }],
    notices: [{ image: 'a.png', text }], previous, todayIso, now: 't',
  });
  assert.equal(run(garbled).sea_status.level, 'warning');
  assert.equal(run(garbled).sea_status.notice_image, 'a.png');
  assert.equal(run(null).sea_status.level, 'warning');
  // Đọc được cả hai bản thì hiểu là chạy lại.
  const both = run(`Ngày 23/12/2026\nTuyến Sa Kỳ - Lý Sơn\n@ HOẠT ĐỘNG TRỞ LẠI\n\n${garbled}`);
  assert.equal(both.sea_status.level, 'ok');
  assert.equal(both.port_resume.from, '2026-12-23');
  // Đang có lệnh cấm mà ảnh mới chưa đọc được: giữ lệnh cấm.
  const prevBan = { ...analyzeNotice(REAL_NOTICE, '2026-12-20'), image: 'b.png' };
  assert.equal(run(garbled, '2026-12-23', { port_ban: prevBan }).sea_status.level, 'suspended');
  // Tin cũ hoặc quảng cáo thì bỏ qua.
  assert.equal(run(garbled, '2026-12-24').sea_status.level, 'ok');
  assert.equal(run('Nhiệt liệt chào mừng Tuần văn hóa 24-12').sea_status.level, 'ok');
});

// Chữ máy đọc được từ ảnh thật cảng đăng trưa 24/12/2026 (hai lượt đọc).
const REAL_CHANGE = "CẾ`* °“ THÔNG BẢO\nĐIỀU CHỈNH LỊCH TÀU\n—— ——\n\nDo ảnh hưởng của thời tiết, lịch tàu tuyến Sa Kỳ - Lý Sơn và ngược lại\nngày 25/12/2026 được điều chỉnh và tổ chức 02 chuyến buổi sáng,\ncụ thể như sau:\n\n[_ Ngày | Thứ) Tuyến hành trình Giờ khởi hành\n\nSŠ LýSơn>SaKỳ  AnVĩnh Express 08:00\n\n25/12/2026. T6\nS SaKỳ = Lý Sơn Siêu Tốc Hòa Bình 09:00\n\nKính mong Quý hành khách, doanh nghiệp và các đơn vị liên quan\nthông cảm và chủ động sắp xếp kế hoạch đi lại.\nTrân trọng thông báo!\n\nse. U0-Á/1J0/ 514 (CC) cangsaky.com.vn ¬š\n\n\n\nDo ảnh hưởng của thời tiết, lịch tàu tuyến Sa Kỳ - Lý Sơn và ngược lại\nngày 25/12/2026 được điều chỉnh và tổ chức 02 chuyến buổi sáng,\ncụ thể như sau:\n\n| Bà | Thứ | — Tuyế \" | tì R s ê n tà U _6 ời hở nà nh.\nLý Sơn => SaKỳ An Vĩnh Express _ 08:00 -\nSa Kỳ —> Lý Sơn, SiêuTốcHòaBình ({ 09:00...\n\n25/12/2026. T6\n\nKính mong Quý hành khách, doanh nghiệp và các đơn vị liên quan\nthông cảm và chủ động sắp xếp kế hoạch đi lại.\nTrân trọng thông báo!\n\n| '6ÕÖ. Mua vé online tại: 7071 12)/-1-14 () cangsaky.com.vn Bo\n";
const TWO = [
  { from: 'Sa Kỳ', to: 'Lý Sơn', depart: '09:00' },
  { from: 'Lý Sơn', to: 'Sa Kỳ', depart: '08:00' },
];
const DAY = (d, ferries) => ({ date: `2026-12-${d}`, display: `${d}/12/2026`, ferries });
const status = (text, days, { today = '2026-12-24', previous = {} } = {}) => {
  const { buildStatus } = require('./port_status');
  const texts = Array.isArray(text) ? text : [text];
  return buildStatus({ days, notices: texts.map((t, i) => ({ image: `${i}.png`, text: t })), previous, todayIso: today, now: 't' });
};

test('thông báo thật "Điều chỉnh lịch tàu" ngày 25/12/2026', () => {
  const n = analyzeNotice(REAL_CHANGE, '2026-12-24');
  assert.deepEqual(
    [n.kind, n.from, n.until, n.onwards, n.weather, n.trips, n.times],
    ['change', '2026-12-25', null, false, true, 2, ['08:00', '09:00']],
  );
  const s = status(REAL_CHANGE, [DAY(24, TWO), DAY(25, TWO), DAY(26, [])]);
  assert.equal(s.sea_status.level, 'warning');
  assert.equal(s.sea_status.message, 'Cảng đổi lịch tàu ngày 25/12/2026');
  assert.match(s.sea_status.detail, /^Do thời tiết, ngày 25\/12 có 2 chuyến: 08:00 Lý Sơn → Sa Kỳ, 09:00 Sa Kỳ → Lý Sơn\. Cần kiểm tra lại/);
  assert.match(s.sea_status.detail_en, /^Because of the weather, 2 ferries on 25 Dec: 08:00 Lý Sơn → Sa Kỳ, 09:00/);
  assert.equal(s.sea_status.notice_image, '0.png');
  // Tàu vẫn chạy: không ngày nào bị ẩn chuyến.
  assert.ok(s.days.every(d => !d.suspended));
  // Đúng ngày đổi lịch vẫn nhắc, qua ngày thì thôi.
  assert.equal(status(REAL_CHANGE, [DAY(25, TWO)], { today: '2026-12-25' }).sea_status.level, 'warning');
  assert.equal(status(REAL_CHANGE, [DAY(26, TWO)], { today: '2026-12-26' }).sea_status.level, 'ok');
});

test('đổi lịch: lịch trên trang cảng chưa khớp với ảnh thì không nêu giờ', () => {
  const old = [...TWO, { from: 'Sa Kỳ', to: 'Lý Sơn', depart: '15:00' }];
  for (const trips of [old, [], [TWO[0], { ...TWO[1], depart: '10:00' }]]) {
    const { detail, detail_en } = status(REAL_CHANGE, [DAY(24, TWO), DAY(25, trips)]).sea_status;
    assert.match(detail, /Do thời tiết, cảng Sa Kỳ điều chỉnh lịch tàu\. Hãy xem ảnh thông báo/);
    assert.doesNotMatch(detail + detail_en, /\d:\d\d/);
  }
});

test('đổi lịch: các cách ghi ngày', () => {
  const read = t => { const n = analyzeNotice(t, '2026-12-24'); return [n.kind, n.from, n.until, n.summary]; };
  assert.deepEqual(read('Thay đổi giờ tàu từ ngày 01/01/2027'), ['change', '2027-01-01', null, 'Cảng đổi lịch tàu từ ngày 01/01/2027']);
  assert.deepEqual(read('Điều chỉnh lịch tàu từ ngày 25/12/2026 đến ngày 27/12/2026'),
    ['change', '2026-12-25', '2026-12-27', 'Cảng đổi lịch tàu từ ngày 25/12/2026 đến ngày 27/12/2026']);
  assert.deepEqual(read('Tăng cường 02 chuyến phục vụ khách dịp Tết'), ['change', null, null, 'Cảng có thông báo đổi lịch tàu']);
  assert.equal(analyzeNotice('Nhiệt liệt chào mừng năm mới. Mua vé online', '2026-12-24').kind, 'other');
});

test('đổi lịch kèm bỏ vài chuyến không bị hiểu là cấm tàu', () => {
  const soft = 'Điều chỉnh lịch tàu ngày 25/12/2026: tạm dừng chuyến 15:00, tổ chức 02 chuyến buổi sáng';
  assert.equal(analyzeNotice(soft, '2026-12-24').kind, 'change');
  // "Không xuất bến" mà lịch cảng còn đúng số chuyến đã ghi: đổi lịch. Lịch không khớp: coi là cấm cho an toàn.
  const hard = 'Điều chỉnh lịch tàu ngày 25/12/2026: chuyến chiều không xuất bến, tổ chức 02 chuyến buổi sáng';
  const kept = status(hard, [DAY(24, TWO), DAY(25, TWO)]);
  assert.deepEqual([kept.port_ban, kept.sea_status.topic], [null, 'change']);
  const gone = status(hard, [DAY(24, TWO), DAY(25, [])]);
  assert.equal(gone.port_ban.from, '2026-12-25');
  assert.equal(gone.port_ban.partial, undefined);
  // Dừng hẳn cả tuyến thì vẫn là cấm, dù có chữ "thay đổi".
  assert.equal(analyzeNotice('Thay đổi lịch: tạm dừng hoạt động tuyến Sa Kỳ - Lý Sơn từ ngày 25/12/2026', '2026-12-24').kind, 'ban');
});

test('đang ngừng tàu mà cảng đăng lịch điều chỉnh: hiểu là chạy lại từ ngày đó', () => {
  const prevBan = { ...analyzeNotice(REAL_NOTICE, '2026-12-20'), image: 'b.png' };
  const days = [DAY(24, []), DAY(25, TWO)];
  const first = status(REAL_CHANGE, days, { previous: { port_ban: prevBan } });
  assert.deepEqual([first.sea_status.level, first.port_ban, first.port_resume.from], ['suspended', null, '2026-12-25']);
  assert.match(first.sea_status.detail, /có tàu trở lại từ ngày 25\/12\/2026, theo lịch điều chỉnh\. Do thời tiết, ngày 25\/12 có 2 chuyến/);
  assert.equal(first.days[1].suspended, undefined);
  // Lần kiểm tra sau vẫn nói như vậy.
  assert.deepEqual(status(REAL_CHANGE, days, { previous: first }).sea_status, first.sea_status);
  // Tới ngày chạy lại.
  const day = status(REAL_CHANGE, [DAY(25, TWO)], { today: '2026-12-25', previous: first });
  assert.equal(day.sea_status.topic, 'change');
});

test('vừa có ảnh đổi lịch vừa có ảnh cấm tàu', () => {
  const ban = d => `Ngày ${d}/12/2026 KHÔNG XUẤT TÀU cho đến khi có thông báo mới`;
  // Cấm đúng ngày đổi lịch: lệnh cấm thắng, không nhắc giờ tàu nữa.
  const same = status([REAL_CHANGE, ban(25)], [DAY(25, TWO)], { today: '2026-12-25' });
  assert.deepEqual([same.sea_status.level, same.port_change], ['suspended', null]);
  assert.doesNotMatch(same.sea_status.detail, /có 2 chuyến/);
  // Cấm từ hôm sau: nói cả hai.
  const later = status([REAL_CHANGE, ban(26)], [DAY(24, TWO), DAY(25, TWO), DAY(26, TWO)]);
  assert.equal(later.port_ban.from, '2026-12-26');
  assert.match(later.sea_status.detail, /ngày 25\/12 có 2 chuyến.*không xuất tàu từ ngày 26\/12\/2026/s);
  assert.equal(later.days[2].suspended, true);
  assert.equal(later.days[1].suspended, undefined);
  // Hôm nay cấm, mai chạy theo lịch điều chỉnh: ngày mai không bị ẩn chuyến.
  const after = status([ban(24), REAL_CHANGE], [DAY(24, []), DAY(25, TWO)]);
  assert.deepEqual([after.sea_status.level, after.port_ban, after.days[1].suspended], ['suspended', null, undefined]);
});

test('đổi lịch cùng lúc với ảnh chưa đọc được, hoặc hôm nay chưa có chuyến: vẫn nói cả hai', () => {
  const unread = status([null, REAL_CHANGE], [DAY(24, TWO), DAY(25, TWO)]);
  assert.match(unread.sea_status.detail, /ngày 25\/12 có 2 chuyến.*App chưa đọc được nội dung/s);
  const none = status(REAL_CHANGE, [DAY(24, []), DAY(25, TWO)]);
  assert.match(none.sea_status.detail, /ngày 25\/12 có 2 chuyến.*App chưa thấy thông báo ngừng tàu/s);
  assert.match(none.sea_status.detail_en, /2 ferries on 25 Dec/);
});

test('lệnh cấm ghi ngày dự kiến có tàu: từ ngày đó không đánh dấu ngừng nữa, trước đó vẫn ngừng', () => {
  const { buildStatus } = require('./port_status');
  const trip = { depart: '08:00', from: 'Sa Kỳ', to: 'Lý Sơn' };
  const s = buildStatus({
    days: ['2026-12-23', '2026-12-24', '2026-12-25'].map(date => ({ date, display: date, ferries: date === '2026-12-25' ? [trip] : [] })),
    notices: [{ image: '1.png', text: 'THÔNG BÁO không xuất tàu từ ngày 23/12/2026. Dự kiến có tàu lại vào ngày 25/12/2026' }],
    previous: {}, todayIso: '2026-12-23', now: 't',
  });
  assert.equal(s.port_ban.expectedDate, '2026-12-25');
  assert.equal(s.sea_status.resume_estimate, 'Ngày 25/12/2026');
  assert.deepEqual(s.days.map(d => !!d.suspended), [true, true, false]);
});
