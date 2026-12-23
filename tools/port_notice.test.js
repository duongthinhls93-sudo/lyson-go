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
