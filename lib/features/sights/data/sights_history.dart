import 'sight.dart';

/// Dấu tích đội Hoàng Sa, và những nơi gắn với đời sống trên đảo.
const historySights = <Sight>[
  Sight(
    id: 'sight_nhatrungbay',
    name: 'Nhà trưng bày Hải đội Hoàng Sa',
    sub: 'Hơn 100 hiện vật, bản đồ cổ',
    area: 'Trung tâm hành chính Đảo Lớn',
    intro: 'Đây là nơi kể lại câu chuyện của những người lính Lý Sơn vượt biển ra Hoàng Sa, Trường Sa từ thế kỷ '
        '17. Nên ghé đây trước, rồi mới tới Âm Linh Tự và đình làng An Vĩnh để hiểu câu chuyện trọn vẹn hơn.',
    facts: [
      'Trưng bày hơn 100 hiện vật và tài liệu: bản đồ cổ, ghe câu, chiếu, nẹp tre và thẻ bài của lính.',
      'Trước nhà là tượng đài 3 người lính bằng đá, cao 4,5 m, nặng gần 40 tấn, tay chỉ về hướng đông.',
      'Chữ đắp nổi trước tượng là "Vạn lý Hoàng Sa".',
      'Khởi công năm 2010, trong khuôn viên rộng khoảng 400 m².',
    ],
    tips: [
      'Giờ mở cửa và tiền vé được ghi khác nhau trên mạng: hãy hỏi trước khi đến.',
      'Dành khoảng 1 giờ để xem và đọc kỹ.',
    ],
    aliases: ['nhà trưng bày', 'bảo tàng', 'bảo tàng Hoàng Sa', 'museum'],
    group: SightGroup.hoangSa,
    sources: [
      handbook,
      SightSource('Báo Văn hóa: Nơi nuôi dưỡng tình yêu biển đảo',
          'https://baovanhoa.vn/multimedia/noi-nuoi-duong-tinh-yeu-bien-dao-125791.html',
          'Văn Hóa newspaper: the museum of the Hoàng Sa fleet (in Vietnamese)'),
      SightSource('OpenStreetMap: Nhà trưng bày Hải đội Hoàng Sa',
          'https://www.openstreetmap.org/#map=18/15.37090/109.11767', 'OpenStreetMap: Hoàng Sa Fleet Museum'),
    ],
    english: SightEnglish(
      name: 'Hoàng Sa Fleet Museum',
      sub: 'Over 100 objects, old maps',
      area: 'Government center of the main island',
      intro: 'This museum tells the story of the men of Lý Sơn who sailed to the Hoàng Sa and Trường Sa islands '
          'from the 17th century. Come here first, then see Âm Linh Tự and the An Vĩnh communal house.',
      facts: [
        'It shows more than 100 objects and documents: old maps, a sailing boat, and the mats, bamboo '
            'strips and name tags the sailors carried.',
        'In front stands a stone monument of 3 sailors. It is 4.5 m tall, weighs almost 40 tonnes and '
            'points to the east.',
        'The raised words in front of the monument mean "Ten thousand miles of Hoàng Sa".',
        'Work began in 2010, on a site of about 400 m².',
      ],
      tips: [
        'Opening hours and ticket prices differ from one website to another. Please ask before you go.',
        'Allow about 1 hour to look around and read.',
      ],
    ),
  ),
  Sight(
    id: 'sight_amlinhtu',
    name: 'Âm Linh Tự và mộ lính Hoàng Sa',
    sub: 'Nơi thờ lính Hoàng Sa',
    area: 'Thôn Tây An Vĩnh, gần cảng Lý Sơn',
    intro: 'Âm Linh Tự là nơi thờ những linh hồn không người thân và những người lính Hoàng Sa không trở về. Đây '
        'là một trong những nơi linh thiêng nhất với người dân Lý Sơn.',
    facts: [
      'Được dựng vào khoảng giữa thế kỷ 17, sửa lại nhiều lần, trong đó có năm 1996.',
      'Trong sân có tháp "Chiến sĩ trận vong" tưởng nhớ những người lính đã hy sinh.',
      'Mộ gió là mộ không có hài cốt. Người thân nhờ thầy nặn hình người bằng đất sét rồi chôn thay '
          'người mất tích trên biển.',
      'Lễ khao lề thế lính Hoàng Sa của các tộc họ diễn ra vào tháng 2 và tháng 3 âm lịch.',
    ],
    tips: [
      templeTip,
      'Không đứng hay ngồi lên mộ gió khi chụp ảnh.',
    ],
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
    bestTime: 'Tháng 3 âm lịch, mùa lễ khao lề',
    sources: [handbook, vneGuide, ceremonyNews],
    english: SightEnglish(
      name: 'Âm Linh Tự Shrine',
      sub: 'For the Hoàng Sa sailors',
      area: 'Tây An Vĩnh village, near Lý Sơn harbor',
      intro: 'Âm Linh Tự is a shrine for souls without family and for the Hoàng Sa sailors who never came home. '
          'It is one of the most sacred places for the people of Lý Sơn.',
      facts: [
        'It was built around the middle of the 17th century and repaired many times, including in 1996.',
        'A tower in the courtyard honors the sailors who lost their lives.',
        'A wind tomb has no body in it. The family asks a priest to shape a figure from clay and buries '
            'it in place of the person lost at sea.',
        'Families hold the ceremony for the Hoàng Sa sailors in the 2nd and 3rd lunar months.',
      ],
      tips: [
        templeTipEn,
        'Do not stand or sit on the wind tombs to take photos.',
      ],
      bestTime: '3rd lunar month, the ceremony season',
    ),
  ),
  Sight(
    id: 'sight_dinhanvinh',
    name: 'Đình làng An Vĩnh',
    sub: 'Nơi mở lễ khao lề',
    area: 'Thôn Đông An Vĩnh, Đảo Lớn',
    intro: 'Đình là ngôi nhà chung để thờ cúng và hội họp của làng. Đình An Vĩnh là nơi diễn ra lễ khao lề thế '
        'lính Hoàng Sa, lễ hội lớn nhất trên đảo, tưởng nhớ những người lính ra Hoàng Sa rồi không trở về.',
    facts: [
      'Có từ giữa thế kỷ 18. Đình từng bị đốt năm 1842, bị bom năm 1953 và sập năm 1957.',
      'Ngôi đình ngày nay được dựng lại năm 2009.',
      'Lễ khao lề thế lính Hoàng Sa: ngày 16 tháng 3 âm lịch. Người dân thả thuyền lễ ra biển trong tiếng ốc u.',
      'Đầu năm có hội đua thuyền tứ linh: Long, Lân, Quy, Phụng.',
    ],
    tips: [
      templeTip,
      'Ngày lễ rất đông: nên giữ chỗ tàu và phòng sớm.',
    ],
    aliases: ['đình An Vĩnh'],
    group: SightGroup.hoangSa,
    heritage: Heritage.national,
    listedIn: 2013,
    bestTime: 'Ngày 16 tháng 3 âm lịch, lễ khao lề',
    sources: [handbook, ceremonyNews],
    english: SightEnglish(
      name: 'An Vĩnh Communal House',
      sub: 'Home of the big ceremony',
      area: 'Đông An Vĩnh village, main island',
      intro: 'A communal house is where a village worships and meets. An Vĩnh hosts the Khao lề thế lính '
          'ceremony, the largest festival on the island. It remembers the sailors who went to Hoàng Sa and '
          'never came back.',
      facts: [
        'It dates from the middle of the 18th century. It was burned in 1842, bombed in 1953 and fell '
            'down in 1957.',
        'The building you see today was rebuilt in 2009.',
        'The ceremony is on the 16th day of the 3rd lunar month. People send small boats out to sea to the '
            'sound of conch shells.',
        'Early in the year there is a boat race with four sacred animals: dragon, unicorn, turtle and phoenix.',
      ],
      tips: [
        templeTipEn,
        'The ceremony days are very busy. Book your ferry and room early.',
      ],
      bestTime: '16th day of the 3rd lunar month, for the ceremony',
    ),
  ),
  Sight(
    id: 'sight_phamquanganh',
    name: 'Mộ và nhà thờ Phạm Quang Ảnh',
    sub: 'Cai đội Hoàng Sa',
    area: 'Thôn Đông An Vĩnh, Đảo Lớn',
    intro: 'Ông Phạm Quang Ảnh là cai đội Hoàng Sa thời vua Gia Long. Ông hy sinh khi đang làm nhiệm vụ trên biển '
        'và được dân làng An Vĩnh thờ như thần của làng.',
    facts: [
      'Sách Đại Nam thực lục chép: năm 1815, vua sai ông ra đảo Hoàng Sa xem xét, đo đạc đường biển.',
      'Đi cùng ông có 70 lính và 5 thuyền.',
      'Một hòn đảo ở quần đảo Hoàng Sa mang tên ông: đảo Quang Ảnh.',
    ],
    tips: [templeTip, askKeeperTip],
    aliases: ['Phạm Quang Ảnh'],
    group: SightGroup.hoangSa,
    heritage: Heritage.provincial,
    listedIn: 2006,
    sources: [handbook],
    english: SightEnglish(
      name: 'Tomb and Shrine of Phạm Quang Ảnh',
      sub: 'A Hoàng Sa captain',
      area: 'Đông An Vĩnh village, main island',
      intro: 'Phạm Quang Ảnh was a captain of the Hoàng Sa fleet under King Gia Long. He died at sea on duty, and '
          'the people of An Vĩnh worship him as a guardian of the village.',
      facts: [
        'The royal records of the Nguyễn dynasty say that in 1815 the king sent him to Hoàng Sa to survey the sea route.',
        'He sailed with 70 men and 5 boats.',
        'An island in the Hoàng Sa group is named after him: Quang Ảnh island.',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_vovankhiet',
    name: 'Mộ và đền thờ Võ Văn Khiết',
    sub: 'Cai đội thời Tây Sơn',
    area: 'Thôn Tây An Vĩnh, Đảo Lớn',
    intro: 'Ông Võ Văn Khiết là cai đội Hoàng Sa từ thời Tây Sơn. Ông lo tuyển lính và đưa hai đội Hoàng Sa, Quế '
        'Hương vượt biển ra các đảo xa.',
    facts: [
      'Nhà thờ họ Võ Văn còn giữ tờ chỉ thị viết năm 1785, giao ông dẫn hai đội ra biển.',
      'Ông làm cai đội đến năm 1803 rồi về lo việc làng An Vĩnh.',
    ],
    tips: [templeTip, askKeeperTip],
    aliases: ['Võ Văn Khiết', 'Lân Vĩnh Thành'],
    group: SightGroup.hoangSa,
    heritage: Heritage.provincial,
    listedIn: 2006,
    sources: [handbook],
    english: SightEnglish(
      name: 'Tomb and Shrine of Võ Văn Khiết',
      sub: 'An early captain',
      area: 'Tây An Vĩnh village, main island',
      intro: 'Võ Văn Khiết was a captain of the Hoàng Sa fleet from the Tây Sơn period. He chose the sailors and '
          'led two fleets, Hoàng Sa and Quế Hương, out to the far islands.',
      facts: [
        'His family still keeps an order written in 1785 that sent him to sea with the two fleets.',
        'He served as captain until 1803, then came home to help run An Vĩnh village.',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_tocvo',
    name: 'Nhà thờ họ Võ Văn',
    sub: 'Dòng họ có nhiều lính Hoàng Sa',
    area: 'Làng An Vĩnh, Đảo Lớn',
    intro: 'Nhà thờ của một trong những dòng họ mở đất lập làng An Vĩnh. Nhiều người trong họ từng là cai đội và '
        'lính Hoàng Sa, từ thời Tây Sơn đến thời Nguyễn.',
    facts: [
      'Dòng họ đã qua hơn 16 đời ở Lý Sơn.',
      'Con cháu làm lễ thế lính Hoàng Sa vào ngày 16 tháng 2 âm lịch hằng năm.',
    ],
    tips: [templeTip, askKeeperTip],
    aliases: ['nhà thờ tộc Võ Văn', 'tộc Võ'],
    group: SightGroup.hoangSa,
    heritage: Heritage.provincial,
    listedIn: 2015,
    sources: [handbook],
    english: SightEnglish(
      name: 'Võ Văn Family Shrine',
      sub: 'A family of sailors',
      area: 'An Vĩnh, main island',
      intro: 'The shrine of one of the families who founded An Vĩnh village. Many of its men were captains and '
          'sailors of the Hoàng Sa fleet, from the Tây Sơn period to the Nguyễn dynasty.',
      facts: [
        'The family has lived on Lý Sơn for more than 16 generations.',
        'They hold their ceremony for the sailors on the 16th day of the 2nd lunar month each year.',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_haidang',
    name: 'Hải đăng Lý Sơn và Nhà Pha',
    sub: 'Tháp đèn cao 45 m',
    area: 'Thôn Đông An Hải, mũi phía đông Đảo Lớn',
    intro: 'Hải đăng đứng ở phía đông Đảo Lớn, bên dãy nhà do người Pháp xây cuối thế kỷ 19. Từ trên cao có thể nhìn '
        'thấy cả đảo, ruộng hành tỏi và tàu thuyền ra vào.',
    facts: [
      'Tháp cao 45 m, bên trong có 362 bậc xoắn ốc. Tháp được dựng lại năm 2000.',
      'Nhà Pha xây năm 1890, là công trình kiểu Pháp duy nhất còn lại trên đảo. Tường dày tới 60 cm.',
      'Nơi này từng bị dùng để giam người hoạt động cách mạng.',
    ],
    tips: [
      'Hải đăng đang hoạt động: hỏi người trực xem hôm đó có cho khách lên không.',
      'Cầu thang dài và hẹp: người sợ độ cao, tim mạch kém nên ngắm từ dưới.',
    ],
    aliases: ['hải đăng', 'ngọn hải đăng', 'Nhà Pha', 'lighthouse'],
    group: SightGroup.life,
    heritage: Heritage.provincial,
    listedIn: 2014,
    bestTime: 'Bình minh hoặc hoàng hôn',
    sources: [
      handbook,
      vne48,
      SightSource('OpenStreetMap: Hải đăng Lý Sơn', 'https://www.openstreetmap.org/#map=18/15.38652/109.14189',
          'OpenStreetMap: Lý Sơn Lighthouse'),
    ],
    english: SightEnglish(
      name: 'Lý Sơn Lighthouse',
      sub: 'A tower 45 m tall',
      area: 'Đông An Hải village, east end of the main island',
      intro: 'The lighthouse stands on the east side of the main island, next to buildings from the French period '
          'at the end of the 19th century. From the top you can see the whole island, the garlic fields and '
          'the boats.',
      facts: [
        'The tower is 45 m tall, with 362 spiral steps inside. It was rebuilt in 2000.',
        'The house next to it (Nhà Pha) dates from 1890 and is the only French building left on the '
            'island. Its walls are up to 60 cm thick.',
        'It was once used as a prison for revolutionaries.',
      ],
      tips: [
        'This is a working lighthouse. Ask the staff whether visitors may go up that day.',
        'The stairs are long and narrow. If you fear heights or have a weak heart, enjoy the view from below.',
      ],
      bestTime: 'Sunrise or sunset',
    ),
  ),
  Sight(
    id: 'sight_xola',
    name: 'Giếng Xó La (giếng Vua)',
    sub: 'Giếng ngọt sát biển',
    area: 'Thôn Đông An Vĩnh, cạnh cảng Bến Đình',
    intro: 'Giếng chỉ cách mép biển vài mét nhưng quanh năm có nước ngọt, kể cả khi biển động. Người dân từng xếp '
        'hàng từ tờ mờ sáng để múc nước, và quen gọi đây là giếng Vua.',
    facts: [
      'Miệng giếng rộng 1,8 m, sâu chừng 20 m, cách bờ biển 5–7 m.',
      'Phần dưới xếp bằng đá núi lửa có khe hở đều để mạch nước chảy ra.',
      'Nhiều nhà nghiên cứu cho rằng người Chăm đào giếng này từ trước thế kỷ 15, rồi bán nước cho '
          'thuyền buôn đi qua.',
      'Dân gian kể rằng vua Gia Long ghé đảo giữa mùa hạn, sai lính đào giếng và gặp ngay mạch nước. '
          'Vì vậy giếng có tên giếng Vua.',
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
    sources: [
      handbook,
      SightSource('VnExpress: Giếng Vua giữa trùng khơi', 'https://vnexpress.net/gieng-vua-giua-trung-khoi-2659952.html',
          'VnExpress: The King’s well in the middle of the sea (in Vietnamese)'),
    ],
    english: SightEnglish(
      name: "Xó La Well (King's Well)",
      sub: 'Fresh water by the sea',
      area: 'Đông An Vĩnh village, next to Bến Đình port',
      intro: 'This well is only a few meters from the sea, but its water is fresh all year, even when the sea is '
          "rough. People used to line up before dawn to draw water here, and they call it the King's Well.",
      facts: [
        'It is 1.8 m wide and about 20 m deep, and lies 5–7 m from the shore.',
        'The lower part is built of volcanic rock with even gaps that let the spring water in.',
        'Many researchers think the Cham people dug it before the 15th century and sold water to passing ships.',
        'A legend says King Gia Long visited the island during a drought, told his men to dig here, and '
            'water came up at once.',
      ],
      tips: [
        'Keep the well clean. Do not wash your hands or feet here, and drop nothing in the water.',
        'Watch small children near the edge.',
      ],
    ),
  ),
  Sight(
    id: 'sight_cangca',
    name: 'Cảng cá buổi sáng',
    sub: 'Thuyền về, hải sản tươi',
    area: 'Đảo Lớn, hỏi người dân bến nào đang có thuyền về',
    intro: 'Sáng sớm, thuyền đánh cá về bến và cá được chuyển lên bờ ngay tại chỗ. Đây là lúc dễ thấy nhất nhịp sống '
        'của người dân đảo, với những con thuyền sơn xanh, cờ đỏ và thuyền thúng.',
    facts: [
      'Khách có thể mua hải sản tươi ngay tại bến.',
      'Gần cảng có nhiều quầy bán tỏi và hải sản khô.',
    ],
    tips: [
      'Hỏi giá theo kg và xem cân trước khi mua.',
      'Mang hải sản tươi lên máy bay cần thùng xốp kín, không chứa đá và nước. Hãy hỏi lại hãng bay.',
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
    sources: [vne48],
    english: SightEnglish(
      name: 'Morning Fishing Harbor',
      sub: 'Boats and fresh seafood',
      area: 'Main island. Ask local people which harbor the boats are using',
      intro: 'Early in the morning the fishing boats come home and unload their catch right on the shore. This is the '
          'best time to see daily life on the island, with its blue boats, red flags and round basket boats.',
      facts: [
        'You can buy fresh seafood right at the harbor.',
        'Many stalls near the port sell garlic and dried seafood.',
      ],
      tips: [
        'Ask the price per kilo and check the scale before you buy.',
        'To take fresh seafood on a plane you need a sealed foam box with no ice or water. Please check '
            'with your airline.',
        'The dock is slippery and people are working. Wear shoes with a good grip and stand to one side for photos.',
      ],
      bestTime: 'Early morning',
    ),
  ),
  Sight(
    id: 'sight_suoichinh',
    name: 'Di chỉ Suối Chình và Xóm Ốc',
    sub: 'Dấu tích người Sa Huỳnh',
    area: 'Làng An Hải và An Vĩnh, Đảo Lớn',
    intro: 'Ở hai nơi này, các nhà khảo cổ tìm thấy mộ, đồ gốm và vỏ ốc của người Sa Huỳnh, những cư dân đầu tiên '
        'được biết đến trên đảo. Nhờ đó ta biết Lý Sơn đã có người ở từ hơn 2.000 năm trước.',
    facts: [
      'Xóm Ốc được khai quật năm 1997, Suối Chình năm 2000 và 2005.',
      'Năm 2018, người ta tìm thấy thêm 6 mộ cổ ở Suối Chình.',
      'Suối Chình nằm phía tây Dinh Bà Thủy Long, sát biển.',
    ],
    tips: [
      'Tại chỗ gần như không còn gì để xem. Hiện vật được giữ ở Bảo tàng Tổng hợp Quảng Ngãi.',
      'Không đào bới, không nhặt mảnh gốm mang về.',
    ],
    aliases: ['Suối Chình', 'Xóm Ốc', 'Sa Huỳnh', 'khảo cổ'],
    group: SightGroup.life,
    sources: [
      handbook,
      SightSource('Báo Gia Lai: Mộ cổ cư dân Sa Huỳnh ở đảo Lý Sơn',
          'https://baogialai.com.vn/phat-hien-nhieu-mo-co-cu-dan-sa-huynh-2000-nam-o-dao-ly-son-post18045.html',
          'Gia Lai newspaper: ancient Sa Huỳnh graves on Lý Sơn (in Vietnamese)'),
      SightSource('Bảo tàng Lịch sử quốc gia: Di tích Suối Chình',
          'https://baotanglichsu.vn/vi/Articles/2005/69524/di-tich-khao-co-hoc-suoi-chinh-huyen-djao-ly-son.html',
          'National Museum of History: the Suối Chình site (in Vietnamese)'),
      SightSource('Hội An Heritage: Văn hóa Sa Huỳnh, một thế kỷ khám phá',
          'https://hoianheritage.net/vi/trao-doi-chuyen-nganh/chuyen-de-nghien-cuu-trao-doi/van-hoa-sa-huynh-tron-mot-the-ky-kham-pha-724.html',
          'Hội An Heritage: a century of research on Sa Huỳnh (in Vietnamese)'),
    ],
    english: SightEnglish(
      name: 'Suối Chình and Xóm Ốc Sites',
      sub: 'Traces of the Sa Huỳnh people',
      area: 'An Hải and An Vĩnh, main island',
      intro: 'At these two sites archaeologists found graves, pottery and shells left by the Sa Huỳnh people, the '
          'earliest known people on the island. They show that people lived on Lý Sơn more than 2,000 years ago.',
      facts: [
        'Xóm Ốc was excavated in 1997, and Suối Chình in 2000 and 2005.',
        'In 2018, another 6 ancient graves were found at Suối Chình.',
        'Suối Chình lies by the sea, west of the shrine of Bà Thủy Long.',
      ],
      tips: [
        'There is almost nothing left to see on site. The finds are kept at the Quảng Ngãi provincial museum.',
        'Do not dig, and do not take pieces of pottery home.',
      ],
    ),
  ),
];

const ceremonyNews = SightSource('Báo Văn hóa: Lễ khao lề thế lính Hoàng Sa 2026',
    'https://baovanhoa.vn/van-hoa/trang-nghiem-le-khao-le-the-linh-hoang-sa-tri-an-hung-binh-giu-bien-dao-224314.html',
    'Văn Hóa newspaper: the ceremony for the Hoàng Sa sailors, 2026 (in Vietnamese)');
