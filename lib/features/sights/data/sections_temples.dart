import 'sight_sections.dart';

/// Nội dung đọc thêm của đình, chùa, dinh, lăng.
const templeSections = <String, SightMore>{
  'sight_chuaduc': SightMore([
    SightSection(
      SightTopic.story,
      'Người xưa kể hang này vốn là hang cọp. Về sau có nhà sư tới, mở rộng lòng hang rồi lập chùa.\nNăm 1972, '
      'chùa chuyển về nơi mới, nay là Tịnh xá Ngọc Đức. Chùa cũ bị bỏ không một thời gian dài. Rồi người trong '
      'làng tự sửa sang và thờ cúng trở lại, và nơi này dần thành ngôi chùa đông khách viếng.',
      'People say this was once a tiger\'s cave. Then a monk came, made it wider and founded the temple.\nIn '
      '1972 the temple moved to a new place, now called Ngọc Đức. The old one stood empty for a long time. Then '
      'people of the village repaired it and began to worship here again, and it slowly became a temple with '
      'many visitors.',
    ),
    SightSection(
      SightTopic.worship,
      'Chùa có ba am thờ: một am ở chân núi, hai am ở lưng chừng núi. Động chính là nơi được xem linh thiêng '
      'nhất, thờ Phật Tổ Như Lai, Địa Tạng Bồ Tát và vị tổ khai sơn, tức người lập chùa. Ánh sáng chỉ lọt vào '
      'qua khe đá nên trong động lúc nào cũng mờ ảo.\nCác lễ lớn do sư từ những chùa khác tới làm.',
      'The temple has three small shrines, one at the foot of the mountain and two halfway up. The main cave is '
      'seen as the most sacred. It honors Shakyamuni Buddha, the Bodhisattva Kshitigarbha and the founder of the '
      'temple. Light comes in only through cracks in the rock, so the cave is always dim.\nMonks from other '
      'temples lead the big ceremonies.',
    ),
    SightSection(
      SightTopic.see,
      'Cổng chùa có gác mái phía trên, kiểu "cổ lâu" hay gặp ở các chùa miền Trung. Từ chỗ tượng Quan Âm, bạn '
      'nhìn thẳng ra biển. Chùa khá vắng khách nên yên tĩnh, hợp với người muốn ngồi nghỉ và ngắm biển.',
      'The gate has a small roofed upper floor, a style often seen at temples in central Vietnam. From the '
      'statue of Quan Âm you look straight out to sea. The temple is rarely crowded, so it is a calm place to '
      'rest and watch the water.',
    ),
  ]),
  'sight_dinhanhai': SightMore([
    SightSection(
      SightTopic.worship,
      'Nhà trong cùng thờ Tam phủ, tức ba cõi trời, đất và nước, cùng năm vị tiên nương và những người mở đất. '
      'Ông Bùi Tá Hán, người có công với vùng Quảng Ngãi thời xưa, có miếu thờ riêng trong khu đình.\nMùng 3 Tết '
      'có lễ động thổ, ngày 20 tháng 2 âm lịch là lễ khao lề và giỗ các vị mở đất.',
      'The inner hall honors the three realms of heaven, earth and water, five fairies and the first settlers. '
      'Bùi Tá Hán, who served the Quảng Ngãi region long ago, has his own small shrine on the grounds.\nThere is '
      'a ground-breaking ceremony on the 3rd day of Tết. The 20th day of the 2nd lunar month is the day for the '
      'Hoàng Sa sailors and the founders.',
    ),
    SightSection(
      SightTopic.see,
      'Hai con nghê ngồi ở cột trước, khắp mình cẩn mảnh sành sứ. Trên cửa có "mắt cửa", hai núm gỗ tròn mà '
      'người xưa tin là canh giữ ngôi nhà. Khung nhà bằng gỗ, dựng theo kiểu nhà rường miền Trung.\nChung quanh '
      'là cả một cụm: lăng cá Ông của vạn An Phú, nhà thờ bảy họ mở đất, nghĩa tự thờ người không ai hương khói, '
      'miếu Thành hoàng và miếu Ông Quỷ. Đi bộ là xem được hết.',
      'Two guardian animals called nghê sit on the front columns, covered in pieces of broken china. Look for '
      'the "door eyes", two round wooden knobs that people believed watch over the house. The frame is wood, in '
      'the style of old houses of central Vietnam.\nAround it is a whole group: the whale temple of the An Phú '
      'guild, the shrine of the seven founding families, a shrine for souls with no family, and those of the '
      'village god and Ông Quỷ. You can see them all on foot.',
    ),
    SightSection(
      SightTopic.festival,
      'Hội đua thuyền tứ linh đã có hơn 200 năm. Mỗi làng có bốn thuyền dài 7–8 m: Long, Lân, Quy, Phụng, mỗi '
      'thuyền 20–25 tay chèo. Mùng 8 Tết, thuyền của hai làng An Hải và An Vĩnh đua chung. Hội là di sản văn hóa '
      'phi vật thể quốc gia từ năm 2020.\nChiều mùng 7 Tết, An Hải còn có hội dồi bòng. Hai phe trai tráng tranh '
      'một quả bưởi to, tức quả bòng, rồi ném vào sọt tre treo trên cột cao chừng 4 m của phe mình.',
      'The boat race is more than 200 years old. Each village has four boats 7–8 m long, the dragon, unicorn, '
      'turtle and phoenix, with 20–25 rowers each. On the 8th day of Tết the boats of An Hải and An Vĩnh race '
      'together. The race has been national intangible heritage since 2020.\nOn the afternoon of the 7th, An Hải '
      'also plays dồi bòng. Two teams of young men fight for a large pomelo and throw it into their own bamboo '
      'basket on a pole about 4 m high.',
    ),
  ], sources: [raceNews, portalHeritage, borderStory]),
  'sight_langtan': SightMore([
    SightSection(
      SightTopic.story,
      '"Tân" nghĩa là mới: đây là lăng thứ ba của vạn chài, sau Lăng Chánh và Lăng Thứ. Lăng dựng khoảng năm '
      '1860, thời vua Tự Đức. Năm 1903 lăng được sửa sau một trận bão. Năm 2002, vì biển lấn dần vào bờ, cả ngôi '
      'lăng được dời tới chỗ hiện nay.\nNgư dân kể rằng bộ xương nhỏ được rước về trước, vị "anh cả" lớn hơn về '
      'sau.',
      '"Tân" means new. This was the third whale temple of the fishing guild, after Lăng Chánh and Lăng Thứ. It '
      'was built around 1860, under Emperor Tự Đức. In 1903 it was repaired after a storm. In 2002, as the sea '
      'was eating away the shore, the whole temple was moved to its present place.\nFishermen say the smaller '
      'whale came first, and its "elder brother", the larger one, came later.',
    ),
    SightSection(
      SightTopic.worship,
      'Người đầu tiên thấy cá Ông chết dạt vào bờ được gọi là "trưởng tử", tức con trai cả, và để tang cá Ông 24 '
      'tháng như với cha mẹ. Cá Ông được chôn từ 3 đến 7 năm. Sau đó người ta rửa xương bằng rượu rồi đưa vào '
      'lăng thờ.\nHai bộ xương ở đây đều có tên. Bộ 22 m là Đồng Đình Đại Vương, bộ 18 m là Đức Ngư nhị vị tôn '
      'thần.',
      'The first person to find a dead whale on the shore is called its eldest son and mourns it for 24 months, '
      'as for a parent. The whale is buried for 3 to 7 years. Then people wash the bones in rice wine and bring '
      'them into the temple.\nBoth skeletons here have names. The 22 m one is Đồng Đình Đại Vương, and the 18 m '
      'one is Đức Ngư nhị vị tôn thần.',
    ),
    SightSection(
      SightTopic.see,
      'Bộ xương lớn có 50 đốt sống và 28 xương sườn, hộp sọ cao khoảng 4 m. Việc dựng lại hai bộ xương kéo dài '
      'từ năm 2019 đến 2022.\nĐừng bỏ qua ngôi lăng bên cạnh: khám thờ chạm rồng phụng, các trụ đỡ mái đẽo theo '
      'hình cánh dơi.',
      'The large skeleton has 50 vertebrae and 28 ribs, and its skull is about 4 m high. Putting the two '
      'skeletons back together took from 2019 to 2022.\nDo not miss the temple next to it: the altar is carved '
      'with dragons and phoenixes, and the roof supports are shaped like bat wings.',
    ),
  ], sources: [whaleTemple]),
  'sight_langdonghai': SightMore([
    SightSection(
      SightTopic.worship,
      'Chuyện kể rằng cá Ông vốn là mảnh áo của Phật Bà Quan Âm, thả xuống biển để cứu người. Khi thuyền gặp '
      'bão, cá Ông nổi lên dìu thuyền vào bờ. Vì vậy, thấy cá Ông dạt vào, ngư dân chôn cất và để tang như với '
      'người.\nMỗi lăng trên đảo giữ hàng chục bộ xương, bộ lâu nhất đã hơn 300 năm.',
      'The story says that the whale was once a piece of the robe of Quan Âm, dropped into the sea to save '
      'people. In a storm the whale comes up and guides the boat to shore. So when a whale is washed up, '
      'fishermen bury and mourn it like a person.\nEach whale temple on the island keeps dozens of skeletons. '
      'The oldest is more than 300 years old.',
    ),
    SightSection(
      SightTopic.see,
      'Mặt trước có ba cửa vòm bằng gỗ. Nhà trước và nhà chính nằm chung một mái chứ không tách rời. Trên nóc '
      'đắp hai con rồng chầu viên ngọc. Vào hậu cung bằng hai cửa nhỏ hai bên, các quách đựng xương nằm bên '
      'trái gian thờ.',
      'The front has three arched wooden doors. The front hall and the main hall share one roof instead of '
      'standing apart. Two dragons on the roof face a pearl. Two small side doors lead to the rear hall, where '
      'the bone caskets stand to the left of the altar.',
    ),
  ], sources: [whaleTemple]),
  'sight_thuylong': SightMore([
    SightSection(
      SightTopic.worship,
      'Bà được triều Nguyễn phong là Trung đẳng thần. Thờ Bà Thủy Long là một cách thờ Mẹ của người dân đảo, '
      'vốn vừa làm ruộng vừa đi biển. Ngư dân vạn An Phú, một phường nghề đi biển, đặc biệt gắn bó với dinh '
      'này.',
      'The Nguyễn court gave her a royal title. Honoring her is one form of the island\'s worship of mother '
      'goddesses, among people who both farm and fish. The fishermen of the An Phú guild feel especially close '
      'to this shrine.',
    ),
    SightSection(
      SightTopic.visit,
      'Hai mùa lễ chính là mùa xuân và mùa thu. Dinh, đình làng An Hải và Suối Chình nằm sát nhau, nên đi bộ '
      'một vòng là xem được cả ba.',
      'The two main ceremonies are in spring and autumn. The shrine, the An Hải communal house and Suối Chình '
      'are next to each other, so one short walk covers all three.',
    ),
  ]),
  'sight_chuayang': SightMore([
    SightSection(
      SightTopic.worship,
      'Người Việt ra đảo gặp những đền thờ người Chăm để lại và tiếp tục thờ các vị nữ thần ấy: Bà Chúa Yàng, Bà '
      'Chúa Lồi, Thiên Y A Na. Triều Nguyễn phong Bà Chúa Yàng là Trung đẳng thần.\nNgười dân kể Bà che chở cho '
      'cả người làm ruộng lẫn người đi biển.',
      'When the Vietnamese came to the island they found Cham temples and went on worshiping the goddesses '
      'there: Bà Chúa Yàng, Bà Chúa Lồi and Thiên Y A Na. The Nguyễn court gave Bà Chúa Yàng a rank among the '
      'gods.\nPeople say she protects both farmers and fishermen.',
    ),
    SightSection(
      SightTopic.see,
      'Dinh gồm ba nhà nối nhau, nhìn từ trên xuống giống chữ Tam, ba nét ngang, trong chữ Hán. Nhà trước có 8 '
      'cột gỗ, nơi đặt đầu và đuôi thuyền Long. Tượng Bà ở nhà trong cùng.\nTường rào bao quanh cả khu. Những '
      'cây đa, cây bàng trong sân làm nơi này mát quanh năm.',
      'The shrine has three halls in a row, like the three strokes of the Chinese character for "three". The '
      'front hall has 8 wooden columns and holds the head and tail of the Dragon boat. The statue is in the '
      'inner hall.\nA wall surrounds the grounds. The old trees in the yard keep it cool all year.',
    ),
  ]),
  'sight_dinhdun': SightMore([
    SightSection(
      SightTopic.story,
      'Khu đất cao này xưa rậm rạp và vắng vẻ. Khi thấy đầu rắn lạ và đụn đất nổi lên, dân làng mời thầy pháp '
      'tới hỏi xem là điềm gì. Vị thần nhập vào người đồng và tự xưng là U Linh Xà Nữ Vương, nghĩa là nữ vương '
      'rắn linh thiêng. Từ đó làng lập dinh thờ.',
      'This high ground was once thick with trees and lonely. When the strange snake head and the mound '
      'appeared, the villagers asked a priest what they meant. The goddess spoke through a medium and called '
      'herself U Linh Xà Nữ Vương, the sacred Snake Queen. So the village built a shrine for her.',
    ),
    SightSection(
      SightTopic.see,
      'Dinh nằm giữa bóng cây sộp và cây bàng cổ thụ, nên giữa trưa hè vẫn mát. Nhìn từ trên xuống, dinh giống '
      'chữ Đinh trong chữ Hán: một nhà nằm ngang, một nhà nằm dọc.\nNgười dân tin rắn là hiện thân của Bà. Gặp '
      'rắn quanh dinh, không ai đánh đuổi. Bạn cũng nên đi chậm và nhìn đường.',
      'The shrine lies in the shade of old fig and sea almond trees, so it is cool even at noon in summer. From '
      'above it looks like the letter T: one hall across and one behind it.\nPeople believe snakes are signs of '
      'the goddess, so nobody harms a snake near the shrine. Walk slowly and watch your step.',
    ),
  ]),
  'sight_thienyana_av': SightMore([
    SightSection(
      SightTopic.worship,
      'Thiên Y A Na là nữ thần được cả người Chăm và người Việt thờ. Người dân xem Bà là người mẹ đem lại mùa '
      'màng và cuộc sống no đủ. Trong dinh còn thờ những người mở đất và các vị thần trên đảo.',
      'Thiên Y A Na is a goddess of both the Cham and the Vietnamese. People see her as a mother who gives '
      'good harvests and enough to eat. The shrine also honors the first settlers and other gods of the island.',
    ),
    SightSection(
      SightTopic.festival,
      'Lễ trong năm, theo âm lịch: ngày 25 tháng 2 là lễ vía Bà, ngày 12 tháng 11 là lễ hoàn nguyện để tạ ơn, '
      'ngày 25 tháng Chạp lên phướn, tức treo dải cờ dài đón năm mới.\nTrong lễ vía, người chủ lễ dâng rượu ba '
      'lần, gọi là sơ hiến, á hiến và chung hiến.',
      'Ceremonies by the lunar calendar: the 25th of month 2 is the main festival of the goddess, the 12th of '
      'month 11 is a thanksgiving, and on the 25th of the last month a long banner is raised for the new '
      'year.\nAt the main festival the leader makes three offerings of wine, the first, the second and the '
      'last.',
    ),
  ]),
  'sight_thienyana_ah': SightMore([
    SightSection(
      SightTopic.story,
      'Người dân kể rằng Bà báo mộng cho biết có khúc gỗ mít quý ở Bình Hải, trong đất liền. Dân làng tìm đúng '
      'khúc gỗ ấy, đem về và mời thợ làng mộc Kim Bồng tạc tượng.\nTrước đền có con nghê đá vớt từ dưới biển '
      'lên, thuộc thời Minh bên Trung Quốc. Con còn lại của cặp nghê đặt ở chùa Vĩnh Ân. Cách đền khoảng 200 m '
      'còn nền cũ của miếu Bà Chúa Lồi và một giếng Chăm.',
      'People say the goddess came in a dream and told them of a fine piece of jackwood at Bình Hải on the '
      'mainland. They found it, brought it home and asked the carvers of Kim Bồng to make the statue.\nIn front '
      'stands a stone guardian animal pulled up from the sea, from the time of the Ming dynasty in China. Its '
      'partner is at the Vĩnh Ân pagoda. About 200 m away are the remains of the Bà Chúa Lồi shrine and a Cham '
      'well.',
    ),
    SightSection(
      SightTopic.worship,
      'Người dân còn gọi Bà là Bà Chúa Ngọc, Bà Chúa Tiên hay Thánh Mẫu. Triều Nguyễn phong Bà là Thượng đẳng '
      'thần, bậc cao nhất.\nHai mùa lễ chính là mùa xuân và mùa thu. Ngày 25 tháng 2 âm lịch là ngày vía Bà, '
      'cùng ngày với các dinh khác trên đảo.',
      'People also call her the Jade Lady, the Fairy Lady or the Holy Mother. The Nguyễn court gave her the '
      'highest rank of the gods.\nThe two main ceremonies are in spring and autumn. The 25th of lunar month 2 is '
      'her festival, on the same day as in other shrines on the island.',
    ),
    SightSection(
      SightTopic.see,
      'Bên đền có cây đa sộp hơn 300 năm tuổi, cao trên 25 m. Đây là Cây Di sản Việt Nam: lễ đón bằng công nhận '
      'được tổ chức tại gốc cây ngày 23/11/2026. Người dân quen gọi khu này là rừng Dinh.\nĐừng khắc chữ, bẻ '
      'cành hay giẫm lên rễ cây.',
      'Next to the temple stands a fig tree more than 300 years old and over 25 m tall. It is a Vietnam Heritage '
      'Tree: the certificate was presented under the tree on 23 November 2026. People call this place the Dinh '
      'forest.\nDo not carve the bark, break branches or step on the roots.',
    ),
  ], sources: [treeNews, treePortal]),
  'sight_tamtoa': SightMore([
    SightSection(
      SightTopic.worship,
      'Hậu cung thờ thần Bạch Mã Thái Giám, nghĩa là thần ngựa trắng, vị thần giữ làng của người An Hải. Trên '
      'bài vị, thần mang tước Thượng đẳng thần, bậc cao nhất ở Lý Sơn.\nNgư dân tin thần giúp ghe thuyền thuận '
      'gió. Người xưa kể: đêm rằm mà nghe tiếng vó ngựa trong sân đình, miếu là thần về, điềm lành cho cả làng.',
      'The rear hall honors Bạch Mã Thái Giám, the White Horse god who guards the village of An Hải. The tablet '
      'gives him the highest rank on Lý Sơn.\nFishermen believe he brings a good wind. Old people say that if '
      'you hear hooves in the temple yard on a full moon night, the god has come home, a good sign for the whole '
      'village.',
    ),
    SightSection(
      SightTopic.see,
      'Đi từ ngoài vào, hãy tìm lần lượt: hai con lân trên trụ, long mã trên bình phong, con dơi ở đầu hồi, cá '
      'chép ở máng nước và chim phượng ở hậu cung. Mỗi hình là một lời chúc: dơi là phúc, cá chép là nỗ lực '
      'thành công.\nNhà trong có ba gian thờ: giữa là Thái Giám, bên phải là Bà Thủy Long và Hồng Nương, bên '
      'trái là năm vị thần Ngũ Đức. Dinh cũng giữ thuyền Phụng của làng An Hải.',
      'As you walk in, look for these one by one: two unicorns on the pillars, a dragon horse on the screen, a '
      'bat on the gable, carp on the gutters and a phoenix on the inner hall. Each is a wish: the bat for luck, '
      'the carp for success after hard work.\nThe inner hall has three altars: Thái Giám in the middle, Bà Thủy '
      'Long and Hồng Nương on the right, and the five gods of Ngũ Đức on the left. The shrine also keeps the '
      'Phoenix boat of An Hải.',
    ),
  ], sources: [horseStory]),
  'sight_langchanh': SightMore([
    SightSection(
      SightTopic.worship,
      'Lăng là của vạn Vĩnh Thạnh, phường nghề của ngư dân xóm Bến Đình, làng An Vĩnh. Trong lăng còn giữ giấy '
      'tờ cũ, có cả lá đơn dân làng xin sửa lăng sau trận bão năm 1901.\nLễ xuống nghề mở đầu mùa biển. Lễ hoàn '
      'nguyện là lúc trở về tạ ơn cá Ông đã che chở.',
      'The temple belongs to the Vĩnh Thạnh guild, the fishermen of the Bến Đình neighborhood in An Vĩnh. It '
      'still keeps old papers, among them the request to repair it after the storm of 1901.\nOne ceremony opens '
      'the fishing season. Another, at the end, thanks the whale for its protection.',
    ),
    SightSection(
      SightTopic.see,
      'Lăng có ba nhà nối nhau. Trong cùng là nơi giữ các hòm đựng xương cá Ông. Phía đông có miếu thờ Bà Thủy '
      'Long. Đình làng An Vĩnh ở ngay bên cạnh.\nNên xem cùng Lăng Thứ và Lăng Tân, vì ba lăng cùng thuộc vạn '
      'Vĩnh Thạnh. Lăng Chánh là nơi thờ lâu đời nhất, còn Lăng Tân có hai bộ xương để xem.',
      'The temple has three halls in a row. The inner one keeps the boxes of whale bones. On the east side is a '
      'small shrine to Bà Thủy Long. The An Vĩnh communal house is right next door.\nSee it together with Lăng '
      'Thứ and Lăng Tân, as all three belong to the same fishing guild. Lăng Chánh is the oldest, and Lăng Tân '
      'has the two skeletons on show.',
    ),
  ]),
  'sight_vinhhoa': SightMore([
    SightSection(
      SightTopic.see,
      'Hồ nước trước lân là thứ không nơi nào khác trên đảo có. Hồ hình vuông, ở sát biển mà không cạn, không '
      'mặn. Có thể đây vốn là giếng người Chăm đào để lấy nước cho tàu thuyền ghé qua. Hai góc ngoài dựng hai '
      'trụ cao.\nBà Thiên Y A Na ngồi ở nhà trong cùng, cùng các bàn thờ Ngũ Hành và những người mở đất. Bên '
      'trái lân có miếu thờ cá Ông. Quanh sân là những cây bàng lâu năm.',
      'The pool in front is found nowhere else on the island. It is square and right by the sea, yet it never '
      'dries up or turns salty. It may have been a Cham well that gave water to passing ships. Two tall pillars '
      'stand at the outer corners.\nThiên Y A Na sits in the inner hall, with altars to the five goddesses and '
      'the first settlers. On the left is a small shrine to the whale god. Old sea almond trees stand around the '
      'yard.',
    ),
    SightSection(
      SightTopic.festival,
      'Các lễ khác, theo âm lịch: mùng 2 tháng 5 giỗ những người mở đất, ngày 29 tháng 9 giỗ thần Nam Hải, mùng '
      '6 tháng 11 tạ cầu an.\nTrước hội đua thuyền mùng 4 đến mùng 7 Tết, thuyền Lân của làng An Vĩnh làm lễ ở '
      'đây. Vì vậy lân còn có tên Lân Ghe Liên.',
      'Other ceremonies, by the lunar calendar: the 2nd of month 5 for the first settlers, the 29th of month 9 '
      'for the whale god, and the 6th of month 11 to give thanks.\nBefore the boat race on days 4 to 7 of Tết, '
      'the Unicorn boat of An Vĩnh has its ceremony here.',
    ),
  ]),
  'sight_vinhloc': SightMore([
    SightSection(
      SightTopic.worship,
      'Tượng Bà Thiên Y A Na đặt ở nhà trong cùng, hai bên có các cô, các cậu theo hầu. Nhà giữa có ngai thờ và '
      'hai con ngựa gỗ, bên cạnh thờ những người mở đất.\nNgoài trời có bàn thờ cho những linh hồn không người '
      'thân. Lễ của xóm gồm hai phần: lễ mời thần về, rồi tới lễ chính.',
      'The statue of Thiên Y A Na is in the inner hall, with young attendants on both sides. The middle hall has '
      'a throne and two wooden horses, and altars to the first settlers.\nOutside is an open-air altar for souls '
      'with no family. The ceremony of the hamlet has two parts: first people invite the goddess, then comes the '
      'main rite.',
    ),
    SightSection(
      SightTopic.see,
      'Đi theo lối giữa, bạn gặp tấm bình phong rồi hai trụ biểu, sau đó mới tới lân. Tấm bình phong che chắn để '
      'người ngoài không nhìn thẳng vào nơi thờ. Giữa nhà trước có một long đình, tức kiệu thờ chạm rồng.\nDinh '
      'Bà và Dinh Ông cũng nằm dưới chân núi Hòn Tai, có thể ghé cả ba trong một buổi.',
      'The middle path leads past a stone screen and two pillars before you reach the shrine. The screen keeps '
      'people from looking straight in. In the front hall stands a small carved dragon shrine.\nDinh Bà and Dinh '
      'Ông are also at the foot of Hòn Tai, so you can visit all three in one trip.',
    ),
  ]),
  'sight_dinhong': SightMore([
    SightSection(
      SightTopic.story,
      'Người xưa tin nơi này có thế đất như một con rồng nằm, đầu rồng là gò đá. Họ Dương chôn người nhà trên '
      'đầu rồng, rồi con cháu làm quan to. Cùng lúc ấy, họ Đặng ở quanh đó lại sa sút.\nHọ Đặng nhờ người gọi '
      'hồn hỏi nguyên do, biết chuyện thì bí mật dời hài cốt đi nơi khác. Sau đó họ dựng dinh thờ thần sấm sét '
      'trên gò đá để được che chở.',
      'People believed the land here had the shape of a lying dragon, with its head at the rocky mound. The '
      'Dương family buried one of their dead on the head, and their sons rose to high office. At the same time '
      'the Đặng family nearby grew poor.\nThe Đặng family asked a medium why. When they learned the reason they '
      'secretly moved the bones away. Then they built a shrine to the god of thunder on the mound to protect '
      'them.',
    ),
    SightSection(
      SightTopic.worship,
      'Gian giữa thờ các thần sấm, chớp và lửa. Hai bên thờ những người mở đất. Với người đi biển và làm ruộng, '
      'giông sét là mối lo lớn, nên họ cầu các thần này cho trời yên gió lặng.',
      'The middle altar is for the gods of thunder, lightning and fire. On both sides are altars to the first '
      'settlers. For people who fish and farm, storms are a great danger, so they ask these gods for calm '
      'weather.',
    ),
  ]),
  'sight_tanthanh': SightMore([
    SightSection(
      SightTopic.worship,
      'Ngũ Hành là năm nữ thần của kim, mộc, thủy, hỏa, thổ. Bà Bạch là thần của kim, màu trắng. Bàn thờ Bà ở '
      'gian giữa, hai bên có hàng đồ thờ và ngựa gỗ. Hai bàn thờ ngoài dành cho những người mở đất.',
      'The five goddesses stand for metal, wood, water, fire and earth. Bà Bạch is the goddess of metal, and her '
      'color is white. Her altar is in the middle, with ritual objects and wooden horses beside it. The two '
      'outer altars are for the first settlers.',
    ),
    SightSection(
      SightTopic.see,
      'Mặt trước đắp nổi rồng, phụng, kỳ lân, dơi, bình hoa và cá chép hóa rồng, trông rất sống động. Trong nhà '
      'giữa có ba hàng cột gỗ mít.\nNhớ đứng lùi ra để thấy trọn cây bàng phễu. Đừng khắc chữ hay bẻ cành.',
      'The front is covered with raised figures: dragons, a phoenix, a unicorn, bats, vases of flowers and a '
      'carp turning into a dragon. The middle hall has three rows of jackwood columns.\nStep back to see the '
      'whole tree. Please do not carve on it or break its branches.',
    ),
  ]),
  'sight_langthu': SightMore([
    SightSection(
      SightTopic.worship,
      'Cá Ông là cách ngư dân gọi cá voi với lòng kính trọng. Hậu cung là nơi thờ thần Nam Hải và giữ xương. Nhà '
      'ngoài thờ những người mở đất và các vị theo hầu.\nLăng Chánh, Lăng Thứ rồi Lăng Tân: tên gọi cho biết thứ '
      'tự dựng lăng của vạn chài An Vĩnh.',
      'Fishermen call the whale cá Ông, Lord Fish, out of respect. The inner hall honors the whale god and keeps '
      'the bones. The outer hall is for the first settlers and the attendants.\nLăng Chánh, Lăng Thứ and Lăng '
      'Tân mean first, second and new: the names tell the order in which the guild of An Vĩnh built them.',
    ),
    SightSection(
      SightTopic.visit,
      'Đi cùng Âm Linh Tự và cảng cá, vì ba nơi ở gần nhau. Sáng sớm bạn vừa xem được tàu về, vừa ghé lăng khi '
      'trời còn mát.',
      'See it together with Âm Linh Tự and the fishing port, as they are close to each other. In the early '
      'morning you can watch the boats come in and visit the temple while it is still cool.',
    ),
  ]),
  'sight_langcon': SightMore([
    SightSection(
      SightTopic.story,
      'Chuyện của lăng là chuyện một xóm chài giữ nơi thờ của mình. Bị buộc dời đi năm 1952, bà con dựng lăng '
      'mới ở Lân Xóm rồi rước cá Ông theo. Hết chiến tranh, họ trở về dựng lại lăng cũ mà không bỏ lăng mới. Vì '
      'vậy ngày nay có hai lăng: Cồn Ngoài và Cồn Trong.',
      'This is the story of a fishing hamlet that kept its place of worship. Forced to move in 1952, people '
      'built a new temple nearby and took the whale god with them. After the war they came back and rebuilt the '
      'old one, and kept the new one too. That is why there are two temples today, the outer and the inner.',
    ),
    SightSection(
      SightTopic.festival,
      'Mỗi năm vạn chài và chủ thuyền trong xóm làm lễ ở đây hai dịp chính: lễ xuống nghề, mở đầu mùa biển, và '
      'lễ lên nghề khi mùa biển kết thúc. Khách được đứng xem, hãy giữ yên lặng.',
      'Each year the guild and the boat owners of the hamlet hold two main ceremonies here, one to open the '
      'fishing season and one to close it. Visitors may watch. Please keep quiet.',
    ),
  ]),
  'sight_controng': SightMore([
    SightSection(
      SightTopic.worship,
      'Người đi biển thờ cá Ông để được che chở ngoài khơi. Người làm ruộng thờ Ngũ Hành để được mùa. Xóm này '
      'vừa chài lưới vừa trồng tỏi, nên hai tín ngưỡng ở chung một nhà.',
      'Fishermen worship the whale god for safety at sea. Farmers worship the five goddesses for a good harvest. '
      'This hamlet does both, so the two beliefs share one house.',
    ),
    SightSection(
      SightTopic.festival,
      'Trước hội đua thuyền đầu xuân, từ mùng 4 đến mùng 7 Tết, hai thuyền Phụng và Quy tới bơi trước lăng để '
      'chào thần, rồi mới đi đua. Đây là lúc đẹp nhất để đến xem.',
      'Before the spring boat race, on days 4 to 7 of Tết, the Phoenix and Turtle boats row in front of the '
      'temple to greet the gods, and only then go to race. This is the best time to come and watch.',
    ),
  ]),
  'sight_amhon': SightMore([
    SightSection(
      SightTopic.story,
      'Bãi Kiều Kiều gắn với chuyện ông Nguyễn Văn Tuất chống giặc Tàu Ô, tức cướp biển. Ông bị giặc bắt khi sa '
      'chân vào hố cát, và mất ở bãi này năm 53 tuổi. Người dân kể triều đình đã gửi lụa ra để tưởng thưởng lòng '
      'dũng cảm của ông.',
      'Kiều Kiều beach is tied to the story of Nguyễn Văn Tuất, who fought the pirates. They caught him when he '
      'fell into a hole in the sand, and he died on this beach at the age of 53. People say the court sent silk '
      'to honor his courage.',
    ),
    SightSection(
      SightTopic.worship,
      'Đời đi biển nhiều rủi ro, nhiều người mất mà không tìm thấy xác. Dinh là nơi chung để cả vạn chài thắp '
      'hương cho họ. Trên cửa có ba chữ Hán đắp nổi, đọc là "Âm Linh Tự". Vì vậy đừng nhầm với Âm Linh Tự thờ '
      'lính Hoàng Sa ở lân Vĩnh Lợi.',
      'Life at sea was dangerous, and many who died were never found. This is the place where the whole guild '
      'burns incense for them. Three raised characters over the door read "Âm Linh Tự". Do not confuse it with '
      'the larger Âm Linh Tự for the Hoàng Sa sailors.',
    ),
  ]),
  'sight_thannong': SightMore([
    SightSection(
      SightTopic.worship,
      'Bàn thờ giữa dành cho Thần Nông, hai bên thờ những người đi trước. Ngoài sân có ba bệ thờ, và ngoài cùng '
      'là tấm bình phong đắp hình con beo.',
      'The middle altar is for Thần Nông, and the two at the sides are for those who came before. Three stone '
      'altars stand in the yard, and outside is a screen with a raised leopard.',
    ),
    SightSection(
      SightTopic.visit,
      'Miếu cùng xóm Trung Yên với Đền Thiên Y A Na và rừng Dinh, nên có thể thăm cả hai trong một buổi. Quanh '
      'miếu là ruộng hành tỏi. Vào mùa, bạn sẽ thấy ngay vì sao người dân thờ vị thần này.',
      'The shrine is in the same hamlet as the Thiên Y A Na temple and its old wood, so you can visit both in '
      'one trip. Onion and garlic fields lie all around. In season you will see at once why people honor this '
      'god.',
    ),
  ]),
  'sight_baroi': SightMore([
    SightSection(
      SightTopic.story,
      'Ngày trước, giặc Tàu Ô hay vào đảo cướp bóc. Một hôm nàng Roi thấy giặc tràn lên bờ. Nàng vừa chạy vừa hô '
      'cho dân làng biết, rồi chạy tiếp ra biển báo cho cha và những người đàn ông ở đó.\nNàng vấp ngã và bị '
      'bắt, nhưng hốt cát ném vào mặt giặc rồi chạy thoát. Đến Vũng Thầy Tu, biết không còn sức, nàng nhảy xuống '
      'nước để giữ mình. Dân làng tìm thấy nàng trong dáng ngồi như Phật Bà, bèn lập miếu thờ.',
      'Pirates often raided the island in the past. One day Roi saw them come ashore. She ran and shouted to '
      'warn the village, then ran on to the sea to tell her father and the men there.\nShe fell and was caught, '
      'but she threw sand in their faces and got away. At a deep pool, with no strength left, she jumped into '
      'the water rather than be taken. The villagers found her sitting like Quan Âm and built this shrine.',
    ),
    SightSection(
      SightTopic.worship,
      'Người đi biển tin Bà linh thiêng, thường báo trước khi có gió bão. Vì vậy nhiều nhà thắp hương xin Bà che '
      'chở trước mỗi chuyến đi.\nPhần lớn đền miếu trên đảo thờ các vị thần. Miếu này thờ một người con của '
      'làng, nên với họ Phạm đây cũng là việc trong nhà. Hãy hỏi người trông miếu trước khi vào.',
      'Fishermen believe she warns them of storms, so many families burn incense here before a trip.\nMost '
      'shrines on the island are for gods. This one is for a daughter of the village, so for the Phạm family it '
      'is also a family matter. Please ask the keeper before you go in.',
    ),
  ]),
};
