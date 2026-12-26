import 'sight.dart';
import 'sights_nature.dart' show closureNews;

/// Dấu tích đội Hoàng Sa, và những nơi gắn với đời sống trên đảo.
const historySights = <Sight>[
  Sight(
    id: 'sight_nhatrungbay',
    name: 'Nhà trưng bày Hải đội Hoàng Sa',
    sub: 'Chuyện đội Hoàng Sa',
    area: 'Trung tâm hành chính Đảo Lớn',
    intro: 'Nhà trưng bày kể về đội Hoàng Sa: những người lính Lý Sơn vượt biển ra Hoàng Sa từ thế kỷ 17. Phía '
        'trước là tượng đài tưởng nhớ họ.',
    facts: ['Đội có 70 người, đi trên 5 chiếc thuyền câu nhỏ.', 'Mỗi chuyến kéo dài từ tháng 2 đến tháng 8 âm lịch.'],
    tips: ['Hỏi giờ mở cửa trước khi đến.'],
    aliases: ['nhà trưng bày', 'bảo tàng', 'bảo tàng Hoàng Sa', 'museum'],
    group: SightGroup.hoangSa,
    sources: [
      SightSource.book('157, 205, 212–214, 237–238'),
      SightSource('OpenStreetMap: Nhà trưng bày Hải đội Hoàng Sa',
          'https://www.openstreetmap.org/#map=18/15.37090/109.11767', 'OpenStreetMap: Hoàng Sa Fleet Museum'),
    ],
    english: SightEnglish(
      name: 'Hoàng Sa Fleet Museum',
      sub: 'The story of the Hoàng Sa sailors',
      area: 'Government center of the main island',
      intro: 'This museum tells the story of the Hoàng Sa sailors, men of Lý Sơn who crossed the sea to the '
          'Hoàng Sa islands from the 17th century on. A monument to them stands in front.',
      facts: [
        'The team had 70 men in 5 small fishing boats.',
        'Each trip lasted from the 2nd to the 8th lunar month.',
      ],
      tips: ['Ask about the opening hours before you go.'],
    ),
  ),
  Sight(
    id: 'sight_amlinhtu',
    name: 'Âm Linh Tự và mộ lính Hoàng Sa',
    sub: 'Nơi thờ lính Hoàng Sa',
    area: 'Thôn Tây An Vĩnh, gần cảng Lý Sơn',
    intro: 'Âm Linh Tự thờ những linh hồn không người hương khói và những người lính Hoàng Sa bỏ mình trên biển. '
        'Đây là di tích quốc gia, nằm ở lân Vĩnh Lợi, thôn Tây An Vĩnh.',
    facts: [
      'Khu mộ lính Hoàng Sa cách đây gần 2 km, ở thôn Đông An Vĩnh.',
      'Được tu bổ thời vua Gia Long, rồi các năm 1883, 1956 và 2020.',
    ],
    tips: [templeTip, 'Không đứng hay ngồi lên mộ khi chụp ảnh.'],
    thumb: 'assets/images/sights/amlinhtu_thumb.webp',
    photos: [
      SightPhoto(
        asset: 'assets/images/sights/amlinhtu_1.webp',
        author: 'Kim Yong Soo (Panoramio)',
        license: 'CC BY 3.0',
        licenseUrl: ccBy3,
        sourceUrl: '${commons}Ly_Son_Island_03_-_panoramio.jpg',
        caption: ('Cổng Âm Linh Tự, năm 2011', 'The gate of Âm Linh Tự, 2011'),
      ),
    ],
    aliases: ['Âm Linh Tự', 'mộ lính Hoàng Sa'],
    group: SightGroup.hoangSa,
    heritage: Heritage.national,
    listedIn: 2007,
    bestTime: 'Tiết Thanh minh, hoặc tháng 3 âm lịch, mùa lễ khao lề',
    sources: [SightSource.book('486–488, 507–510')],
    english: SightEnglish(
      name: 'Âm Linh Tự Shrine',
      sub: 'For the Hoàng Sa sailors',
      area: 'Tây An Vĩnh village, near Lý Sơn harbor',
      intro: 'Âm Linh Tự honors souls with no family and the Hoàng Sa sailors who died at sea. It is a national '
          'heritage site in Tây An Vĩnh village.',
      facts: [
        'The graves of the sailors are almost 2 km away, in Đông An Vĩnh village.',
        'It was repaired under Emperor Gia Long, then in 1883, 1956 and 2020.',
      ],
      tips: [templeTipEn, 'Do not stand or sit on the graves when you take photos.'],
      bestTime: 'Tomb-sweeping days (Thanh minh), or the 3rd lunar month, the ceremony season',
    ),
  ),
  Sight(
    id: 'sight_dinhanvinh',
    name: 'Đình làng An Vĩnh',
    sub: 'Nơi mở lễ khao lề',
    area: 'Xóm Bến Đình, thôn Đông An Vĩnh, Đảo Lớn',
    intro: 'Đình làng An Vĩnh là nơi thờ cúng và hội họp của làng. Đây là nơi diễn ra lễ khao lề thế lính Hoàng '
        'Sa, tưởng nhớ những người lính ra đảo rồi không trở về.',
    facts: [
      'Lễ khao lề: ngày 15 và 16 tháng 3 âm lịch, ngày 16 là lễ chính.',
      'Lễ là di sản văn hóa phi vật thể quốc gia từ năm 2013.',
      'Khuôn viên rộng khoảng 2.000 m², mặt đình quay về hướng nam.',
    ],
    tips: [templeTip, 'Ngày lễ rất đông: nên giữ chỗ tàu và phòng sớm.'],
    aliases: ['đình An Vĩnh'],
    group: SightGroup.hoangSa,
    heritage: Heritage.national,
    listedIn: 2013,
    bestTime: 'Ngày 16 tháng 3 âm lịch, lễ khao lề',
    sources: [SightSource.book('486–488, 505–507')],
    english: SightEnglish(
      name: 'An Vĩnh Communal House',
      sub: 'Home of the big ceremony',
      area: 'Bến Đình hamlet, Đông An Vĩnh village, main island',
      intro: 'An Vĩnh Communal House is where the village worships and meets. The ceremony for the Hoàng Sa '
          'sailors, the men who went out to the islands and never came back, is held here.',
      facts: [
        'The ceremony is on the 15th and 16th of the 3rd lunar month. The 16th is the main day.',
        'It has been national intangible heritage since 2013.',
        'The grounds cover about 2,000 m², and the house faces south.',
      ],
      tips: [templeTipEn, 'It gets very busy during festivals. Book your boat and room early.'],
      bestTime: '16th day of the 3rd lunar month, for the ceremony',
    ),
  ),
  Sight(
    id: 'sight_phamquanganh',
    name: 'Mộ và nhà thờ Phạm Quang Ảnh',
    sub: 'Cai đội Hoàng Sa',
    area: 'Thôn Đông An Vĩnh, Đảo Lớn',
    intro: 'Ông Phạm Quang Ảnh, người làng An Vĩnh, là cai đội Hoàng Sa thời vua Gia Long. Ông hy sinh khi làm '
        'nhiệm vụ trên biển và được dân làng thờ như một vị thần.',
    facts: [
      'Ông dẫn đội ra Hoàng Sa vào năm 1815 và năm 1816.',
      'Nhà thờ họ Phạm Quang được xây lại năm 2018, giữ dáng cổ.',
    ],
    tips: [templeTip, askKeeperTip],
    aliases: ['Phạm Quang Ảnh'],
    group: SightGroup.hoangSa,
    heritage: Heritage.provincial,
    listedIn: 2006,
    sources: [SightSource.book('214, 236–237, 529')],
    english: SightEnglish(
      name: 'Tomb and Shrine of Phạm Quang Ảnh',
      sub: 'A Hoàng Sa captain',
      area: 'Đông An Vĩnh village, main island',
      intro: 'Phạm Quang Ảnh of An Vĩnh village was captain of the Hoàng Sa sailors under Emperor Gia Long. He '
          'died on duty at sea, and the village worships him as a god.',
      facts: [
        'He led the team to the Hoàng Sa islands in 1815 and 1816.',
        'The Phạm Quang family house was rebuilt in 2018 in the old style.',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_vovankhiet',
    name: 'Mộ và đền thờ Võ Văn Khiết',
    sub: 'Cai đội thời Tây Sơn',
    area: 'Xóm Đất Thịt, thôn Tây An Vĩnh, Đảo Lớn',
    intro: 'Ông Võ Văn Khiết là cai đội Hoàng Sa thời Tây Sơn. Đền thờ ông cũng là Lân Vĩnh Thành, nơi thờ thần '
        'giữ làng của xóm Đất Thịt.',
    facts: ['Năm 1786, ông nhận lệnh đưa 4 thuyền câu ra Hoàng Sa.', 'Đền còn có tên dinh Ông Thắm.'],
    tips: [templeTip, askKeeperTip],
    aliases: ['Võ Văn Khiết', 'Lân Vĩnh Thành', 'dinh Ông Thắm'],
    group: SightGroup.hoangSa,
    heritage: Heritage.provincial,
    listedIn: 2006,
    sources: [SightSource.book('214, 235–236, 528–529')],
    english: SightEnglish(
      name: 'Tomb and Shrine of Võ Văn Khiết',
      sub: 'An early captain',
      area: 'Đất Thịt hamlet, Tây An Vĩnh village, main island',
      intro: 'Võ Văn Khiết was captain of the Hoàng Sa sailors in the Tây Sơn period. His temple is also Lân '
          'Vĩnh Thành, where the hamlet worships its guardian god.',
      facts: [
        'In 1786 he was ordered to take 4 fishing boats to the Hoàng Sa islands.',
        'The temple is also called Dinh Ông Thắm.',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_tocvo',
    name: 'Nhà thờ họ Võ Văn',
    sub: 'Dòng họ có nhiều lính Hoàng Sa',
    area: 'Làng An Vĩnh, Đảo Lớn',
    intro: 'Nhà thờ của họ Võ Văn, một trong những dòng họ mở đất lập làng An Vĩnh. Nhiều người trong họ từng là '
        'cai đội và lính Hoàng Sa.',
    facts: [
      'Nhà thờ còn giữ nhiều giấy tờ chữ Hán và câu đối cổ.',
      'Khu đất mộ của họ có nơi chôn cất gọi hồn những người lính Hoàng Sa.',
    ],
    tips: [templeTip, askKeeperTip],
    aliases: ['nhà thờ tộc Võ Văn', 'tộc Võ'],
    group: SightGroup.hoangSa,
    heritage: Heritage.provincial,
    listedIn: 2015,
    sources: [SightSource.book('487, 527–528')],
    english: SightEnglish(
      name: 'Võ Văn Family Shrine',
      sub: 'A family of sailors',
      area: 'An Vĩnh, main island',
      intro: 'This is the house of the Võ Văn family, one of the families that founded An Vĩnh village. Many of '
          'its men were captains and sailors of the Hoàng Sa team.',
      facts: [
        'The house still keeps many old papers and carved verses.',
        'The family graveyard has a place for the souls of the lost sailors.',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_haidang',
    name: 'Hải đăng Lý Sơn và Nhà Pha',
    sub: 'Tháp đèn cao 45 m',
    area: 'Thôn Đông An Hải, mũi phía đông Đảo Lớn',
    intro: 'Nhà Pha là khu nhà người Pháp xây năm 1890 ở phía đông Đảo Lớn, gồm nơi làm việc, trại giam và cột '
        'đèn biển. Ngọn hải đăng này dẫn đường cho tàu thuyền từ năm 1900.',
    facts: [
      'Đèn được xây trong ba năm và thắp thử vào tháng 7 năm 1900.',
      'Cột đèn cao 45 m.',
      'Nhà Pha có 7 gian, mỗi gian 36 m², tường gạch hai lớp dày 40 cm.',
    ],
    tips: ['Hải đăng đang hoạt động: hỏi người trực xem hôm đó có cho khách lên không.'],
    aliases: ['hải đăng', 'ngọn hải đăng', 'Nhà Pha', 'lighthouse'],
    group: SightGroup.life,
    heritage: Heritage.provincial,
    listedIn: 2014,
    sources: [
      SightSource.book('163–164, 340–341, 529–531'),
      SightSource('OpenStreetMap: Hải đăng Lý Sơn', 'https://www.openstreetmap.org/#map=18/15.38652/109.14189',
          'OpenStreetMap: Lý Sơn Lighthouse'),
    ],
    english: SightEnglish(
      name: 'Lý Sơn Lighthouse',
      sub: 'A tower 45 m tall',
      area: 'Đông An Hải village, east end of the main island',
      intro: 'The French built Nhà Pha in 1890 in the east of the main island. It had offices, a prison and a '
          'light tower. The lighthouse has guided ships since 1900.',
      facts: [
        'The light took three years to build and was first lit in July 1900.',
        'The tower is 45 m high.',
        'Nhà Pha has 7 rooms of 36 m² each. The double brick walls are 40 cm thick.',
      ],
      tips: ['The lighthouse is in use. Ask the keeper if visitors may go up that day.'],
    ),
  ),
  Sight(
    id: 'sight_xola',
    name: 'Giếng Xó La (giếng Vua)',
    sub: 'Giếng ngọt sát biển',
    area: 'Thôn Đông An Vĩnh, dưới chân núi Hòn Vung, cạnh cảng Bến Đình',
    intro: 'Giếng Xó La nằm ngay sát biển nhưng nước luôn ngọt và mát, mùa khô cũng không cạn. Đây từng là nguồn '
        'nước ngọt chính của người dân trên đảo.',
    facts: [
      'Giếng sâu khoảng 7 m, lòng giếng rộng 1,9 m.',
      'Miệng giếng chỉ cách mép nước lúc triều cao nhất khoảng 10 m.',
    ],
    tips: [
      'Giữ sạch miệng giếng: không rửa chân tay, không bỏ gì xuống nước.',
      'Trông chừng trẻ nhỏ khi đứng gần thành giếng.',
    ],
    thumb: 'assets/images/sights/xola_thumb.webp',
    photos: [
      SightPhoto(
        asset: 'assets/images/sights/xola_1.webp',
        author: 'BertholdD',
        license: 'CC BY-SA 3.0',
        licenseUrl: ccBySa3,
        sourceUrl: '${commons}Xo_La_well.jpg',
        caption: ('Múc nước ở giếng, năm 2011', 'Drawing water, 2011'),
      ),
    ],
    aliases: ['Xó La', 'giếng Vua', 'giếng nước ngọt', "king's well"],
    group: SightGroup.life,
    heritage: Heritage.provincial,
    listedIn: 2017,
    sources: [SightSource.book('533–534')],
    english: SightEnglish(
      name: "Xó La Well (King's Well)",
      sub: 'Fresh water by the sea',
      area: 'Đông An Vĩnh village, at the foot of Hòn Vung, next to Bến Đình port',
      intro: 'The Xó La well is right by the sea, yet its water is always sweet and cool, even in the dry '
          'season. It was once the main source of fresh water on the island.',
      facts: ['The well is about 7 m deep and 1.9 m wide.', 'At the highest tide, the sea is only about 10 m away.'],
      tips: ['Keep the well clean. Do not wash here or drop anything in.', 'Watch small children near the edge.'],
    ),
  ),
  Sight(
    id: 'sight_cangca',
    name: 'Cảng cá buổi sáng',
    sub: 'Thuyền về, hải sản tươi',
    area: 'Đảo Lớn, hỏi người dân bến nào đang có thuyền về',
    intro: 'Cảng cá Lý Sơn nằm ở thôn Tây An Vĩnh, là nơi tàu thuyền đánh cá ra vào. Đây là nơi dễ thấy nhất '
        'nhịp sống của người dân đảo.',
    facts: ['Phía đông đảo còn có vũng neo đậu tàu thuyền, hoàn thành năm 2023, đủ chỗ cho 500 tàu.'],
    tips: [
      'Hỏi giá theo kg và xem cân trước khi mua hải sản.',
      'Bến trơn và nhiều người làm việc: đi giày bám tốt, đứng gọn một bên khi chụp ảnh.',
    ],
    thumb: 'assets/images/sights/cangca_thumb.webp',
    photos: [
      SightPhoto(
        asset: 'assets/images/sights/cangca_1.webp',
        author: 'Từ Khôi, báo Đại Đoàn Kết',
        license: 'CC BY 3.0',
        licenseUrl: ccBy3,
        sourceUrl: '${commons}Tau_danh_ca_tai_Ly_Son.jpg',
        caption: ('Tàu cá trong cảng, năm 2011', 'Fishing boats in the harbor, 2011'),
      ),
      SightPhoto(
        asset: 'assets/images/sights/cangca_2.webp',
        author: 'Kim Yong Soo (Panoramio)',
        license: 'CC BY 3.0',
        licenseUrl: ccBy3,
        sourceUrl: '${commons}Ly_Son_Island_10_-_panoramio.jpg',
        caption: ('Cờ trên thuyền ở cảng Lý Sơn, năm 2011', 'Flags on boats at Lý Sơn harbor, 2011'),
      ),
    ],
    aliases: ['cảng cá', 'chợ cá', 'fishing harbor', 'fish market'],
    group: SightGroup.life,
    bestTime: 'Sáng sớm',
    sources: [SightSource.book('121–122, 292, 470')],
    english: SightEnglish(
      name: 'Morning Fishing Harbor',
      sub: 'Boats and fresh seafood',
      area: 'Main island. Ask local people which harbor the boats are using',
      intro: 'Lý Sơn fishing port is in Tây An Vĩnh village. The fishing boats of the island come and go here. '
          'It is the easiest place to feel the rhythm of island life.',
      facts: ['On the east side there is also a storm harbor for 500 boats, finished in 2023.'],
      tips: [
        'Ask the price per kg and check the scale before you buy seafood.',
        'The dock is slippery and busy. Wear shoes with good grip and keep to one side when you take photos.',
      ],
      bestTime: 'Early morning',
    ),
  ),
  Sight(
    id: 'sight_suoichinh',
    name: 'Di chỉ Suối Chình và Xóm Ốc',
    sub: 'Dấu tích người Sa Huỳnh',
    area: 'Xóm Ốc: thôn Đông An Vĩnh. Suối Chình: thôn Đông An Hải',
    intro: 'Ở Suối Chình và Xóm Ốc, các nhà khảo cổ tìm thấy mộ, đồ gốm và vỏ ốc của người Sa Huỳnh. Nhờ đó ta '
        'biết Lý Sơn có người sống bằng nghề biển từ hơn 2.000 năm trước.',
    facts: [
      'Xóm Ốc: đào lần đầu năm 1996, lớp sớm nhất khoảng 2.500 năm tuổi.',
      'Suối Chình: tìm ra năm 1999, thuộc khoảng thế kỷ 1 và 2.',
    ],
    tips: [
      'Tại chỗ gần như không còn gì để xem. Hiện vật được giữ ở Bảo tàng Tổng hợp tỉnh Quảng Ngãi.',
      'Không đào bới, không nhặt mảnh gốm mang về.',
    ],
    aliases: ['Suối Chình', 'Xóm Ốc', 'Sa Huỳnh', 'khảo cổ'],
    group: SightGroup.life,
    heritage: Heritage.provincial,
    listedIn: 2019,
    sources: [SightSource.book('82–84, 531–533')],
    english: SightEnglish(
      name: 'Suối Chình and Xóm Ốc Sites',
      sub: 'Traces of the Sa Huỳnh people',
      area: 'Xóm Ốc: Đông An Vĩnh village. Suối Chình: Đông An Hải village',
      intro: 'At Suối Chình and Xóm Ốc, archaeologists found graves, pottery and shells of the Sa Huỳnh people. '
          'They show that people lived from the sea on Lý Sơn more than 2,000 years ago.',
      facts: [
        'Xóm Ốc was first dug in 1996. The oldest layer is about 2,500 years old.',
        'Suối Chình was found in 1999 and dates from about the 1st and 2nd centuries.',
      ],
      tips: [
        'There is almost nothing to see on site. The finds are kept in the Quảng Ngãi museum on the mainland.',
        'Do not dig or take pieces of pottery home.',
      ],
    ),
  ),
  Sight(
    id: 'sight_khaocogt',
    name: 'Di chỉ đồ đá Giếng Tiền',
    sub: 'Dấu người 30 vạn năm trước',
    area: 'Thềm cổ ở miệng núi lửa Giếng Tiền',
    intro: 'Ngay ở miệng núi lửa Giếng Tiền, các nhà khảo cổ tìm thấy công cụ bằng đá của người thời đồ đá cũ, '
        'khoảng 30 vạn năm trước. Đây là dấu vết con người sớm nhất được biết đến trên đảo.',
    facts: ['Hiện vật gồm rìu tay, bàn mài, mũi nhọn, hòn ném và vòng trang sức.'],
    tips: [
      'Tại chỗ không có bảng giới thiệu hay hiện vật để xem. Hãy ngắm núi từ Cổng Tò Vò.',
      'Không đào bới, không nhặt đá mang về.',
    ],
    aliases: ['khảo cổ Giếng Tiền', 'đồ đá cũ', 'rìu tay'],
    group: SightGroup.life,
    notice: 'Lối lên miệng núi Giếng Tiền đang tạm đóng vì nguy cơ đá lở (Báo Văn hóa, tháng 6/2026). Đừng tự '
        'tìm lối khác để lên.',
    sources: [SightSource.book('82, 531'), closureNews],
    english: SightEnglish(
      name: 'Giếng Tiền Stone Age Site',
      sub: 'People 300,000 years ago',
      area: 'An old terrace on the crater of Giếng Tiền',
      intro: 'Right at the crater of Giếng Tiền, archaeologists found stone tools of people from the Old Stone '
          'Age, about 300,000 years ago. They are the oldest known trace of humans on the island.',
      facts: ['The finds include hand axes, grindstones, points, throwing stones and rings.'],
      tips: [
        'There are no signs or finds on site. Enjoy the mountain from Tò Vò Gate.',
        'Do not dig or take stones home.',
      ],
      notice: 'The path to the Giếng Tiền crater is closed because rocks may fall (Văn Hóa newspaper, June '
          '2026). Do not look for another way up.',
    ),
  ),
];

