import 'sight.dart';

/// Biển, núi lửa và các nơi trên Đảo Bé.
const natureSights = <Sight>[
  Sight(
    id: 'sight_giengtien',
    name: 'Giếng Tiền',
    sub: 'Miệng núi lửa tròn',
    area: 'Thôn Tây An Vĩnh, phía tây Đảo Lớn',
    intro: 'Giếng Tiền là núi lớn thứ hai ở Lý Sơn, sau Thới Lới. Miệng núi lửa tròn và sắc cạnh như một '
        'đồng tiền nên có tên này. Lòng miệng núi phủ cỏ xanh. Chùa Đục nằm trên sườn núi hướng ra biển.',
    facts: [
      'Núi cao khoảng 90 m, đường kính khoảng 500 m.',
      'Cổng Tò Vò gần đó được tạo từ dung nham của núi lửa này.',
      'Người dân lấy đất sét ở đây nặn hình nhân cho lễ khao lề thế lính Hoàng Sa.',
      'Chuyện kể rằng những đêm trăng sáng, hai vị tiên xuống đỉnh núi ngồi đánh cờ.',
    ],
    tips: [
      'Có thể ngắm núi an toàn từ Cổng Tò Vò và con đường ven biển.',
      'Không tự tìm lối khác để leo lên miệng núi.',
    ],
    thumb: 'assets/images/sights/giengtien_thumb.webp',
    photos: [
      SightPhoto(
        asset: 'assets/images/sights/giengtien_1.webp',
        author: 'Kim Yong Soo (Panoramio)',
        license: 'CC BY 3.0',
        licenseUrl: ccBy3,
        sourceUrl: '${commons}Ly_Son_Island_13_-_panoramio.jpg',
        caption: ('Sườn núi phía biển, năm 2011', 'The slope facing the sea, 2011'),
      ),
    ],
    aliases: ['núi Giếng Tiền'],
    group: SightGroup.nature,
    heritage: Heritage.national,
    listedIn: 2020,
    notice: 'Lối duy nhất lên miệng núi và đỉnh Liêm Tự đang tạm đóng vì nguy cơ đá lở (Báo Văn hóa, '
        'tháng 6/2026). Hãy làm theo biển báo và hỏi người dân trước khi đến.',
    sources: [
      handbook,
      closureNews,
      SightSource('OpenStreetMap: Núi Giếng Tiền', 'https://www.openstreetmap.org/#map=17/15.38456/109.10344',
          'OpenStreetMap: Giếng Tiền'),
    ],
    english: SightEnglish(
      name: 'Giếng Tiền Volcano',
      sub: 'A round crater',
      area: 'Tây An Vĩnh village, west of the main island',
      intro: 'Giếng Tiền is the second largest mountain on Lý Sơn, after Thới Lới. Its crater is round with '
          'sharp edges, like an old coin, which gave it its name. Grass covers the inside. Chùa Đục '
          'pagoda stands on the slope facing the sea.',
      facts: [
        'It is about 90 m high and about 500 m across.',
        'Tò Vò Gate, close by, was made by lava from this volcano.',
        'People take clay from here to shape figures for the ceremony for the Hoàng Sa sailors.',
        'A legend says two fairies come down to the top to play chess on bright moonlit nights.',
      ],
      tips: [
        'You can enjoy the mountain safely from Tò Vò Gate and the coast road.',
        'Do not look for another way up to the crater.',
      ],
      notice: 'The only path to the crater and the Liêm Tự peak is closed because rocks may fall (Văn Hóa '
          'newspaper, June 2026). Follow the signs and ask local people before you go.',
    ),
  ),
  Sight(
    id: 'sight_mucu',
    name: 'Hòn Mù Cu',
    sub: 'Đón bình minh',
    area: 'Phía đông Đảo Lớn, sát vũng neo đậu An Hải',
    intro: 'Hòn Mù Cu là đảo đá nhỏ không có người ở, nằm sát phía đông Đảo Lớn. Nhiều người ra đây từ sớm '
        'để ngắm mặt trời mọc trên biển, giữa những bãi đá đen.',
    facts: [
      'Cách trung tâm Đảo Lớn khoảng 3 km về phía đông.',
      'Lý Sơn gồm Đảo Lớn, Đảo Bé và Hòn Mù Cu.',
      'Có đường bê tông và kè chắn sóng nối ra gần hòn, theo các trang du lịch.',
      'Trên hòn có đèn biển nhỏ, hay được chụp cùng mặt trời mọc.',
    ],
    tips: [
      'Hỏi giờ mặt trời mọc và xem thời tiết từ tối hôm trước: trời nhiều mây sẽ khó thấy.',
      'Đi sớm nhớ mang đèn. Đá ướt rất trơn, đừng ra sát mép sóng.',
      'Không có hàng quán: mang theo nước và mang rác về.',
    ],
    thumb: 'assets/images/sights/mucu_thumb.webp',
    photos: [
      SightPhoto(
        asset: 'assets/images/sights/mucu_1.webp',
        author: 'Kim Yong Soo (Panoramio)',
        license: 'CC BY 3.0',
        licenseUrl: ccBy3,
        sourceUrl: '${commons}Ly_Son_Island_07_-_panoramio.jpg',
        caption: ('Biển gần Hòn Mù Cu', 'The sea near Hòn Mù Cu'),
      ),
      SightPhoto(
        asset: 'assets/images/sights/mucu_2.webp',
        author: 'Kim Yong Soo (Panoramio)',
        license: 'CC BY 3.0',
        licenseUrl: ccBy3,
        sourceUrl: '${commons}Ly_Son_Island_08_-_panoramio.jpg',
        caption: ('Thuyền thúng ở vũng An Hải', 'Basket boats in An Hải bay'),
      ),
    ],
    aliases: ['Mù Cu', 'bình minh', 'mặt trời mọc', 'sunrise'],
    group: SightGroup.nature,
    bestTime: 'Bình minh',
    sources: [
      vne48,
      vneGuide,
      SightSource('Mia.vn: Khám phá Hòn Mù Cu', 'https://mia.vn/cam-nang-du-lich/kham-pha-hon-mu-cu-ly-son-19319',
          'Mia.vn: Hòn Mù Cu (in Vietnamese)'),
      SightSource('OpenStreetMap: Hòn Mù Cu', 'https://www.openstreetmap.org/#map=17/15.37978/109.14517'),
    ],
    english: SightEnglish(
      name: 'Hòn Mù Cu Islet',
      sub: 'Watch the sunrise',
      area: 'East of the main island, next to An Hải harbor',
      intro: 'Hòn Mù Cu is a small rocky islet just off the east side of the main island. Nobody lives there. '
          'Many people come early to watch the sun rise over the sea between the black rocks.',
      facts: [
        'It is about 3 km east of the center of the main island.',
        'Lý Sơn is made up of the main island, Đảo Bé and Hòn Mù Cu.',
        'Travel sites say a concrete path and a breakwater lead out to the islet.',
        'A small sea light stands on the islet. People like to photograph it at sunrise.',
      ],
      tips: [
        'Check the sunrise time and the weather the evening before. On a cloudy day you may not see the sun.',
        'Bring a light if you go early. Wet rocks are very slippery, so stay back from the waves.',
        'There are no shops. Bring water and take your trash back with you.',
      ],
      bestTime: 'Sunrise',
    ),
  ),
  Sight(
    id: 'sight_baihang',
    name: 'Bãi Hang (Bãi Sau)',
    sub: 'Tắm biển, ngắm san hô',
    area: 'Bờ bắc Đảo Bé, thôn Bắc An Bình',
    intro: 'Bãi Hang là nơi đông khách nhất Đảo Bé. Những bãi cát trắng nhỏ nằm gọn giữa vách đá bazan đen. '
        'Nước trong tới mức nhìn thấy đáy, trên bãi có thuyền thúng chờ đưa khách đi ngắm san hô.',
    facts: [
      'Vách đá bazan cao chừng 3–5 m, có chỗ dạng cột, có chỗ bị sóng khoét thành hàm ếch.',
      'Bên dưới lớp đá đen mới là lớp đá cổ hơn nhiều, có màu vàng đỏ.',
      'Người dân kể về hang Thút Thít, nay đã chìm dưới nước.',
      'Đây gần như là nơi duy nhất trên đảo có hàng quán.',
    ],
    tips: [
      'Mặc áo phao khi đi thuyền thúng và khi lặn ngắm san hô.',
      'Đừng đứng lên san hô, đừng bẻ san hô mang về.',
      'Hỏi rõ giá thuê thúng, kính lặn và giá món ăn trước khi dùng.',
    ],
    aliases: ['Bãi Hang', 'Bãi Sau', 'bãi tắm'],
    group: SightGroup.smallIsland,
    bestTime: 'Tháng 4 đến tháng 8, biển êm',
    sources: [handbook, smallIslandNews, vne3days],
    english: SightEnglish(
      name: 'Bãi Hang Beach (Bãi Sau)',
      sub: 'Swimming and coral',
      area: 'North shore of Đảo Bé, Bắc An Bình village',
      intro: 'Bãi Hang is the busiest place on Đảo Bé. Small white beaches sit between black basalt cliffs. The '
          'water is so clear that you can see the bottom, and basket boats wait to take you to the coral.',
      facts: [
        'The basalt cliffs are about 3–5 m high. Some parts look like columns, and the waves have cut '
            'hollows into others.',
        'Under the young black rock is a much older layer that looks yellow and red.',
        'Local people tell of Thút Thít cave, which is now under water.',
        'This is almost the only place on the island with food stalls.',
      ],
      tips: [
        'Wear a life jacket in a basket boat and when you snorkel.',
        'Do not stand on the coral or break pieces off to take home.',
        'Ask the price of the boat, the mask and the food before you start.',
      ],
      bestTime: 'April to August, when the sea is calm',
    ),
  ),
  Sight(
    id: 'sight_hondun',
    name: 'Hòn Đụn',
    sub: 'Núi lửa nhỏ, xỉ nâu đỏ',
    area: 'Đảo Bé, thôn Bắc An Bình',
    intro: 'Hòn Đụn là ngọn núi lửa nhỏ trên Đảo Bé. Lớp xỉ núi lửa ở đây có màu nâu đỏ, khác hẳn đá bazan '
        'đen quanh bờ biển. Đây là nơi dễ thấy nhất dấu vết của những lần phun trào.',
    facts: [
      'Núi cao khoảng 20–25 m, đường kính khoảng 200–250 m.',
      'Màu nâu đỏ là do sắt trong đá bị gỉ khi xỉ nóng rơi xuống trong không khí, lúc quanh đó chưa có biển.',
      'Theo cẩm nang Lý Sơn, núi hoạt động khoảng 3.000–4.000 năm trước.',
    ],
    tips: [
      'Xỉ núi lửa vụn và dễ trượt: đi giày kín, đừng đứng sát mép.',
      'Đừng lấy đá mang về: đây là di sản của đảo.',
    ],
    group: SightGroup.smallIsland,
    sources: [handbook],
    english: SightEnglish(
      name: 'Hòn Đụn',
      sub: 'A small red-brown volcano',
      area: 'Đảo Bé, Bắc An Bình village',
      intro: 'Hòn Đụn is a small volcano on Đảo Bé. Its volcanic cinders are red-brown, very different from the '
          'black basalt along the shore. This is the easiest place to see traces of the eruptions.',
      facts: [
        'It is about 20–25 m high and about 200–250 m across.',
        'The red-brown color comes from iron that rusted as hot cinders fell through the air, before '
            'the sea reached this place.',
        'The Lý Sơn handbook says it was active about 3,000–4,000 years ago.',
      ],
      tips: [
        'The cinders are loose and slide easily. Wear closed shoes and stay back from the edge.',
        'Leave the rocks where they are. They are part of the heritage of the island.',
      ],
    ),
  ),
  Sight(
    id: 'sight_momtau',
    name: 'Mom Tàu',
    sub: 'Bãi đá đón bình minh',
    area: 'Đảo Bé, cách Hòn Đụn khoảng 200 m về phía đông',
    intro: 'Mom Tàu là bãi đá bazan nổi lên cách mép nước một hai chục mét. Từ đây nhìn về Đảo Lớn rất gần và '
        'đẹp. Buổi sáng, đây là nơi đón những tia nắng đầu tiên trên Đảo Bé.',
    facts: [
      'Rạn đá ngầm nhô xa ra biển. Ngày trước nhiều tàu thuyền va phải và mắc cạn, nên có tên Mom Tàu.',
      'Trên mặt đá thấy rõ những dòng dung nham quấn vào nhau như sợi thừng.',
      'Người dân từng làm một cầu gỗ tạm nối bờ với bãi đá.',
    ],
    tips: [
      'Xem kỹ cầu gỗ trước khi bước lên. Đừng ra bãi đá khi sóng lớn hoặc nước đang lên.',
      'Muốn ngắm bình minh ở đây thì nên ngủ lại Đảo Bé.',
    ],
    group: SightGroup.smallIsland,
    bestTime: 'Bình minh',
    sources: [handbook],
    english: SightEnglish(
      name: 'Mom Tàu',
      sub: 'Rocks at sunrise',
      area: 'Đảo Bé, about 200 m east of Hòn Đụn',
      intro: 'Mom Tàu is a patch of basalt rock a short way off the shore. The main island looks very close and '
          'beautiful from here. In the morning it gets the first sunlight on Đảo Bé.',
      facts: [
        'The reef reaches far out into the sea. Many boats once hit it and ran aground, which gave the '
            'place its name.',
        'You can clearly see lava that flowed and twisted like rope.',
        'Local people once built a simple wooden bridge from the shore to the rocks.',
      ],
      tips: [
        'Check the wooden bridge before you step on it. Stay off the rocks when waves are high or the tide is rising.',
        'To see the sunrise here, stay the night on Đảo Bé.',
      ],
      bestTime: 'Sunrise',
    ),
  ),
  Sight(
    id: 'sight_bichhoa',
    name: 'Làng bích họa An Bình',
    sub: 'Tường nhà vẽ tranh',
    area: 'Đảo Bé, gần cầu tàu',
    intro: 'Ngay gần cầu tàu Đảo Bé, nhiều bức tường nhà dân được các bạn trẻ vẽ tranh nhiều màu sắc. Đi bộ '
        'trong làng, bạn còn thấy những chiếc lu lớn hứng nước mưa, nét riêng của hòn đảo thiếu nước ngọt.',
    facts: [
      'Mỗi nhà thường có vài chiếc lu lớn, một phần chôn dưới đất, để dành nước cho mùa nắng.',
      'Đảo có nhà máy lọc nước biển thành nước ngọt, nhưng chưa đủ dùng.',
      'Các tour của huyện còn ghé đường hoa giấy và bãi Tây.',
    ],
    tips: [
      'Tranh vẽ trên tường nhà dân: chụp ảnh nhẹ nhàng, không vào sân khi chưa hỏi.',
      'Đi bộ thong thả được, vì đảo nhỏ và ít xe.',
    ],
    aliases: ['bích họa', 'bích hoạ', 'murals', 'mural'],
    group: SightGroup.smallIsland,
    sources: [handbook, smallIslandNews],
    english: SightEnglish(
      name: 'An Bình Mural Village',
      sub: 'Paintings on house walls',
      area: 'Đảo Bé, near the pier',
      intro: 'Close to the Đảo Bé pier, young artists have covered many house walls with colorful paintings. As '
          'you walk through the village you will also see the large jars that catch rain, a special sight on '
          'an island with little fresh water.',
      facts: [
        'Most homes have several large jars, partly buried, to keep water for the dry season.',
        'A plant on the island turns seawater into fresh water, but it does not make enough for everyone.',
        'Tours by the district also stop at a road of bougainvillea and at the west beach.',
      ],
      tips: [
        'The paintings are on the walls of family homes. Take photos quietly, and ask before you enter a yard.',
        'It is easy to go on foot. The island is small and has little traffic.',
      ],
    ),
  ),
];

const closureNews = SightSource('Báo Văn hóa: Đường lên miệng núi Giếng Tiền tạm đóng (6/2026)',
    'https://baovanhoa.vn/van-chua-co-giai-phap-cap-thiet-240354.html',
    'Văn Hóa newspaper: the path to the Giếng Tiền crater is closed, June 2026 (in Vietnamese)');
const smallIslandNews = SightSource('VnExpress: Hòn đảo chưa đầy một km2',
    'https://vnexpress.net/hon-dao-chua-day-mot-km2-3983591.html',
    'VnExpress: An island of less than 1 km² (in Vietnamese)');
const vne3days = SightSource('VnExpress: 3 ngày 2 đêm khám phá Lý Sơn',
    'https://vnexpress.net/3-ngay-2-dem-kham-pha-ly-son-4104648.html',
    'VnExpress: 3 days and 2 nights on Lý Sơn (in Vietnamese)');
