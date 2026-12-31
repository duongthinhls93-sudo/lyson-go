import 'sight.dart';
import 'sights_history.dart';
import 'sights_nature.dart';
import 'sights_temples.dart';

export 'sight.dart';

const sights = <Sight>[
  Sight(
    id: 'sight_daobe',
    name: 'Đảo Bé',
    sub: 'Biển xanh trong vắt',
    area: 'Đảo nhỏ phía tây bắc Đảo Lớn',
    intro: 'Đảo Bé, tên cũ là cù lao Bờ Bãi, nằm phía tây bắc Đảo Lớn, cách khoảng 2,5 hải lý, tức gần 5 km. Đảo '
        'nhỏ nổi tiếng với nước biển trong xanh, bãi cát trắng và ghềnh đá núi lửa nhiều hình thù.',
    facts: [
      'Thuộc thôn Bắc An Bình, rộng khoảng 0,67 km², có khoảng 500 người sống.',
      'Có ba miệng núi lửa. Dễ thấy nhất là Hòn Đụn, cao gần 45 m.',
      'Đảo không có nước ngọt. Người dân dùng nước mưa và nước chở từ Đảo Lớn sang.',
    ],
    tips: [
      'Giờ ca nô thay đổi theo mùa và thời tiết: hỏi lại tại cảng trước khi đi. Biển động thì tàu nghỉ.',
      'Ghềnh đá sắc và trơn: mang giày đi biển.',
      'Nước ngọt rất quý: dùng tiết kiệm và mang rác về Đảo Lớn.',
    ],
    thumb: 'assets/images/sights/daobe_thumb.webp',
    photos: [
      SightPhoto(
        asset: 'assets/images/sights/daobe_1.webp',
        author: 'Đôi Ta Đi',
        license: 'CC BY-SA 4.0',
        licenseUrl: ccBySa4,
        sourceUrl: '${commons}B%C3%A3i_t%E1%BA%AFm_%C4%91%E1%BA%A3o_b%C3%A9_L%C3%BD_S%C6%A1n.jpg',
      ),
      SightPhoto(
        asset: 'assets/images/sights/daobe_2.webp',
        author: 'Đôi Ta Đi',
        license: 'CC BY-SA 4.0',
        licenseUrl: ccBySa4,
        sourceUrl: '${commons}M%E1%BB%99t_g%C3%B3c_%C4%91%E1%BA%A3o_b%C3%A9_l%C3%BD_s%C6%A1n.jpg',
      ),
    ],
    group: SightGroup.smallIsland,
    heritage: Heritage.provincial,
    listedIn: 2018,
    bestTime: 'Mùa khô, từ tháng 3 đến tháng 8, vào ngày biển êm',
    sources: [SightSource.book('47, 118–120, 542–545, 585')],
    english: SightEnglish(
      name: 'Đảo Bé (Small Island)',
      sub: 'Clear blue water',
      area: 'A small island northwest of the main island',
      intro: 'Đảo Bé, once called Bờ Bãi, lies about 2.5 nautical miles (nearly 5 km) northwest of the main '
          'island. This small island is known for its clear blue water, white sand and volcanic rocks in many '
          'shapes.',
      facts: [
        'It belongs to Bắc An Bình village, covers about 0.67 km² and is home to about 500 people.',
        'It has three craters. The easiest to see is Hòn Đụn, almost 45 m high.',
        'There is no fresh water. People use rain and water brought from the main island.',
      ],
      tips: [
        'Boat times change with the season and the weather. Check at the harbor before you go. Boats stop when '
            'the sea is rough.',
        'The rocks are sharp and slippery. Wear water shoes.',
        'Fresh water is precious here. Use little and take your trash back to the main island.',
      ],
      bestTime: 'The dry season, March to August, on calm days',
    ),
  ),
  Sight(
    id: 'sight_tovo',
    name: 'Cổng Tò Vò',
    sub: 'Ngắm hoàng hôn',
    area: 'Thôn Tây An Vĩnh, phía tây Đảo Lớn',
    intro: 'Cổng Tò Vò là vòm đá tự nhiên nằm sát mép biển, trông như một cây cầu đá nhỏ. Cổng đẹp nhất lúc '
        'hoàng hôn và lúc bình minh.',
    facts: [
      'Trần cổng cao hơn 2 m, rộng 5 m. Đỉnh vòm cao hơn 4 m so với mặt biển.',
      'Dòng dung nham tạo nên cổng khoảng 1 đến 1,1 triệu năm tuổi.',
      'Cả dải đá dài hơn 40 m, chỗ rộng nhất khoảng 8 m.',
    ],
    tips: ['Thềm đá trơn và sắc: mang giày bám tốt, chú ý sóng khi thủy triều lên.'],
    thumb: 'assets/images/sights/tovo_thumb.webp',
    photos: [
      SightPhoto(
        asset: 'assets/images/sights/tovo_1.webp',
        author: 'minhphuc_99kdd',
        license: publicDomain,
        licenseUrl: pdMark,
        sourceUrl: '${commons}Ly_Son_Islands_(15006161705).jpg',
      ),
    ],
    group: SightGroup.nature,
    heritage: Heritage.national,
    listedIn: 2025,
    bestTime: 'Hoàng hôn hoặc bình minh',
    notice: 'Từ ngày 15/4/2026, Lý Sơn nghiêm cấm leo lên Cổng Tò Vò để giữ an toàn cho khách và bảo vệ vòm đá. '
        'Hãy ngắm và chụp ảnh từ bên dưới.',
    sources: [SightSource.book('41, 540–541, 585'), archNews, safetyNews],
    english: SightEnglish(
      name: 'Tò Vò Gate',
      sub: 'Sunset by the sea',
      area: 'Tây An Vĩnh village, west of the main island',
      intro: 'Tò Vò Gate is a natural rock arch at the edge of the sea, like a small stone bridge. It is at its '
          'best at sunset and sunrise.',
      facts: [
        'The ceiling of the arch is more than 2 m high and 5 m wide. Its top is more than 4 m above the sea.',
        'The lava that made the gate is about 1 to 1.1 million years old.',
        'The whole strip of rock is more than 40 m long and about 8 m at its widest.',
      ],
      tips: [
        'The rocks are slippery and sharp. Wear shoes with good grip and watch the waves when the tide comes in.',
      ],
      bestTime: 'Sunset or sunrise',
      notice: 'Since 15 April 2026, climbing Tò Vò Gate is strictly forbidden, to keep visitors safe and protect '
          'the arch. Please enjoy it and take photos from below.',
    ),
  ),
  Sight(
    id: 'sight_chuahang',
    name: 'Chùa Hang',
    sub: 'Chùa trong hang đá',
    area: 'Thôn Đồng Hộ, bờ bắc Đảo Lớn, dưới chân núi Thới Lới',
    intro: 'Chùa Hang, tên chữ là Thiên Khổng Thạch Tự, nghĩa là "chùa đá trời xây". Chùa nằm trong một hang đá '
        'dưới vách núi Thới Lới, sân trước nhìn thẳng ra biển.',
    facts: [
      'Hang sâu 24 m, rộng 20 m, cao 3 m, diện tích 480 m².',
      'Trong chùa còn 9 bàn thờ bằng đá do người Chăm để lại.',
    ],
    tips: [templeTip, 'Nền hang thấp hơn sân: bước xuống các bậc đá thật chậm.'],
    thumb: 'assets/images/sights/chuahang_thumb.webp',
    photos: [
      SightPhoto(
        asset: 'assets/images/sights/chuahang_1.webp',
        author: 'Kim Yong Soo (Panoramio)',
        license: 'CC BY 3.0',
        licenseUrl: ccBy3,
        sourceUrl: '${commons}Ly_Son_Island_23_-_panoramio.jpg',
      ),
      SightPhoto(
        asset: 'assets/images/sights/chuahang_2.webp',
        author: 'Kim Yong Soo (Panoramio)',
        license: 'CC BY 3.0',
        licenseUrl: ccBy3,
        sourceUrl: '${commons}Ly_Son_Island_22_-_panoramio.jpg',
      ),
      SightPhoto(
        asset: 'assets/images/sights/chuahang_3.webp',
        author: 'Kim Yong Soo (Panoramio)',
        license: 'CC BY 3.0',
        licenseUrl: ccBy3,
        sourceUrl: '${commons}Ly_Son_Island_26_-_panoramio.jpg',
      ),
    ],
    group: SightGroup.temple,
    heritage: Heritage.national,
    listedIn: 1994,
    sources: [SightSource.book('534–536, 586–587')],
    english: SightEnglish(
      name: 'Chùa Hang (Cave Pagoda)',
      sub: 'A pagoda inside a cave',
      area: 'Đồng Hộ village, north coast of the main island, at the foot of Thới Lới',
      intro: 'Chùa Hang, formally named Thiên Khổng Thạch Tự, means "the stone temple built by heaven". It sits '
          'in a cave under the cliffs of Thới Lới, and its yard looks straight out to the sea.',
      facts: [
        'The cave is 24 m deep, 20 m wide and 3 m high, with 480 m² of floor.',
        'Inside are 9 stone altars left by the Cham people.',
      ],
      tips: [templeTipEn, 'The cave floor is lower than the yard. Take the stone steps slowly.'],
    ),
  ),
  Sight(
    id: 'sight_thoiloi',
    name: 'Đỉnh Thới Lới',
    sub: 'Núi lửa cao nhất đảo',
    area: 'Thôn Đông An Hải, phía đông Đảo Lớn',
    intro: 'Thới Lới là núi lửa lớn nhất và cao nhất ở Lý Sơn, đã tắt từ lâu. Trong lòng miệng núi có hồ nước. '
        'Từ đỉnh núi có thể nhìn bao quát cả đảo và biển.',
    facts: [
      'Đỉnh cao 169 m so với mặt biển.',
      'Lòng miệng núi rộng khoảng 10 ha, bờ miệng cao 20–40 m.',
      'Phía nam có đập giữ nước mưa, tạo thành hồ.',
    ],
    tips: ['Đường lên quanh co: người chưa quen lái xe máy nên đi xe điện.', 'Mang theo nước và mũ che nắng.'],
    thumb: 'assets/images/sights/thoiloi_thumb.webp',
    // Ảnh chủ app chụp, tháng 12/2026. Đã cắt phần có nhà riêng.
    panorama: SightPanorama(
      asset: 'assets/images/sights/thoiloi_360.webp',
      author: 'Lý Sơn Go',
      from: ('Núi Thới Lới nhìn từ khu dân cư, không phải từ trên đỉnh', 'Thới Lới seen from a residential area, not from the top'),
      wide: 210,
      tall: 57.6,
      horizon: 1.9,
    ),
    photos: [
      SightPhoto(
        asset: 'assets/images/sights/thoiloi_2.webp',
        author: 'minhphuc_99kdd',
        license: publicDomain,
        licenseUrl: pdMark,
        sourceUrl: '${commons}Ly_Son_Islands_(14817868968).jpg',
        caption: ('Vách núi và cột cờ', 'The cliff and the flagpole'),
      ),
      SightPhoto(
        asset: 'assets/images/sights/thoiloi_1.webp',
        author: 'Nghiem DangVi (Panoramio)',
        license: 'CC BY 3.0',
        licenseUrl: ccBy3,
        sourceUrl: '${commons}H%E1%BB%93_Th%E1%BB%9Bi_L%E1%BB%9Bi_(An_H%E1%BA%A3i-L%C3%BD_S%C6%A1n-Qu%E1%BA%A3ng_Ng%C3%A3i)_-_panoramio.jpg',
      ),
    ],
    group: SightGroup.nature,
    heritage: Heritage.national,
    listedIn: 2020,
    notice: 'Đừng bước qua lan can ra sát mép vực để chụp ảnh. Chính quyền Lý Sơn đã cảnh báo việc này trong năm 2026.',
    sources: [
      SightSource.book('39, 537–538, 586'),
      SightSource('Znews: Lý Sơn cảnh báo (2026)', 'https://znews.vn/ly-son-canh-bao-post1653611.html',
          'Znews: Lý Sơn safety warning, 2026 (in Vietnamese)'),
      SightSource('OpenStreetMap: Núi Thới Lới', 'https://www.openstreetmap.org/#map=16/15.3842/109.1263',
          'OpenStreetMap: Thới Lới'),
    ],
    english: SightEnglish(
      name: 'Thới Lới Peak',
      sub: 'The highest volcano on the island',
      area: 'Đông An Hải village, east of the main island',
      intro: 'Thới Lới is the largest and highest volcano on Lý Sơn. It went out long ago, and there is a lake '
          'in its crater. From the top you can see the whole island and the sea.',
      facts: [
        'The top is 169 m above the sea.',
        'The crater covers about 10 hectares, with walls 20–40 m high.',
        'A dam on the south side holds the rain and makes the lake.',
      ],
      tips: [
        'The road up is winding. If you are not used to a motorbike, take an electric car.',
        'Bring water and a sun hat.',
      ],
      notice: 'Do not step past the railing to the edge of the cliff for a photo. The Lý Sơn authorities '
          'warned visitors about this in 2026.',
    ),
  ),
  Sight(
    id: 'sight_toi',
    name: 'Ruộng tỏi Lý Sơn',
    sub: 'Đặc sản của đảo',
    area: 'Nhiều nơi trên đảo',
    intro: 'Lý Sơn được gọi là vương quốc tỏi. Ruộng tỏi phủ cát trắng có ở nhiều nơi trên đảo. Tỏi Lý Sơn cay '
        'dịu, không gắt, củ nhỏ vừa, vỏ mỏng và trắng.',
    facts: [
      'Năm 2020, đảo trồng 323 ha tỏi và thu 3.016 tấn.',
      'Được bảo hộ nhãn hiệu tập thể năm 2009 và chỉ dẫn địa lý năm 2020.',
      'Tỏi cô đơn, còn gọi là tỏi một, là loại củ chỉ có một tép.',
    ],
    tips: [
      'Ruộng là tài sản của người dân: ngắm và chụp ảnh từ lối đi, không bước vào ruộng.',
      'Mua tỏi nên hỏi rõ giá theo kg trước khi mua.',
    ],
    thumb: 'assets/images/sights/toi_thumb.webp',
    photos: [
      SightPhoto(
        asset: 'assets/images/sights/toi_1.webp',
        author: 'BertholdD',
        license: 'CC BY-SA 3.0',
        licenseUrl: ccBySa3,
        sourceUrl: '${commons}Ly_Son1.jpg',
      ),
      SightPhoto(
        asset: 'assets/images/sights/toi_2.webp',
        author: 'minhphuc_99kdd',
        license: publicDomain,
        licenseUrl: pdMark,
        sourceUrl: '${commons}Ly_Son_Islands_(14983179006).jpg',
      ),
      SightPhoto(
        asset: 'assets/images/sights/toi_3.webp',
        author: 'BertholdD',
        license: 'CC BY-SA 3.0',
        licenseUrl: ccBySa3,
        sourceUrl: '${commons}Ly_Son_irrigation.jpg',
      ),
    ],
    group: SightGroup.life,
    bestTime: 'Từ tháng 9 âm lịch đến tháng Giêng, ruộng còn xanh',
    sources: [SightSource.book('37, 258–262')],
    english: SightEnglish(
      name: 'Lý Sơn Garlic Fields',
      sub: "The island's famous crop",
      area: 'Many places on the island',
      intro: 'Lý Sơn is called the kingdom of garlic. You will see garlic fields covered with white sand all '
          'over the island. The garlic is mild, not harsh, with small bulbs and thin white skin.',
      facts: [
        'In 2020 the island grew 323 hectares of garlic and harvested 3,016 tons.',
        'It became a protected trademark in 2009 and a protected geographical indication in 2020.',
        'Single-clove garlic, called "lonely garlic", has just one clove.',
      ],
      tips: [
        'The fields belong to local families. Look and take photos from the path, and do not step in.',
        'Ask the price per kg before you buy.',
      ],
      bestTime: '9th to 1st lunar month, when the fields are green',
    ),
  ),
  Sight(
    id: 'sight_hangcau',
    name: 'Hang Câu',
    sub: 'Bãi biển dưới vách đá',
    area: 'Bờ biển phía bắc, chân núi Thới Lới, An Hải',
    intro: 'Hang Câu là vách đá cao khoảng 70 m, dài khoảng 500 m ở phía bắc chân núi Thới Lới. Sóng và gió bào '
        'mòn vách đá, chỗ lõm sâu, chỗ dựng đứng. Trước mặt là biển xanh và bãi cát.',
    facts: [
      'Từ tháng 1 đến tháng 4, rêu xanh phủ các bãi đá như tấm thảm.',
      'Thác Hang Câu cao khoảng 60 m, nhưng không chảy thường xuyên.',
    ],
    tips: ['Đừng đứng lâu sát chân vách đá, nhất là sau mưa lớn.', 'Ghềnh đá trơn: mang giày bám tốt và chú ý sóng.'],
    group: SightGroup.nature,
    bestTime: 'Từ tháng 1 đến tháng 4, khi đá phủ rêu xanh',
    sources: [
      SightSource.book('39, 539–540'),
      SightSource('OpenStreetMap: Hang Câu', 'https://www.openstreetmap.org/#map=17/15.3888/109.1340'),
    ],
    english: SightEnglish(
      name: 'Hang Câu Cave',
      sub: 'A beach under a cliff',
      area: 'North coast, at the foot of Thới Lới, An Hải',
      intro: 'Hang Câu is a cliff about 70 m high and 500 m long, at the northern foot of Thới Lới. Waves and '
          'wind have shaped it: deep hollows here, straight walls there. In front are the blue sea and the sand.',
      facts: [
        'From January to April, green moss covers the rocks like a carpet.',
        'The waterfall here is about 60 m high, but it does not run all the time.',
      ],
      tips: [
        'Do not stay close under the cliff, above all after heavy rain.',
        'The rocks are slippery. Wear shoes with good grip and watch the waves.',
      ],
      bestTime: 'January to April, when green moss covers the rocks',
    ),
  ),
  ...natureSights,
  ...historySights,
  ...templeSights,
];

Sight? sightById(String id) {
  for (final s in sights) {
    if (s.id == id) return s;
  }
  return null;
}
