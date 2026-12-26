import 'sight.dart';

/// Biển, núi lửa và các nơi trên Đảo Bé.
const natureSights = <Sight>[
  Sight(
    id: 'sight_giengtien',
    name: 'Giếng Tiền',
    sub: 'Miệng núi lửa tròn',
    area: 'Phía tây Đảo Lớn, làng An Vĩnh',
    intro: 'Giếng Tiền là núi lửa lớn thứ hai ở Lý Sơn, sau Thới Lới. Miệng núi tròn và sắc cạnh, lòng núi hình '
        'chảo phủ cỏ xanh và dứa dại. Chùa Đục nằm trên vách phía bắc, nhìn ra biển.',
    facts: [
      'Núi cao 84 m. Miệng núi rộng trung bình 200 m, vách đá cao 20–40 m.',
      'Vành miệng núi rộng nhất trong các núi lửa trên đảo và khá bằng phẳng.',
      'Nơi cao nhất gọi là đỉnh Meo.',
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
      closureNews,
      SightSource('OpenStreetMap: Núi Giếng Tiền', 'https://www.openstreetmap.org/#map=17/15.38456/109.10344',
          'OpenStreetMap: Giếng Tiền'),
    ],
    english: SightEnglish(
      name: 'Giếng Tiền Volcano',
      sub: 'A round crater',
      area: 'West of the main island, An Vĩnh',
      intro: 'Giếng Tiền is the second largest volcano on Lý Sơn, after Thới Lới. Its crater is round with sharp '
          'edges, and the inside is like a pan covered with green grass. Chùa Đục pagoda is on the northern '
          'cliff, facing the sea.',
      facts: [
        'It is 84 m high. The crater is about 200 m across, with cliffs 20–40 m high.',
        'Its rim is the widest of all the volcanoes on the island, and quite flat.',
        'The highest point is called Đỉnh Meo.',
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
        'tỏi.',
    facts: ['Núi cao khoảng 105 m so với mặt biển.', 'Miệng núi rộng khoảng 300 m, đường kính ngoài khoảng 500 m.'],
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
          'of onion and garlic fields.',
      facts: [
        'It is about 105 m above the sea.',
        'The crater is about 300 m across, and the whole ring about 500 m.',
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
    intro: 'Hòn Tai là núi lửa duy nhất trên Đảo Lớn còn nhìn thấy những dòng dung nham xưa. Dưới chân núi là '
        'một cụm đền cổ của làng An Vĩnh.',
    facts: ['Núi cao khoảng 85 m.', 'Dưới chân núi có Dinh Bà, Dinh Ông và Lân Vĩnh Lộc.'],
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
          'is a group of old shrines of An Vĩnh.',
      facts: ['It is about 85 m high.', 'At its foot are Dinh Bà, Dinh Ông and Lân Vĩnh Lộc.'],
      tips: [
        'Ask local people for the path and take care of the fields on both sides.',
        'If you visit the shrines, dress modestly and keep quiet.',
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
    facts: ['Núi cao khoảng 50 m.', 'Giếng Xó La nằm ở dải đất thấp dưới chân núi.'],
    tips: ['Hỏi người dân lối đi và giữ gìn ruộng vườn hai bên.', 'Trên đồi ít bóng râm: mang nước và mũ.'],
    aliases: ['Hòn Vung'],
    group: SightGroup.nature,
    sources: [SightSource.book('38–40, 237–238, 533')],
    english: SightEnglish(
      name: 'Hòn Vung Volcano',
      sub: 'A round hill of red soil',
      area: 'South of the main island, Đông An Vĩnh village',
      intro: 'Hòn Vung is a round hill in the south of the main island, shaped like the lid of a pot. The soil '
          'is red-brown, and round blocks of gray basalt lie on top.',
      facts: ['It is about 50 m high.', 'The Xó La well lies on low ground at its foot.'],
      tips: [
        'Ask local people for the path and take care of the fields on both sides.',
        'There is little shade. Bring water and a hat.',
      ],
    ),
  ),
  Sight(
    id: 'sight_mucu',
    name: 'Hòn Mù Cu',
    sub: 'Đón bình minh',
    area: 'Phía đông Đảo Lớn, sát vũng neo đậu An Hải',
    intro: 'Hòn Mù Cu là đảo nhỏ nhất của Lý Sơn, không có người ở, nằm sát phía đông Đảo Lớn. Đây là nơi đón '
        'bình minh đầu tiên và đẹp nhất trên đảo.',
    facts: [
      'Cách trung tâm đảo khoảng 3,2 km, gần vũng neo đậu tàu thuyền An Hải.',
      'Xưa kia chỉ có cây mù cu mọc được trên hòn, nên có tên Hòn Mù Cu.',
    ],
    tips: ['Đi sớm nhớ mang đèn. Đá ướt rất trơn, đừng ra sát mép sóng.', 'Mang theo nước và mang rác về.'],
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
      SightSource.book('530, 541–542, 586'),
      SightSource('OpenStreetMap: Hòn Mù Cu', 'https://www.openstreetmap.org/#map=17/15.37978/109.14517'),
    ],
    english: SightEnglish(
      name: 'Hòn Mù Cu Islet',
      sub: 'Watch the sunrise',
      area: 'East of the main island, next to An Hải harbor',
      intro: 'Hòn Mù Cu is the smallest island of Lý Sơn. Nobody lives here, and it lies just east of the main '
          'island. It is the first and most beautiful place on Lý Sơn to see the sunrise.',
      facts: [
        'It is about 3.2 km from the center, near the An Hải boat harbor.',
        'In the past only the mù cu tree could grow here, and that gave the island its name.',
      ],
      tips: [
        'Bring a light if you come early. Wet rocks are very slippery, so stay back from the waves.',
        'Bring water and take your trash away.',
      ],
      bestTime: 'Sunrise',
    ),
  ),
  Sight(
    id: 'sight_baihang',
    name: 'Bãi Hang',
    sub: 'Hang đá bên bờ biển',
    area: 'Bờ bắc Đảo Bé, thôn Bắc An Bình',
    intro: 'Bãi Hang là nơi nổi bật nhất Đảo Bé. Nhiều hang đá nhỏ và vách đá góc cạnh nối nhau ra tới biển.',
    facts: [
      'Ba chỗ đẹp nhất: hang Kẻ Cướp, ao Tắm Tiên và hòn Hôn Lén.',
      'Trong các hang bên dưới có nhũ đá nhiều hình thù.',
    ],
    tips: [
      'Mặc áo phao khi đi thuyền thúng và khi lặn ngắm san hô.',
      'Đừng đứng lên san hô, đừng bẻ san hô mang về.',
    ],
    aliases: ['bãi tắm', 'hang Kẻ Cướp', 'ao Tắm Tiên', 'Hòn Hôn Lén', 'hang Thút Thít'],
    group: SightGroup.smallIsland,
    heritage: Heritage.provincial,
    listedIn: 2018,
    bestTime: 'Mùa khô, từ tháng 3 đến tháng 8, vào ngày biển êm',
    sources: [SightSource.book('40–41, 47, 542–543')],
    english: SightEnglish(
      name: 'Bãi Hang Beach',
      sub: 'Sea caves and cliffs',
      area: 'North shore of Đảo Bé, Bắc An Bình village',
      intro: 'Bãi Hang is the highlight of Đảo Bé. Many small caves and sharp cliffs run down to the sea.',
      facts: [
        'The three best spots are Pirate Cave, Fairy Pool and Stolen Kiss Rock.',
        'The caves below hold stone drips in many shapes.',
      ],
      tips: [
        'Wear a life jacket on a basket boat and when you snorkel.',
        'Do not stand on the coral or break it to take home.',
      ],
      bestTime: 'The dry season, March to August, on calm days',
    ),
  ),
  Sight(
    id: 'sight_baisau',
    name: 'Bãi Sau',
    sub: 'Cát trắng, còn hoang sơ',
    area: 'Đảo Bé, thôn Bắc An Bình',
    intro: 'Bãi Sau là bãi tắm nổi bật của Đảo Bé, đến nay vẫn còn hoang sơ. Cát trắng mịn, nước trong như ngọc, '
        'nhìn thấy mọi thứ dưới đáy.',
    facts: ['Nhiều người hay gộp Bãi Sau với Bãi Hang, nhưng đây là hai bãi khác nhau.'],
    tips: [
      'Chỉ tắm khi biển êm, không bơi một mình và hỏi người dân chỗ nước sâu.',
      'Đá sắc: mang giày đi biển. Đừng giẫm lên san hô.',
    ],
    aliases: ['bãi tắm Đảo Bé'],
    group: SightGroup.smallIsland,
    bestTime: 'Mùa khô, từ tháng 3 đến tháng 8, vào ngày biển êm',
    sources: [SightSource.book('47, 544')],
    english: SightEnglish(
      name: 'Bãi Sau Beach',
      sub: 'White sand, still wild',
      area: 'Đảo Bé, Bắc An Bình village',
      intro: 'Bãi Sau is the best swimming beach on Đảo Bé, and it is still wild. The sand is white and fine, '
          'and the water is so clear that you can see everything on the bottom.',
      facts: ['Many people mix it up with Bãi Hang, but they are two different places.'],
      tips: [
        'Swim only when the sea is calm, never alone, and ask local people where it gets deep.',
        'The rocks are sharp. Wear water shoes and do not step on the coral.',
      ],
      bestTime: 'The dry season, March to August, on calm days',
    ),
  ),
  Sight(
    id: 'sight_hondun',
    name: 'Hòn Đụn',
    sub: 'Núi lửa nhỏ, xỉ nâu đỏ',
    area: 'Đảo Bé, thôn Bắc An Bình',
    intro: 'Hòn Đụn là phần còn lại của một núi lửa trên Đảo Bé: khối đá lớn màu đỏ bầm nhô ra biển. Đây là nơi '
        'dễ thấy nhất dấu vết của những lần phun trào.',
    facts: ['Đỉnh cao gần 45 m so với mặt biển.', 'Núi lửa trên Đảo Bé phun khoảng 1 triệu năm trước.'],
    tips: ['Đá núi lửa vụn và dễ trượt: đi giày kín, đừng đứng sát mép.', 'Đừng lấy đá mang về.'],
    aliases: ['đá Bản', 'núi lửa Đảo Bé'],
    group: SightGroup.smallIsland,
    heritage: Heritage.provincial,
    listedIn: 2018,
    sources: [SightSource.book('40, 542–543')],
    english: SightEnglish(
      name: 'Hòn Đụn',
      sub: 'A small red-brown volcano',
      area: 'Đảo Bé, Bắc An Bình village',
      intro: 'Hòn Đụn is what is left of a volcano on Đảo Bé: a large dark red rock that sticks out into the '
          'sea. It is the best place to see traces of the eruptions.',
      facts: ['Its top is almost 45 m above the sea.', 'The volcanoes of Đảo Bé erupted about 1 million years ago.'],
      tips: [
        'The volcanic rock is loose and slippery. Wear closed shoes and stay back from the edge.',
        'Please do not take any rocks home.',
      ],
    ),
  ),
  Sight(
    id: 'sight_momtau',
    name: 'Mom Tàu',
    sub: 'Bãi đá nổi gần bờ',
    area: 'Đảo Bé, cách Hòn Đụn khoảng 200 m về phía đông',
    intro: 'Mom Tàu là bãi đá nổi nhấp nhô gần bờ Đảo Bé. Quanh bãi là rạn san hô có nhiều cá, ốc và rau câu.',
    facts: [
      'Rạn san hô ở đây có ốc xà cừ, cá mú và cá hồng.',
      'Rau câu mọc dày, dùng nấu sương sa, món thạch mát của người miền Trung.',
    ],
    tips: ['Đừng ra bãi đá khi sóng lớn hoặc nước đang lên.', 'Đá sắc và trơn: mang giày đi biển.'],
    aliases: ['mũi Tình Yêu', 'đồi Gió Hú', 'vách Đá Dựng'],
    group: SightGroup.smallIsland,
    heritage: Heritage.provincial,
    listedIn: 2018,
    sources: [SightSource.book('542–544')],
    english: SightEnglish(
      name: 'Mom Tàu',
      sub: 'Rocks just off the shore',
      area: 'Đảo Bé, about 200 m east of Hòn Đụn',
      intro: 'Mom Tàu is a field of rocks that rise from the sea just off Đảo Bé. The reef around it is full of '
          'fish, sea snails and seaweed.',
      facts: [
        'Large sea snails, grouper and red snapper live on this reef.',
        'Seaweed grows thick here. People cook it into a cool jelly.',
      ],
      tips: [
        'Do not walk out on the rocks in big waves or when the tide is coming in.',
        'The rocks are sharp and slippery. Wear water shoes.',
      ],
    ),
  ),
  Sight(
    id: 'sight_tovonuoc',
    name: 'Cổng Tò Vò dưới nước',
    sub: 'Vòm đá dưới đáy biển',
    area: 'Ngoài khơi Đảo Bé, cách bờ hơn 1 hải lý',
    intro: 'Dưới đáy biển gần Đảo Bé có một vòm đá bazan rất lớn, giống Cổng Tò Vò trên bờ nhưng dài gấp 7–8 '
        'lần. Chỉ người biết lặn, đi cùng hướng dẫn, mới xem được.',
    facts: ['Vòm dài gần 100 m.', 'Đỉnh vòm cách mặt nước chừng 5 m, đáy cách mặt nước chừng 13 m.'],
    tips: [
      'Chỉ lặn cùng đơn vị có giấy phép và người hướng dẫn. Đừng tự thuê thuyền ra lặn.',
      'Hỏi kỹ về sóng, dòng chảy và thiết bị trước khi đi.',
    ],
    aliases: ['vòm đá dưới biển', 'cổng Tò Vò dưới đáy biển', 'lặn biển', 'diving'],
    group: SightGroup.smallIsland,
    bestTime: 'Mùa khô, từ tháng 3 đến tháng 8, vào ngày biển êm',
    sources: [SightSource.book('47, 544–545')],
    english: SightEnglish(
      name: 'Underwater Tò Vò Gate',
      sub: 'A rock arch under the sea',
      area: 'Off Đảo Bé, more than 1 nautical mile from the shore',
      intro: 'On the seabed near Đảo Bé there is a huge arch of basalt. It looks like Tò Vò Gate on land but is '
          '7–8 times longer. Only divers with a guide can see it.',
      facts: ['The arch is nearly 100 m long.', 'Its top is about 5 m below the surface, and its base about 13 m.'],
      tips: [
        'Dive only with a licensed operator and a guide. Do not rent a boat and go on your own.',
        'Ask about waves, currents and equipment before you go.',
      ],
      bestTime: 'The dry season, March to August, on calm days',
    ),
  ),
  Sight(
    id: 'sight_bichhoa',
    name: 'Làng bích họa An Bình',
    sub: 'Tranh 3D trên tường nhà',
    area: 'Đảo Bé, gần cầu tàu',
    intro: 'Làng bích họa là nơi người dân Đảo Bé sống quây quần, nhà mái thấp, san sát nhau. Trên tường nhà là '
        'những bức tranh 3D do các nhóm bạn trẻ vẽ.',
    facts: [
      'Tranh được vẽ từ năm 2017 đến năm 2018.',
      'Trên Đảo Bé có khoảng 500 người sống, đều thuộc thôn Bắc An Bình.',
    ],
    tips: ['Tranh vẽ trên tường nhà dân: chụp ảnh nhẹ nhàng, không vào sân khi chưa hỏi.'],
    aliases: ['bích họa', 'bích hoạ', 'murals', 'mural'],
    group: SightGroup.smallIsland,
    sources: [SightSource.book('118–120, 605')],
    english: SightEnglish(
      name: 'An Bình Mural Village',
      sub: '3D paintings on house walls',
      area: 'Đảo Bé, near the pier',
      intro: 'The painted village is where the people of Đảo Bé live, in low houses close together. Groups of '
          'young people painted 3D pictures on the walls.',
      facts: [
        'The pictures were painted in 2017 and 2018.',
        'About 500 people live on Đảo Bé, all in Bắc An Bình village.',
      ],
      tips: ['These are people\'s homes. Take photos quietly and ask before you enter a yard.'],
    ),
  ),
];

const closureNews = SightSource('Báo Văn hóa: Đường lên miệng núi Giếng Tiền tạm đóng (6/2026)',
    'https://baovanhoa.vn/van-chua-co-giai-phap-cap-thiet-240354.html',
    'Văn Hóa newspaper: the path to the Giếng Tiền crater is closed, June 2026 (in Vietnamese)');
