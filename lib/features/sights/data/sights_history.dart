import 'sight.dart';
import 'sights_nature.dart' show closureNews;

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
      SightSource.book('212–224, 237–238'),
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
      'Có từ khoảng giữa thế kỷ 17. Lúc đầu là chỗ thờ ngoài trời, xây bằng đá san hô với vôi trộn mật và nước '
          'lá cây.',
      'Được tu bổ dưới thời vua Gia Long, rồi vào các năm 1883, 1956 và 2020.',
      'Trước sân có đài "Chiến sĩ trận vong", tưởng nhớ những người lính đã hy sinh, trong đó có lính Hoàng Sa.',
      'Khu mộ lính Hoàng Sa cách đây gần 2 km, ở thôn Đông An Vĩnh.',
      'Mộ gió là mộ không có hài cốt. Người thân nhờ thầy nặn hình người bằng đất sét rồi chôn thay người mất '
          'tích trên biển.',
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
    bestTime: 'Tiết Thanh minh, hoặc tháng 3 âm lịch, mùa lễ khao lề',
    sources: [SightSource.book('507–510'), handbook, vneGuide, ceremonyNews],
    english: SightEnglish(
      name: 'Âm Linh Tự Shrine',
      sub: 'For the Hoàng Sa sailors',
      area: 'Tây An Vĩnh village, near Lý Sơn harbor',
      intro: 'Âm Linh Tự is a shrine for souls without family and for the Hoàng Sa sailors who never came home. '
          'It is one of the most sacred places for the people of Lý Sơn.',
      facts: [
        'It dates from around the middle of the 17th century. At first it was an open-air altar built of coral '
            'stone, with lime mixed with molasses and leaf juice.',
        'It was repaired under Emperor Gia Long, then in 1883, 1956 and 2020.',
        'A monument in the courtyard honors soldiers who lost their lives, among them the Hoàng Sa sailors.',
        'The burial ground of the Hoàng Sa sailors is almost 2 km away, in Đông An Vĩnh village.',
        'A wind tomb has no body in it. The family asks a priest to shape a figure from clay and buries it in '
            'place of the person lost at sea.',
      ],
      tips: [
        templeTipEn,
        'Do not stand or sit on the wind tombs to take photos.',
      ],
      bestTime: 'Tomb-sweeping days (Thanh minh), or the 3rd lunar month, the ceremony season',
    ),
  ),
  Sight(
    id: 'sight_dinhanvinh',
    name: 'Đình làng An Vĩnh',
    sub: 'Nơi mở lễ khao lề',
    area: 'Xóm Bến Đình, thôn Đông An Vĩnh, Đảo Lớn',
    intro: 'Đình là ngôi nhà chung để thờ cúng và hội họp của làng. Đình An Vĩnh là nơi diễn ra lễ khao lề thế '
        'lính Hoàng Sa, lễ hội lớn nhất trên đảo, tưởng nhớ những người lính ra Hoàng Sa rồi không trở về.',
    facts: [
      'Có từ đầu thế kỷ 18, được mở rộng trong thế kỷ 19.',
      'Năm 1951, máy bay Pháp bắn sập mái đình. Đình được dựng lại năm 2009 và mở cửa đón dân làng từ năm 2010.',
      'Khuôn viên rộng khoảng 2.000 m², mặt đình quay về hướng nam.',
      'Lễ khao lề thế lính Hoàng Sa: ngày 15 và 16 tháng 3 âm lịch, ngày 16 là lễ chính.',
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
    sources: [SightSource.book('486–488, 505–507'), handbook, ceremonyNews],
    english: SightEnglish(
      name: 'An Vĩnh Communal House',
      sub: 'Home of the big ceremony',
      area: 'Bến Đình hamlet, Đông An Vĩnh village, main island',
      intro: 'A communal house is where a village worships and meets. An Vĩnh hosts the Khao lề thế lính '
          'ceremony, the largest festival on the island. It remembers the sailors who went to Hoàng Sa and '
          'never came back.',
      facts: [
        'It dates from the early 18th century and was made larger in the 19th.',
        'In 1951 French planes shot down its roof. It was rebuilt in 2009 and has been open to the village again '
            'since 2010.',
        'The grounds cover about 2,000 m², and the house faces south.',
        'The ceremony is on the 15th and 16th days of the 3rd lunar month. The main day is the 16th.',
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
    intro: 'Ông Phạm Quang Ảnh, người làng An Vĩnh, là cai đội Hoàng Sa thời vua Gia Long. Ông hy sinh khi đang '
        'làm nhiệm vụ trên biển và được dân làng thờ như thần của làng.',
    facts: [
      'Sách Đại Nam thực lục chép: năm 1815, vua Gia Long sai ông cùng đội Hoàng Sa ra đảo thăm dò đường biển. '
          'Năm 1816, đội lại ra đi.',
      'Nơi thờ ông là nhà thờ họ Phạm Quang, trong nhà có bàn thờ riêng cho ông. Nhà được xây lại năm 2018, giữ '
          'dáng cổ.',
      'Cạnh vườn nhà thờ là khu mộ gọi hồn của ông và những người lính cùng đội.',
      'Một hòn đảo ở quần đảo Hoàng Sa mang tên ông: đảo Quang Ảnh.',
    ],
    tips: [templeTip, askKeeperTip],
    aliases: ['Phạm Quang Ảnh'],
    group: SightGroup.hoangSa,
    heritage: Heritage.provincial,
    listedIn: 2006,
    sources: [SightSource.book('236–237, 529'), handbook],
    english: SightEnglish(
      name: 'Tomb and Shrine of Phạm Quang Ảnh',
      sub: 'A Hoàng Sa captain',
      area: 'Đông An Vĩnh village, main island',
      intro: 'Phạm Quang Ảnh of An Vĩnh was a captain of the Hoàng Sa fleet under Emperor Gia Long. He died at '
          'sea on duty, and the village worships him as one of its guardians.',
      facts: [
        'The royal records of the Nguyễn dynasty say that in 1815 the king sent him and the Hoàng Sa team to '
            'survey the sea route. In 1816 the team went out again.',
        'He is honored in the Phạm Quang family house, which has a separate altar for him. It was rebuilt in '
            '2018 in the old style.',
        'Next to the garden are the wind tombs of the captain and the sailors of his team.',
        'An island in the Hoàng Sa group is named after him: Quang Ảnh island.',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_vovankhiet',
    name: 'Mộ và đền thờ Võ Văn Khiết',
    sub: 'Cai đội thời Tây Sơn',
    area: 'Xóm Đất Thịt, thôn Tây An Vĩnh, Đảo Lớn',
    intro: 'Ông Võ Văn Khiết là cai đội Hoàng Sa thời Tây Sơn, mang tước Hội Nghĩa hầu. Ông chỉ huy hai đội '
        'Hoàng Sa và Quế Hương vượt biển ra các đảo xa. Đền thờ ông cũng là Lân Vĩnh Thành, nơi thờ thần giữ '
        'làng.',
    facts: [
      'Năm 1786, ông nhận lệnh đưa 4 thuyền câu ra Hoàng Sa.',
      'Đền còn có tên dinh Ông Thắm: ông Võ Văn Thắm, cha ông Khiết, cùng con dựng đền thờ thần đất rồi giao cho '
          'làng.',
      'Năm 1804, ông cùng nhiều người đứng đơn xin tách phường An Vĩnh trên đảo khỏi xã An Vĩnh trong đất liền.',
    ],
    tips: [templeTip, askKeeperTip],
    aliases: ['Võ Văn Khiết', 'Lân Vĩnh Thành', 'dinh Ông Thắm'],
    group: SightGroup.hoangSa,
    heritage: Heritage.provincial,
    listedIn: 2006,
    sources: [SightSource.book('235–236, 528–529'), handbook],
    english: SightEnglish(
      name: 'Tomb and Shrine of Võ Văn Khiết',
      sub: 'An early captain',
      area: 'Đất Thịt hamlet, Tây An Vĩnh village, main island',
      intro: 'Võ Văn Khiết was a captain of the Hoàng Sa fleet in the Tây Sơn period and held a noble title. He '
          'led two teams, Hoàng Sa and Quế Hương, out to the far islands. His shrine is also Lân Vĩnh Thành, '
          'home of the guardian god of the village.',
      facts: [
        'In 1786 he was ordered to take 4 fishing boats to Hoàng Sa.',
        'The shrine is also called Dinh Ông Thắm. His father, Võ Văn Thắm, built it with him for the god of the '
            'land and then gave it to the village.',
        'In 1804 he and others asked for An Vĩnh on the island to be separated from An Vĩnh on the mainland.',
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
    sources: [SightSource.book('527–528'), handbook],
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
    intro: 'Hải đăng đứng ở phía đông Đảo Lớn, cạnh Nhà Pha, khu nhà người Pháp xây cuối thế kỷ 19. Từ trên cao '
        'có thể nhìn thấy cả đảo, ruộng hành tỏi và tàu thuyền ra vào.',
    facts: [
      'Tháp cao 45 m, bên trong có 362 bậc xoắn ốc. Tháp được dựng lại năm 2000.',
      'Cây đèn đầu tiên xây trong ba năm, từ 1898 đến 1900. Tháng 7/1900 đèn được thắp sáng lần đầu.',
      'Nhà Pha xây năm 1890, có 7 gian, mỗi gian 36 m². Tường xây hai lớp gạch, dày 40 cm.',
      'Nơi này từng là nhà giam. Trại giam có 4 phòng, mỗi phòng 8 m², cửa sổ nhỏ có song sắt.',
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
      SightSource.book('529–531'),
      handbook,
      vne48,
      SightSource('OpenStreetMap: Hải đăng Lý Sơn', 'https://www.openstreetmap.org/#map=18/15.38652/109.14189',
          'OpenStreetMap: Lý Sơn Lighthouse'),
    ],
    english: SightEnglish(
      name: 'Lý Sơn Lighthouse',
      sub: 'A tower 45 m tall',
      area: 'Đông An Hải village, east end of the main island',
      intro: 'The lighthouse stands on the east side of the main island, next to Nhà Pha, buildings from the '
          'French period at the end of the 19th century. From the top you can see the whole island, the garlic '
          'fields and the boats.',
      facts: [
        'The tower is 45 m tall, with 362 spiral steps inside. It was rebuilt in 2000.',
        'The first light took three years to build, from 1898 to 1900. It was first lit in July 1900.',
        'Nhà Pha dates from 1890 and has 7 rooms of 36 m² each. Its walls are two layers of brick, 40 cm thick.',
        'It was once a prison. The jail has 4 rooms of 8 m² each, with small barred windows.',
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
    area: 'Thôn Đông An Vĩnh, dưới chân núi Hòn Vung, cạnh cảng Bến Đình',
    intro: 'Giếng nằm ngay sát biển nhưng quanh năm có nước ngọt và mát, mùa khô cũng không cạn, không nhiễm '
        'mặn. Ngày trước đây là nguồn nước ngọt chính của người dân trên đảo.',
    facts: [
      'Giếng sâu khoảng 7 m, lòng giếng rộng 1,9 m, mực nước thường ở khoảng 1,5 m.',
      'Miệng giếng chỉ cách mép nước lúc triều cao nhất khoảng 10 m.',
      'Các nhà nghiên cứu cho rằng giếng của người Chăm, có muộn nhất từ khoảng thế kỷ 16.',
      'Dân gian kể rằng vua Gia Long từng ghé đảo và cho đào giếng, nên giếng còn có tên giếng Vua. Chưa có tài '
          'liệu nào cho thấy vua từng ra Lý Sơn.',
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
      SightSource.book('533–534'),
      handbook,
      SightSource('VnExpress: Giếng Vua giữa trùng khơi', 'https://vnexpress.net/gieng-vua-giua-trung-khoi-2659952.html',
          'VnExpress: The King’s well in the middle of the sea (in Vietnamese)'),
    ],
    english: SightEnglish(
      name: "Xó La Well (King's Well)",
      sub: 'Fresh water by the sea',
      area: 'Đông An Vĩnh village, at the foot of Hòn Vung, next to Bến Đình port',
      intro: 'This well is right next to the sea, but its water is fresh and cool all year. It does not run dry '
          'or turn salty, even in the dry season. It was once the main source of fresh water for the island.',
      facts: [
        'It is about 7 m deep and 1.9 m wide inside. The water usually stands at about 1.5 m.',
        'It is only about 10 m from the sea at the highest tide.',
        'Researchers think the Cham people dug it, in the 16th century at the latest.',
        'A legend says King Gia Long stopped here and had the well dug, so it is also called the King\'s Well. '
            'No document shows that he ever came to Lý Sơn.',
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
    area: 'Xóm Ốc: thôn Đông An Vĩnh. Suối Chình: thôn Đông An Hải',
    intro: 'Ở hai nơi này, các nhà khảo cổ tìm thấy mộ, đồ gốm và vỏ ốc của người Sa Huỳnh. Nhờ đó ta biết Lý '
        'Sơn có cộng đồng sống bằng nghề biển từ hơn 2.000 năm trước.',
    facts: [
      'Xóm Ốc nằm bên suối Ốc, được thăm dò năm 1996 và đào nhiều lần từ năm 1997 đến năm 2002. Lớp sớm nhất '
          'khoảng 2.500 năm tuổi.',
      'Suối Chình được tìm ra năm 1999, đào năm 2000 và 2005, thuộc khoảng thế kỷ 1 và 2.',
      'Năm 2018, người ta tìm thấy thêm 6 mộ cổ ở Suối Chình.',
      'Người xưa làm rìu, lưỡi câu và đồ trang sức từ vỏ ốc tai tượng, ốc xà cừ, giống cư dân nhiều đảo ở Thái '
          'Bình Dương.',
    ],
    tips: [
      'Tại chỗ gần như không còn gì để xem. Hiện vật được giữ ở Bảo tàng Tổng hợp Quảng Ngãi.',
      'Không đào bới, không nhặt mảnh gốm mang về.',
    ],
    aliases: ['Suối Chình', 'Xóm Ốc', 'Sa Huỳnh', 'khảo cổ'],
    group: SightGroup.life,
    heritage: Heritage.provincial,
    listedIn: 2019,
    sources: [
      SightSource.book('82–84, 531–533'),
      handbook,
      SightSource('Báo Gia Lai: Mộ cổ cư dân Sa Huỳnh ở đảo Lý Sơn',
          'https://baogialai.com.vn/phat-hien-nhieu-mo-co-cu-dan-sa-huynh-2000-nam-o-dao-ly-son-post18045.html',
          'Gia Lai newspaper: ancient Sa Huỳnh graves on Lý Sơn (in Vietnamese)'),
      SightSource('Bảo tàng Lịch sử quốc gia: Di tích Suối Chình',
          'https://baotanglichsu.vn/vi/Articles/2005/69524/di-tich-khao-co-hoc-suoi-chinh-huyen-djao-ly-son.html',
          'National Museum of History: the Suối Chình site (in Vietnamese)'),
    ],
    english: SightEnglish(
      name: 'Suối Chình and Xóm Ốc Sites',
      sub: 'Traces of the Sa Huỳnh people',
      area: 'Xóm Ốc: Đông An Vĩnh village. Suối Chình: Đông An Hải village',
      intro: 'At these two sites archaeologists found graves, pottery and shells left by the Sa Huỳnh people. '
          'They show that a community living from the sea was here more than 2,000 years ago.',
      facts: [
        'Xóm Ốc lies by a small stream. It was first tested in 1996 and dug several times from 1997 to 2002. Its '
            'oldest layer is about 2,500 years old.',
        'Suối Chình was found in 1999 and dug in 2000 and 2005. It dates from about the 1st and 2nd centuries.',
        'In 2018, another 6 ancient graves were found at Suối Chình.',
        'People made axes, hooks and jewelry from giant clam and turban shells, like the people of many Pacific '
            'islands.',
      ],
      tips: [
        'There is almost nothing left to see on site. The finds are kept at the Quảng Ngãi provincial museum.',
        'Do not dig, and do not take pieces of pottery home.',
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
    facts: [
      'Hiện vật gồm rìu tay, bàn mài, mũi nhọn, hòn ghè, hòn nghiền, hòn ném và vòng trang sức.',
      'Có rất nhiều mảnh tước, tức vụn đá văng ra khi đẽo công cụ. Vậy người xưa đã làm công cụ ngay tại đây.',
      'Được tìm ra năm 2006.',
    ],
    tips: [
      'Tại chỗ không có bảng giới thiệu hay hiện vật để xem. Hãy đọc trước, rồi ngắm núi từ Cổng Tò Vò.',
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
      intro: 'Right on the crater of the Giếng Tiền volcano, archaeologists found stone tools from the Old Stone '
          'Age, about 300,000 years old. They are the earliest known trace of people on the island.',
      facts: [
        'The finds include hand axes, grinding stones, points, hammer stones, throwing stones and rings.',
        'There were also many flakes, the chips that fly off when a tool is cut. So people made their tools '
            'right here.',
        'The site was found in 2006.',
      ],
      tips: [
        'There are no signs or objects to see here. Read about it first, then enjoy the mountain from Tò Vò '
            'Gate.',
        'Do not dig, and do not take stones home.',
      ],
      notice: 'The path to the Giếng Tiền crater is closed because rocks may fall (Văn Hóa newspaper, June '
          '2026). Do not look for another way up.',
    ),
  ),
];

const ceremonyNews = SightSource('Báo Văn hóa: Lễ khao lề thế lính Hoàng Sa 2026',
    'https://baovanhoa.vn/van-hoa/trang-nghiem-le-khao-le-the-linh-hoang-sa-tri-an-hung-binh-giu-bien-dao-224314.html',
    'Văn Hóa newspaper: the ceremony for the Hoàng Sa sailors, 2026 (in Vietnamese)');
