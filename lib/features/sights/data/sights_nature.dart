import 'sight.dart';

/// Biển, núi lửa và các nơi trên Đảo Bé.
const natureSights = <Sight>[
  Sight(
    id: 'sight_giengtien',
    name: 'Giếng Tiền',
    sub: 'Miệng núi lửa tròn',
    area: 'Phía tây Đảo Lớn, làng An Vĩnh',
    intro: 'Giếng Tiền là núi lửa lớn thứ hai ở Lý Sơn, sau Thới Lới. Miệng núi tròn và sắc cạnh như một đồng '
        'tiền nên có tên này. Lòng núi hình chảo, phủ cỏ xanh và dứa dại. Chùa Đục nằm trên vách phía bắc, hướng '
        'ra biển.',
    facts: [
      'Núi cao 84 m so với mặt biển. Miệng núi rộng trung bình 200 m, các vách đá cao 20–40 m.',
      'Vành miệng núi rộng nhất trong các núi lửa trên đảo và khá bằng phẳng.',
      'Nơi cao nhất gọi là đỉnh Meo. Trên núi có tảng đá phẳng mang tên Bàn cờ Tiên.',
      'Cổng Tò Vò gần đó được tạo từ dung nham của núi lửa này.',
      'Người dân lấy đất sét trong lòng núi nặn hình nhân cho lễ gọi hồn lính Hoàng Sa.',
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
      SightSource.book('38–39, 538–539, 585'),
      handbook,
      closureNews,
      SightSource('OpenStreetMap: Núi Giếng Tiền', 'https://www.openstreetmap.org/#map=17/15.38456/109.10344',
          'OpenStreetMap: Giếng Tiền'),
    ],
    english: SightEnglish(
      name: 'Giếng Tiền Volcano',
      sub: 'A round crater',
      area: 'West of the main island, An Vĩnh',
      intro: 'Giếng Tiền is the second largest volcano on Lý Sơn, after Thới Lới. Its crater is round with sharp '
          'edges, like an old coin, which gave it its name. The inside is shaped like a pan and covered with '
          'grass. Chùa Đục pagoda stands on the northern cliff, facing the sea.',
      facts: [
        'It is 84 m above the sea. The crater is about 200 m across, with cliffs 20–40 m high.',
        'Its rim is the widest of all the volcanoes on the island, and quite flat.',
        'The highest point is called Đỉnh Meo. A flat rock on the mountain is known as the Fairy Chessboard.',
        'Tò Vò Gate, close by, was made by lava from this volcano.',
        'People take clay from the crater to shape figures for the ceremony that calls home the souls of the '
            'Hoàng Sa sailors.',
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
    id: 'sight_honsoi',
    name: 'Núi Hòn Sỏi',
    sub: 'Núi lửa ôm ruộng tỏi',
    area: 'Cạnh núi Giếng Tiền, Đảo Lớn',
    intro: 'Hòn Sỏi là núi lửa hình vành khuyên, hở về phía bắc. Giữa lòng miệng núi nay là những ô ruộng hành, '
        'tỏi. Ít nơi nào cho thấy rõ như ở đây: người Lý Sơn trồng trọt ngay trong một miệng núi lửa đã tắt.',
    facts: [
      'Miệng núi rộng khoảng 300 m, đường kính ngoài khoảng 500 m.',
      'Núi cao khoảng 105 m so với mặt biển.',
      'Núi chỉ gồm những viên đá cỡ hòn sỏi, xốp, nhẹ và rời rạc, nên có tên Hòn Sỏi.',
    ],
    tips: [
      'Hỏi người dân lối đi và giữ gìn ruộng vườn hai bên.',
      'Sỏi núi lửa dễ trượt chân: mang giày kín, đừng trèo lên sườn dốc.',
    ],
    aliases: ['Hòn Sỏi', 'Vòng Sỏi', 'núi Sỏi'],
    group: SightGroup.nature,
    sources: [SightSource.book('38–40')],
    english: SightEnglish(
      name: 'Hòn Sỏi Volcano',
      sub: 'Garlic fields in a crater',
      area: 'Next to the Giếng Tiền volcano, main island',
      intro: 'Hòn Sỏi is a ring-shaped volcano, open to the north. The middle of the crater is now a patchwork '
          'of onion and garlic fields. Few places show it so well: the people of Lý Sơn farm right inside an old '
          'volcano.',
      facts: [
        'The crater is about 300 m across, and the whole ring about 500 m.',
        'It is about 105 m above the sea.',
        'It is made only of light, loose stones the size of pebbles. "Sỏi" means pebble.',
      ],
      tips: [
        'Ask local people for the path and take care of the fields on both sides.',
        'Volcanic pebbles slide under your feet. Wear closed shoes and do not climb the steep sides.',
      ],
    ),
  ),
  Sight(
    id: 'sight_hontai',
    name: 'Núi Hòn Tai',
    sub: 'Còn thấy dòng dung nham',
    area: 'Thôn Tây An Vĩnh, Đảo Lớn',
    intro: 'Hòn Tai là núi lửa duy nhất trên Đảo Lớn mà ta còn nhìn thấy những dòng dung nham xưa. Dưới chân núi '
        'là một cụm đền cổ của làng An Vĩnh: dinh Bà, dinh Ông và Lân Vĩnh Lộc.',
    facts: [
      'Núi cao khoảng 85 m.',
      'Núi phun hai đợt: đợt đầu để lại sỏi xốp, đợt sau để lại đá bazan có nếp như sợi thừng.',
      'Trong Ngũ hành sơn của đảo, Hòn Tai mang hành kim.',
    ],
    tips: [
      'Hỏi người dân lối đi và giữ gìn ruộng vườn hai bên.',
      'Ghé các dinh dưới chân núi thì mặc kín đáo và giữ yên lặng.',
    ],
    aliases: ['Hòn Tai'],
    group: SightGroup.nature,
    sources: [SightSource.book('38–40, 512–514')],
    english: SightEnglish(
      name: 'Hòn Tai Volcano',
      sub: 'Old lava flows you can see',
      area: 'Tây An Vĩnh village, main island',
      intro: 'Hòn Tai is the only volcano on the main island where you can still see old lava flows. At its foot '
          'is a group of old shrines of An Vĩnh: Dinh Bà, Dinh Ông and Lân Vĩnh Lộc.',
      facts: [
        'It is about 85 m high.',
        'It erupted twice. The first eruption left light pebbles, and the second left basalt with folds like '
            'rope.',
        'Among the five volcanoes of the island, it stands for metal.',
      ],
      tips: [
        'Ask local people for the path and take care of the fields on both sides.',
        'If you visit the shrines at its foot, dress modestly and keep quiet.',
      ],
    ),
  ),
  Sight(
    id: 'sight_honvung',
    name: 'Núi Hòn Vung',
    sub: 'Đồi tròn, đất nâu đỏ',
    area: 'Phía nam Đảo Lớn, thôn Đông An Vĩnh',
    intro: 'Hòn Vung là ngọn đồi tròn như chiếc vung úp, nằm ở phía nam Đảo Lớn. Đất trên đồi màu nâu đỏ, trên '
        'đỉnh có những khối bazan xám tròn trịa.',
    facts: [
      'Núi cao khoảng 50 m.',
      'Trong Ngũ hành sơn của đảo, Hòn Vung mang hành thủy.',
      'Mưa thấm qua núi được xem là nguồn nước ngọt của giếng Xó La dưới chân núi.',
    ],
    tips: ['Hỏi người dân lối đi và giữ gìn ruộng vườn hai bên.', 'Trên đồi ít bóng râm: mang nước và mũ.'],
    aliases: ['Hòn Vung'],
    group: SightGroup.nature,
    sources: [SightSource.book('38–40, 533')],
    english: SightEnglish(
      name: 'Hòn Vung Volcano',
      sub: 'A round hill of red soil',
      area: 'South of the main island, Đông An Vĩnh village',
      intro: 'Hòn Vung is a round hill in the south of the main island, shaped like the lid of a pot. The soil '
          'is red-brown, and round blocks of gray basalt lie on top.',
      facts: [
        'It is about 50 m high.',
        'Among the five volcanoes of the island, it stands for water.',
        'Rain that seeps through the hill is thought to feed the Xó La well at its foot.',
      ],
      tips: [
        'Ask local people for the path and take care of the fields on both sides.',
        'There is little shade on the hill. Bring water and a hat.',
      ],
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
      'Hòn nhỏ nhất trong ba đảo của Lý Sơn, cách trung tâm Đảo Lớn khoảng 3,2 km.',
      'Xưa kia chỉ có cây mù cu mọc được trên hòn, nên người dân gọi là Hòn Mù Cu.',
      'Đá ở đây là bazan màu xanh sẫm và xám xanh, nứt nẻ nhiều, đôi chỗ lẫn san hô hóa thạch và tro núi lửa.',
      'Có đường bê tông và kè chắn sóng nối ra gần hòn, theo các trang du lịch.',
      'Trên hòn có đèn biển, hay được chụp cùng mặt trời mọc.',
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
      SightSource.book('541–542, 586'),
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
        'It is the smallest of the three islands of Lý Sơn, about 3.2 km from the center of the main island.',
        'Only one kind of tree, the mù cu, once grew here, and it gave the islet its name.',
        'The rock is dark green and blue-gray basalt with many cracks, in places mixed with fossil coral and '
            'volcanic ash.',
        'Travel sites say a concrete path and a breakwater lead out to the islet.',
        'A sea light stands on the islet. People like to photograph it at sunrise.',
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
    name: 'Bãi Hang',
    sub: 'Tắm biển, ngắm san hô',
    area: 'Bờ bắc Đảo Bé, thôn Bắc An Bình',
    intro: 'Bãi Hang là nơi nổi bật nhất Đảo Bé. Nhiều hang đá nhỏ và vách đá góc cạnh nối nhau ra tới biển, xen '
        'giữa là những bãi cát trắng. Nước trong tới mức nhìn thấy đáy, trên bãi có thuyền thúng chờ đưa khách '
        'đi ngắm san hô.',
    facts: [
      'Ba chỗ đẹp nhất có tên riêng: hang Kẻ Cướp, ao Tắm Tiên và hòn Hôn Lén.',
      'Vách đá bazan cao chừng 3–5 m, có chỗ dạng cột, có chỗ bị sóng khoét thành hàm ếch.',
      'Trong các hang bên dưới có nhũ đá nhiều hình thù.',
      'Vùng biển này nhiều cá, mực, san hô và rong biển, cần được giữ gìn.',
      'Đây gần như là nơi duy nhất trên đảo có hàng quán.',
    ],
    tips: [
      'Mặc áo phao khi đi thuyền thúng và khi lặn ngắm san hô.',
      'Đừng đứng lên san hô, đừng bẻ san hô mang về.',
      'Hỏi rõ giá thuê thúng, kính lặn và giá món ăn trước khi dùng.',
    ],
    aliases: ['bãi tắm', 'hang Kẻ Cướp', 'ao Tắm Tiên', 'Hòn Hôn Lén', 'hang Thút Thít'],
    group: SightGroup.smallIsland,
    heritage: Heritage.provincial,
    listedIn: 2018,
    bestTime: 'Tháng 4 đến tháng 8, biển êm',
    sources: [SightSource.book('41, 542–543'), handbook, smallIslandNews, vne3days],
    english: SightEnglish(
      name: 'Bãi Hang Beach',
      sub: 'Swimming and coral',
      area: 'North shore of Đảo Bé, Bắc An Bình village',
      intro: 'Bãi Hang is the highlight of Đảo Bé. Small caves and jagged cliffs run out to the sea, with white '
          'beaches between them. The water is so clear that you can see the bottom, and basket boats wait to '
          'take you to the coral.',
      facts: [
        'The three finest spots have their own names: Robber Cave, Fairy Pool and Stolen Kiss Rock.',
        'The basalt cliffs are about 3–5 m high. Some parts look like columns, and the waves have cut hollows '
            'into others.',
        'The caves below hold stalactites of many shapes.',
        'The sea here is rich in fish, squid, coral and seaweed. Please help protect it.',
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
    id: 'sight_baisau',
    name: 'Bãi Sau',
    sub: 'Cát trắng, còn hoang sơ',
    area: 'Đảo Bé, thôn Bắc An Bình',
    intro: 'Bãi Sau là bãi tắm nổi bật của Đảo Bé, đến nay vẫn còn hoang sơ. Cát trắng mịn, nước trong như ngọc, '
        'nhìn thấy mọi thứ dưới đáy. Hai bên là những khối đá bazan đen nhiều hình dạng lạ, một phần chìm trong '
        'nước.',
    facts: [
      'Mặt đá có chỗ quấn lại như sợi thừng. Đó là dung nham nguội dần khi đang chảy.',
      'Ở đây có cả đá bazan đặc, bazan nhiều lỗ và bazan bọt rất nhẹ.',
      'Nhiều người hay gộp Bãi Sau với Bãi Hang, nhưng đây là hai bãi khác nhau.',
    ],
    tips: [
      'Chỉ tắm khi biển êm, không bơi một mình và hỏi người dân chỗ nước sâu.',
      'Đá sắc: mang giày đi biển. Đừng giẫm lên san hô.',
      'Mang rác về: bãi đẹp vì còn sạch.',
    ],
    aliases: ['bãi tắm Đảo Bé'],
    group: SightGroup.smallIsland,
    bestTime: 'Tháng 4 đến tháng 8, biển êm',
    sources: [SightSource.book('544')],
    english: SightEnglish(
      name: 'Bãi Sau Beach',
      sub: 'White sand, still wild',
      area: 'Đảo Bé, Bắc An Bình village',
      intro: 'Bãi Sau is one of the best beaches on Đảo Bé and still quite wild. The sand is fine and white, and '
          'the water is so clear that you can see everything on the bottom. Black basalt rocks in strange shapes '
          'stand on both sides, partly under water.',
      facts: [
        'In places the rock is twisted like rope. That is lava that cooled while it was still moving.',
        'You can find solid basalt, basalt full of holes and very light foam-like basalt here.',
        'People often mix up Bãi Sau and Bãi Hang, but they are two different beaches.',
      ],
      tips: [
        'Swim only when the sea is calm, never alone, and ask local people where it gets deep.',
        'The rocks are sharp. Bring water shoes, and do not step on the coral.',
        'Take your trash home. The beach is beautiful because it is clean.',
      ],
      bestTime: 'April to August, when the sea is calm',
    ),
  ),
  Sight(
    id: 'sight_hondun',
    name: 'Hòn Đụn',
    sub: 'Núi lửa nhỏ, xỉ nâu đỏ',
    area: 'Đảo Bé, thôn Bắc An Bình',
    intro: 'Hòn Đụn là phần còn lại của một núi lửa trên Đảo Bé: khối đá lớn màu đỏ bầm nhô ra biển, khác hẳn đá '
        'bazan đen quanh bờ. Đây là nơi dễ thấy nhất dấu vết của những lần phun trào.',
    facts: [
      'Đỉnh cao gần 45 m so với mặt biển. Núi lửa trên Đảo Bé phun khoảng 1 triệu năm trước.',
      'Màu nâu đỏ là do sắt trong đá bị gỉ khi xỉ nóng rơi xuống trong không khí.',
      'Phía trước là dải đá Bản: dung nham vừa gặp nước biển đã đông cứng.',
      'Bên cạnh có bãi cát trắng, nước trong thấy đáy và hàng dừa xanh.',
    ],
    tips: [
      'Xỉ núi lửa vụn và dễ trượt: đi giày kín, đừng đứng sát mép.',
      'Đừng lấy đá mang về: đây là di sản của đảo.',
    ],
    aliases: ['đá Bản', 'núi lửa Đảo Bé'],
    group: SightGroup.smallIsland,
    heritage: Heritage.provincial,
    listedIn: 2018,
    sources: [SightSource.book('40, 542–543'), handbook],
    english: SightEnglish(
      name: 'Hòn Đụn',
      sub: 'A small red-brown volcano',
      area: 'Đảo Bé, Bắc An Bình village',
      intro: 'Hòn Đụn is what is left of a volcano on Đảo Bé: a large dark red mass of rock that juts into the '
          'sea, very different from the black basalt along the shore. This is the easiest place to see traces of '
          'the eruptions.',
      facts: [
        'Its top is almost 45 m above the sea. The volcanoes of Đảo Bé erupted about 1 million years ago.',
        'The red-brown color comes from iron that rusted as hot cinders fell through the air.',
        'In front is a flat strip of rock where the lava turned hard as soon as it touched the sea.',
        'Next to it are a white beach, clear water and a row of coconut palms.',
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
      'Rạn san hô ở đây có nhiều ốc xà cừ, cá mú, cá hồng và rau câu.',
      'Đi về phía bắc là đồi đất đỏ. Đi về phía tây là mũi Tình Yêu, vách Đá Dựng và đồi Gió Hú.',
    ],
    tips: [
      'Xem kỹ cầu gỗ trước khi bước lên. Đừng ra bãi đá khi sóng lớn hoặc nước đang lên.',
      'Muốn ngắm bình minh ở đây thì nên ngủ lại Đảo Bé.',
    ],
    aliases: ['mũi Tình Yêu', 'đồi Gió Hú', 'vách Đá Dựng'],
    group: SightGroup.smallIsland,
    heritage: Heritage.provincial,
    listedIn: 2018,
    bestTime: 'Bình minh',
    sources: [SightSource.book('542–544'), handbook],
    english: SightEnglish(
      name: 'Mom Tàu',
      sub: 'Rocks at sunrise',
      area: 'Đảo Bé, about 200 m east of Hòn Đụn',
      intro: 'Mom Tàu is a patch of basalt rock a short way off the shore. The main island looks very close and '
          'beautiful from here. In the morning it gets the first sunlight on Đảo Bé.',
      facts: [
        'The reef reaches far out into the sea. Many boats once hit it and ran aground, which gave the place its '
            'name.',
        'You can clearly see lava that flowed and twisted like rope.',
        'The coral here is home to turban snails, grouper, snapper and seaweed.',
        'To the north is a hill of red soil. To the west are Cape Love, a standing cliff and Howling Wind Hill.',
      ],
      tips: [
        'Check the wooden bridge before you step on it. Stay off the rocks when waves are high or the tide is rising.',
        'To see the sunrise here, stay the night on Đảo Bé.',
      ],
      bestTime: 'Sunrise',
    ),
  ),
  Sight(
    id: 'sight_tovonuoc',
    name: 'Cổng Tò Vò dưới nước',
    sub: 'Vòm đá dưới đáy biển',
    area: 'Ngoài khơi Đảo Bé, cách bờ hơn 1 hải lý',
    intro: 'Dưới đáy biển gần Đảo Bé có một vòm đá bazan rất lớn, giống Cổng Tò Vò trên bờ nhưng dài gấp 7–8 '
        'lần. San hô và nhiều loài cá sống quanh vòm. Chỉ người biết lặn, đi cùng hướng dẫn, mới xem được.',
    facts: [
      'Vòm dài gần 100 m.',
      'Đỉnh vòm cách mặt nước chừng 5 m, đáy cách mặt nước chừng 13 m.',
      'Nhìn từ xa dưới nước, vòm giống một ô cửa sổ trên bức tường đá.',
    ],
    tips: [
      'Chỉ lặn cùng đơn vị có giấy phép và người hướng dẫn. Đừng tự thuê thuyền ra lặn.',
      'Hỏi kỹ về sóng, dòng chảy và thiết bị trước khi đi.',
      'Không chạm vào san hô, không bắt sinh vật biển.',
    ],
    aliases: ['vòm đá dưới biển', 'cổng Tò Vò dưới đáy biển', 'lặn biển', 'diving'],
    group: SightGroup.smallIsland,
    bestTime: 'Tháng 4 đến tháng 8, biển êm',
    sources: [SightSource.book('544–545')],
    english: SightEnglish(
      name: 'Underwater Tò Vò Gate',
      sub: 'A rock arch under the sea',
      area: 'Off Đảo Bé, more than 1 nautical mile from the shore',
      intro: 'On the sea floor near Đảo Bé stands a huge basalt arch. It looks like Tò Vò Gate on land, but it '
          'is 7–8 times longer. Coral and many kinds of fish live around it. Only trained divers with a guide '
          'can see it.',
      facts: [
        'The arch is almost 100 m long.',
        'Its top is about 5 m below the surface, and its foot about 13 m below.',
        'From a distance under water it looks like a window in a wall of rock.',
      ],
      tips: [
        'Dive only with a licensed company and a guide. Do not hire a boat and go on your own.',
        'Ask about the waves, the current and the equipment before you go.',
        'Do not touch the coral or take any sea animals.',
      ],
      bestTime: 'April to August, when the sea is calm',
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
