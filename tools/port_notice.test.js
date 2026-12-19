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
