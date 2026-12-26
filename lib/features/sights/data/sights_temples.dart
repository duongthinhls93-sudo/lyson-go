import 'sight.dart';
import 'sights_nature.dart' show closureNews;

/// Đình, chùa, lăng cá Ông và các dinh thờ nữ thần.
const templeSights = <Sight>[
  Sight(
    id: 'sight_chuaduc',
    name: 'Chùa Đục',
    sub: 'Tượng Quan Âm nhìn ra biển',
    area: 'Vách bắc núi Giếng Tiền, thôn Tây An Vĩnh',
    intro: 'Chùa Đục, tên chữ là Đỉnh Liêm Tự, nằm lưng chừng vách núi Giếng Tiền và nhìn thẳng ra biển. Người '
        'xưa đục rộng thêm các hang đá có sẵn để làm nơi thờ Phật, nên có tên Chùa Đục.',
    facts: [
      'Chùa được tạo dựng năm 1962 bởi một nhà sư tên Tuấn, thuộc hệ phái Khất sĩ.',
      'Chùa ở độ cao khoảng 40 m so với mặt biển. Đường lên men theo 139 bậc đá.',
      'Tượng Phật Bà Quan Âm dưới chân chùa cao chừng 25 m, mặt hướng ra biển.',
      'Người dân tự lo nhang khói nên hay gọi đây là "chùa không sư". Đông nhất vào đầu năm, ngày rằm và mùng 1 '
          'âm lịch.',
    ],
    tips: [
      templeTip,
      'Leo bậc thang nên đi chậm, mang nước và giày bám tốt.',
    ],
    thumb: 'assets/images/sights/chuaduc_thumb.webp',
    photos: [
      SightPhoto(
        asset: 'assets/images/sights/chuaduc_1.webp',
        author: 'Kim Yong Soo (Panoramio)',
        license: 'CC BY 3.0',
        licenseUrl: ccBy3,
        sourceUrl: '${commons}Ly_Son_Island_17_-_panoramio.jpg',
      ),
      SightPhoto(
        asset: 'assets/images/sights/chuaduc_2.webp',
        author: 'Kim Yong Soo (Panoramio)',
        license: 'CC BY 3.0',
        licenseUrl: ccBy3,
        sourceUrl: '${commons}Ly_Son_Island_16_-_panoramio.jpg',
      ),
    ],
    aliases: ['Đỉnh Liêm Tự', 'Quan Âm', 'chùa không sư'],
    group: SightGroup.temple,
    notice: 'Vách đá phía trên chùa có vết nứt lớn. Một số chỗ đã chặn lối, đường lên đỉnh Liêm Tự và miệng núi lửa '
        'đang đóng (báo chí, tháng 6 và 7/2026). Hãy làm theo biển báo.',
    sources: [
      SightSource.book('39, 536–537'),
      pagodaNews,
      closureNews,
      handbook,
    ],
    english: SightEnglish(
      name: 'Chùa Đục (pagoda)',
      sub: 'A tall statue facing the sea',
      area: 'Northern cliff of the Giếng Tiền volcano, Tây An Vĩnh village',
      intro: 'Chùa Đục, formally named Đỉnh Liêm Tự, sits halfway up the Giếng Tiền volcano and looks straight '
          'out to sea. People carved the natural caves wider to worship Buddha here. "Đục" means to carve.',
      facts: [
        'It was founded in 1962 by a monk named Tuấn, of an order of monks who live on alms.',
        'It is about 40 m above the sea. The way up follows 139 stone steps.',
        'The statue of Quan Âm below the temple is about 25 m tall and faces the sea.',
        'Local people look after it themselves, so many call it "the temple with no monks". It is busiest at New '
            'Year and on the 1st and 15th days of the lunar month.',
      ],
      tips: [
        templeTipEn,
        'Take the steps slowly. Bring water and wear shoes with a good grip.',
      ],
      notice: 'There are large cracks in the cliff above the pagoda. Some spots are blocked, and the path to the '
          'Liêm Tự peak and the crater is closed (news reports, June and July 2026). Follow the signs.',
    ),
  ),
  Sight(
    id: 'sight_dinhanhai',
    name: 'Đình làng An Hải',
    sub: 'Trùng tu lớn năm 1820',
    area: 'Thôn Đông An Hải, Đảo Lớn',
    intro: 'Đình An Hải là một trong những ngôi đình tiêu biểu còn giữ dáng kiến trúc cổ ở Quảng Ngãi. Đây là nơi dân '
        'làng thờ thần, thờ các vị mở đất và tụ họp trong ngày lễ.',
    facts: [
      'Có từ khi lập làng, lúc đầu vách đất, mái tranh. Năm 1780 đình được xây lại bằng đá ong.',
      'Năm 1820, bảy họ mở đất cùng góp công trùng tu lớn và lợp ngói. Lần sửa lớn nhất về sau là năm 1943.',
      'Đình có ba nhà nối nhau. Nhà ngoài cùng rộng hơn 119 m², có 18 cột gỗ.',
      'Đầu năm có hội đua thuyền tứ linh, từ mùng 4 đến mùng 7 Tết.',
      'Ngày 24 tháng Chạp, làng dựng cây nêu đón Tết trước sân đình.',
    ],
    tips: [
      templeTip,
      'Đình được trùng tu trong năm 2026: có thể còn chỗ đang rào lại.',
    ],
    aliases: ['đình An Hải'],
    group: SightGroup.temple,
    heritage: Heritage.national,
    listedIn: 1997,
    bestTime: 'Mùng 4 đến mùng 7 Tết, hội đua thuyền',
    sources: [
      SightSource.book('484–490, 502–505'),
      handbook,
      SightSource('Trang tin Lý Sơn: Lễ hội đua thuyền tứ linh đầu xuân',
          'https://lyson.quangngai.gov.vn/danh-muc-cot-phai/tin-tuc/van-hoa-nghe-thuat/tung-bung-le-hoi-dua-thuyen-tu-linh-dau-xuan-o-dao-ly-son.html',
          'Lý Sơn website: the New Year boat races (in Vietnamese)'),
    ],
    english: SightEnglish(
      name: 'An Hải Communal House',
      sub: 'Restored in 1820',
      area: 'Đông An Hải village, main island',
      intro: 'An Hải is one of the best communal houses in Quảng Ngãi that still keeps its old style. Here people '
          'worship the village gods and the founders, and meet on festival days.',
      facts: [
        'It dates from the founding of the village, at first with earth walls and a thatched roof. In 1780 it '
            'was rebuilt in laterite.',
        'In 1820 the seven founding families restored it together and gave it a tiled roof. The largest repair '
            'after that was in 1943.',
        'It has three halls in a row. The front hall covers more than 119 m² and has 18 wooden columns.',
        'The boat race with four sacred animals takes place from the 4th to the 7th day of Tết.',
        'On the 24th day of the last lunar month, the village raises a tall New Year pole in front of the house.',
      ],
      tips: [
        templeTipEn,
        'The building was under repair in 2026, so some parts may still be fenced off.',
      ],
      bestTime: '4th to 7th day of Tết, for the boat races',
    ),
  ),
  Sight(
    id: 'sight_langtan',
    name: 'Lăng Tân, bộ xương cá Ông',
    sub: 'Hai bộ xương cá voi khổng lồ',
    area: 'Thôn Đông An Vĩnh, Đảo Lớn',
    intro: 'Ngư dân gọi cá voi là cá Ông và thờ như một vị thần cứu người gặp nạn trên biển. Nhà trưng bày ở Lăng Tân '
        'giữ hai bộ xương cá Ông rất lớn, được dựng lại nguyên hình để khách vào xem.',
    facts: [
      'Hai bộ xương dài 22 m và 18 m, cao gần 4 m, khoảng 250–300 năm tuổi.',
      'Được ghi nhận kỷ lục: hai bộ xương cá Ông phục dựng trên đảo lớn nhất Việt Nam.',
      'Mở cho khách xem từ năm 2022.',
      'Trên đảo có 10 lăng và miếu thờ cá Ông.',
    ],
    tips: [
      templeTip,
      'Không chạm vào xương. Hỏi giờ mở cửa trước khi đến.',
    ],
    aliases: ['Lăng Tân', 'xương cá Ông', 'bộ xương cá Ông', 'cá Ông', 'cá voi', 'whale', 'whale skeleton', 'whale skeletons'],
    group: SightGroup.temple,
    heritage: Heritage.provincial,
    listedIn: 2015,
    notice: 'Báo Văn hóa tháng 1/2026 cho biết một số đoạn xương bằng nhựa dùng để ghép đã hư hỏng, chờ sửa. Hãy hỏi '
        'xem nhà trưng bày có mở cửa không.',
    sources: [
      SightSource.book('470–473, 522–523'),
      handbook,
      SightSource('Báo Văn hóa: Kỷ lục hai bộ xương cá Ông ở Lý Sơn',
          'https://baovanhoa.vn/doi-song/trao-tang-bang-xac-lap-ky-luc-viet-nam-hai-bo-xuong-ca-ong-o-ly-son-144654.html',
          'Văn Hóa newspaper: the record for the two whale skeletons (in Vietnamese)'),
      SightSource('Báo Văn hóa: Hai bộ xương cá Ông bị hư hỏng (1/2026)',
          'https://baovanhoa.vn/van-hoa/hai-bo-xuong-ca-ong-tai-lang-tan-bi-hu-hong-nghiem-trong-200834.html',
          'Văn Hóa newspaper: damage to the two skeletons, January 2026 (in Vietnamese)'),
    ],
    english: SightEnglish(
      name: 'Lăng Tân Whale Skeletons',
      sub: 'Two giant whale skeletons',
      area: 'Đông An Vĩnh village, main island',
      intro: 'Fishermen call the whale cá Ông, "Lord Fish", and worship it as a god who saves people at sea. The hall at '
          'Lăng Tân keeps two very large skeletons, put back together so that visitors can see them.',
      facts: [
        'The skeletons are 22 m and 18 m long and almost 4 m high, about 250–300 years old.',
        'They hold a national record as the largest rebuilt whale skeletons on an island in Vietnam.',
        'Open to visitors since 2022.',
        'The island has 10 temples and shrines to the whale god.',
      ],
      tips: [
        templeTipEn,
        'Do not touch the bones. Ask about opening hours before you go.',
      ],
      notice: 'In January 2026, Văn Hóa newspaper said that some of the plastic parts used to complete the bones were '
          'damaged and waiting for repair. Please ask if the hall is open.',
    ),
  ),
  Sight(
    id: 'sight_langdonghai',
    name: 'Lăng Đông Hải',
    sub: 'Đền thờ cá Ông',
    area: 'Thôn Đông An Hải, Đảo Lớn',
    intro: 'Lăng Đông Hải, còn gọi là đền thờ cá Ông, có từ thời vua Minh Mạng. Ngư dân An Hải tới đây cầu bình an trước '
        'mỗi mùa biển. Cổng lăng đắp hình rồng và phượng bằng mảnh sành sứ nhiều màu.',
    facts: [
      'Lăng rộng 450 m², mặt hướng về phía đông ra biển.',
      'Hậu cung có 16 cột gỗ. Hài cốt cá Ông được giữ bên cạnh gian thờ chính.',
      'Ngày 8 tháng Giêng, ngư dân làm lễ ra quân đánh bắt đầu năm ở đây.',
      'Được tỉnh bảo vệ từ năm 1993. Lần sửa gần nhất là năm 2017.',
    ],
    tips: [templeTip, askKeeperTip],
    thumb: 'assets/images/sights/langdonghai_thumb.webp',
    photos: [
      SightPhoto(
        asset: 'assets/images/sights/langdonghai_1.webp',
        author: 'Từ Khôi, báo Đại Đoàn Kết',
        license: 'CC BY 3.0',
        licenseUrl: ccBy3,
        sourceUrl: '${commons}Den_tho_Ca_Ong,_Ly_Son.jpg',
        caption: ('Cổng lăng, năm 2011', 'The gate, 2011'),
      ),
    ],
    aliases: ['Đông Hải', 'đền thờ cá Ông'],
    group: SightGroup.temple,
    sources: [SightSource.book('523–524'), handbook],
    english: SightEnglish(
      name: 'Lăng Đông Hải Whale Temple',
      sub: 'Where fishermen pray',
      area: 'Đông An Hải village, main island',
      intro: 'Lăng Đông Hải dates from the time of King Minh Mạng. Fishermen from An Hải come here to pray for safety '
          'before each season at sea. Dragons and phoenixes made of colorful pottery pieces decorate the gate.',
      facts: [
        'It covers 450 m² and faces east, out to sea.',
        'The inner hall has 16 wooden columns. The whale bones are kept next to the main altar.',
        'On the 8th day of the 1st lunar month, fishermen hold their ceremony here to open the fishing year.',
        'The province has protected it since 1993. It was last repaired in 2017.',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_thuylong',
    name: 'Dinh Bà Thủy Long',
    sub: 'Thờ con gái Long Vương',
    area: 'Xóm Trung Hòa, thôn Đông An Hải',
    intro: 'Dinh nằm bên bờ đông suối Chình, sát biển, cách đình An Hải vài trăm mét. Người dân tin Bà Thủy Long '
        'là con gái Long Vương, giữ cửa sông cửa biển và cứu ngư dân gặp nạn.',
    facts: [
      'Chủ thuyền thường làm lễ ở đây trước khi ra khơi và khi mùa cá kết thúc.',
      'Dinh có hai phần nối nhau. Bão năm 2009 làm hư nặng, dân làng sửa lại và giữ được nhà sau.',
      'Trước hội đua thuyền đầu xuân, thuyền Lân của làng An Hải làm lễ ở đây.',
      'Phía tây dinh là di chỉ khảo cổ Suối Chình.',
    ],
    tips: [templeTip, askKeeperTip],
    aliases: ['Bà Thủy Long', 'Thủy Long'],
    group: SightGroup.temple,
    heritage: Heritage.provincial,
    listedIn: 2015,
    sources: [SightSource.book('517–518'), handbook],
    english: SightEnglish(
      name: 'Shrine of Bà Thủy Long',
      sub: 'Daughter of the Sea King',
      area: 'Đông An Hải village, main island',
      intro: 'The shrine stands on the east bank of the Suối Chình stream, right by the sea, a few hundred '
          'meters from the An Hải communal house. People believe Bà Thủy Long is the daughter of the Dragon '
          'King. She guards the river mouths and saves fishermen in danger.',
      facts: [
        'Boat owners hold a ceremony here before they go to sea and when the fishing season ends.',
        'It has two halls. A storm in 2009 did great damage. The village repaired it and kept the old rear hall.',
        'Before the spring boat race, the Unicorn boat of An Hải has its ceremony here.',
        'West of the shrine is the Suối Chình archaeological site.',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_chuayang',
    name: 'Dinh Bà Chúa Yàng',
    sub: 'Bóng đa cổ thụ',
    area: 'Xóm Đông, thôn Đông An Hải, Đảo Lớn',
    intro: 'Dinh thờ một nữ thần gốc Chăm: trong tiếng Chăm, "Yàng" nghĩa là thần. Có thể Bà chính là Pô Inư '
        'Nagar, người mẹ của xứ sở. Trong khuôn viên có cây đa, cây bàng hàng trăm năm tuổi, tỏa bóng mát quanh '
        'dinh.',
    facts: [
      'Dinh cũ ở phía đông Nhà Pha, phải dời khi người Pháp xây đèn biển. Dinh ngày nay xây năm 1951.',
      'Ngày vía Bà là ngày 10 tháng 8 âm lịch.',
      'Dinh giữ đầu và đuôi thuyền Long của làng An Hải cho hội đua thuyền tứ linh.',
      'Đây là một trong số ít nơi trên đảo có tượng Bà để thờ.',
    ],
    tips: [templeTip, askKeeperTip],
    aliases: ['Bà Chúa Yàng', 'Chúa Yàng', 'Bà Yàng'],
    group: SightGroup.temple,
    heritage: Heritage.provincial,
    listedIn: 2015,
    sources: [SightSource.book('465–466, 516–517'), handbook],
    english: SightEnglish(
      name: 'Shrine of Bà Chúa Yàng',
      sub: 'Under very old trees',
      area: 'Đông hamlet, Đông An Hải village, main island',
      intro: 'This shrine honors a goddess of Cham origin: in the Cham language, "Yàng" means god. She may be Pô '
          'Inư Nagar, the mother of the land. Banyan and sea almond trees hundreds of years old shade the '
          'grounds.',
      facts: [
        'The first shrine stood east of Nhà Pha and had to move when the French built the lighthouse. The '
            'present one dates from 1951.',
        'The main ceremony is on the 10th day of the 8th lunar month.',
        'It keeps the head and tail of the Dragon boat of An Hải for the boat race.',
        'It is one of the few shrines on the island with a statue of the goddess.',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_dinhdun',
    name: 'Dinh Đụn',
    sub: 'Nữ thần rắn, dấu tích Chăm',
    area: 'Thôn Đông An Vĩnh, Đảo Lớn',
    intro: 'Dinh thờ nữ thần U Linh Xà Nữ Vương trên một gò đất cao, quanh có nhiều cây sộp, cây bàng cổ thụ. Có thể xưa '
        'kia đây là nơi người Chăm thờ rắn thần Naga.',
    facts: [
      'Chuyện kể rằng một đầu rắn lạ hiện ra, rồi một đụn đất lớn nổi lên. Dân làng lập dinh thờ và gọi là Dinh '
          'Đụn.',
      'Dinh được xây mới năm 2018, giữ dáng cũ. Khuôn viên rộng hơn 1.270 m².',
      'Trên nóc có hình quả hồ lô, tức quả bầu. Trên đảo chỉ dinh này có.',
      'Lễ tế Bà là ngày mùng 3 tháng 5 âm lịch.',
    ],
    tips: [templeTip, askKeeperTip],
    group: SightGroup.temple,
    heritage: Heritage.provincial,
    listedIn: 2015,
    sources: [SightSource.book('518–519'), handbook],
    english: SightEnglish(
      name: 'Dinh Đụn Shrine',
      sub: 'The snake goddess',
      area: 'Đông An Vĩnh village, main island',
      intro: 'This shrine to a snake goddess stands on a mound among very old trees. Long ago the Cham people may have '
          'worshipped the sacred snake Naga here.',
      facts: [
        'A story says that the head of a strange snake appeared, and then a large mound of earth rose up. The '
            'villagers built a shrine and named it after the mound.',
        'It was rebuilt in 2018 in the old style. The grounds cover more than 1,270 m².',
        'A gourd stands on the roof. No other shrine on the island has one.',
        'The main ceremony is on the 3rd day of the 5th lunar month.',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_baroi',
    name: 'Miếu Bà Roi',
    sub: 'Người con gái báo tin giặc',
    area: 'Thôn Đông An Vĩnh, Đảo Lớn',
    intro: 'Miếu thờ cô gái Phạm Tiên Điều, thường gọi là nàng Roi, người chạy báo tin giặc cướp biển đến và mất '
        'khi còn trẻ. Miếu còn có tên Trinh Tịnh Đường, nghĩa là nơi thờ người trong sạch.',
    facts: [
      'Trong tỉnh Quảng Ngãi, đây là ngôi miếu duy nhất thờ một người phụ nữ có thật.',
      'Miếu còn giữ dáng kiến trúc cổ.',
      'Đến ngày giỗ, họ Phạm và dân làng An Vĩnh về dự rất đông.',
    ],
    tips: [templeTip, askKeeperTip],
    aliases: ['Bà Roi', 'nàng Roi', 'Phạm Tiên Điều', 'Trinh Tịnh Đường'],
    group: SightGroup.temple,
    sources: [SightSource.book('584–585')],
    english: SightEnglish(
      name: 'Bà Roi Shrine',
      sub: 'The girl who warned them',
      area: 'Đông An Vĩnh village, main island',
      intro: 'This shrine honors Phạm Tiên Điều, a young woman known as Roi, who ran to warn the island of '
          'pirates and died young. Its other name means "house of the pure".',
      facts: [
        'It is the only shrine in Quảng Ngãi province to a woman who really lived.',
        'The shrine keeps its old style.',
        'On the day she is remembered, the Phạm family and many people of An Vĩnh gather here.',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_thienyana_av',
    name: 'Dinh Bà Thiên Y A Na, An Vĩnh',
    sub: 'Lễ vía Bà tháng 2 âm lịch',
    area: 'Xóm họ Đặng, thôn Tây An Vĩnh, dưới chân núi Hòn Tai',
    intro: 'Dinh thờ Bà Thiên Y A Na, còn gọi là Bà Chúa Ngọc, và hai người con. Trước đây dinh ở xóm Cồn. Năm '
        '1951, quân Pháp lấy khu đất làm chỗ đóng quân, nên dân làng dời dinh về gò đá dưới chân núi Hòn Tai.',
    facts: [
      'Lễ chính trong năm là lễ vía Bà, ngày 25 tháng 2 âm lịch.',
      'Dinh giữ đầu và đuôi hai thuyền đua Phụng và Quy.',
      'Ngoài sân có hai con nghê đá đặt trên trụ. Ngay bên cạnh là Dinh Ông.',
      'Ngày 25 tháng Chạp có lễ dựng phướn đón năm mới.',
    ],
    tips: [templeTip, askKeeperTip],
    aliases: ['Thiên Y A Na', 'Bà Chúa Ngọc', 'Dinh Bà'],
    group: SightGroup.temple,
    heritage: Heritage.provincial,
    listedIn: 2014,
    sources: [SightSource.book('512–513'), handbook],
    english: SightEnglish(
      name: 'Shrine of Thiên Y A Na, An Vĩnh',
      sub: 'The mother goddess',
      area: 'Đặng family hamlet, Tây An Vĩnh village, at the foot of Hòn Tai',
      intro: 'This shrine honors the goddess Thiên Y A Na, also called Bà Chúa Ngọc, and her two children. It '
          'once stood in Xóm Cồn. In 1951 French troops took the land for a camp, so the villagers moved the '
          'shrine to a rocky mound at the foot of Hòn Tai.',
      facts: [
        'The main ceremony is on the 25th day of the 2nd lunar month.',
        'It keeps the heads and tails of two racing boats, the Phoenix and the Turtle.',
        'Two stone guardian animals sit on pillars in the yard. The Dinh Ông shrine is right next door.',
        'On the 25th day of the last lunar month, people raise a long flag to welcome the New Year.',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_dinhong',
    name: 'Dinh Ông',
    sub: 'Thờ thần sấm sét',
    area: 'Dưới chân núi Hòn Tai, sát Dinh Bà, thôn Tây An Vĩnh',
    intro: 'Dinh Ông thờ các vị thần sấm sét và thần lửa. Dinh nằm trên gò đá cao, ngay cạnh Dinh Bà. Có lẽ vì ở '
        'cạnh Dinh Bà nên người dân gọi là Dinh Ông. Cây cối phủ quanh làm nơi này trầm lặng và mát.',
    facts: [
      'Dinh gồm một nhà thờ, tấm bình phong và hai trụ biểu.',
      'Gần dinh còn một ngôi mộ xưa của họ Dương, hình mu rùa.',
      'Sau dinh có tảng đá hình lưỡi cày, người dân gọi là lưỡi rồng.',
    ],
    tips: [templeTip, askKeeperTip],
    aliases: ['dinh Ông Tây An Vĩnh', 'thần sấm sét'],
    group: SightGroup.temple,
    sources: [SightSource.book('513–514')],
    english: SightEnglish(
      name: 'Dinh Ông Shrine',
      sub: 'For the god of thunder',
      area: 'At the foot of Hòn Tai, next to the Dinh Bà shrine, Tây An Vĩnh village',
      intro: 'This shrine honors the gods of thunder, lightning and fire. It stands on a high rocky mound right '
          'next to Dinh Bà, the shrine of the Lady. People probably call it Dinh Ông, the shrine of the Lord, '
          'for that reason. Trees all around make it quiet and cool.',
      facts: [
        'It has one hall, a stone screen and two pillars.',
        'Close by is an old tomb of the Dương family, shaped like a turtle shell.',
        'Behind the shrine is a rock like a plowshare. People call it the tongue of the dragon.',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_thienyana_ah',
    name: 'Đền Thiên Y A Na, An Hải',
    sub: 'Giữa rừng Dinh',
    area: 'Xóm Trung Yên, thôn Đông An Hải, Đảo Lớn',
    intro: 'Người Chăm xưa thờ nữ thần Pô Inư Nagar ở đây. Khi người Việt ra đảo, họ tiếp tục thờ và gọi Bà là Thiên Y A '
        'Na. Đền nằm trên gò đá cao, giữa khoảng rừng cổ thụ mà người dân gọi là rừng Dinh.',
    facts: [
      'Lúc đầu đền lợp tranh. Năm 1934 người dân góp tiền sửa, đến năm 1944 đền rộng như ngày nay.',
      'Tượng Bà cao khoảng 0,6 m, tạc từ một khúc gỗ mít lâu năm, hai bên có hai vị thái tử.',
      'Cánh cửa chạm hai con voi, hình thường gặp trong nghệ thuật Chăm.',
      'Đền có ba nhà nối nhau. Bờ kè phía trước xếp bằng đá bazan bọt lấy ngay trên đảo.',
    ],
    tips: [templeTip, askKeeperTip],
    aliases: ['Pô Inư Nagar', 'rừng Dinh', 'Dinh Bà Trung Yên', 'Bà Trời'],
    group: SightGroup.temple,
    heritage: Heritage.provincial,
    listedIn: 2006,
    sources: [SightSource.book('510–512'), handbook],
    english: SightEnglish(
      name: 'Temple of Thiên Y A Na, An Hải',
      sub: 'In an old forest',
      area: 'Trung Yên hamlet, Đông An Hải village, main island',
      intro: 'Long ago the Cham people worshipped the goddess Pô Inư Nagar here. Vietnamese settlers kept the tradition '
          'and called her Thiên Y A Na. The temple stands on a rocky mound in a small forest of very old trees.',
      facts: [
        'At first the shrine had a thatched roof. People gave money to repair it in 1934, and by 1944 it was as '
            'large as today.',
        'The statue is about 0.6 m tall, carved from an old piece of jackwood, with two princes beside her.',
        'Two elephants are carved on the doors, a common image in Cham art.',
        'It has three halls in a row. The wall in front is built of light volcanic rock from the island.',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_thannong',
    name: 'Miếu Thần Nông',
    sub: 'Thờ thần nghề nông',
    area: 'Xóm Trung Yên, thôn Đông An Hải, dưới chân núi Thới Lới',
    intro: 'Thần Nông là vị thần dạy người ta cày cấy. Ở một hòn đảo sống nhờ hành tỏi, ngôi miếu nhỏ dưới chân '
        'núi Thới Lới này nhắc rằng Lý Sơn không chỉ có nghề biển.',
    facts: [
      'Miếu dựng khoảng năm 1848–1849, đầu thời vua Tự Đức.',
      'Nhà trước từng bị sập. Năm 2005, người dân góp tiền sửa lại.',
      'Mặt trước có ba chữ Hán "Tiên Nông Miếu", nghĩa là miếu thờ người khai mở nghề nông.',
    ],
    tips: [templeTip, askKeeperTip],
    aliases: ['Thần Nông', 'Tiên Nông Miếu'],
    group: SightGroup.temple,
    sources: [SightSource.book('524')],
    english: SightEnglish(
      name: 'Thần Nông Shrine',
      sub: 'For the god of farming',
      area: 'Trung Yên hamlet, Đông An Hải village, at the foot of Thới Lới',
      intro: 'Thần Nông is the god who taught people to farm. On an island that lives from onions and garlic, '
          'this small shrine at the foot of Thới Lới reminds us that Lý Sơn is not only about fishing.',
      facts: [
        'It was built around 1848–1849, early in the time of Emperor Tự Đức.',
        'The front hall once fell down. In 2005 the people gave money to repair it.',
        'Three Chinese characters on the front mean "shrine of the first farmer".',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_tamtoa',
    name: 'Dinh Tam Tòa',
    sub: 'Mái chạm tứ linh',
    area: 'Thôn Tây An Hải, Đảo Lớn',
    intro: 'Dinh Tam Tòa dựng vào đời vua Gia Long, đầu thế kỷ 19. Đây là nơi nên đến nếu bạn thích kiến trúc cổ: mái đắp '
        'nổi long, lân, quy, phụng, cửa gỗ chạm trổ tinh tế, cổng tam quan hai tầng.',
    facts: [
      'Dựng vào đời vua Gia Long, từ năm 1802 đến năm 1820.',
      'Trong dinh có 7 bức hoành phi khảm xà cừ.',
      'Hậu cung lợp mái hai tầng, chia thành 8 mái nhỏ.',
      'Tường rào xếp bằng đá, rất dày. Sau lưng là núi Thới Lới, phía trước có bãi đá Hang Cò.',
    ],
    tips: [templeTip, askKeeperTip],
    aliases: ['Tam Tòa'],
    group: SightGroup.temple,
    heritage: Heritage.provincial,
    listedIn: 2006,
    sources: [SightSource.book('520'), handbook],
    english: SightEnglish(
      name: 'Dinh Tam Tòa Shrine',
      sub: 'Finely carved roofs',
      area: 'Tây An Hải village, main island',
      intro: 'Dinh Tam Tòa was built under King Gia Long in the early 19th century. Come here if you like old buildings: '
          'the roofs carry dragons, unicorns, turtles and phoenixes, the wooden doors are finely carved, and the '
          'gate has two floors.',
      facts: [
        'It was built under Emperor Gia Long, between 1802 and 1820.',
        'Inside are 7 name boards inlaid with mother-of-pearl.',
        'The inner hall has a double roof divided into 8 small ones.',
        'The outer wall is thick stone. Thới Lới rises behind it, and the Hang Cò rocks lie in front.',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_langchanh',
    name: 'Lăng Chánh',
    sub: 'Lăng cá Ông ở Bến Đình',
    area: 'Xóm Bến Đình, thôn Đông An Vĩnh',
    intro: 'Lăng Chánh là nơi thờ cá Ông lâu đời của ngư dân An Vĩnh, có từ thời vua Minh Mạng. Trước mỗi mùa biển, bà con '
        'làm lễ xuống nghề ở đây.',
    facts: [
      'Có từ thời vua Minh Mạng, lúc đầu bằng tranh tre, vách đất. Năm 1901 lăng bị bão làm sập và được dựng '
          'lại.',
      'Lăng có quy mô như ngày nay từ năm 1997. Khuôn viên rộng 970 m².',
      '"Chánh" nghĩa là chính: đây là lăng thờ cá Ông đầu tiên của vạn chài.',
      'Các lễ trong năm: lễ xuống nghề, lễ hoàn nguyện và lễ vía thần Nam Hải.',
    ],
    tips: [templeTip, askKeeperTip],
    group: SightGroup.temple,
    heritage: Heritage.provincial,
    listedIn: 2006,
    sources: [SightSource.book('521–522'), handbook],
    english: SightEnglish(
      name: 'Lăng Chánh Whale Temple',
      sub: 'An old whale temple',
      area: 'Bến Đình, Đông An Vĩnh village',
      intro: 'Lăng Chánh is an old temple where the fishermen of An Vĩnh worship the whale. It dates from the time of King '
          'Minh Mạng. Before each fishing season, people hold a ceremony here.',
      facts: [
        'It dates from the time of Emperor Minh Mạng, at first with earth walls and a thatched roof. A storm '
            'brought it down in 1901, and it was built again.',
        'It has had its present size since 1997. The grounds cover 970 m².',
        '"Chánh" means main. This was the first whale temple of the fishing guild.',
        'Ceremonies in the year: the start of the fishing season, the thanksgiving and the day of the whale god.',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_langthu',
    name: 'Lăng Thứ',
    sub: 'Lăng cá Ông thứ hai',
    area: 'Xóm Bến Ngoài, gần Âm Linh Tự',
    intro: 'Lăng Thứ thờ cá Ông, dựng sau Lăng Chánh chừng vài năm, vào thời vua Minh Mạng. "Thứ" nghĩa là thứ '
        'hai. Trong lăng giữ rất nhiều xương cá Ông.',
    facts: [
      'Lăng cách Âm Linh Tự vài trăm mét.',
      'Xưa lăng nằm sát bến thuyền. Khi làm cảng cá, lăng được dời khoảng 500 m về phía bắc.',
      'Lăng có hai nhà nối nhau: chánh điện và hậu cung.',
    ],
    tips: [templeTip, askKeeperTip],
    group: SightGroup.temple,
    sources: [SightSource.book('525–526')],
    english: SightEnglish(
      name: 'Lăng Thứ Whale Temple',
      sub: 'The second whale temple',
      area: 'Bến Ngoài hamlet, near Âm Linh Tự',
      intro: 'Lăng Thứ honors the whale god. It was built a few years after Lăng Chánh, under Emperor Minh Mạng. '
          '"Thứ" means second. It keeps many whale bones.',
      facts: [
        'It is a few hundred meters from Âm Linh Tự.',
        'It once stood right by the boat landing. When the fishing port was built, it was moved about 500 m to '
            'the north.',
        'It has two halls, a main hall and an inner hall.',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_langcon',
    name: 'Lăng Cồn',
    sub: 'Lăng cá Ông bên cồn cát',
    area: 'Xóm Cồn, thôn Tây An Vĩnh, sát biển',
    intro: 'Lăng Cồn, còn gọi là Lăng Cồn Ngoài, thờ cá Ông từ thời vua Minh Mạng. Lăng nằm sát biển, cạnh một '
        'cồn cát lớn nên có tên này.',
    facts: [
      'Năm 1952, quân Pháp buộc dân dời lăng để làm nơi đóng quân. Lăng mới dựng lúc ấy là Lăng Cồn Trong.',
      'Khi quân Pháp rút đi, người dân dựng lại lăng ở đúng chỗ cũ.',
      'Lăng có hai nhà bằng gỗ kiểu cổ, bên trong giữ xương cá Ông.',
    ],
    tips: [templeTip, askKeeperTip],
    aliases: ['Lăng Cồn Ngoài'],
    group: SightGroup.temple,
    sources: [SightSource.book('526–527')],
    english: SightEnglish(
      name: 'Lăng Cồn Whale Temple',
      sub: 'Beside a big sand dune',
      area: 'Cồn hamlet, Tây An Vĩnh village, by the sea',
      intro: 'Lăng Cồn has honored the whale god since the time of Emperor Minh Mạng. It stands right by the sea '
          'next to a large sand dune, and "cồn" means dune.',
      facts: [
        'In 1952 French troops made the people move the temple so they could set up a camp. The new temple built '
            'then is Lăng Cồn Trong.',
        'When the French left, the people built the temple again in the same place.',
        'It has two wooden halls in the old style and keeps whale bones.',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_controng',
    name: 'Lăng Cồn Trong',
    sub: 'Thờ cá Ông và Ngũ Hành',
    area: 'Bờ biển thôn Tây An Vĩnh',
    intro: 'Lăng Cồn Trong, còn gọi là Lân Xóm hay dinh Ghe Phụng, là nơi hiếm có trên đảo: trong một ngôi lăng '
        'vừa thờ cá Ông, vừa thờ năm nữ thần Ngũ Hành.',
    facts: [
      'Lăng dựng khoảng năm 1952, được trùng tu lớn năm 2005.',
      'Lăng có ba nhà nối nhau, ngoài sân có bình phong, trụ biểu và cổng tam quan.',
      'Nhà trước đặt đầu và đuôi thuyền Phụng.',
    ],
    tips: [templeTip, askKeeperTip],
    aliases: ['Lân Xóm', 'dinh Ghe Phụng'],
    group: SightGroup.temple,
    sources: [SightSource.book('525')],
    english: SightEnglish(
      name: 'Lăng Cồn Trong Temple',
      sub: 'Whale god and five goddesses',
      area: 'The shore of Tây An Vĩnh village',
      intro: 'Lăng Cồn Trong is rare on the island: in one temple people worship both the whale god and the five '
          'goddesses of the elements.',
      facts: [
        'It was built around 1952 and restored on a large scale in 2005.',
        'It has three halls in a row, with a stone screen, two pillars and a gate with three doors.',
        'The front hall holds the head and tail of the Phoenix boat.',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_amhon',
    name: 'Dinh Âm Hồn',
    sub: 'Tưởng nhớ người đi biển',
    area: 'Xóm Bến Đình, bên bãi Kiều Kiều',
    intro: 'Dinh Âm Hồn, còn gọi là chùa Âm Hồn, thờ những người đi biển của vạn Vĩnh Thạnh không có dịp trở về. '
        'Dinh nằm dưới bóng cây cổ thụ, trước mặt là bãi Kiều Kiều với những tảng đá nhô cao sát biển.',
    facts: [
      'Chưa rõ dựng năm nào. Nhìn vật liệu và kiểu nhà, người ta đoán muộn nhất là thập niên 1820.',
      'Dinh xây bằng vôi vữa, lợp ngói âm dương, có hai nhà rộng gần bằng nhau.',
      'Phía sau có gò đá tự nhiên che chắn. Trước dinh có miếu nhỏ thờ cô hồn.',
    ],
    tips: [templeTip, askKeeperTip],
    aliases: ['chùa Âm Hồn', 'bãi Kiều Kiều'],
    group: SightGroup.temple,
    sources: [SightSource.book('524–525')],
    english: SightEnglish(
      name: 'Dinh Âm Hồn Shrine',
      sub: 'For those lost at sea',
      area: 'Bến Đình hamlet, by Kiều Kiều beach',
      intro: 'This shrine honors the seafarers of the Vĩnh Thạnh guild who never came home. It lies under old '
          'trees. In front is Kiều Kiều beach, with tall rocks at the edge of the sea.',
      facts: [
        'Nobody knows the year it was built. From its materials and style, people think it was in the 1820s at '
            'the latest.',
        'It is built with lime mortar and roofed with yin and yang tiles. Its two halls are about the same size.',
        'A natural rocky mound shelters it from behind. In front is a small shrine for lost souls.',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_vinhhoa',
    name: 'Lân Vĩnh Hòa (Dinh Chàm)',
    sub: 'Hồ nước ngọt sát biển',
    area: 'Thôn Đông An Vĩnh, Đảo Lớn',
    intro: 'Lân là nơi thờ chung của một xóm. Lân Vĩnh Hòa thờ Bà Thiên Y A Na, còn có tên Dinh Chàm. Trước sân có hồ nước '
        'xây rất lạ. Hồ ở sát biển mà nước không mặn, có thể vốn là giếng cổ của người Chăm.',
    facts: [
      'Dựng vào khoảng thập niên 1830, được dân trong xóm xây lại năm 2021.',
      'Lễ chính là lễ vía Bà, ngày 25 tháng 2 âm lịch.',
      'Đây là nơi làm lễ cho ghe Lân trước hội đua thuyền tứ linh.',
    ],
    tips: [templeTip, askKeeperTip],
    aliases: ['Vĩnh Hòa', 'Dinh Chàm', 'dinh Bà Lồi', 'lân Ghe Liên'],
    group: SightGroup.temple,
    heritage: Heritage.provincial,
    listedIn: 2017,
    sources: [SightSource.book('514–516'), handbook],
    english: SightEnglish(
      name: 'Lân Vĩnh Hòa Shrine (Dinh Chàm)',
      sub: 'A freshwater pool by the sea',
      area: 'Đông An Vĩnh village, main island',
      intro: 'A lân is a shrine shared by a small neighborhood. This one honors the goddess Thiên Y A Na. In front is an '
          'unusual pool. It lies right by the sea but the water is not salty, so it may once have been a Cham well.',
      facts: [
        'It dates from around the 1830s. The neighborhood rebuilt it in 2021.',
        'The main festival is on the 25th day of the 2nd lunar month.',
        'The crew of the unicorn boat holds a ceremony here before the boat races.',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_vinhloc',
    name: 'Lân Vĩnh Lộc',
    sub: 'Trên đồi đá dưới chân Hòn Tai',
    area: 'Xóm Bến Đình, thôn Đông An Vĩnh, dưới chân núi Hòn Tai',
    intro: 'Lân Vĩnh Lộc, còn gọi là dinh Dồi, thờ Bà Thiên Y A Na. Lân nằm trên đồi đá cao dưới chân núi Hòn '
        'Tai, chung quanh là những cây cổ thụ nên lúc nào cũng mát.',
    facts: [
      'Lúc đầu lân làm bằng tranh tre, được dân làng xây lại rồi sửa nhiều lần. Lần gần nhất là năm 2002.',
      'Khuôn viên rộng 1.339 m². Lân có ba nhà nối nhau.',
      'Người trong xóm làm lễ vào mùa xuân, mùa thu và ngày vía Bà.',
    ],
    tips: [templeTip, askKeeperTip],
    aliases: ['Vĩnh Lộc', 'dinh Dồi'],
    group: SightGroup.temple,
    heritage: Heritage.provincial,
    listedIn: 2014,
    sources: [SightSource.book('514'), handbook],
    english: SightEnglish(
      name: 'Lân Vĩnh Lộc Shrine',
      sub: 'On a rocky hill by Hòn Tai',
      area: 'Bến Đình hamlet, Đông An Vĩnh village, at the foot of Hòn Tai',
      intro: 'Lân Vĩnh Lộc honors the goddess Thiên Y A Na. It stands on a rocky hill at the foot of the Hòn Tai '
          'volcano, with old trees around it that keep it cool.',
      facts: [
        'At first it was made of bamboo and thatch. The village rebuilt it and has repaired it many times, most '
            'recently in 2002.',
        'The grounds cover 1,339 m². It has three halls in a row.',
        'The hamlet holds ceremonies in spring, in autumn and on the day of the goddess.',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_tanthanh',
    name: 'Lân Tân Thành',
    sub: 'Dưới bóng cây bàng phễu',
    area: 'Xóm Vò Vò, thôn Tây An Vĩnh',
    intro: 'Lân Tân Thành thờ Bà Bạch, một trong năm nữ thần Ngũ Hành. Phía bắc lân có cây bàng phễu rất lớn, '
        'tán che cả ngôi lân. Vì vậy người dân quen gọi đây là dinh Bàng Phễu.',
    facts: [
      'Lân do họ Nguyễn dựng, về sau giao cho xóm trông coi.',
      'Lúc đầu vách đất, mái tranh. Đầu thế kỷ 20 lân được xây lại bằng vôi vữa, khung gỗ.',
      'Lân giữ đầu và đuôi thuyền Phụng cho hội đua thuyền đầu xuân.',
    ],
    tips: [templeTip, askKeeperTip],
    aliases: ['Tân Thành', 'dinh Bàng Phễu', 'Bà Bạch'],
    group: SightGroup.temple,
    sources: [SightSource.book('527')],
    english: SightEnglish(
      name: 'Lân Tân Thành Shrine',
      sub: 'In the shade of a great tree',
      area: 'Vò Vò hamlet, Tây An Vĩnh village',
      intro: 'This shrine honors Bà Bạch, the White Lady, one of the five goddesses of the elements. On its '
          'north side stands a very large old tree that shades the whole shrine, and people often name the '
          'shrine after it.',
      facts: [
        'The Nguyễn family built it and later gave it to the hamlet.',
        'At first it had earth walls and a thatched roof. In the early 20th century it was rebuilt with lime '
            'mortar and a wooden frame.',
        'It keeps the head and tail of the Phoenix boat for the spring boat race.',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
];

const pagodaNews = SightSource('VnExpress: Chùa không sư ở đảo Lý Sơn (7/2026)',
    'https://vnexpress.net/chua-khong-su-o-dao-ly-son-5099565.html',
    'VnExpress: The pagoda without monks, July 2026 (in Vietnamese)');
