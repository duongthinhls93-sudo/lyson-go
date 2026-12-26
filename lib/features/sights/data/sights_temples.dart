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
    facts: ['Chùa ở độ cao khoảng 40 m so với mặt biển.', 'Tượng Phật Bà Quan Âm dưới chân chùa cao chừng 25 m.'],
    tips: [templeTip, 'Leo bậc thang nên đi chậm, mang nước và giày bám tốt.'],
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
    sources: [SightSource.book('39, 536–537, 539'), pagodaNews, closureNews],
    english: SightEnglish(
      name: 'Chùa Đục (pagoda)',
      sub: 'A tall statue facing the sea',
      area: 'Northern cliff of the Giếng Tiền volcano, Tây An Vĩnh village',
      intro: 'Chùa Đục, formally named Đỉnh Liêm Tự, sits halfway up the cliff of the Giếng Tiền volcano and '
          'faces the sea. People cut the natural caves deeper to make a place for Buddha. "Đục" means to carve.',
      facts: ['The pagoda is about 40 m above the sea.', 'The statue of Quan Âm below it is about 25 m high.'],
      tips: [templeTipEn, 'Take the steps slowly, with water and shoes that grip.'],
      notice: 'There are large cracks in the cliff above the pagoda. Some spots are blocked, and the path to the '
          'Liêm Tự peak and the crater is closed (news reports, June and July 2026). Follow the signs.',
    ),
  ),
  Sight(
    id: 'sight_dinhanhai',
    name: 'Đình làng An Hải',
    sub: 'Trùng tu lớn năm 1820',
    area: 'Thôn Đông An Hải, Đảo Lớn',
    intro: 'Đình làng An Hải là di tích quốc gia, còn giữ dáng kiến trúc cổ thời Nguyễn. Đây là nơi dân làng thờ '
        'thần, thờ các vị mở đất và tụ họp trong ngày lễ.',
    facts: [
      'Lễ khao lề ở An Hải: ngày 19 và 20 tháng 2 âm lịch, ngày 20 là lễ chính.',
      'Hội đua thuyền tứ linh: mùng 4 đến mùng 7 Tết.',
      'Hội đua thuyền là di sản văn hóa phi vật thể quốc gia từ năm 2020.',
    ],
    tips: [templeTip, 'Ngày hội rất đông: nên giữ chỗ tàu và phòng sớm.'],
    aliases: ['đình An Hải'],
    group: SightGroup.temple,
    heritage: Heritage.national,
    listedIn: 1997,
    bestTime: 'Mùng 4 đến mùng 7 Tết, hội đua thuyền',
    sources: [SightSource.book('484–490, 502–505')],
    english: SightEnglish(
      name: 'An Hải Communal House',
      sub: 'Restored in 1820',
      area: 'Đông An Hải village, main island',
      intro: 'An Hải Communal House is a national heritage site that keeps the old style of the Nguyễn dynasty. '
          'The village worships its gods and its first settlers here, and meets on festival days.',
      facts: [
        'The ceremony for the sailors in An Hải is on the 19th and 20th of the 2nd lunar month. The 20th is the '
            'main day.',
        'The boat race is from the 4th to the 7th day of Tết.',
        'The race has been national intangible heritage since 2020.',
      ],
      tips: [templeTipEn, 'It gets very busy during festivals. Book your boat and room early.'],
      bestTime: '4th to 7th day of Tết, for the boat races',
    ),
  ),
  Sight(
    id: 'sight_langtan',
    name: 'Lăng Tân, bộ xương cá Ông',
    sub: 'Hai bộ xương cá voi khổng lồ',
    area: 'Thôn Đông An Vĩnh, Đảo Lớn',
    intro: 'Ngư dân gọi cá voi là cá Ông và thờ như vị thần cứu người trên biển. Nhà trưng bày ở Lăng Tân có hai '
        'bộ xương cá Ông vào loại lớn nhất Việt Nam, đã được dựng lại để khách vào xem.',
    facts: ['Bộ xương lớn nhất mang tên Đồng Đình Đại Vương.', 'Lăng được dựng khoảng năm 1860, thời vua Tự Đức.'],
    tips: [templeTip, 'Không chạm vào xương. Hỏi giờ mở cửa trước khi đến.'],
    aliases: ['Lăng Tân', 'xương cá Ông', 'bộ xương cá Ông', 'cá Ông', 'cá voi', 'whale', 'whale skeleton', 'whale skeletons'],
    group: SightGroup.temple,
    heritage: Heritage.provincial,
    listedIn: 2015,
    notice: 'Báo Văn hóa tháng 1/2026 cho biết một số đoạn xương bằng nhựa dùng để ghép đã hư hỏng, chờ sửa. Hãy hỏi '
        'xem nhà trưng bày có mở cửa không.',
    sources: [
      SightSource.book('126, 468–472, 522–523'),
      SightSource('Báo Văn hóa: Hai bộ xương cá Ông bị hư hỏng (1/2026)',
          'https://baovanhoa.vn/van-hoa/hai-bo-xuong-ca-ong-tai-lang-tan-bi-hu-hong-nghiem-trong-200834.html',
          'Văn Hóa newspaper: damage to the two skeletons, January 2026 (in Vietnamese)'),
    ],
    english: SightEnglish(
      name: 'Lăng Tân Whale Skeletons',
      sub: 'Two giant whale skeletons',
      area: 'Đông An Vĩnh village, main island',
      intro: 'Fishermen call the whale "cá Ông" and worship it as a god who saves people at sea. The hall at '
          'Lăng Tân shows two whale skeletons, among the largest in Vietnam, put back together for visitors.',
      facts: [
        'The largest skeleton is named Đồng Đình Đại Vương.',
        'The temple was built around 1860, under Emperor Tự Đức.',
      ],
      tips: [templeTipEn, 'Do not touch the bones. Ask about the opening hours before you go.'],
      notice: 'In January 2026, Văn Hóa newspaper said that some of the plastic parts used to complete the bones were '
          'damaged and waiting for repair. Please ask if the hall is open.',
    ),
  ),
  Sight(
    id: 'sight_langdonghai',
    name: 'Lăng Đông Hải',
    sub: 'Đền thờ cá Ông',
    area: 'Thôn Đông An Hải, Đảo Lớn',
    intro: 'Lăng Đông Hải thờ cá Ông, có từ thời vua Minh Mạng. Lăng quay mặt về hướng đông, nhìn ra biển. Ngư '
        'dân An Hải tới đây cầu bình an trước mỗi mùa biển.',
    facts: [
      'Ngày mùng 8 tháng Giêng, ngư dân làm lễ ra quân đánh bắt đầu năm.',
      'Lăng rộng 450 m², lần sửa gần nhất là năm 2017.',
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
    sources: [SightSource.book('468–471, 523–524')],
    english: SightEnglish(
      name: 'Lăng Đông Hải Whale Temple',
      sub: 'Where fishermen pray',
      area: 'Đông An Hải village, main island',
      intro: 'Lăng Đông Hải is a whale temple from the time of Emperor Minh Mạng. It faces east, to the sea. '
          'Fishermen of An Hải come here to pray for a safe season.',
      facts: [
        'On the 8th day of the first lunar month, fishermen open the new season here.',
        'It covers 450 m² and was last repaired in 2017.',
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
        'là con gái Long Vương, thường dạo chơi trên sông biển và cứu ngư dân gặp nạn.',
    facts: ['Dinh giữ thuyền Lân của làng An Hải.', 'Dinh có hai nhà nối nhau, được sửa lại sau trận bão năm 2009.'],
    tips: [templeTip, askKeeperTip],
    aliases: ['Bà Thủy Long', 'Thủy Long'],
    group: SightGroup.temple,
    heritage: Heritage.provincial,
    listedIn: 2015,
    sources: [SightSource.book('485, 517–518')],
    english: SightEnglish(
      name: 'Shrine of Bà Thủy Long',
      sub: 'Daughter of the Sea King',
      area: 'Đông An Hải village, main island',
      intro: 'This shrine is on the east bank of the Chình stream, close to the sea and a few hundred meters '
          'from An Hải Communal House. People believe Bà Thủy Long is the daughter of the Dragon King, who '
          'wanders over rivers and sea and saves fishermen.',
      facts: [
        'The shrine keeps the Unicorn boat of An Hải.',
        'It has two halls and was repaired after a storm in 2009.',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_chuayang',
    name: 'Dinh Bà Chúa Yàng',
    sub: 'Nữ thần gốc Chăm',
    area: 'Xóm Đông, thôn Đông An Hải, Đảo Lớn',
    intro: 'Dinh thờ một nữ thần gốc Chăm. Trong tiếng Chăm, "Yàng" nghĩa là thần. Có lẽ Bà cũng chính là Pô Inư '
        'Nagar, người mẹ của xứ sở.',
    facts: ['Ngày vía Bà là ngày 10 tháng 8 âm lịch.', 'Dinh giữ thuyền Long của làng An Hải.'],
    tips: [templeTip, askKeeperTip],
    aliases: ['Bà Chúa Yàng', 'Chúa Yàng', 'Bà Yàng'],
    group: SightGroup.temple,
    heritage: Heritage.provincial,
    listedIn: 2015,
    sources: [SightSource.book('465–466, 485, 516–517')],
    english: SightEnglish(
      name: 'Shrine of Bà Chúa Yàng',
      sub: 'A Cham goddess',
      area: 'Đông hamlet, Đông An Hải village, main island',
      intro: 'This shrine honors a goddess of the Cham people. In Cham, "Yàng" means god. She may be Pô Inư '
          'Nagar, the mother of the land.',
      facts: [
        'Her festival is on the 10th day of the 8th lunar month.',
        'The shrine keeps the Dragon boat of An Hải.',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_dinhdun',
    name: 'Dinh Đụn',
    sub: 'Nữ thần rắn, dấu tích Chăm',
    area: 'Thôn Đông An Vĩnh, Đảo Lớn',
    intro: 'Dinh thờ nữ thần U Linh Xà Nữ Vương, tức thần rắn, trên một khu đất cao có nhiều cây sộp cổ thụ. Tục '
        'thờ này có gốc từ người Chăm xưa.',
    facts: ['Lễ tế Bà là ngày mùng 3 tháng 5 âm lịch.', 'Dinh được xây mới năm 2018, giữ dáng cũ.'],
    tips: [templeTip, askKeeperTip],
    group: SightGroup.temple,
    heritage: Heritage.provincial,
    listedIn: 2015,
    sources: [SightSource.book('466, 518–519')],
    english: SightEnglish(
      name: 'Dinh Đụn Shrine',
      sub: 'The snake goddess',
      area: 'Đông An Vĩnh village, main island',
      intro: 'This shrine honors U Linh Xà Nữ Vương, the snake goddess, on high ground among very old fig trees. '
          'The custom comes from the Cham people.',
      facts: ['Her festival is on the 3rd day of the 5th lunar month.', 'It was rebuilt in 2018 in the old style.'],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_baroi',
    name: 'Miếu Bà Roi',
    sub: 'Người con gái báo tin giặc',
    area: 'Thôn Đông An Vĩnh, Đảo Lớn',
    intro: 'Miếu thờ cô gái Phạm Tiên Điều, thường gọi là nàng Roi, người chạy báo tin giặc cướp biển và mất khi '
        'còn trẻ. Miếu còn có tên Trinh Tịnh Đường.',
    facts: ['Đây là ngôi miếu duy nhất ở tỉnh Quảng Ngãi thờ một người phụ nữ có thật.'],
    tips: [templeTip, askKeeperTip],
    aliases: ['Bà Roi', 'nàng Roi', 'Phạm Tiên Điều', 'Trinh Tịnh Đường'],
    group: SightGroup.temple,
    sources: [SightSource.book('584–585')],
    english: SightEnglish(
      name: 'Bà Roi Shrine',
      sub: 'The girl who warned them',
      area: 'Đông An Vĩnh village, main island',
      intro: 'This shrine honors Phạm Tiên Điều, called Miss Roi, a young woman who ran to warn the village of '
          'pirates and lost her life.',
      facts: ['It is the only shrine in Quảng Ngãi province for a woman who really lived.'],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_thienyana_av',
    name: 'Dinh Bà Thiên Y A Na, An Vĩnh',
    sub: 'Dưới chân núi Hòn Tai',
    area: 'Xóm họ Đặng, thôn Tây An Vĩnh, dưới chân núi Hòn Tai',
    intro: 'Dinh thờ Bà Thiên Y A Na, còn gọi là Bà Chúa Ngọc, và hai người con. Dinh nằm trên gò đá cao, sát '
        'chân núi Hòn Tai, ngay cạnh Dinh Ông.',
    facts: ['Hai làng An Vĩnh và An Hải đều có dinh thờ Bà Thiên Y A Na.'],
    tips: [templeTip, askKeeperTip],
    aliases: ['Thiên Y A Na', 'Bà Chúa Ngọc', 'Dinh Bà'],
    group: SightGroup.temple,
    heritage: Heritage.provincial,
    listedIn: 2014,
    sources: [SightSource.book('465–466, 510–513')],
    english: SightEnglish(
      name: 'Shrine of Thiên Y A Na, An Vĩnh',
      sub: 'At the foot of Hòn Tai',
      area: 'Đặng family hamlet, Tây An Vĩnh village, at the foot of Hòn Tai',
      intro: 'This shrine honors the goddess Thiên Y A Na, also called Bà Chúa Ngọc, and her two sons. It stands '
          'on a high rocky mound at the foot of Hòn Tai, right next to Dinh Ông.',
      facts: ['Both An Vĩnh and An Hải have shrines to Thiên Y A Na.'],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_dinhong',
    name: 'Dinh Ông',
    sub: 'Thờ thần sấm sét',
    area: 'Dưới chân núi Hòn Tai, sát Dinh Bà, thôn Tây An Vĩnh',
    intro: 'Dinh Ông thờ các vị thần sấm sét và thần lửa, nằm trên gò đá cao ngay cạnh Dinh Bà. Có lẽ vì ở cạnh '
        'Dinh Bà nên người dân gọi là Dinh Ông.',
    facts: ['Sau dinh có tảng đá hình lưỡi cày, người dân gọi là lưỡi rồng.'],
    tips: [templeTip, askKeeperTip],
    aliases: ['dinh Ông Tây An Vĩnh', 'thần sấm sét'],
    group: SightGroup.temple,
    sources: [SightSource.book('513–514')],
    english: SightEnglish(
      name: 'Dinh Ông Shrine',
      sub: 'For the god of thunder',
      area: 'At the foot of Hòn Tai, next to the Dinh Bà shrine, Tây An Vĩnh village',
      intro: 'Dinh Ông honors the gods of thunder, lightning and fire. It stands on a high rocky mound next to '
          'Dinh Bà. "Bà" means lady and "Ông" means lord, so people probably named the two as a pair.',
      facts: ['Behind it is a rock like a plow blade, which people call the dragon\'s tongue.'],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_thienyana_ah',
    name: 'Đền Thiên Y A Na, An Hải',
    sub: 'Giữa rừng Dinh',
    area: 'Xóm Trung Yên, thôn Đông An Hải, Đảo Lớn',
    intro: 'Người Chăm xưa thờ nữ thần Pô Inư Nagar, Mẹ Xứ Sở, ở đây. Khi người Việt ra đảo, họ tiếp tục thờ và '
        'gọi Bà là Thiên Y A Na. Quanh đền là vùng gò đồi nhiều cây cổ thụ, người dân gọi là rừng Dinh.',
    facts: [
      'Tượng Bà cao khoảng 0,6 m, tạc từ gỗ mít lâu năm.',
      'Lúc đầu đền lợp tranh. Đền có dáng như ngày nay từ năm 1944.',
    ],
    tips: [templeTip, askKeeperTip],
    aliases: ['Pô Inư Nagar', 'rừng Dinh', 'Dinh Bà Trung Yên', 'Bà Trời'],
    group: SightGroup.temple,
    heritage: Heritage.provincial,
    listedIn: 2006,
    sources: [SightSource.book('510–512')],
    english: SightEnglish(
      name: 'Temple of Thiên Y A Na, An Hải',
      sub: 'In an old forest',
      area: 'Trung Yên hamlet, Đông An Hải village, main island',
      intro: 'The Cham people once worshiped the goddess Pô Inư Nagar, the mother of the land, here. Vietnamese '
          'settlers kept the custom and call her Thiên Y A Na. The hill around the temple is full of very old '
          'trees.',
      facts: [
        'Her statue is about 0.6 m high, carved from old jackfruit wood.',
        'The temple first had a thatched roof. It has looked as it does now since 1944.',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_thannong',
    name: 'Miếu Thần Nông',
    sub: 'Thờ thần nghề nông',
    area: 'Xóm Trung Yên, thôn Đông An Hải, dưới chân núi Thới Lới',
    intro: 'Thần Nông là vị thần dạy người ta cày cấy. Ở hòn đảo sống nhờ hành tỏi, ngôi miếu nhỏ dưới chân núi '
        'Thới Lới này nhắc rằng Lý Sơn không chỉ có nghề biển.',
    facts: ['Miếu dựng khoảng năm 1848, đầu thời vua Tự Đức.'],
    tips: [templeTip, askKeeperTip],
    aliases: ['Thần Nông', 'Tiên Nông Miếu'],
    group: SightGroup.temple,
    sources: [SightSource.book('524')],
    english: SightEnglish(
      name: 'Thần Nông Shrine',
      sub: 'For the god of farming',
      area: 'Trung Yên hamlet, Đông An Hải village, at the foot of Thới Lới',
      intro: 'Thần Nông is the god who taught people to farm. On an island that lives from onions and garlic, '
          'this small shrine at the foot of Thới Lới is a reminder that Lý Sơn is not only about the sea.',
      facts: ['It was built around 1848, early in the reign of Emperor Tự Đức.'],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_tamtoa',
    name: 'Dinh Tam Tòa',
    sub: 'Mái chạm tứ linh',
    area: 'Thôn Tây An Hải, Đảo Lớn',
    intro: 'Dinh Tam Tòa dựng vào thời vua Gia Long, đầu thế kỷ 19, và còn giữ dáng kiến trúc cổ. Mái đắp nổi '
        'long, lân, quy, phụng, cửa gỗ chạm trổ tinh xảo, cổng tam quan hai tầng.',
    facts: ['Dựng trong khoảng năm 1802 đến năm 1820.', 'Trong dinh có 7 bức hoành phi khảm xà cừ.'],
    tips: [templeTip, askKeeperTip],
    aliases: ['Tam Tòa'],
    group: SightGroup.temple,
    heritage: Heritage.provincial,
    listedIn: 2006,
    sources: [SightSource.book('485, 520')],
    english: SightEnglish(
      name: 'Dinh Tam Tòa Shrine',
      sub: 'Finely carved roofs',
      area: 'Tây An Hải village, main island',
      intro: 'Dinh Tam Tòa was built under Emperor Gia Long in the early 19th century and keeps its old style. A '
          'dragon, a unicorn, a turtle and a phoenix decorate the roof. The wooden doors are finely carved, and '
          'the gate has two levels.',
      facts: ['It was built between 1802 and 1820.', 'Inside are 7 panels with mother-of-pearl.'],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_langchanh',
    name: 'Lăng Chánh',
    sub: 'Lăng cá Ông ở Bến Đình',
    area: 'Xóm Bến Đình, thôn Đông An Vĩnh',
    intro: 'Lăng Chánh là lăng thờ cá Ông chính của vạn chài An Vĩnh, có từ thời vua Minh Mạng. "Chánh" nghĩa là '
        'chính. Lăng nằm ở xóm Bến Đình, ngay cạnh đình làng An Vĩnh.',
    facts: ['Khuôn viên rộng 970 m². Lăng có dáng như ngày nay từ năm 1997.'],
    tips: [templeTip, askKeeperTip],
    group: SightGroup.temple,
    heritage: Heritage.provincial,
    listedIn: 2006,
    sources: [SightSource.book('470–472, 521–522')],
    english: SightEnglish(
      name: 'Lăng Chánh Whale Temple',
      sub: 'An old whale temple',
      area: 'Bến Đình, Đông An Vĩnh village',
      intro: 'Lăng Chánh is the main whale temple of the An Vĩnh fishermen, from the time of Emperor Minh Mạng. '
          '"Chánh" means main. It stands right next to An Vĩnh Communal House.',
      facts: ['The grounds cover 970 m². It has looked as it does now since 1997.'],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_langthu',
    name: 'Lăng Thứ',
    sub: 'Lăng cá Ông thứ hai',
    area: 'Xóm Bến Ngoài, gần Âm Linh Tự',
    intro: 'Lăng Thứ thờ cá Ông, nằm ở xóm Bến Ngoài, cách Âm Linh Tự vài trăm mét. Trong lăng giữ rất nhiều '
        'xương cá Ông.',
    facts: ['Lăng có từ thời vua Minh Mạng.'],
    tips: [templeTip, askKeeperTip],
    group: SightGroup.temple,
    sources: [SightSource.book('525–526')],
    english: SightEnglish(
      name: 'Lăng Thứ Whale Temple',
      sub: 'The second whale temple',
      area: 'Bến Ngoài hamlet, near Âm Linh Tự',
      intro: 'Lăng Thứ is a whale temple in Bến Ngoài hamlet, a few hundred meters from Âm Linh Tự. It keeps a '
          'great many whale bones.',
      facts: ['It dates from the time of Emperor Minh Mạng.'],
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
    facts: ['Lăng có hai nhà bằng gỗ kiểu cổ, bên trong giữ xương cá Ông.'],
    tips: [templeTip, askKeeperTip],
    aliases: ['Lăng Cồn Ngoài'],
    group: SightGroup.temple,
    sources: [SightSource.book('526–527')],
    english: SightEnglish(
      name: 'Lăng Cồn Whale Temple',
      sub: 'Beside a big sand dune',
      area: 'Cồn hamlet, Tây An Vĩnh village, by the sea',
      intro: 'Lăng Cồn has been a whale temple since the time of Emperor Minh Mạng. It stands by the sea next to '
          'a large sand dune, and "cồn" means dune.',
      facts: ['It has two old-style wooden halls, with whale bones inside.'],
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
    facts: ['Lăng dựng khoảng năm 1952, được trùng tu lớn năm 2005.'],
    tips: [templeTip, askKeeperTip],
    aliases: ['Lân Xóm', 'dinh Ghe Phụng'],
    group: SightGroup.temple,
    sources: [SightSource.book('485, 525')],
    english: SightEnglish(
      name: 'Lăng Cồn Trong Temple',
      sub: 'Whale god and five goddesses',
      area: 'The shore of Tây An Vĩnh village',
      intro: 'Lăng Cồn Trong is rare on the island: one temple for both the whale and the five goddesses of the '
          'elements.',
      facts: ['It was built around 1952 and largely repaired in 2005.'],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_amhon',
    name: 'Dinh Âm Hồn',
    sub: 'Tưởng nhớ người đi biển',
    area: 'Xóm Bến Đình, bên bãi Kiều Kiều',
    intro: 'Dinh Âm Hồn, còn gọi là chùa Âm Hồn, thờ những người đi biển của vạn Vĩnh Thạnh không có dịp trở về. '
        'Dinh nằm dưới bóng cây cổ thụ, trước mặt là bãi Kiều Kiều.',
    facts: ['Dinh có muộn nhất từ những năm 1820.'],
    tips: [templeTip, askKeeperTip],
    aliases: ['chùa Âm Hồn', 'bãi Kiều Kiều'],
    group: SightGroup.temple,
    sources: [SightSource.book('524–525, 583–584')],
    english: SightEnglish(
      name: 'Dinh Âm Hồn Shrine',
      sub: 'For those lost at sea',
      area: 'Bến Đình hamlet, by Kiều Kiều beach',
      intro: 'Dinh Âm Hồn honors the fishermen of the Vĩnh Thạnh guild who never came home. It stands in the '
          'shade of old trees, facing Kiều Kiều beach.',
      facts: ['It dates from the 1820s at the latest.'],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_vinhhoa',
    name: 'Lân Vĩnh Hòa (Dinh Chàm)',
    sub: 'Hồ nước ngọt sát biển',
    area: 'Thôn Đông An Vĩnh, Đảo Lớn',
    intro: 'Lân là nơi thờ chung của một xóm. Lân Vĩnh Hòa thờ Bà Thiên Y A Na, còn có tên Dinh Chàm. Có thể đây '
        'vốn là nơi thờ của người Chăm, người Việt đến sau tiếp tục gìn giữ.',
    facts: ['Lễ chính: ngày 25 tháng 2 âm lịch.', 'Dựng khoảng những năm 1830, được xây lại năm 2021.'],
    tips: [templeTip, askKeeperTip],
    aliases: ['Vĩnh Hòa', 'Dinh Chàm', 'dinh Bà Lồi', 'lân Ghe Liên'],
    group: SightGroup.temple,
    heritage: Heritage.provincial,
    listedIn: 2017,
    sources: [SightSource.book('484, 514–516')],
    english: SightEnglish(
      name: 'Lân Vĩnh Hòa Shrine (Dinh Chàm)',
      sub: 'A freshwater pool by the sea',
      area: 'Đông An Vĩnh village, main island',
      intro: 'A lân is the shared shrine of a hamlet. Lân Vĩnh Hòa honors Thiên Y A Na and is also called Dinh '
          'Chàm. It may once have been a Cham place of worship that Vietnamese settlers kept alive.',
      facts: [
        'The main festival is on the 25th of the 2nd lunar month.',
        'It was built around the 1830s and rebuilt in 2021.',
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
        'Tai, thuộc xóm Bến Đình.',
    facts: ['Khuôn viên rộng 1.339 m². Lần sửa gần nhất là năm 2002.'],
    tips: [templeTip, askKeeperTip],
    aliases: ['Vĩnh Lộc', 'dinh Dồi'],
    group: SightGroup.temple,
    heritage: Heritage.provincial,
    listedIn: 2014,
    sources: [SightSource.book('514')],
    english: SightEnglish(
      name: 'Lân Vĩnh Lộc Shrine',
      sub: 'On a rocky hill by Hòn Tai',
      area: 'Bến Đình hamlet, Đông An Vĩnh village, at the foot of Hòn Tai',
      intro: 'Lân Vĩnh Lộc is a hamlet shrine to the goddess Thiên Y A Na. It stands on a high rocky hill at the '
          'foot of Hòn Tai.',
      facts: ['The grounds cover 1,339 m². It was last repaired in 2002.'],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_tanthanh',
    name: 'Lân Tân Thành',
    sub: 'Dưới bóng cây bàng phễu',
    area: 'Xóm Vò Vò, thôn Tây An Vĩnh',
    intro: 'Lân Tân Thành thờ Bà Bạch, một trong năm nữ thần Ngũ Hành. Phía bắc lân có cây bàng phễu rất lớn, '
        'tán che cả ngôi lân, nên người dân quen gọi là dinh Bàng Phễu.',
    facts: ['Lân giữ đầu và đuôi thuyền Phụng của làng An Vĩnh.'],
    tips: [templeTip, askKeeperTip],
    aliases: ['Tân Thành', 'dinh Bàng Phễu', 'Bà Bạch'],
    group: SightGroup.temple,
    sources: [SightSource.book('466, 484, 527')],
    english: SightEnglish(
      name: 'Lân Tân Thành Shrine',
      sub: 'In the shade of a great tree',
      area: 'Vò Vò hamlet, Tây An Vĩnh village',
      intro: 'Lân Tân Thành honors Bà Bạch, one of the five goddesses of the elements. A huge old tree on the '
          'north side covers the whole shrine with its shade.',
      facts: ['The head and tail of the Phoenix boat of An Vĩnh are kept here.'],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
];

const pagodaNews = SightSource('VnExpress: Chùa không sư ở đảo Lý Sơn (7/2026)',
    'https://vnexpress.net/chua-khong-su-o-dao-ly-son-5099565.html',
    'VnExpress: The pagoda without monks, July 2026 (in Vietnamese)');
