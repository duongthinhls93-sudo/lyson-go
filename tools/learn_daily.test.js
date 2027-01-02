// Chạy: node --test tools/learn_daily.test.js
const test = require('node:test');
const assert = require('node:assert');
const { readPortal, readPortalMedia, readBaoVanHoa, readRss, calmTitle, topicOf, pick, merge, safeUrl } = require('./learn_daily');

test('đọc danh sách tin của trang đặc khu', () => {
  const html = `<div class="article-item"><article class="item-block"><span class="article-date"><i class="fa"></i>Thứ sáu, 28/08/2026</span>
    <a class="article-title common-title" href="/danh-muc-cot-phai/tin-tuc/a.html" title="L&#221; SƠN SẴN S&#192;NG Đ&#211;N KH&#193;CH DỊP LỄ QUỐC KH&#193;NH 2/9">x</a></article></div>`;
  assert.deepStrictEqual(readPortal(html), [
    { date: '2026-08-28', url: 'https://lyson.quangngai.gov.vn/danh-muc-cot-phai/tin-tuc/a.html', title: 'LÝ SƠN SẴN SÀNG ĐÓN KHÁCH DỊP LỄ QUỐC KHÁNH 2/9' },
  ]);
  assert.strictEqual(pick(readPortal(html), 'portal')[0].title, 'Lý Sơn sẵn sàng đón khách dịp lễ Quốc khánh 2/9');
});

test('tin đa phương tiện lấy ngày theo ảnh', () => {
  const html = '<a class="thumb" href="/tin-da-phuong-tien/b.html" title="Lễ hội chèo SUP" target="_self"> <img src="/upload/2006771/20260608/b.jpg">';
  assert.strictEqual(readPortalMedia(html)[0].date, '2026-06-08');
});

test('đọc Báo Văn Hóa và RSS', () => {
  const html = '<article class="card"><time datetime="2026-12-09T21:54:56+07:00">09/12</time><h3 class="card__title"><a href="/ly-son.html" data-x="t"><mark>Lý</mark> <mark>Sơn</mark> đón khách</a></h3></article>';
  assert.deepStrictEqual(readBaoVanHoa(html), [{ date: '2026-12-09', url: 'https://baovanhoa.vn/ly-son.html', title: 'Lý Sơn đón khách', more: '' }]);
  // 23:30 giờ quốc tế đã là hôm sau ở Việt Nam.
  const xml = '<item><title><![CDATA[Đi Lý Sơn & Đảo Bé]]></title><link>https://vnexpress.net/a.html</link><pubDate>Fri, 01 Jan 2027 23:30:00 GMT</pubDate></item>';
  assert.strictEqual(readRss(xml)[0].date, '2027-01-02');
  assert.strictEqual(readRss(xml)[0].title, 'Đi Lý Sơn & Đảo Bé');
});

test('đổi tên viết hoa hết thành chữ thường, giữ tên riêng', () => {
  assert.strictEqual(calmTitle('VIETTEL QUẢNG NGÃI ĐỀ XUẤT INTERNET VỆ TINH STARLINK TẠI LÝ SƠN'), 'Viettel Quảng Ngãi đề xuất Internet vệ tinh Starlink tại Lý Sơn');
  assert.strictEqual(calmTitle('Ngư dân Lý Sơn làm du lịch'), 'Ngư dân Lý Sơn làm du lịch');
});

test('chọn tin có ích cho khách, bỏ chuyện nội bộ', () => {
  assert.strictEqual(topicOf('Tạm đóng cửa đường lên Giếng Tiền vì sạt lở'), 'alert');
  assert.strictEqual(topicOf('Lý Sơn tổ chức lễ hội đua thuyền Tứ linh'), 'event');
  assert.strictEqual(topicOf('Lý Sơn đón hơn 7.000 lượt khách dịp Giỗ Tổ Hùng Vương'), 'visit');
  for (const t of [
    'HĐND đặc khu Lý Sơn tổ chức Kỳ họp thứ 6',
    'Đặc khu Lý Sơn thăm, chúc mừng Giáng sinh năm 2026 tại các cơ sở tôn giáo',
    'Công khai danh sách công dân trong độ tuổi thực hiện nghĩa vụ quân sự năm 2027',
    'Lý Sơn ra quân bảo đảm an ninh, trật tự Tết Nguyên đán Đinh Mùi 2027',
    'Hội nghị tổng kết công tác phát triển du lịch năm 2024',
  ]) assert.strictEqual(topicOf(t), null, t);
});

test('báo viết nhiều nơi: chỉ lấy bài có tên Lý Sơn', () => {
  const at = { date: '2026-12-09', url: 'https://baovanhoa.vn/a.html' };
  assert.strictEqual(pick([{ ...at, title: 'Sơn La nâng cao hiệu quả quản lý du lịch' }], 'baovanhoa').length, 0);
  assert.strictEqual(pick([{ ...at, title: 'Ngư dân Lý Sơn làm du lịch' }], 'baovanhoa').length, 1);
});

test('chỉ nhận đường dẫn của nguồn đã chọn', () => {
  assert.ok(safeUrl('https://baovanhoa.vn/a.html'));
  for (const u of ['http://baovanhoa.vn/a.html', 'https://baovanhoa.vn.evil.com/a', 'javascript:alert(1)', 'https://a@baovanhoa.vn/x', 'không phải link']) assert.strictEqual(safeUrl(u), null, u);
});

test('gộp tin: bỏ trùng, bỏ bài quá cũ và bài ghi ngày tương lai, mới nhất trước', () => {
  const item = (title, date, url) => ({ title, date, url: `https://baovanhoa.vn/${url}`, source: 'Báo Văn Hóa', topic: 'visit' });
  const out = merge(
    [item('Tin cũ còn hạn', '2026-10-01', 'a'), item('Tin quá cũ', '2024-01-01', 'b'), item('Trùng đường dẫn', '2026-12-01', 'c')],
    [item('Trùng đường dẫn, tên sửa', '2026-12-01', 'c'), item('TIN CŨ, CÒN HẠN!', '2026-10-02', 'd'), item('Ngày mai', '2027-01-03', 'e')],
    '2027-01-02',
  );
  assert.deepStrictEqual(out.map(i => i.url.slice(-1)), ['c', 'd']);
});
