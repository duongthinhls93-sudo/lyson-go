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
    area: 'Đảo nhỏ phía bắc Đảo Lớn',
    intro: 'Đảo Bé, tên cũ là cù lao Bờ Bãi, là hòn đảo nhỏ nằm phía bắc Đảo Lớn. '
        'Nơi đây nổi tiếng với nước biển xanh trong, bãi cát nhỏ xen giữa những ghềnh đá '
        'bazan sẫm màu.',
    facts: [
      'Thuộc thôn Bắc An Bình, đặc khu Lý Sơn. Đảo rộng 0,69 km², có hơn 100 hộ dân.',
      'Nơi nên ghé: Bãi Hang, Hòn Đụn, Mom Tàu và làng bích họa.',
      'Đảo không có nước ngầm. Người dân hứng nước mưa vào những chiếc lu lớn cạnh nhà.',
      'Trên đảo có một vòm đá nhỏ, thường được gọi là "Cổng Tò Vò mini".',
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
    bestTime: 'Tháng 4 đến tháng 8, biển êm',
    sources: [
      handbook,
      vne48,
      wikiLySon,
      SightSource('Wikipedia: Cổng Tò Vò (Lý Sơn)', 'https://vi.wikipedia.org/wiki/C%E1%BB%95ng_T%C3%B2_V%C3%B2_(L%C3%BD_S%C6%A1n)',
          'Wikipedia: Tò Vò Gate (in Vietnamese)'),
    ],
    english: SightEnglish(
      name: 'Đảo Bé (Small Island)',
      sub: 'Clear blue water',
      area: 'A small island north of the main island',
      intro: 'Đảo Bé, once called Bờ Bãi, is a small island just north of the main island. It is '
          'known for its clear blue water and small sandy beaches between dark basalt rocks.',
      facts: [
        'It belongs to Bắc An Bình village, in the Lý Sơn special zone. The island covers 0.69 km² '
            'and has more than 100 households.',
        'Places to stop: Bãi Hang beach, Hòn Đụn, Mom Tàu and the mural village.',
        'There is no groundwater here. People collect rain in the large jars you see next to houses.',
        'The island has a small rock arch, often called the "mini Tò Vò Gate".',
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
    area: 'Phía tây bắc Đảo Lớn',
    intro: 'Vòm đá tự nhiên nằm sát mép biển. Vòm được tạo từ dung nham của núi lửa '
        'Giếng Tiền. Về sau sóng biển bào mòn lớp đá yếu ở giữa, để lại cổng đá có hình '
        'giống tổ con tò vò. Đây là nơi nhiều người chọn để ngắm hoàng hôn.',
    facts: [
      'Vòm cao khoảng 3,5 m, chỗ rộng nhất khoảng 8 m, chỗ hẹp nhất khoảng 1,5 m. Chiều cao '
          'nhìn thấy thay đổi theo thủy triều.',
      'Chiều dài được ghi khác nhau, có lẽ vì cách đo: VnExpress ghi riêng phần vòm dài 9 m, Wikipedia '
          'ghi khoảng 20 m, cẩm nang Lý Sơn ghi hơn 40 m.',
      'Đây có thể là phần còn sót lại của một dải dung nham bị sóng biển mài phẳng khoảng 4.000 năm trước.',
      'Quanh cổng là thềm đá bazan, bãi đá và rạn san hô.',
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
      handbook,
      SightSource('Wikipedia: Cổng Tò Vò (Lý Sơn)', 'https://vi.wikipedia.org/wiki/C%E1%BB%95ng_T%C3%B2_V%C3%B2_(L%C3%BD_S%C6%A1n)',
          'Wikipedia: Tò Vò Gate (in Vietnamese)'),
    ],
    english: SightEnglish(
      name: 'Tò Vò Gate',
      sub: 'Sunset by the sea',
      area: 'Northwest side of the main island',
      intro: 'A natural rock arch right at the edge of the sea. It was made by lava from the Giếng '
          'Tiền volcano. Over time, waves wore away the softer rock in the middle and left a gate '
          'shaped like the nest of a mud wasp, which is called tò vò in Vietnamese. Many people '
          'come here to watch the sunset.',
      facts: [
        'The arch is about 3.5 m high, 8 m wide at its widest and 1.5 m at its narrowest. How much '
            'you see depends on the tide.',
        'Sources give different lengths, maybe because they measure differently: 9 m for the arch alone in '
            'VnExpress, about 20 m on Wikipedia, more than 40 m in the Lý Sơn handbook.',
        'It may be the remains of a strip of lava that the sea wore flat about 4,000 years ago.',
        'Around it are basalt ledges, rocky beaches and coral reefs.',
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
    area: 'Bờ biển phía bắc Đảo Lớn, dưới chân núi Thới Lới',
    intro: 'Chùa Hang, tên chữ là Thiên Khổng Thạch Tự, nằm trong hang đá lớn nhất ở '
        'Lý Sơn, dưới vách đá cao gần 20 m. Sân chùa nhìn thẳng ra biển, quanh sân có '
        'những cây bàng biển lâu năm.',
    facts: [
      'Hang sâu khoảng 24 m, rộng khoảng 20 m, trần cao khoảng 3,2 m. Từ sân phải đi xuống '
          'khoảng 10 bậc để vào hang.',
      'Trong chùa còn nhiều bệ thờ bằng đá của người Chăm.',
      'Trên vách đá trước cửa có mạch nước ngọt nhỏ giọt suốt ngày đêm. Trong sân có những cây '
          'bàng vuông hơn 100 tuổi.',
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
      handbook,
      SightSource('VnExpress: Ngôi chùa 400 tuổi nằm trong hang núi lửa',
          'https://vnexpress.net/ngoi-chua-400-tuoi-nam-trong-hang-nui-lua-3983260.html',
          'VnExpress: A 400-year-old pagoda in a volcanic cave (in Vietnamese)'),
      SightSource('Wikipedia: Chùa Hang (Quảng Ngãi)', 'https://vi.wikipedia.org/wiki/Ch%C3%B9a_Hang_(Qu%E1%BA%A3ng_Ng%C3%A3i)',
          'Wikipedia: Chùa Hang (in Vietnamese)'),
    ],
    english: SightEnglish(
      name: 'Chùa Hang (Cave Pagoda)',
      sub: 'A pagoda inside a cave',
      area: 'North coast of the main island, at the foot of Thới Lới',
      intro: 'Chùa Hang, formally named Thiên Khổng Thạch Tự, sits inside the largest cave on Lý Sơn, '
          'under a cliff almost 20 m high. The courtyard looks straight out to the sea, with old '
          'sea almond trees around it.',
      facts: [
        'The cave is about 24 m deep and 20 m wide. The ceiling is about 3.2 m high. About 10 steps '
            'lead down from the courtyard into the cave.',
        'Many stone altars made by the Cham people are still inside.',
        'A freshwater spring drips from the cliff by the entrance day and night. The box fruit trees '
            'in the courtyard are more than 100 years old.',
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
      'Núi có hai miệng. Miệng lớn rộng khoảng 1 km. Miệng nhỏ rộng khoảng 500 m, nay là hồ trữ nước ngọt cho đảo.',
      'Trên núi có cột cờ Tổ quốc cao 20 m, nhìn ra biển.',
      'Phần lớn đảo hình thành khoảng 1 triệu năm trước, theo kết quả đo tuổi đá.',
      'Sỏi núi Thới Lới được người dân rải lên ruộng, góp phần tạo nên vị riêng của tỏi Lý Sơn.',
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
      area: 'Northeast of the main island',
      intro: 'Lý Sơn was built by volcanoes, and Thới Lới is the largest crater on the main island. '
          'Thới Lới lake lies inside the crater. From the top you can look out over the island and '
          'the sea.',
      facts: [
        'The peak is about 169 m high, the highest point on the island.',
        'The mountain has two craters. The large one is about 1 km across. The small one is about '
            '500 m across and now holds a lake that stores fresh water for the island.',
        'A national flagpole, 20 m tall, stands on the mountain and looks out to sea.',
        'Most of the island formed about 1 million years ago, based on dating of the rocks.',
        'Farmers spread gravel from Thới Lới on their fields. It helps give Lý Sơn garlic its '
            'special taste.',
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
      bestTime: 'October to February, when the fields are green',
    ),
  ),
  Sight(
    id: 'sight_hangcau',
    name: 'Hang Câu',
    sub: 'Bãi biển dưới vách đá',
    area: 'Bờ biển phía bắc, dưới chân núi Thới Lới',
    intro: 'Hang Câu nối tiếp Chùa Hang về phía đông. Một bên là vách núi cao dựng đứng, bị sóng và '
        'gió bào thành từng lớp. Một bên là biển xanh và bãi cát trắng.',
    facts: [
      'Sóng khoét sâu vào chân vách, tạo thành những hõm đá lớn.',
      'Tên gọi có hai cách giải thích: vùng biển này nhiều rau câu, loại tảo dùng nấu xu xoa; '
          'hoặc vì người dân hay ra ghềnh đá ngồi câu cá.',
      'Phía nam là bãi tắm rộng, có rạn san hô. Khách có thể lặn ngắm san hô và chèo thuyền kayak.',
    ],
    tips: [
      'Đừng đứng lâu sát chân vách đá, nhất là sau mưa lớn.',
      'Ghềnh đá trơn: mang giày bám tốt và chú ý sóng.',
      'Bãi ít bóng râm: mang theo nước, mũ và kem chống nắng.',
    ],
    group: SightGroup.nature,
    bestTime: 'Sáng sớm hoặc chiều mát',
    sources: [
      handbook,
      vne48,
      SightSource('OpenStreetMap: Hang Câu', 'https://www.openstreetmap.org/#map=17/15.3888/109.1340'),
    ],
    english: SightEnglish(
      name: 'Hang Câu Cave',
      sub: 'A beach under a cliff',
      area: 'North coast, at the foot of Thới Lới',
      intro: 'Hang Câu lies just east of Chùa Hang. On one side is a tall, steep cliff that waves and wind '
          'have carved into layers. On the other side are blue water and white sand.',
      facts: [
        'The sea has cut deep hollows into the foot of the cliff.',
        'There are two stories about the name. One says it comes from rau câu, a seaweed used to make '
            'jelly. The other says it comes from the word for fishing, because people fish from the rocks.',
        'To the south is a wide beach with a coral reef. You can snorkel and paddle a kayak.',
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
