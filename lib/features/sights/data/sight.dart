import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';

/// Nhóm điểm đến, theo thứ tự hiện trong danh sách.
enum SightGroup {
  nature('Biển và núi lửa', 'Sea and volcanoes', LucideIcons.mountain),
  smallIsland('Đảo Bé', 'Đảo Bé', LucideIcons.treePalm),
  hoangSa('Dấu tích Hoàng Sa', 'Hoàng Sa sailors', LucideIcons.sailboat),
  temple('Đình, chùa, lăng', 'Temples and shrines', LucideIcons.landmark),
  life('Đời sống trên đảo', 'Island life', LucideIcons.house);

  final String _vi, _en;
  final IconData icon;
  const SightGroup(this._vi, this._en, this.icon);

  String get title => say(_vi, _en);
}

/// Cấp xếp hạng di tích. Chỉ ghi khi có quyết định hoặc nguồn báo.
enum Heritage {
  national('Di tích quốc gia', 'National heritage site'),
  provincial('Di tích cấp tỉnh', 'Provincial heritage site');

  final String _vi, _en;
  const Heritage(this._vi, this._en);

  String get title => say(_vi, _en);
}

/// Điểm đến nổi bật ở Lý Sơn.
///
/// Nội dung tự viết lại dựa trên các nguồn ghi trong [Sight.sources].
/// Ảnh lấy từ Wikimedia Commons, có giấy phép tự do; phải giữ nguyên tên tác
/// giả và giấy phép ([SightPhoto]); app ghi chung ở trang /credits, không ghi cạnh ảnh.
/// Không thêm giá vé, giờ mở cửa hay số liệu khi chưa có nguồn.
class Sight {
  final String id;
  final String name;

  /// Dòng ngắn dưới tên, dùng ở thẻ Trang chủ.
  final String sub;

  /// Vị trí mô tả bằng lời, ví dụ "Phía tây bắc Đảo Lớn".
  final String area;
  final String intro;
  final List<String> facts;
  final List<String> tips;
  final List<SightPhoto> photos;

  /// Ảnh xoay quanh được. Có thì trang hiện nút "Xem ảnh 360°".
  final SightPanorama? panorama;

  /// Ảnh nhỏ cho thẻ ở Trang chủ (nhẹ hơn ảnh lớn).
  final String? thumb;
  final List<SightSource> sources;

  final SightGroup group;
  final Heritage? heritage;

  /// Năm được xếp hạng [heritage].
  final int? listedIn;

  /// Lúc nên đến, ví dụ "bình minh".
  final String? bestTime;

  /// Cảnh báo an toàn hoặc tạm đóng. Luôn ghi nguồn và tháng, vì tình hình có thể đã đổi.
  final String? notice;

  /// Cách gọi khác, để tìm kiếm và trợ lý chat nhận ra.
  final List<String> aliases;
  final SightEnglish english;

  const Sight({
    required this.id,
    required this.name,
    required this.sub,
    required this.area,
    required this.intro,
    this.facts = const [],
    this.tips = const [],
    this.photos = const [],
    this.panorama,
    this.thumb,
    this.sources = const [],
    required this.group,
    this.heritage,
    this.listedIn,
    this.bestTime,
    this.notice,
    this.aliases = const [],
    required this.english,
  });

  bool get hasPhoto => photos.isNotEmpty;

  // Chữ theo thứ tiếng khách đang chọn.
  String get shownName => say(name, english.name);
  String get shownSub => say(sub, english.sub);
  String get shownArea => say(area, english.area);
  String get shownIntro => say(intro, english.intro);
  List<String> get shownFacts => AppLanguage.english ? english.facts : facts;
  List<String> get shownTips => AppLanguage.english ? english.tips : tips;
  String? get shownBestTime => AppLanguage.english ? english.bestTime : bestTime;
  String? get shownNotice => AppLanguage.english ? english.notice : notice;

  /// "Di tích quốc gia · 2013".
  String? get shownHeritage => heritage == null ? null : '${heritage!.title}${listedIn == null ? '' : ' · $listedIn'}';
}

/// Bản tiếng Anh. Khi sửa tiếng Việt phải sửa cả ở đây.
/// [name] và [sub] trùng với bài nghe (tools/audio/scripts_en.json).
class SightEnglish {
  final String name;
  final String sub;
  final String area;
  final String intro;
  final List<String> facts;
  final List<String> tips;
  final String? bestTime;
  final String? notice;

  const SightEnglish({
    required this.name,
    required this.sub,
    required this.area,
    required this.intro,
    this.facts = const [],
    this.tips = const [],
    this.bestTime,
    this.notice,
  });
}

/// Ảnh xoay quanh được, tạo bằng tools/pano.py từ ảnh toàn cảnh chụp bằng điện thoại.
class SightPanorama {
  final String asset;
  final String author;

  /// Đứng ở đâu mà chụp, chụp khi nào. Ghi ở trang /credits và đọc cho người dùng trình đọc màn hình.
  final (String, String) from;

  /// Ba số do tools/pano.py in ra: độ rộng, độ cao và độ lệch chân trời, tính bằng độ.
  final double wide, tall, horizon;

  const SightPanorama({
    required this.asset,
    required this.author,
    required this.from,
    this.wide = 360,
    required this.tall,
    this.horizon = 0,
  });

  String get shownFrom => say(from.$1, from.$2);
}

class SightPhoto {
  final String asset;
  final String author;
  final String license;
  final String licenseUrl;

  /// Trang gốc của ảnh trên Wikimedia Commons.
  final String sourceUrl;

  /// Ảnh chụp gì, khi không phải chính điểm đó. (Tiếng Việt, tiếng Anh)
  final (String, String)? caption;

  const SightPhoto({
    required this.asset,
    required this.author,
    required this.license,
    required this.licenseUrl,
    required this.sourceUrl,
    this.caption,
  });

  String? get shownCaption => caption == null ? null : say(caption!.$1, caption!.$2);

  String get shownLicense => license == publicDomain ? say(license, 'Public domain') : license;
}

const publicDomain = 'Phạm vi công cộng';

class SightSource {
  final String title;

  /// Đường dẫn. Để trống khi nguồn là sách in.
  final String url;

  /// Tên tiếng Anh. Null thì tra trong bảng dịch chung.
  final String? english;
  const SightSource(this.title, this.url, [this.english]);

  /// Sách "Địa chí huyện Lý Sơn", nguồn gốc của mọi điểm đến. [pages] là số trang trong sách.
  /// Chỉ viết lại ý bằng lời của app, không chép đoạn văn hay ảnh của sách.
  const SightSource.book(String pages)
      : title = 'Địa chí huyện Lý Sơn, NXB Khoa học xã hội, 2024, trang $pages',
        url = '',
        english = 'Địa chí huyện Lý Sơn (the Lý Sơn district book, 2024, in Vietnamese), pages $pages';

  bool get isBook => url.isEmpty;

  String get shownTitle => say(title, english ?? tr(title));
}

const ccBy3 = 'https://creativecommons.org/licenses/by/3.0/';
const ccBySa3 = 'https://creativecommons.org/licenses/by-sa/3.0/';
const ccBySa4 = 'https://creativecommons.org/licenses/by-sa/4.0/';
const pdMark = 'https://creativecommons.org/publicdomain/mark/1.0/';
const commons = 'https://commons.wikimedia.org/wiki/File:';

/// Tin mới hơn sách: xếp hạng năm 2025 và cảnh báo an toàn.
const safetyNews = SightSource(
    'Báo Văn hóa: Đừng đánh đổi an toàn chỉ để có một bức ảnh đẹp ở Lý Sơn (7/2026)',
    'https://baovanhoa.vn/du-lich/dung-danh-doi-an-toan-chi-de-co-mot-buc-anh-dep-o-ly-son-246616.html',
    'Văn Hóa newspaper: staying safe while taking photos on Lý Sơn (7/2026, in Vietnamese)');
const archNews = SightSource('VnExpress: Cổng Tò Vò thành di tích quốc gia (9/2025)',
    'https://vnexpress.net/cong-to-vo-o-dao-ly-son-thanh-di-tich-quoc-gia-4937200.html',
    'VnExpress: the arch becomes a national heritage site (9/2025, in Vietnamese)');

/// Lưu ý chung cho nơi thờ tự.
const templeTip = 'Đây là nơi thờ tự: mặc kín đáo, giữ yên lặng, không chạm vào đồ thờ.';
const templeTipEn = 'This is a place of worship. Dress modestly, keep quiet and do not touch things on the altars.';
const askKeeperTip = 'Ngày thường cửa có thể đóng. Muốn vào trong, hãy hỏi người trông coi hoặc nhà bên cạnh.';
const askKeeperTipEn = 'The doors may be closed on normal days. To go in, ask the keeper or a neighbor.';
