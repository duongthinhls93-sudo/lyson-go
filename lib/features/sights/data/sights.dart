import '../../../core/services/language.dart';

/// Điểm đến nổi bật ở Lý Sơn.
///
/// Nội dung tự viết lại dựa trên các nguồn ghi trong [Sight.sources].
/// Ảnh lấy từ Wikimedia Commons, có giấy phép tự do; phải giữ nguyên tên tác
/// giả và giấy phép ([SightPhoto]) khi hiển thị.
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

  /// Ảnh nhỏ cho thẻ ở Trang chủ (nhẹ hơn ảnh lớn).
  final String? thumb;
  final List<SightSource> sources;

  /// Id điểm trên bản đồ (map_data.dart). Null nếu không gắn với một điểm.
  final String? mapPointId;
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
    this.thumb,
    this.sources = const [],
    this.mapPointId,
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

  /// Chữ để tìm kiếm. Khách chọn English vẫn tìm được bằng tên tiếng Việt.
  String get searchText => say('$name $sub', '$name $sub ${english.name} ${english.sub}');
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

  const SightEnglish({
    required this.name,
    required this.sub,
    required this.area,
    required this.intro,
    this.facts = const [],
    this.tips = const [],
  });
}

class SightPhoto {
  final String asset;
  final String author;
  final String license;
  final String licenseUrl;

  /// Trang gốc của ảnh trên Wikimedia Commons.
  final String sourceUrl;

  const SightPhoto({
    required this.asset,
    required this.author,
    required this.license,
    required this.licenseUrl,
    required this.sourceUrl,
  });

  String get shownLicense => license == publicDomain ? say(license, 'Public domain') : license;
}

const publicDomain = 'Phạm vi công cộng';

class SightSource {
  final String title;
  final String url;

  /// Tên tiếng Anh. Null thì giữ tên gốc: nguồn là trang tiếng Việt.
  final String? english;
  const SightSource(this.title, this.url, [this.english]);

  String get shownTitle => say(title, english ?? title);
}

const _ccBy3 = 'https://creativecommons.org/licenses/by/3.0/';
const _ccBySa3 = 'https://creativecommons.org/licenses/by-sa/3.0/';
const _ccBySa4 = 'https://creativecommons.org/licenses/by-sa/4.0/';
const _pdMark = 'https://creativecommons.org/publicdomain/mark/1.0/';
const _commons = 'https://commons.wikimedia.org/wiki/File:';

/// Đo tuổi đá bazan: Lý Sơn khoảng 1,1–0,9 triệu năm và 0,4 triệu năm.
const basaltStudy = SightSource('Nghiên cứu bazan ven biển Việt Nam (2025, tiếng Anh)',
    'https://www.sciencedirect.com/science/article/abs/pii/S1367912025000045', 'Study of basalts along the coast of Vietnam (2025)');

const _wikiLySon = SightSource('Wikipedia: Lý Sơn', 'https://vi.wikipedia.org/wiki/L%C3%BD_S%C6%A1n',
    'Wikipedia: Lý Sơn (in Vietnamese)');

const sights = <Sight>[
  Sight(
    id: 'sight_daobe',
    name: 'Đảo Bé',
    sub: 'Biển xanh trong vắt',
    area: 'Đảo nhỏ phía bắc Đảo Lớn',
    intro: 'Đảo Bé, tên cũ là cù lao Bờ Bãi, là hòn đảo nhỏ nằm phía bắc Đảo Lớn. '
        'Nơi đây nổi tiếng với nước biển xanh trong, bãi cát nhỏ xen giữa những ghềnh đá '
        'bazan sẫm màu.',
    facts: [
      'Thuộc thôn Bắc An Bình, đặc khu Lý Sơn.',
      'Trên đảo có một vòm đá nhỏ, thường được gọi là "Cổng Tò Vò mini".',
    ],
    tips: [
      'Đi tàu hoặc ca nô từ Đảo Lớn. Giờ chạy và giá vé thay đổi theo mùa, '
          'cần kiểm tra lại tại cảng trước khi đi.',
      'Khi biển động, tàu ra Đảo Bé có thể tạm dừng.',
      'Ghềnh đá sắc và trơn: nên mang giày đi biển.',
    ],
    thumb: 'assets/images/sights/daobe_thumb.webp',
    photos: [
      SightPhoto(
        asset: 'assets/images/sights/daobe_1.webp',
        author: 'Đôi Ta Đi',
        license: 'CC BY-SA 4.0',
        licenseUrl: _ccBySa4,
        sourceUrl: '${_commons}B%C3%A3i_t%E1%BA%AFm_%C4%91%E1%BA%A3o_b%C3%A9_L%C3%BD_S%C6%A1n.jpg',
      ),
      SightPhoto(
        asset: 'assets/images/sights/daobe_2.webp',
        author: 'Đôi Ta Đi',
        license: 'CC BY-SA 4.0',
        licenseUrl: _ccBySa4,
        sourceUrl: '${_commons}M%E1%BB%99t_g%C3%B3c_%C4%91%E1%BA%A3o_b%C3%A9_l%C3%BD_s%C6%A1n.jpg',
      ),
    ],
    sources: [
      _wikiLySon,
      SightSource('Wikipedia: Cổng Tò Vò (Lý Sơn)', 'https://vi.wikipedia.org/wiki/C%E1%BB%95ng_T%C3%B2_V%C3%B2_(L%C3%BD_S%C6%A1n)',
          'Wikipedia: Tò Vò Gate (in Vietnamese)'),
    ],
    mapPointId: 'sight_daobe',
    english: SightEnglish(
      name: 'Đảo Bé (Small Island)',
      sub: 'Clear blue water',
      area: 'A small island north of the main island',
      intro: 'Đảo Bé, once called Bờ Bãi, is a small island just north of the main island. It is '
          'known for its clear blue water and small sandy beaches between dark basalt rocks.',
      facts: [
        'It belongs to Bắc An Bình village, in the Lý Sơn special zone.',
        'The island has a small rock arch, often called the "mini Tò Vò Gate".',
      ],
      tips: [
        'Take a boat from the main island. Times and fares change with the season, so check at '
            'the port before you go.',
        'When the sea is rough, boats to Đảo Bé may stop running.',
        'The rocks are sharp and slippery. Bring water shoes.',
      ],
    ),
  ),
  Sight(
    id: 'sight_tovo',
    name: 'Cổng Tò Vò',
    sub: 'Ngắm hoàng hôn',
    area: 'Phía tây bắc Đảo Lớn',
    intro: 'Vòm đá tự nhiên nằm sát mép biển. Vòm được tạo từ dung nham của núi lửa '
        'Giếng Tiền. Về sau sóng biển bào mòn lớp đá yếu ở giữa, để lại cổng đá có hình '
        'giống tổ con tò vò. Đây là nơi nhiều người chọn để ngắm hoàng hôn.',
    facts: [
      'Cổng đá dài khoảng 20 m. Chiều cao thay đổi theo mực thủy triều.',
      'Quanh cổng là thềm đá bazan, bãi đá và rạn san hô.',
      'Được xếp hạng di tích quốc gia (danh lam thắng cảnh) tháng 9/2025.',
    ],
    tips: [
      'Thềm đá bazan có thể trơn và sắc: nên mang giày bám tốt.',
      'Chú ý sóng khi đứng sát mép đá, nhất là lúc thủy triều lên.',
    ],
    thumb: 'assets/images/sights/tovo_thumb.webp',
    photos: [
      SightPhoto(
        asset: 'assets/images/sights/tovo_1.webp',
        author: 'minhphuc_99kdd',
        license: publicDomain,
        licenseUrl: _pdMark,
        sourceUrl: '${_commons}Ly_Son_Islands_(15006161705).jpg',
      ),
    ],
    sources: [
      SightSource('Wikipedia: Cổng Tò Vò (Lý Sơn)', 'https://vi.wikipedia.org/wiki/C%E1%BB%95ng_T%C3%B2_V%C3%B2_(L%C3%BD_S%C6%A1n)',
          'Wikipedia: Tò Vò Gate (in Vietnamese)'),
    ],
    mapPointId: 'sight_tovo',
    english: SightEnglish(
      name: 'Tò Vò Gate',
      sub: 'Sunset by the sea',
      area: 'Northwest side of the main island',
      intro: 'A natural rock arch right at the edge of the sea. It was made by lava from the Giếng '
          'Tiền volcano. Over time, waves wore away the softer rock in the middle and left a gate '
          'shaped like the nest of a mud wasp, which is called tò vò in Vietnamese. Many people '
          'come here to watch the sunset.',
      facts: [
        'The arch is about 20 m long. Its height above the water changes with the tide.',
        'Around it are basalt ledges, rocky beaches and coral reefs.',
        'It was listed as a national scenic site in September 2025.',
      ],
      tips: [
        'The basalt can be slippery and sharp. Wear shoes with a good grip.',
        'Watch the waves when you stand near the edge, especially when the tide is rising.',
      ],
    ),
  ),
  Sight(
    id: 'sight_chuahang',
    name: 'Chùa Hang',
    sub: 'Chùa trong hang đá',
    area: 'Bờ biển phía bắc Đảo Lớn, dưới chân núi Thới Lới',
    intro: 'Chùa Hang, tên chữ là Thiên Khổng Thạch Tự, nằm trong hang đá lớn nhất ở '
        'Lý Sơn, dưới vách đá cao gần 20 m. Sân chùa nhìn thẳng ra biển, quanh sân có '
        'những cây bàng biển lâu năm.',
    facts: [
      'Hang sâu khoảng 24 m, rộng khoảng 20 m, trần cao khoảng 3,2 m.',
      'Được xếp hạng thắng cảnh quốc gia năm 1994.',
      'Theo tài liệu, nơi đây vốn là đền thờ của người Chăm. Khi người Việt đến khai '
          'phá đảo vào thế kỷ 17, hang trở thành nơi thờ Phật.',
    ],
    tips: [
      'Đây là nơi thờ tự: mặc trang phục kín đáo và giữ yên lặng.',
      'Dịp Tết Nguyên Đán, Phật Đản, Vu Lan chùa có lễ lớn, thường đông người.',
    ],
    thumb: 'assets/images/sights/chuahang_thumb.webp',
    photos: [
      SightPhoto(
        asset: 'assets/images/sights/chuahang_1.webp',
        author: 'Kim Yong Soo (Panoramio)',
        license: 'CC BY 3.0',
        licenseUrl: _ccBy3,
        sourceUrl: '${_commons}Ly_Son_Island_23_-_panoramio.jpg',
      ),
      SightPhoto(
        asset: 'assets/images/sights/chuahang_2.webp',
        author: 'Kim Yong Soo (Panoramio)',
        license: 'CC BY 3.0',
        licenseUrl: _ccBy3,
        sourceUrl: '${_commons}Ly_Son_Island_22_-_panoramio.jpg',
      ),
      SightPhoto(
        asset: 'assets/images/sights/chuahang_3.webp',
        author: 'Kim Yong Soo (Panoramio)',
        license: 'CC BY 3.0',
        licenseUrl: _ccBy3,
        sourceUrl: '${_commons}Ly_Son_Island_26_-_panoramio.jpg',
      ),
    ],
    sources: [
      SightSource('Wikipedia: Chùa Hang (Quảng Ngãi)', 'https://vi.wikipedia.org/wiki/Ch%C3%B9a_Hang_(Qu%E1%BA%A3ng_Ng%C3%A3i)',
          'Wikipedia: Chùa Hang (in Vietnamese)'),
    ],
    mapPointId: 'sight_chuahang',
    english: SightEnglish(
      name: 'Chùa Hang (Cave Pagoda)',
      sub: 'A pagoda inside a cave',
      area: 'North coast of the main island, at the foot of Thới Lới',
      intro: 'Chùa Hang, formally named Thiên Khổng Thạch Tự, sits inside the largest cave on Lý Sơn, '
          'under a cliff almost 20 m high. The courtyard looks straight out to the sea, with old '
          'sea almond trees around it.',
      facts: [
        'The cave is about 24 m deep and 20 m wide. The ceiling is about 3.2 m high.',
        'It was listed as a national scenic site in 1994.',
        'According to historical documents, this was once a temple of the Cham people. When '
            'Vietnamese settlers came to the island in the 17th century, the cave became a place to '
            'worship Buddha.',
      ],
      tips: [
        'This is a place of worship. Dress modestly and keep quiet.',
        "Large ceremonies take place at Lunar New Year (Tết), Buddha's Birthday and Vu Lan. The "
            'pagoda is often crowded then.',
      ],
    ),
  ),
  Sight(
    id: 'sight_thoiloi',
    name: 'Đỉnh Thới Lới',
    sub: 'Núi lửa cao nhất đảo',
    area: 'Phía đông bắc Đảo Lớn',
    intro: 'Đảo Lý Sơn là dấu tích của núi lửa, và Thới Lới là miệng núi lửa lớn nhất '
        'trên Đảo Lớn. Trong lòng miệng núi lửa có hồ Thới Lới. Từ trên cao có thể nhìn '
        'bao quát đảo và biển.',
    facts: [
      'Đỉnh cao khoảng 169 m, là điểm cao nhất đảo.',
      'Phần lớn đảo hình thành khoảng 1 triệu năm trước, theo kết quả đo tuổi đá.',
      'Sỏi núi Thới Lới được người dân rải lên ruộng, góp phần tạo nên vị riêng của tỏi Lý Sơn.',
    ],
    tips: [
      'Đường lên dốc, nhiều khúc cua gấp: người chưa quen lái xe máy nên đi xe điện.',
      'Mang theo nước và mũ che nắng.',
    ],
    thumb: 'assets/images/sights/thoiloi_thumb.webp',
    photos: [
      SightPhoto(
        asset: 'assets/images/sights/thoiloi_1.webp',
        author: 'Nghiem DangVi (Panoramio)',
        license: 'CC BY 3.0',
        licenseUrl: _ccBy3,
        sourceUrl: '${_commons}H%E1%BB%93_Th%E1%BB%9Bi_L%E1%BB%9Bi_(An_H%E1%BA%A3i-L%C3%BD_S%C6%A1n-Qu%E1%BA%A3ng_Ng%C3%A3i)_-_panoramio.jpg',
      ),
    ],
    sources: [
      basaltStudy,
      _wikiLySon,
      SightSource('OpenStreetMap: Núi Thới Lới', 'https://www.openstreetmap.org/#map=16/15.3842/109.1263',
          'OpenStreetMap: Thới Lới'),
      SightSource('Wikipedia (tiếng Anh): Lý Sơn', 'https://en.wikipedia.org/wiki/L%C3%BD_S%C6%A1n',
          'Wikipedia: Lý Sơn'),
      SightSource('Wikipedia: Tỏi Lý Sơn', 'https://vi.wikipedia.org/wiki/T%E1%BB%8Fi_L%C3%BD_S%C6%A1n',
          'Wikipedia: Lý Sơn garlic (in Vietnamese)'),
    ],
    mapPointId: 'sight_thoiloi',
    english: SightEnglish(
      name: 'Thới Lới Peak',
      sub: 'The highest volcano on the island',
      area: 'Northeast of the main island',
      intro: 'Lý Sơn was built by volcanoes, and Thới Lới is the largest crater on the main island. '
          'Thới Lới lake lies inside the crater. From the top you can look out over the island and '
          'the sea.',
      facts: [
        'The peak is about 169 m high, the highest point on the island.',
        'Most of the island formed about 1 million years ago, based on dating of the rocks.',
        'Farmers spread gravel from Thới Lới on their fields. It helps give Lý Sơn garlic its '
            'special taste.',
      ],
      tips: [
        'The road up is steep, with many sharp bends. If you are not used to riding a motorbike, '
            'take an electric car.',
        'Bring water and a sun hat.',
      ],
    ),
  ),
  Sight(
    id: 'sight_toi',
    name: 'Ruộng tỏi Lý Sơn',
    sub: 'Đặc sản của đảo',
    area: 'Nhiều nơi trên đảo',
    intro: 'Những thửa ruộng tỏi phủ cát trắng là hình ảnh quen thuộc ở Lý Sơn. Mỗi mùa '
        'trồng, người dân rải sỏi núi Thới Lới và cát biển lên mặt ruộng. Nhờ vậy tỏi '
        'Lý Sơn có vị cay dịu, khác với nhiều vùng khác.',
    facts: [
      'Mùa trồng: từ tháng 9 âm lịch đến tháng Giêng.',
      'Tỏi cô đơn là loại củ chỉ có một tép.',
      'Được bảo hộ nhãn hiệu tập thể năm 2009 và chỉ dẫn địa lý năm 2020.',
    ],
    tips: [
      'Ruộng là tài sản của người dân: chỉ ngắm và chụp ảnh từ lối đi, không bước vào ruộng.',
      'Mua tỏi nên hỏi rõ giá theo kg trước khi mua.',
    ],
    thumb: 'assets/images/sights/toi_thumb.webp',
    photos: [
      SightPhoto(
        asset: 'assets/images/sights/toi_1.webp',
        author: 'BertholdD',
        license: 'CC BY-SA 3.0',
        licenseUrl: _ccBySa3,
        sourceUrl: '${_commons}Ly_Son1.jpg',
      ),
      SightPhoto(
        asset: 'assets/images/sights/toi_2.webp',
        author: 'minhphuc_99kdd',
        license: publicDomain,
        licenseUrl: _pdMark,
        sourceUrl: '${_commons}Ly_Son_Islands_(14983179006).jpg',
      ),
      SightPhoto(
        asset: 'assets/images/sights/toi_3.webp',
        author: 'BertholdD',
        license: 'CC BY-SA 3.0',
        licenseUrl: _ccBySa3,
        sourceUrl: '${_commons}Ly_Son_irrigation.jpg',
      ),
    ],
    sources: [
      SightSource('Wikipedia: Tỏi Lý Sơn', 'https://vi.wikipedia.org/wiki/T%E1%BB%8Fi_L%C3%BD_S%C6%A1n',
          'Wikipedia: Lý Sơn garlic (in Vietnamese)'),
    ],
    english: SightEnglish(
      name: 'Lý Sơn Garlic Fields',
      sub: "The island's famous crop",
      area: 'Many places on the island',
      intro: 'Garlic fields covered with white sand are a familiar sight on Lý Sơn. Each season, '
          'farmers spread gravel from Thới Lới mountain and sea sand over the fields. This gives '
          'Lý Sơn garlic a mild heat, different from garlic grown in many other places.',
      facts: [
        'Growing season: from the 9th lunar month to the 1st lunar month.',
        'Lonely garlic is a bulb with only one clove.',
        'Lý Sơn garlic has been a protected collective trademark since 2009 and a protected '
            'geographical indication since 2020.',
      ],
      tips: [
        'The fields belong to local families. Enjoy the view and take photos from the path, and '
            'do not step into the fields.',
        'Ask for the price per kilogram before you buy garlic.',
      ],
    ),
  ),
  Sight(
    id: 'sight_hangcau',
    name: 'Hang Câu',
    sub: 'Hang đá ven biển',
    area: 'Bờ biển phía bắc, dưới chân núi Thới Lới',
    intro: 'Hang đá ven biển nằm dưới chân núi Thới Lới, phía đông Chùa Hang. '
        'Ảnh và thông tin chi tiết đang được bổ sung.',
    sources: [
      SightSource('OpenStreetMap: Hang Câu', 'https://www.openstreetmap.org/#map=17/15.3888/109.1340'),
    ],
    mapPointId: 'sight_hangcau',
    english: SightEnglish(
      name: 'Hang Câu Cave',
      sub: 'A cave by the sea',
      area: 'North coast, at the foot of Thới Lới',
      intro: 'A seaside cave at the foot of Thới Lới mountain, east of Chùa Hang. Photos and more '
          'details are on the way.',
    ),
  ),
];

Sight? sightById(String id) {
  for (final s in sights) {
    if (s.id == id) return s;
  }
  return null;
}
