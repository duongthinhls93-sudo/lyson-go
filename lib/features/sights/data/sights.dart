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
    intro: 'Đảo Bé, tên cũ là cù lao Bờ Bãi, nằm phía tây bắc Đảo Lớn khoảng 2,5 hải lý, tức gần 5 km. Đảo do '
        'núi lửa tạo thành khoảng 1 triệu năm trước. Nơi đây nổi tiếng với nước biển trong xanh và những bãi cát '
        'nhỏ xen giữa ghềnh đá bazan sẫm màu.',
    facts: [
      'Thuộc thôn Bắc An Bình, đặc khu Lý Sơn. Đảo rộng khoảng 0,67 km², có khoảng 500 người sống.',
      'Trên đảo có ba miệng núi lửa. Dễ thấy nhất là Hòn Đụn, cao gần 45 m. Hai miệng kia nay thành ruộng.',
      'Đảo không có nước ngọt. Người dân hứng nước mưa vào lu và chở thêm nước từ Đảo Lớn sang.',
      'Nơi nên ghé: Bãi Hang, Bãi Sau, Hòn Đụn, Mom Tàu và làng bích họa.',
    ],
    tips: [
      'Ca nô từ Đảo Lớn chạy khoảng 12–15 phút. Giờ chạy và giá vé thay đổi theo mùa, '
          'cần kiểm tra lại tại cảng trước khi đi.',
      'Khi biển động, tàu ra Đảo Bé có thể tạm dừng.',
      'Ghềnh đá sắc và trơn: nên mang giày đi biển.',
      'Nước ngọt trên đảo rất quý: hãy dùng tiết kiệm và mang rác về Đảo Lớn.',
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
    bestTime: 'Tháng 4 đến tháng 8, biển êm',
    sources: [
      SightSource.book('118–120, 542–545'),
      handbook,
      wikiLySon,
    ],
    english: SightEnglish(
      name: 'Đảo Bé (Small Island)',
      sub: 'Clear blue water',
      area: 'A small island northwest of the main island',
      intro: 'Đảo Bé, once called Bờ Bãi, lies about 2.5 nautical miles (nearly 5 km) northwest of the main '
          'island. Volcanoes built it about 1 million years ago. It is known for its clear blue water and small '
          'sandy beaches between dark basalt rocks.',
      facts: [
        'It belongs to Bắc An Bình village, in the Lý Sơn special zone. The island covers about 0.67 km² and '
            'about 500 people live here.',
        'The island has three craters. The easiest to see is Hòn Đụn, almost 45 m high. The other two are now '
            'fields.',
        'There is no fresh water here. People collect rain in large jars and bring more water from the main '
            'island.',
        'Places to stop: Bãi Hang, Bãi Sau, Hòn Đụn, Mom Tàu and the mural village.',
      ],
      tips: [
        'The speedboat from the main island takes about 12–15 minutes. Times and fares change with '
            'the season, so check at the port before you go.',
        'When the sea is rough, boats to Đảo Bé may stop running.',
        'The rocks are sharp and slippery. Bring water shoes.',
        'Fresh water is precious here. Use little of it, and take your trash back to the main island.',
      ],
      bestTime: 'April to August, when the sea is calm',
    ),
  ),
  Sight(
    id: 'sight_tovo',
    name: 'Cổng Tò Vò',
    sub: 'Ngắm hoàng hôn',
    area: 'Thôn Tây An Vĩnh, phía tây Đảo Lớn',
    intro: 'Vòm đá tự nhiên nằm sát mép biển, trông như một cây cầu đá nhỏ. Dung nham từ núi lửa Giếng Tiền chảy '
        'ra biển rồi đông cứng, sau đó sóng đánh vỡ lớp đá yếu bên dưới và để lại cổng đá này. Đây là nơi nhiều '
        'người chọn để ngắm hoàng hôn.',
    facts: [
      'Trần cổng cao hơn 2 m, rộng 5 m. Đỉnh vòm cao hơn 4 m so với mặt biển.',
      'Tính cả dải đá, cổng dài hơn 40 m, chỗ rộng nhất khoảng 8 m, chỗ hẹp nhất khoảng 1,5 m.',
      'Dòng dung nham tạo nên cổng khoảng 1 đến 1,1 triệu năm tuổi.',
      'Phía đông cổng có viền đá kết từ vụn san hô, vỏ sò ốc và cuội bazan.',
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
        licenseUrl: pdMark,
        sourceUrl: '${commons}Ly_Son_Islands_(15006161705).jpg',
      ),
    ],
    group: SightGroup.nature,
    heritage: Heritage.national,
    listedIn: 2025,
    bestTime: 'Hoàng hôn',
    notice: 'Từ ngày 15/4/2026, Lý Sơn nghiêm cấm leo lên Cổng Tò Vò để giữ an toàn cho khách và bảo vệ vòm đá. '
        'Hãy ngắm và chụp ảnh từ bên dưới.',
    sources: [
      SightSource.book('41, 540–541'),
      handbook,
    ],
    english: SightEnglish(
      name: 'Tò Vò Gate',
      sub: 'Sunset by the sea',
      area: 'Tây An Vĩnh village, west of the main island',
      intro: 'A natural rock arch right at the edge of the sea, like a small stone bridge. Lava from the Giếng '
          'Tiền volcano ran into the sea and turned hard. Then waves broke away the weak rock below and left '
          'this gate. Its name comes from the mud wasp, tò vò. Many people come here to watch the sunset.',
      facts: [
        'The ceiling of the arch is more than 2 m high and 5 m wide. Its top is more than 4 m above the sea.',
        'With the whole strip of rock, the gate is more than 40 m long, about 8 m at its widest and 1.5 m at its '
            'narrowest.',
        'The lava that made the gate is about 1 to 1.1 million years old.',
        'East of the gate is a rim of rock made from bits of coral, shells and basalt pebbles.',
      ],
      tips: [
        'The basalt can be slippery and sharp. Wear shoes with a good grip.',
        'Watch the waves when you stand near the edge, especially when the tide is rising.',
      ],
      bestTime: 'Sunset',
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
        'dưới vách núi Thới Lới, sân nhìn thẳng ra biển, có cây phong ba và bàng biển lâu năm tỏa bóng.',
    facts: [
      'Hang sâu 24 m, rộng 20 m, cao khoảng 3 m, diện tích 480 m². Nền hang thấp hơn sân nên phải đi xuống các '
          'bậc đá.',
      'Trong chùa còn 9 bàn thờ bằng đá do người Chăm để lại, đục đẽo rất công phu.',
      'Nơi đây vốn là đền của người Chăm. Người Việt ra mở đất rồi dần biến hang thành nơi thờ Phật.',
      'Trên vách đá trước cửa có mạch nước ngọt nhỏ giọt suốt ngày đêm. Trong sân có những cây bàng vuông hơn '
          '100 tuổi.',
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
    sources: [
      SightSource.book('534–536, 586–587'),
      handbook,
      SightSource('VnExpress: Ngôi chùa 400 tuổi nằm trong hang núi lửa',
          'https://vnexpress.net/ngoi-chua-400-tuoi-nam-trong-hang-nui-lua-3983260.html',
          'VnExpress: A 400-year-old pagoda in a volcanic cave (in Vietnamese)'),
    ],
    english: SightEnglish(
      name: 'Chùa Hang (Cave Pagoda)',
      sub: 'A pagoda inside a cave',
      area: 'Đồng Hộ village, north coast of the main island, at the foot of Thới Lới',
      intro: 'Chùa Hang, formally named Thiên Khổng Thạch Tự, means "the stone temple built by heaven". It sits '
          'in a cave under the cliffs of Thới Lới. The courtyard looks straight out to the sea, in the shade of '
          'old seaside trees.',
      facts: [
        'The cave is 24 m deep, 20 m wide and about 3 m high, with 480 m² of floor. The floor is lower than the '
            'courtyard, so you walk down stone steps.',
        'Inside are 9 finely cut stone altars left by the Cham people.',
        'This was once a Cham temple. When Vietnamese settlers came to the island, the cave slowly became a '
            'place to worship Buddha.',
        'A freshwater spring drips from the cliff by the entrance day and night. The box fruit trees in the '
            'courtyard are more than 100 years old.',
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
    area: 'Thôn Đông An Hải, phía đông Đảo Lớn',
    intro: 'Thới Lới là núi lửa lớn nhất và cao nhất ở Lý Sơn, một trong năm núi lửa đã tắt trên Đảo Lớn. Trong '
        'lòng miệng núi có hồ nước. Từ trên cao có thể nhìn bao quát đảo và biển.',
    facts: [
      'Đỉnh cao 169 m so với mặt biển, là điểm cao nhất đảo.',
      'Đường kính đáy núi 1,4 km, đường kính miệng 0,35 km. Lòng miệng núi rộng khoảng 10 ha, bờ miệng cao 20–40 '
          'm.',
      'Phía nam miệng núi có đập giữ nước mưa, tạo thành hồ nước ngọt cho đảo.',
      'Trên núi có cột cờ Tổ quốc cao 20 m, nhìn ra biển.',
      'Bên hồ, phía đông, có tảng đá lớn giống con trâu, người dân gọi là đá Con Trâu.',
    ],
    tips: [
      'Đường lên dốc, nhiều khúc cua gấp: người chưa quen lái xe máy nên đi xe điện.',
      'Mang theo nước và mũ che nắng.',
      'Lên trước bình minh hoặc hoàng hôn khoảng nửa giờ để có chỗ đứng đẹp và kịp xuống khi trời còn sáng.',
    ],
    thumb: 'assets/images/sights/thoiloi_thumb.webp',
    photos: [
      SightPhoto(
        asset: 'assets/images/sights/thoiloi_1.webp',
        author: 'Nghiem DangVi (Panoramio)',
        license: 'CC BY 3.0',
        licenseUrl: ccBy3,
        sourceUrl: '${commons}H%E1%BB%93_Th%E1%BB%9Bi_L%E1%BB%9Bi_(An_H%E1%BA%A3i-L%C3%BD_S%C6%A1n-Qu%E1%BA%A3ng_Ng%C3%A3i)_-_panoramio.jpg',
      ),
      SightPhoto(
        asset: 'assets/images/sights/thoiloi_2.webp',
        author: 'minhphuc_99kdd',
        license: publicDomain,
        licenseUrl: pdMark,
        sourceUrl: '${commons}Ly_Son_Islands_(14817868968).jpg',
        caption: ('Vách núi và cột cờ', 'The cliff and the flagpole'),
      ),
    ],
    group: SightGroup.nature,
    heritage: Heritage.national,
    listedIn: 2020,
    bestTime: 'Bình minh hoặc hoàng hôn',
    notice: 'Đừng bước qua lan can ra sát mép vực để chụp ảnh. Chính quyền Lý Sơn đã cảnh báo việc này trong năm 2026.',
    sources: [
      SightSource.book('39, 537–538, 586'),
      handbook,
      vne48,
      SightSource('Znews: Lý Sơn cảnh báo (2026)', 'https://znews.vn/ly-son-canh-bao-post1653611.html',
          'Znews: Lý Sơn safety warning, 2026 (in Vietnamese)'),
      basaltStudy,
      wikiLySon,
      SightSource('OpenStreetMap: Núi Thới Lới', 'https://www.openstreetmap.org/#map=16/15.3842/109.1263',
          'OpenStreetMap: Thới Lới'),
      SightSource('Wikipedia (tiếng Anh): Lý Sơn', 'https://en.wikipedia.org/wiki/L%C3%BD_S%C6%A1n',
          'Wikipedia: Lý Sơn'),
      SightSource('Wikipedia: Tỏi Lý Sơn', 'https://vi.wikipedia.org/wiki/T%E1%BB%8Fi_L%C3%BD_S%C6%A1n',
          'Wikipedia: Lý Sơn garlic (in Vietnamese)'),
    ],
    english: SightEnglish(
      name: 'Thới Lới Peak',
      sub: 'The highest volcano on the island',
      area: 'Đông An Hải village, east of the main island',
      intro: 'Thới Lới is the largest and highest volcano on Lý Sơn, one of five old volcanoes on the main '
          'island. A lake lies inside the crater. From the top you can look out over the island and the sea.',
      facts: [
        'The peak is 169 m above the sea, the highest point on the island.',
        'The mountain is 1.4 km across at its base and 0.35 km across at the crater. The crater covers about 10 '
            'ha, and its rim is 20–40 m high.',
        'A dam on the south side of the crater keeps the rain and makes a freshwater lake for the island.',
        'A national flagpole, 20 m tall, stands on the mountain and looks out to sea.',
        'East of the lake is a large rock shaped like a buffalo. People call it Buffalo Rock.',
      ],
      tips: [
        'The road up is steep, with many sharp bends. If you are not used to riding a motorbike, '
            'take an electric car.',
        'Bring water and a sun hat.',
        'Come about half an hour before sunrise or sunset to find a good spot, and ride down while there is still light.',
      ],
      bestTime: 'Sunrise or sunset',
      notice: 'Do not step past the railing to the edge of the cliff for a photo. The Lý Sơn authorities '
          'warned visitors about this in 2026.',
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
      'Tỏi Lý Sơn cay dịu, không gắt. Củ nhỏ vừa, vỏ mỏng và trắng.',
      'Tỏi cô đơn, còn gọi là tỏi một, là loại củ chỉ có một tép.',
      'Năm 2020, đảo trồng 323 ha tỏi và thu 3.016 tấn.',
      'Mùa trồng: từ tháng 9 âm lịch đến tháng Giêng. Mỗi vụ, người dân trải lên ruộng một lớp cát biển mới dày '
          'chừng 5 cm.',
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
    bestTime: 'Từ tháng 10 đến tháng 2, ruộng còn xanh',
    sources: [
      SightSource.book('37, 258–262'),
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
        'Lý Sơn garlic is mild, not harsh. The bulbs are small, with thin white skin.',
        'Lonely garlic is a bulb with only one clove.',
        'In 2020 the island grew 323 ha of garlic and harvested 3,016 tonnes.',
        'Growing season: from the 9th lunar month to the 1st lunar month. For each crop, farmers spread a new '
            'layer of sea sand about 5 cm thick.',
        'Lý Sơn garlic has been a protected collective trademark since 2009 and a protected geographical '
            'indication since 2020.',
      ],
      tips: [
        'The fields belong to local families. Enjoy the view and take photos from the path, and '
            'do not step into the fields.',
        'Ask for the price per kilogram before you buy garlic.',
      ],
      bestTime: 'October to February, when the fields are green',
    ),
  ),
  Sight(
    id: 'sight_hangcau',
    name: 'Hang Câu',
    sub: 'Bãi biển dưới vách đá',
    area: 'Bờ biển phía bắc, chân núi Thới Lới, An Hải',
    intro: 'Hang Câu là vách đá cao khoảng 70 m, dài khoảng 500 m dưới chân núi Thới Lới. Sóng và gió bào vách '
        'thành từng lớp, chỗ lõm sâu, chỗ dựng đứng. Trước mặt là biển xanh và bãi cát.',
    facts: [
      'Nước biển ăn vào chân núi khoảng 4.500 năm trước. Trên vách còn những ngấn nước cổ.',
      'Mùa mưa có thác nước cao khoảng 60 m chảy theo vách đá. Thác không chảy thường xuyên.',
      'Từ tháng 1 đến tháng 4, rêu xanh phủ các bãi đá như tấm thảm.',
      'Tên gọi có hai cách giải thích: vùng biển này nhiều rau câu, loại tảo dùng nấu xu xoa; hoặc vì người dân '
          'hay ra ghềnh đá ngồi câu cá.',
      'Đi về phía nam là bãi cát lẫn san hô, rồi tới ghềnh đá dài. Khách có thể lặn ngắm san hô và chèo thuyền '
          'kayak.',
    ],
    tips: [
      'Đừng đứng lâu sát chân vách đá, nhất là sau mưa lớn.',
      'Ghềnh đá trơn: mang giày bám tốt và chú ý sóng.',
      'Bãi ít bóng râm: mang theo nước, mũ và kem chống nắng.',
    ],
    group: SightGroup.nature,
    bestTime: 'Sáng sớm hoặc chiều mát',
    sources: [
      SightSource.book('39, 539–540'),
      handbook,
      vne48,
      SightSource('OpenStreetMap: Hang Câu', 'https://www.openstreetmap.org/#map=17/15.3888/109.1340'),
    ],
    english: SightEnglish(
      name: 'Hang Câu Cave',
      sub: 'A beach under a cliff',
      area: 'North coast, at the foot of Thới Lới, An Hải',
      intro: 'Hang Câu is a cliff about 70 m high and 500 m long at the foot of Thới Lới. Waves and wind have '
          'carved it into layers, with deep hollows and steep walls. In front are blue water and a sandy beach.',
      facts: [
        'The sea cut into the foot of the mountain about 4,500 years ago. You can still see old water lines on '
            'the cliff.',
        'In the rainy season a waterfall about 60 m high runs down the cliff. It does not flow all the time.',
        'From January to April, green moss covers the rocks like a carpet.',
        'There are two stories about the name. One says it comes from rau câu, a seaweed used to make jelly. The '
            'other says it comes from the word for fishing, because people fish from the rocks.',
        'To the south is a beach of sand and coral pieces, then a long rocky shore. You can snorkel and paddle a '
            'kayak.',
      ],
      tips: [
        'Do not stay long right under the cliff, especially after heavy rain.',
        'The rocks are slippery. Wear shoes with a good grip and watch the waves.',
        'There is little shade. Bring water, a hat and sunscreen.',
      ],
      bestTime: 'Early morning or late afternoon',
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
