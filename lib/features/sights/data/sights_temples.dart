import 'sight.dart';
import 'sights_nature.dart' show closureNews;

/// Đình, chùa, lăng cá Ông và các dinh thờ nữ thần.
const templeSights = <Sight>[
  Sight(
    id: 'sight_chuaduc',
    name: 'Chùa Đục',
    sub: 'Tượng Quan Âm nhìn ra biển',
    area: 'Sườn núi Giếng Tiền, thôn Tây An Vĩnh',
    intro: 'Chùa Đục, tên chữ là Đỉnh Liêm Tự, tựa lưng vào vách núi lửa và nhìn thẳng ra biển. Chùa gồm ba am thờ '
        'nằm trong hang đá tự nhiên. Người dân tin rằng Phật Bà Quan Âm từng ngự ở đây để che chở ngư dân.',
    facts: [
      'Chùa khởi công năm 2008, xây trong 2 năm. Đường lên men theo 139 bậc đá.',
      'Tượng Quan Âm trước chùa cao gần 30 m, đứng trên tòa sen trắng.',
      'Người dân tự lo nhang khói nên hay gọi đây là "chùa không sư".',
      'Đông nhất vào đầu năm, ngày rằm và mùng 1 âm lịch.',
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
    heritage: Heritage.provincial,
    listedIn: 2015,
    notice: 'Vách đá phía trên chùa có vết nứt lớn. Một số chỗ đã chặn lối, đường lên đỉnh Liêm Tự và miệng núi lửa '
        'đang đóng (báo chí, tháng 6 và 7/2026). Hãy làm theo biển báo.',
    sources: [
      pagodaNews,
      closureNews,
      handbook,
    ],
    english: SightEnglish(
      name: 'Chùa Đục (pagoda)',
      sub: 'A tall statue facing the sea',
      area: 'On the side of Giếng Tiền, Tây An Vĩnh village',
      intro: 'Chùa Đục, formally named Đỉnh Liêm Tự, leans against a volcanic cliff and looks straight out to sea. It '
          'has three shrines inside natural caves. People believe the goddess Quan Âm once stayed here to '
          'protect the fishermen.',
      facts: [
        'Work began in 2008 and took 2 years. The path up follows 139 stone steps.',
        'The statue of Quan Âm in front is almost 30 m tall and stands on a white lotus.',
        'Local people look after it themselves, so they call it "the pagoda without monks".',
        'It is busiest at New Year, at full moon and on the 1st day of the lunar month.',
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
    sub: 'Ngôi đình cổ từ 1820',
    area: 'Thôn Đông An Hải, Đảo Lớn',
    intro: 'Đình An Hải là một trong những ngôi đình tiêu biểu còn giữ dáng kiến trúc cổ ở Quảng Ngãi. Đây là nơi dân '
        'làng thờ thần, thờ các vị mở đất và tụ họp trong ngày lễ.',
    facts: [
      'Dựng năm 1820, theo kiểu nhà rường miền Trung: ba gian, hai chái, khung bằng gỗ.',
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
      handbook,
      SightSource('Trang tin Lý Sơn: Lễ hội đua thuyền tứ linh đầu xuân',
          'https://lyson.quangngai.gov.vn/danh-muc-cot-phai/tin-tuc/van-hoa-nghe-thuat/tung-bung-le-hoi-dua-thuyen-tu-linh-dau-xuan-o-dao-ly-son.html',
          'Lý Sơn website: the New Year boat races (in Vietnamese)'),
    ],
    english: SightEnglish(
      name: 'An Hải Communal House',
      sub: 'A village house from 1820',
      area: 'Đông An Hải village, main island',
      intro: 'An Hải is one of the best communal houses in Quảng Ngãi that still keeps its old style. Here people '
          'worship the village gods and the founders, and meet on festival days.',
      facts: [
        'It was built in 1820 in the style of central Vietnam, with a wooden frame.',
        'At New Year there is a boat race with four sacred animals, from the 4th to the 7th day of Tết.',
        'On the 24th day of the 12th lunar month, the village raises a tall bamboo pole to welcome Tết.',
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
      'Lý Sơn có 7 lăng thờ cá Ông.',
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
        'The skeletons are 22 m and 18 m long and almost 4 m high. They are about 250–300 years old.',
        'They hold a national record as the largest pair of restored whale skeletons on an island.',
        'The hall opened to visitors in 2022.',
        'Lý Sơn has 7 whale temples.',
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
      'Lăng dài 30 m, rộng 15 m, chia ba phần: tiền đường, chánh điện và hậu cung.',
      'Hậu cung có 16 cột gỗ. Hài cốt cá Ông được giữ bên cạnh gian thờ chính.',
      'Được tỉnh bảo vệ từ năm 1993.',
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
    sources: [handbook],
    english: SightEnglish(
      name: 'Lăng Đông Hải Whale Temple',
      sub: 'Where fishermen pray',
      area: 'Đông An Hải village, main island',
      intro: 'Lăng Đông Hải dates from the time of King Minh Mạng. Fishermen from An Hải come here to pray for safety '
          'before each season at sea. Dragons and phoenixes made of colorful pottery pieces decorate the gate.',
      facts: [
        'The temple is 30 m long and 15 m wide, with three parts: a front hall, a main hall and an inner shrine.',
        'The inner shrine has 16 wooden columns. Whale bones are kept next to the main altar.',
        'It has been protected by the province since 1993.',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_thuylong',
    name: 'Dinh Bà Thủy Long',
    sub: 'Thờ con gái Long Vương',
    area: 'Xóm Trung Hòa, thôn Đông An Hải',
    intro: 'Dinh nằm sát biển, cách đình An Hải vài chục mét. Người dân tin Bà Thủy Long là con gái Long Vương, hay dạo '
        'chơi trên biển và cứu ngư dân gặp nạn.',
    facts: [
      'Chủ thuyền thường làm lễ ở đây trước khi ra khơi và khi mùa cá kết thúc.',
      'Dinh có ba phần nối nhau: nhà tiền bái, chánh điện và hậu cung.',
      'Phía tây dinh là di chỉ khảo cổ Suối Chình.',
    ],
    tips: [templeTip, askKeeperTip],
    aliases: ['Bà Thủy Long', 'Thủy Long'],
    group: SightGroup.temple,
    heritage: Heritage.provincial,
    listedIn: 2015,
    sources: [handbook],
    english: SightEnglish(
      name: 'Shrine of Bà Thủy Long',
      sub: 'Daughter of the Sea King',
      area: 'Đông An Hải village, main island',
      intro: 'This shrine stands right by the sea, a short walk from the An Hải communal house. People believe Bà Thủy '
          'Long is the daughter of the Sea King. She travels over the waves and saves fishermen in danger.',
      facts: [
        'Boat owners make offerings here before they go to sea and when the fishing season ends.',
        'It has three connected parts: a front hall, a main hall and an inner shrine.',
        'The Suối Chình archaeological site is just to the west.',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_chuayang',
    name: 'Dinh Bà Chúa Yàng',
    sub: 'Bóng đa cổ thụ',
    area: 'Thôn Đông An Hải, Đảo Lớn',
    intro: 'Dinh thờ Dương Phi phu nhân, vị nữ thần che chở dân làng. Trong khuôn viên có cây đa, cây bàng hàng trăm năm '
        'tuổi, tỏa bóng mát quanh ngôi dinh cổ.',
    facts: [
      'Ban đầu dinh làm bằng tranh tre, vách đất. Năm 1951 dinh được xây lại.',
      'Đây là nơi diễn ra hội tế Bà và gắn với hội đua thuyền tứ linh.',
    ],
    tips: [templeTip, askKeeperTip],
    aliases: ['Bà Chúa Yàng', 'Chúa Yàng', 'Bà Yàng'],
    group: SightGroup.temple,
    heritage: Heritage.provincial,
    listedIn: 2015,
    sources: [handbook],
    english: SightEnglish(
      name: 'Shrine of Bà Chúa Yàng',
      sub: 'Under very old trees',
      area: 'Đông An Hải village, main island',
      intro: 'This shrine honors Lady Dương Phi, a goddess who protects the village. Banyan and sea almond trees, '
          'hundreds of years old, give shade around the old building.',
      facts: [
        'It was first made of bamboo, straw and earth, and rebuilt in 1951.',
        'A festival for the goddess takes place here, together with the boat races.',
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
      'Chuyện kể rằng một đầu rắn lạ hiện ra, rồi một đụn đất lớn nổi lên. Dân làng lập dinh thờ và gọi là Dinh Đụn.',
      'Nhiều cây quanh dinh đã vài trăm năm tuổi.',
    ],
    tips: [templeTip, askKeeperTip],
    group: SightGroup.temple,
    heritage: Heritage.provincial,
    listedIn: 2015,
    sources: [handbook],
    english: SightEnglish(
      name: 'Dinh Đụn Shrine',
      sub: 'The snake goddess',
      area: 'Đông An Vĩnh village, main island',
      intro: 'This shrine to a snake goddess stands on a mound among very old trees. Long ago the Cham people may have '
          'worshipped the sacred snake Naga here.',
      facts: [
        'A story says that a strange snake head appeared here, then a large mound of earth rose up. The '
            'villagers built a shrine and named it after the mound.',
        'Many of the trees around it are hundreds of years old.',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_thienyana_av',
    name: 'Dinh Bà Thiên Y A Na, An Vĩnh',
    sub: 'Lễ vía Bà tháng 2 âm lịch',
    area: 'Thôn Tây An Vĩnh, Đảo Lớn',
    intro: 'Dinh thờ Bà Thiên Y A Na và hai người con. Dinh ban đầu dựng ở Xóm Cồn vào thế kỷ 19, bị bom phá sập trong '
        'chiến tranh, sau đó dân làng An Vĩnh xây lại ở chỗ hiện nay.',
    facts: [
      'Lễ chính trong năm là lễ vía Bà, ngày 25 tháng 2 âm lịch.',
      'Ngày 25 tháng Chạp có lễ dựng phướn đón năm mới.',
    ],
    tips: [templeTip, askKeeperTip],
    aliases: ['Thiên Y A Na'],
    group: SightGroup.temple,
    heritage: Heritage.provincial,
    listedIn: 2014,
    sources: [handbook],
    english: SightEnglish(
      name: 'Shrine of Thiên Y A Na, An Vĩnh',
      sub: 'The mother goddess',
      area: 'Tây An Vĩnh village, main island',
      intro: 'This shrine honors the goddess Thiên Y A Na and her two children. It was first built at Xóm Cồn in the '
          '19th century and destroyed by bombs during the war. The people of An Vĩnh rebuilt it here.',
      facts: [
        'The main festival is on the 25th day of the 2nd lunar month.',
        'On the 25th day of the 12th lunar month, people raise a long flag to welcome the new year.',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
  Sight(
    id: 'sight_thienyana_ah',
    name: 'Đền Thiên Y A Na, An Hải',
    sub: 'Giữa rừng Dinh',
    area: 'Thôn Tây An Hải, Đảo Lớn',
    intro: 'Người Chăm xưa thờ nữ thần Pô Inư Nagar ở đây. Khi người Việt ra đảo, họ tiếp tục thờ và gọi Bà là Thiên Y A '
        'Na. Đền nằm trên gò đá cao, giữa khoảng rừng cổ thụ mà người dân gọi là rừng Dinh.',
    facts: [
      'Bờ kè trước đền xếp bằng đá bazan bọt lấy ngay trên đảo.',
      'Đền có kiến trúc ba nhà nối nhau, kiểu thời Nguyễn thế kỷ 19.',
    ],
    tips: [templeTip, askKeeperTip],
    aliases: ['Pô Inư Nagar', 'rừng Dinh'],
    group: SightGroup.temple,
    heritage: Heritage.provincial,
    listedIn: 2006,
    sources: [handbook],
    english: SightEnglish(
      name: 'Temple of Thiên Y A Na, An Hải',
      sub: 'In an old forest',
      area: 'Tây An Hải village, main island',
      intro: 'Long ago the Cham people worshipped the goddess Pô Inư Nagar here. Vietnamese settlers kept the tradition '
          'and called her Thiên Y A Na. The temple stands on a rocky mound in a small forest of very old trees.',
      facts: [
        'The wall in front is built of light volcanic rock from the island.',
        'It has three connected halls in the Nguyễn style of the 19th century.',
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
      'Nhà tiền tế có 4 cột cái và 18 cột quân bằng gỗ.',
      'Hậu cung lợp mái hai tầng, chia thành 8 mái nhỏ.',
      'Tường rào xếp bằng đá, rất dày.',
    ],
    tips: [templeTip, askKeeperTip],
    aliases: ['Tam Tòa'],
    group: SightGroup.temple,
    heritage: Heritage.provincial,
    listedIn: 2006,
    sources: [handbook],
    english: SightEnglish(
      name: 'Dinh Tam Tòa Shrine',
      sub: 'Finely carved roofs',
      area: 'Tây An Hải village, main island',
      intro: 'Dinh Tam Tòa was built under King Gia Long in the early 19th century. Come here if you like old buildings: '
          'the roofs carry dragons, unicorns, turtles and phoenixes, the wooden doors are finely carved, and the '
          'gate has two floors.',
      facts: [
        'The front hall has 4 large and 18 smaller wooden columns.',
        'The inner shrine has a double roof divided into 8 small roofs.',
        'The surrounding wall is built of stone and is very thick.',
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
      'Ban đầu lăng làm bằng tranh tre, vách đất. Năm 1901 lăng bị bão làm hư và được sửa lại.',
      'Các lễ trong năm: lễ xuống nghề, lễ hoàn nguyện và lễ vía thần Nam Hải.',
    ],
    tips: [templeTip, askKeeperTip],
    group: SightGroup.temple,
    heritage: Heritage.provincial,
    listedIn: 2006,
    sources: [handbook],
    english: SightEnglish(
      name: 'Lăng Chánh Whale Temple',
      sub: 'An old whale temple',
      area: 'Bến Đình, Đông An Vĩnh village',
      intro: 'Lăng Chánh is an old temple where the fishermen of An Vĩnh worship the whale. It dates from the time of King '
          'Minh Mạng. Before each fishing season, people hold a ceremony here.',
      facts: [
        'It was first made of bamboo, straw and earth. A storm damaged it in 1901 and it was repaired.',
        'Ceremonies mark the start of fishing, the end of the season and the day of the sea god.',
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
    aliases: ['Vĩnh Hòa', 'Dinh Chàm'],
    group: SightGroup.temple,
    heritage: Heritage.provincial,
    listedIn: 2017,
    sources: [handbook],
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
    sub: 'Trên gò đá, giữa cây cổ thụ',
    area: 'Xóm Vĩnh Lộc, Đảo Lớn',
    intro: 'Lân thờ các vị thần Ngũ Hành, nằm trên gò đá cao được xếp rất công phu. Chung quanh là những cây cổ thụ hàng '
        'trăm năm tuổi nên lúc nào cũng mát.',
    facts: [
      'Người trong xóm làm lễ vào mùa xuân, mùa thu và ngày vía Bà.',
    ],
    tips: [templeTip, askKeeperTip],
    aliases: ['Vĩnh Lộc'],
    group: SightGroup.temple,
    heritage: Heritage.provincial,
    listedIn: 2014,
    sources: [handbook],
    english: SightEnglish(
      name: 'Lân Vĩnh Lộc Shrine',
      sub: 'On a mound under old trees',
      area: 'Vĩnh Lộc neighborhood, main island',
      intro: 'This neighborhood shrine honors the gods of the five elements. It stands on a mound of carefully stacked '
          'stone. Trees that are hundreds of years old keep it cool all day.',
      facts: [
        'People hold ceremonies here in spring, in autumn and on the day of the goddess.',
      ],
      tips: [templeTipEn, askKeeperTipEn],
    ),
  ),
];

const pagodaNews = SightSource('VnExpress: Chùa không sư ở đảo Lý Sơn (7/2026)',
    'https://vnexpress.net/chua-khong-su-o-dao-ly-son-5099565.html',
    'VnExpress: The pagoda without monks, July 2026 (in Vietnamese)');
