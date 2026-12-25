import 'sight_sections.dart';

/// Nội dung đọc thêm của đình, chùa, dinh, lăng.
const templeSections = <String, SightMore>{
  'sight_chuaduc': SightMore([
    SightSection(
      SightTopic.worship,
      'Chùa có ba am thờ: một am ở chân núi, hai am ở lưng chừng núi. Động chính là nơi được xem linh thiêng '
      'nhất, thờ Phật Tổ Như Lai, Địa Tạng Bồ Tát và vị tổ khai sơn, tức người lập chùa. Ánh sáng chỉ lọt vào '
      'qua khe đá nên trong động lúc nào cũng mờ ảo.\nCác lễ lớn do sư từ những chùa khác tới làm.',
      'The temple has three small shrines, one at the foot of the mountain and two halfway up. The main cave '
      'is seen as the most sacred. It honors Shakyamuni Buddha, the Bodhisattva Kshitigarbha and the founder '
      'of the temple. Light comes in only through cracks in the rock, so the cave is always dim.\nMonks from '
      'other temples lead the big ceremonies.',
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
      'Đình thờ những người mở đất lập làng và nhiều vị thần. Ông Bùi Tá Hán và ông Mai Đình Dõng, hai người '
      'có công với vùng Quảng Ngãi thời xưa, cũng được thờ ở đây. Mùng 3 Tết có lễ động thổ, ngày 20 tháng 2 '
      'âm lịch có lễ giỗ các vị mở đất.',
      'The house honors the founders of the village and many gods. Bùi Tá Hán and Mai Đình Dõng, two men who '
      'served the Quảng Ngãi region long ago, are honored here too. A ceremony to open the ground is held on '
      'the 3rd day of Tết, and one for the founders on the 20th of lunar month 2.',
    ),
    SightSection(
      SightTopic.see,
      'Đình có ba nếp nhà nối nhau: thượng, trung và hạ. Nhà giữa được sửa năm 2019.\nChung quanh còn nhà thờ '
      'bảy họ mở đất, nghĩa tự thờ những người đã khuất không ai hương khói, dinh thờ nữ thần và lăng cá Ông. '
      'Đi bộ là xem được cả cụm.',
      'It has three halls, one behind another. The middle one was repaired in 2019.\nAround it stand the '
      'temple of the seven founding families, a shrine for the dead with no family, a shrine to a goddess and '
      'a whale temple. You can see them all on foot.',
    ),
    SightSection(
      SightTopic.festival,
      'Hội đua thuyền tứ linh là hội vui nhất đầu năm. Chiều mùng 3 Tết, dân làng đưa thuyền ra. Mùng 4 làm lễ '
      'rồi hạ thủy. Mùng 8, thuyền của hai làng An Hải và An Vĩnh đua chung. Người dân tin rằng thuyền Quy '
      'hoặc Phụng về nhất thì năm đó được mùa cá, thuyền Long hoặc Lân về nhất thì được mùa trên đồng.\nHội có '
      'từ gần 200 năm trước, là di sản văn hóa phi vật thể quốc gia từ năm 2020. Có năm đảo mở thêm hội vào '
      'dịp lễ: ngày 30/4/2026 có 8 thuyền, gần 200 tay chèo, đua hơn 6 km.',
      'The boat race of the four sacred animals is the happiest festival of the new year. On the afternoon of '
      'the 3rd day of Tết, the villagers bring the boats out. On the 4th day there is a ceremony and the boats '
      'go into the water. On the 8th day, the boats of An Hải and An Vĩnh race together. People believe that '
      'if the Turtle or the Phoenix wins, the year will be good for fishing, and if the Dragon or the Unicorn '
      'wins, it will be good for the fields.\nThe race is almost 200 years old and has been national '
      'intangible heritage since 2020. Some years there is an extra race on a holiday: on 30 April 2026, 8 '
      'boats with almost 200 rowers raced more than 6 km.',
    ),
  ], sources: [raceNews, portalHeritage, borderStory]),
  'sight_langtan': SightMore([
    SightSection(
      SightTopic.story,
      'Lăng dựng khoảng năm 1840, lúc đầu chỉ là nhà tranh vách nứa. Năm 1903, sau một trận bão, dân làng xây '
      'lại bằng vôi vữa cho chắc. Năm 2002, vì biển lấn dần vào bờ, cả ngôi lăng được dời tới chỗ hiện nay, '
      'lưng tựa núi Vòng Sỏi, mặt nhìn ra biển.',
      'The temple was built around 1840, at first only of thatch and bamboo. In 1903, after a storm, the '
      'villagers rebuilt it in lime and mortar. In 2002 the sea was eating into the shore, so the whole temple '
      'was moved to where it stands now, with Vòng Sỏi mountain behind it and the sea in front.',
    ),
    SightSection(
      SightTopic.worship,
      'Người đầu tiên thấy cá Ông chết dạt vào bờ được gọi là "trưởng tử", tức con trai cả. Người đó để tang '
      'cá Ông như để tang người thân: Báo Quảng Ngãi ghi 2 năm, cẩm nang Lý Sơn ghi 3 năm. Sau đó, xương được '
      'đưa vào lăng để thờ. Ngày giỗ là ngày cá Ông dạt vào bờ.\nHai bộ xương ở đây đều có tên. Bộ 22 m là '
      'Đồng Đình Đại Vương, bộ 18 m là Đức Ngư nhị vị tôn thần.',
      'The first person to find a dead whale on the shore is called its eldest son. That person mourns the '
      'whale like a member of the family: for 2 years according to the Quảng Ngãi newspaper, for 3 years '
      'according to the Lý Sơn handbook. Then the bones are brought into the temple. The memorial day is the '
      'day the whale came ashore.\nBoth skeletons here have names. The 22 m one is Đồng Đình Đại Vương, and '
      'the 18 m one is Đức Ngư nhị vị tôn thần.',
    ),
    SightSection(
      SightTopic.see,
      'Bộ xương lớn có 50 đốt sống và 28 xương sườn, hộp sọ cao khoảng 4 m. Việc dựng lại hai bộ xương kéo dài '
      'từ năm 2019 đến 2022.\nĐừng bỏ qua ngôi lăng bên cạnh: khám thờ chạm rồng phụng, các trụ đỡ mái đẽo '
      'theo hình cánh dơi.',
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
      'Dương Phi phu nhân được triều Nguyễn phong là Trung đẳng thần. Tên "Yàng" gợi nhớ tới lớp người Chăm '
      'từng sống trên đảo: trong tiếng Chăm, từ này chỉ thần linh.',
      'The Nguyễn court gave Lady Dương Phi a royal title. The name "Yàng" recalls the Cham people who once '
      'lived on the island: in their language the word means a god.',
    ),
    SightSection(
      SightTopic.see,
      'Dinh gồm hai phần nối nhau, nhìn từ trên xuống giống chữ Đinh trong chữ Hán: nhà tiền tế nằm ngang, hậu '
      'cung nằm dọc. Tường rào bao quanh cả khu. Những cây đa, cây bàng trong sân có thể già bằng chính ngôi '
      'dinh.',
      'The shrine has two parts that form a T: a wide front hall and a long rear hall. A wall surrounds the '
      'grounds. The banyan and almond trees in the yard may be as old as the shrine itself.',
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
      'Dinh nằm giữa bóng cây sộp và cây bàng cổ thụ, nên giữa trưa hè vẫn mát. Không gian rất yên. Đây là một '
      'trong nhiều nơi ở Lý Sơn mà tục thờ nữ thần của người Việt gặp tín ngưỡng của người Chăm xưa.',
      'The shrine stands in the shade of old fig and almond trees, so it is cool even at noon in summer, and '
      'very quiet. It is one of many places on Lý Sơn where the Vietnamese worship of goddesses meets the '
      'older beliefs of the Cham.',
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
      SightTopic.worship,
      'Người dân còn gọi Bà là Bà Chúa Ngọc, Bà Chúa Tiên hay Thánh Mẫu. Triều Nguyễn phong Bà là Thượng đẳng '
      'thần, bậc cao nhất.\nHai mùa lễ chính là mùa xuân và mùa thu. Ngày 25 tháng 2 âm lịch là ngày vía Bà, '
      'cùng ngày với các dinh khác trên đảo.',
      'People also call her the Jade Lady, the Fairy Lady or the Holy Mother. The Nguyễn court gave her the '
      'highest rank of the gods.\nThe two main ceremonies are in spring and autumn. The 25th of lunar month 2 '
      'is her festival, on the same day as in other shrines on the island.',
    ),
    SightSection(
      SightTopic.see,
      'Bên đền có cây đa sộp hơn 300 năm tuổi, cao trên 25 m. Đây là Cây Di sản Việt Nam: lễ đón bằng công '
      'nhận được tổ chức tại gốc cây ngày 23/11/2026. Người dân quen gọi khu này là rừng Dinh.\nĐừng khắc chữ, '
      'bẻ cành hay giẫm lên rễ cây.',
      'Next to the temple stands a fig tree more than 300 years old and over 25 m tall. It is a Vietnam '
      'Heritage Tree: the certificate was presented under the tree on 23 November 2026. People call this place '
      'the Dinh forest.\nDo not carve the bark, break branches or step on the roots.',
    ),
  ], sources: [treeNews, treePortal]),
  'sight_tamtoa': SightMore([
    SightSection(
      SightTopic.worship,
      'Hậu cung thờ thần Bạch Mã Thái Giám, nghĩa là thần ngựa trắng, vị thần giữ làng của người An Hải. Trên '
      'bài vị, thần mang tước Thượng đẳng thần, bậc cao nhất ở Lý Sơn.\nNgư dân tin thần giúp ghe thuyền thuận '
      'gió. Người xưa kể: đêm rằm mà nghe tiếng vó ngựa trong sân đình, miếu là thần về, điềm lành cho cả làng.',
      'The rear hall honors Bạch Mã Thái Giám, the White Horse god who guards the village of An Hải. The '
      'tablet gives him the highest rank on Lý Sơn.\nFishermen believe he brings a good wind. Old people say '
      'that if you hear hooves in the temple yard on a full moon night, the god has come home, a good sign for '
      'the whole village.',
    ),
    SightSection(
      SightTopic.see,
      'Đi từ ngoài vào, hãy tìm lần lượt: hai con lân trên trụ, long mã trên bình phong, con dơi ở đầu hồi, cá '
      'chép ở máng nước và chim phượng ở hậu cung. Mỗi hình là một lời chúc: dơi là phúc, cá chép là nỗ lực '
      'thành công.\nBên trái nhà tiền tế thờ Thành hoàng, bên phải thờ Bà Thủy Long và những người mở đất.',
      'From the gate inward, look for these one by one: two unicorns on the pillars, a dragon horse on the '
      'screen, a bat on the gable, carp on the gutters and a phoenix on the rear hall. Each is a wish: the bat '
      'stands for good fortune, the carp for success through effort.\nThe left side of the front hall honors '
      'the village god. The right side honors Lady Thủy Long and the first settlers.',
    ),
  ], sources: [horseStory]),
  'sight_langchanh': SightMore([
    SightSection(
      SightTopic.worship,
      'Lăng là của vạn Vĩnh Thạnh, phường nghề của ngư dân xóm Bến Đình, làng An Vĩnh. Trong lăng còn giữ giấy '
      'tờ cũ, có cả lá đơn dân làng xin sửa lăng sau trận bão năm 1901.\nLễ xuống nghề mở đầu mùa biển. Lễ '
      'hoàn nguyện là lúc trở về tạ ơn cá Ông đã che chở.',
      'The temple belongs to the Vĩnh Thạnh guild, the fishermen of the Bến Đình neighborhood in An Vĩnh. It '
      'still keeps old papers, among them the request to repair it after the storm of 1901.\nOne ceremony '
      'opens the fishing season. Another, at the end, thanks the whale for its protection.',
    ),
    SightSection(
      SightTopic.see,
      'Lăng có ba nếp nhà nối nhau: nhà trước, chánh điện và hậu cung. Nên xem cùng Lăng Tân, vì hai lăng cùng '
      'thuộc vạn Vĩnh Thạnh: Lăng Chánh là nơi thờ lâu đời, còn Lăng Tân có hai bộ xương để xem.',
      'It has three halls, one behind another: front, main and rear. Visit it together with Lăng Tân, as both '
      'belong to the same guild. Lăng Chánh is the old place of worship, and Lăng Tân has the two skeletons to '
      'see.',
    ),
  ]),
  'sight_vinhhoa': SightMore([
    SightSection(
      SightTopic.see,
      'Hồ nước trước lân là thứ không nơi nào khác trên đảo có. Hồ xây bằng vôi vữa và gạch, hai góc ngoài '
      'dựng hai trụ cao. Theo quan niệm xưa, nước tụ trước cửa thì khí lành cũng tụ lại, thần mới phù hộ được '
      'cho xóm.\nBà Thiên Y A Na ngồi ở hậu cung, cùng các bàn thờ Ngũ Hành, Hồng Nương Công chúa và những '
      'người mở đất. Lân cũng thờ cá Ông.',
      'No other place on the island has a pond like the one in front. It is built of brick and lime mortar, '
      'with two tall pillars at the outer corners. In the old belief, water that gathers at the door gathers '
      'good energy too, so that the gods can help the neighborhood.\nA statue of Thiên Y A Na stands in the '
      'rear hall, with altars to the Five Elements, to Princess Hồng Nương and to the first settlers. The '
      'whale is honored here too.',
    ),
    SightSection(
      SightTopic.festival,
      'Các lễ khác, theo âm lịch: ngày 16 tháng 5 giỗ những người mở đất, ngày 29 tháng 9 giỗ thần Nam Hải, '
      'ngày 6 tháng 11 tạ cầu an.\nTrước hội đua thuyền mùng 4 đến mùng 7 Tết, thuyền Lân của làng An Vĩnh làm '
      'lễ ở đây. Vì vậy lân còn có tên Lân Ghe Liên.',
      'Other ceremonies by the lunar calendar: the 16th of month 5 for the first settlers, the 29th of month 9 '
      'for the whale god, and the 6th of month 11 to give thanks for peace.\nBefore the boat race on the 4th '
      'to the 7th day of Tết, the Unicorn boat of An Vĩnh has its ceremony here.',
    ),
  ]),
  'sight_vinhloc': SightMore([
    SightSection(
      SightTopic.worship,
      'Ngũ Hành là năm vị nữ thần của kim, mộc, thủy, hỏa, thổ. Bà Thiên Y A Na cũng được thờ ở đây.\nLễ của '
      'xóm gồm hai phần: lễ nhập yết để mời thần về, rồi tới lễ chính.',
      'The Five Elements are five goddesses of metal, wood, water, fire and earth. Thiên Y A Na is honored '
      'here too.\nThe ceremony has two parts: first the gods are invited in, then comes the main rite.',
    ),
    SightSection(
      SightTopic.see,
      'Đi theo lối giữa, bạn gặp tấm bình phong rồi hai trụ biểu, sau đó mới tới lân. Tấm bình phong che chắn '
      'để người ngoài không nhìn thẳng vào nơi thờ. Lân có ba phần: tiền sảnh, nhà tiền tế và hậu cung.',
      'On the middle path you first meet a screen, then two pillars, and only then the shrine. The screen '
      'keeps people outside from looking straight at the altar. There are three parts: an entrance, a front '
      'hall and a rear hall.',
    ),
  ]),
};
