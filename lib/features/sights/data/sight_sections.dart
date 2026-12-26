import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import 'sections_history.dart';
import 'sections_nature.dart';
import 'sections_temples.dart';
import 'sight.dart';

/// Các mục đọc thêm ở trang điểm đến, theo thứ tự hiện trên trang.
enum SightTopic {
  nature('Vì sao có cảnh này', 'How it was formed', LucideIcons.mountain),
  story('Câu chuyện', 'The story', LucideIcons.bookOpen),
  worship('Thờ ai', 'Who is honored here', LucideIcons.flame),
  see('Xem gì ở đây', 'What to see', LucideIcons.eye),
  festival('Lễ trong năm', 'Festivals', LucideIcons.calendarDays),
  life('Đời sống quanh đây', 'Local life', LucideIcons.users),
  visit('Nên đi thế nào', 'Planning your visit', LucideIcons.route);

  final String _vi, _en;
  final IconData icon;
  const SightTopic(this._vi, this._en, this.icon);

  String get title => say(_vi, _en);
}

/// Một mục đọc thêm. Dấu xuống dòng ngăn các đoạn.
/// Khi sửa tiếng Việt phải sửa cả tiếng Anh.
class SightSection {
  final SightTopic topic;
  final String text;
  final String english;
  const SightSection(this.topic, this.text, this.english);

  List<String> get shownParagraphs => say(text, english).split('\n');
}

/// Nội dung đọc thêm của một điểm, và những nguồn chỉ dùng cho phần này.
///
/// Tự viết lại từ các nguồn, không chép nguyên câu. Nguồn ghi khác nhau thì nói rõ.
/// Không thêm giá, giờ hay số liệu khi chưa có nguồn.
class SightMore {
  final List<SightSection> sections;
  final List<SightSource> sources;
  const SightMore(this.sections, {this.sources = const []});
}

const sightMore = <String, SightMore>{...natureSections, ...historySections, ...templeSections};

extension SightReading on Sight {
  List<SightSection> get sections => sightMore[id]?.sections ?? const [];

  /// Nguồn của cả trang, mỗi nguồn một lần. Sách in không có đường dẫn nên so bằng tên.
  List<SightSource> get allSources {
    final seen = <String>{};
    return [...sources, ...?sightMore[id]?.sources].where((s) => seen.add(s.isBook ? s.title : s.url)).toList();
  }
}

// ---- Nguồn dùng cho phần đọc thêm ----

const _portal = 'https://lyson.quangngai.gov.vn/danh-muc-cot-phai';

const portalHistory = SightSource('Cổng thông tin Lý Sơn: Lịch sử hình thành', '$_portal/gioi-thieu/lich-su-hinh-thanh',
    'Lý Sơn government website: history of the island (in Vietnamese)');
const portalHeritage = SightSource('Cổng thông tin Lý Sơn: Bảo tồn di sản ở Lý Sơn',
    '$_portal/tin-tuc/van-hoa-nghe-thuat/bao-ton-di-san-o-ly-son.html',
    'Lý Sơn government website: heritage on the island (in Vietnamese)');
const garlicStory = SightSource('Cổng thông tin Lý Sơn: Quảng bá du lịch từ câu chuyện của tỏi',
    '$_portal/tin-tuc/kinh-te/quang-ba-du-lich-tu-cau-chuyen-cua-toi.html',
    'Lý Sơn government website: the story of garlic (in Vietnamese)');
const treePortal = SightSource(
    'Cổng thông tin Lý Sơn: Đón bằng Cây Di sản Việt Nam (11/2026)',
    '$_portal/tin-tuc/chinh-tri-xa-hoi/ly-son-long-trong-to-chuc-le-don-nhan-bang-cong-nhan-cay-di-san-viet-nam-'
        'doi-voi-cay-da-sop-tai-thon-tay-an-hai.html',
    'Lý Sơn government website: a Vietnam Heritage Tree (11/2026, in Vietnamese)');

const treeNews = SightSource('Báo Quảng Ngãi: Báu vật xanh nơi chân sóng',
    'https://baoquangngai.vn/bau-vat-xanh-noi-chan-song-3576593.html',
    'Quảng Ngãi newspaper: the old fig tree by the sea (in Vietnamese)');
const raceNews = SightSource('Báo Quảng Ngãi: Lễ hội đua thuyền tứ linh ở Lý Sơn (4/2026)',
    'https://baoquangngai.vn/dac-sac-le-hoi-dua-thuyen-tu-linh-o-dac-khu-ly-son-3580535.html',
    'Quảng Ngãi newspaper: the boat race on Lý Sơn (4/2026, in Vietnamese)');
const whaleTemple = SightSource('Báo Quảng Ngãi: Lăng Tân, nơi thờ cá Ông', 'https://baoquangngai.vn/print/news/45668',
    'Quảng Ngãi newspaper: the Lăng Tân whale temple (in Vietnamese)');

const safetyNews = SightSource(
    'Báo Văn hóa: Đừng đánh đổi an toàn chỉ để có một bức ảnh đẹp ở Lý Sơn (7/2026)',
    'https://baovanhoa.vn/du-lich/dung-danh-doi-an-toan-chi-de-co-mot-buc-anh-dep-o-ly-son-246616.html',
    'Văn Hóa newspaper: staying safe while taking photos on Lý Sơn (7/2026, in Vietnamese)');
const wonderNews = SightSource('Báo Văn hóa: Khám phá Lý Sơn giữa biển khơi',
    'https://baovanhoa.vn/du-lich/kham-pha-ly-son-thieng-duong-giua-bien-khoi-92097.html',
    'Văn Hóa newspaper: exploring Lý Sơn (in Vietnamese)');
const ritualStory = SightSource('Báo Văn hóa: Một nghi lễ tri ân trên đất đảo',
    'https://baovanhoa.vn/bien-dao-to-quoc/mot-nghi-le-tri-an-tren-dat-dao-84692.html',
    'Văn Hóa newspaper: the ceremony for the sailors (in Vietnamese)');
const borderStory = SightSource('Báo Văn hóa: Khúc tráng ca bất tử trên Biển Đông',
    'https://baovanhoa.vn/bien-dao-to-quoc/nhung-cot-moc-chu-quyen-vinh-cuu-bai-2-khuc-trang-ca-bat-tu-tren-bien-dong-44077.html',
    'Văn Hóa newspaper: the men of the Hoàng Sa team (in Vietnamese)');
const horseStory = SightSource('Báo Văn hóa: Tín ngưỡng Bạch Mã nơi đầu sóng Lý Sơn',
    'https://baovanhoa.vn/van-hoa/tin-nguong-bach-ma-noi-dau-song-ly-son-204976.html',
    'Văn Hóa newspaper: the White Horse god on Lý Sơn (in Vietnamese)');

const vneMaldives = SightSource('VnExpress: Đảo Bé ở Lý Sơn (2026)',
    'https://vnexpress.net/hon-dao-duoc-menh-danh-maldives-cua-viet-nam-5097138.html',
    'VnExpress: Đảo Bé (2026, in Vietnamese)');
const vneSummer = SightSource('VnExpress: 8 trải nghiệm ở Lý Sơn mùa hè (2026)',
    'https://vnexpress.net/8-trai-nghiem-khong-the-bo-lo-o-ly-son-mua-he-5097167.html',
    'VnExpress: 8 things to do on Lý Sơn in summer (2026, in Vietnamese)');
const archNews = SightSource('VnExpress: Cổng Tò Vò thành di tích quốc gia (9/2025)',
    'https://vnexpress.net/cong-to-vo-o-dao-ly-son-thanh-di-tich-quoc-gia-4937200.html',
    'VnExpress: the arch becomes a national heritage site (9/2025, in Vietnamese)');
const undersea = SightSource('VnExpress: Vòm đá dung nham dưới đáy biển Lý Sơn (2014)',
    'https://vnexpress.net/phat-hien-vom-da-dung-nham-nui-lua-duoi-day-bien-ly-son-3091584.html',
    'VnExpress: a lava arch under the sea (2014, in Vietnamese)');
const garlicMark = SightSource('VnExpress: Cách phân biệt tỏi Lý Sơn với tỏi nơi khác',
    'https://vnexpress.net/toi-ly-son-co-chi-dan-dia-ly-4123238.html',
    'VnExpress: how to tell Lý Sơn garlic from others (in Vietnamese)');
const gravesNews = SightSource('VnExpress: Nhiều mộ cổ 2.000 năm ở đảo Lý Sơn (2018)',
    'https://vnexpress.net/nhieu-mo-co-2-000-nam-duoc-phat-hien-o-dao-ly-son-3838429.html',
    'VnExpress: 2,000-year-old graves on Lý Sơn (2018, in Vietnamese)');
const fleetDay = SightSource('VnExpress: Tưởng niệm Hải đội Hoàng Sa',
    'https://vnexpress.net/tuong-niem-hai-doi-hoang-sa-2227738.html',
    'VnExpress: remembering the Hoàng Sa sailors (in Vietnamese)');

const fleetWiki = SightSource('Wikipedia: Hải đội Hoàng Sa',
    'https://vi.wikipedia.org/wiki/H%E1%BA%A3i_%C4%91%E1%BB%99i_Ho%C3%A0ng_Sa', 'Wikipedia: the Hoàng Sa team (in Vietnamese)');
