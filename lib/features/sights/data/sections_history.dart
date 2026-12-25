import 'sight.dart';
import 'sight_sections.dart';

/// Nội dung đọc thêm của dấu tích đội Hoàng Sa và đời sống trên đảo.
const historySections = <String, SightMore>{
  'sight_nhatrungbay': SightMore([
    SightSection(
      SightTopic.story,
      'Lê Quý Đôn, học giả thế kỷ 18, chép rằng đội Hoàng Sa có 70 người, lấy từ xã An Vĩnh. Mỗi năm họ nhận '
      'lương thực đủ 6 tháng, chèo 5 chiếc thuyền câu nhỏ, đi 3 ngày 3 đêm mới tới đảo. Họ thu nhặt đồ của '
      'những con tàu bị đắm, đồi mồi, hải sâm. Tháng 8 họ trở về, vào thành Phú Xuân ở Huế để nộp.\nHọ Đặng '
      'trên đảo giữ suốt 175 năm một tờ lệnh năm 1834 của triều đình về việc đi Hoàng Sa. Gia đình đã tặng tờ '
      'lệnh này cho Nhà nước.',
      'Lê Quý Đôn, a scholar of the 18th century, wrote that the Hoàng Sa team had 70 men, all from An Vĩnh. '
      'Each year they received food for 6 months, rowed 5 small fishing boats and needed 3 days and 3 nights '
      'to reach the islands. They collected goods from sunken ships, turtle shell and sea cucumbers. In the '
      '8th month they came back and handed these in at the citadel of Phú Xuân in Huế.\nFor 175 years the Đặng '
      'family on the island kept a court order from 1834 about a trip to Hoàng Sa. The family has given it to '
      'the State.',
    ),
    SightSection(
      SightTopic.see,
      'Nhà trưng bày có ba phòng. Phòng chính ở giữa bày hiện vật: ghe câu, ghe bầu, chiếu cói, dây mây, nẹp '
      'tre, thẻ tre, lu đựng nước. Cùng chỗ là các bản đồ xưa về vùng biển này, của Việt Nam và của nước '
      'ngoài.\nNhớ xem cả mặt sau tượng đài. Trên đó có câu chữ năm 1836, thời vua Minh Mạng, nói rằng vùng '
      'Hoàng Sa rất hiểm yếu, tức là rất quan trọng về vị trí.',
      'The museum has three rooms. The main one in the middle shows the objects: fishing boats, sedge mats, '
      'rattan cords, bamboo strips, bamboo tags and water jars. With them are old maps of these waters, from '
      'Vietnam and from other countries.\nDo not miss the back of the monument. It carries a line from 1836, '
      'under Emperor Minh Mạng, saying that the waters of Hoàng Sa are of great importance.',
    ),
    SightSection(
      SightTopic.visit,
      'Đi theo thứ tự này dễ hiểu nhất: Nhà trưng bày, Âm Linh Tự, rồi đình làng An Vĩnh. Ba nơi kể nối nhau '
      'một câu chuyện: người lính ra đi, người không trở về, và lễ tưởng nhớ họ.',
      'This order is the easiest to follow: the museum, Âm Linh Tự, then the An Vĩnh communal house. Together '
      'they tell one story: the men who left, those who never came back, and the ceremony that remembers them.',
    ),
  ], sources: [fleetWiki, borderStory]),
  'sight_amlinhtu': SightMore([
    SightSection(
      SightTopic.story,
      'Người dân kể rằng cai đội Phạm Quang Ảnh và đồng đội gặp bão rồi mất tích trên biển. Triều đình cho '
      'người ra đảo làm lễ gọi hồn. Một thầy pháp nặn 25 hình người bằng đất. Hình của ông Ảnh được chôn '
      'trước, sau đó tới 24 người lính. Từ đó, người Lý Sơn có tục đắp mộ gió cho người mất trên biển.',
      'People say that the captain Phạm Quang Ảnh and his men were lost at sea in a storm. The court sent '
      'people to the island to call their souls home. A priest shaped 25 figures from clay. The captain\'s was '
      'buried first, then those of 24 sailors. Since then, the people of Lý Sơn have made wind tombs for those '
      'lost at sea.',
    ),
    SightSection(
      SightTopic.see,
      'Nơi này có hai gian đền: một gian thờ thần Thượng Thiên Chúa Quỷ, một gian thờ cô hồn, tức những người '
      'đã khuất không ai hương khói. Mái được lợp ngói âm dương từ năm 1883. Nhà trước và các cửa vòm làm năm '
      '1956, cổng làm năm 1996.',
      'There are two shrines here: one to the Lord of Spirits, and one to lost souls, the dead with no family '
      'to care for them. The roof got its yin and yang tiles in 1883. The front hall and the arches date from '
      '1956, and the gate from 1996.',
    ),
    SightSection(
      SightTopic.festival,
      'Sáng ngày lễ khao lề, các họ trên đảo làm lễ rước những người lính đã khuất từ Âm Linh Tự về đình làng '
      'An Vĩnh. Tiếng trống, tiếng chiêng và tiếng ốc u vang suốt đường đi. Khách có thể đi theo sau đoàn, giữ '
      'yên lặng và nhường lối.',
      'On the morning of the big ceremony, the families of the island lead the souls of the lost sailors from '
      'Âm Linh Tự to the An Vĩnh communal house. Drums, gongs and conch shells sound all the way. Visitors may '
      'walk behind the line. Please keep quiet and leave room.',
    ),
  ], sources: [borderStory, fleetDay, vneGuide]),
  'sight_dinhanvinh': SightMore([
    SightSection(
      SightTopic.story,
      'Ngôi đình trải qua nhiều chuyện không may. Cướp biển, dân gian gọi là giặc Tàu Ô, đốt đình năm 1842. '
      'Đình được sửa năm 1920 thì năm 1922 lại gặp bão. Năm 1946, đây là trụ sở Ủy ban kháng chiến trên đảo. '
      'Đến năm 2009, đình mới được dựng lại như ngày nay.\nHai câu đối trong đình nhắc người đời sau nhớ ơn '
      'những người đã dựng xây đảo Lý và bồi đắp dải Hoàng Sa.',
      'The house has seen many hard times. Pirates burned it in 1842. It was repaired in 1920, then a storm '
      'hit it in 1922. In 1946 it was the office of the Resistance Committee on the island. It was rebuilt in '
      'its present form in 2009.\nTwo lines written inside ask later generations to remember those who built '
      'up the island and Hoàng Sa.',
    ),
    SightSection(
      SightTopic.festival,
      'Ngày xưa, mỗi người lính tự mang theo một đôi chiếu, 7 nẹp tre, 7 sợi dây mây và một thẻ bài ghi tên. '
      'Nếu chết trên biển, đồng đội dùng chúng để bó thân rồi thả xuống nước, mong ngày trôi về quê.\nTrong '
      'lễ, thầy cúng đặt hình nhân, gạo, muối, củi và nước ngọt lên thuyền làm bằng thân chuối rồi thả ra '
      'biển. Hình nhân đi thay cho người sống, đó là nghĩa của hai chữ "thế lính". Năm 2013, lễ được ghi vào '
      'danh mục di sản văn hóa phi vật thể quốc gia.',
      'In the old days each sailor brought a pair of mats, 7 bamboo strips, 7 rattan cords and a tag with his '
      'name. If he died at sea, his friends wrapped him in them and let him go, hoping that he would drift '
      'home.\nIn the ceremony a priest puts small figures, rice, salt, firewood and fresh water on a boat of '
      'banana trunks and sends it out to sea. The figures go in place of the living, and that is what "thế '
      'lính" means. In 2013 the ceremony was listed as national intangible heritage.',
    ),
    SightSection(
      SightTopic.visit,
      'Các lễ khác trong năm, tính theo âm lịch: ngày 20 tháng 2 tế xuân, ngày 16 tháng 7 giỗ sáu họ mở đất, '
      'ngày 20 tháng 8 tế thu. Khách được đứng xem. Khi chụp ảnh, đừng đi ngang trước bàn thờ và người đang '
      'làm lễ.',
      'Other ceremonies, by the lunar calendar: the 20th of month 2 in spring, the 16th of month 7 for the six '
      'founding families, and the 20th of month 8 in autumn. Visitors may watch. When you take photos, do not '
      'walk in front of the altar or the people at the ceremony.',
    ),
  ], sources: [ritualStory, fleetDay, portalHeritage]),
  'sight_phamquanganh': SightMore([
    SightSection(
      SightTopic.story,
      'Ông Ảnh khỏe mạnh và giỏi nghề biển nên được giao chức cai đội. Con cháu kể rằng ông nhận lệnh vua Gia '
      'Long ra Hoàng Sa năm 1815 và thêm một lần năm 1816. Thuyền đi vào tháng 2 âm lịch, tháng 8 về cửa Thuận '
      'An rồi vào Huế báo việc. Trong một chuyến đi, ông cùng cả đội gặp bão và mất tích.',
      'He was strong and knew the sea well, so he was made captain. His descendants say that Emperor Gia Long '
      'sent him to Hoàng Sa in 1815 and again in 1816. The boats left in lunar month 2, came back to the Thuận '
      'An river mouth in month 8 and reported in Huế. On one trip, he and all his men were lost in a storm.',
    ),
    SightSection(
      SightTopic.worship,
      'Triều đình phong ông là Thượng đẳng thần, bậc cao nhất trong các vị thần được thờ ở Lý Sơn.\nĐảo Quang '
      'Ảnh thuộc nhóm Lưỡi Liềm của quần đảo Hoàng Sa. Con cháu ông làm nghề biển kể rằng mỗi lần tới vùng '
      'biển này, họ vẫn hướng về đảo để khấn ông phù hộ.',
      'The court gave him the highest rank among the gods of Lý Sơn.\nQuang Ảnh Island is in the Crescent '
      'group of the Hoàng Sa islands. His descendants, who are fishermen, say that when they reach those '
      'waters they still turn toward the island and ask him to protect them.',
    ),
  ], sources: [borderStory, horseStory]),
  'sight_vovankhiet': SightMore([
    SightSection(
      SightTopic.story,
      'Tờ chỉ thị trong nhà thờ họ Võ Văn ghi rõ việc của ông: dẫn hai đội vượt biển tới các đảo xa, tìm đồ '
      'đồng, đồi mồi và vật quý, được bao nhiêu phải nộp hết. Ai lười biếng sẽ bị phạt theo luật nhà '
      'binh.\nNăm viết tờ chỉ thị được ghi khác nhau: cẩm nang Lý Sơn ghi năm 1785, một số bài báo ghi năm '
      '1786.',
      'The order kept by the Võ Văn family says what he had to do: lead two teams across the sea to far '
      'islands, look for bronze goods, turtle shell and other valuable things, and hand in all of it. Anyone '
      'lazy would be punished under army law.\nSources give different years for this order: the Lý Sơn '
      'handbook says 1785, and some newspapers say 1786.',
    ),
    SightSection(
      SightTopic.see,
      'Có hai nơi để ghé: ngôi mộ và ngôi đền. Nên đi cùng nhà thờ tộc Võ Văn, nơi giữ tờ chỉ thị, để hiểu '
      'thêm về cả dòng họ.\nÔng quê ở thôn Tây An Vĩnh.',
      'There are two places to visit, the tomb and the temple. See them together with the Võ Văn family '
      'temple, which keeps the order, to learn more about the whole family.\nHe came from Tây An Vĩnh village.',
    ),
  ], sources: [ritualStory, fleetDay]),
  'sight_tocvo': SightMore([
    SightSection(
      SightTopic.story,
      'Họ Võ Văn có nhiều người đi biển và làm tướng. Ông Võ Huệ là đốc chiến thời Tây Sơn. Ông Võ Văn Khiết '
      'và ông Võ Văn Phú là cai đội Hoàng Sa. Ông Võ Văn Hùng là đà công, tức người cầm lái. Đi thuyền nhỏ '
      'nhiều ngày giữa biển, người cầm lái giỏi quyết định sự sống còn của cả đội.',
      'Many men of the Võ Văn family were sailors or officers. Võ Huệ was a commander in the Tây Sơn time. Võ '
      'Văn Khiết and Võ Văn Phú were captains of the Hoàng Sa team. Võ Văn Hùng was a helmsman. In a small '
      'boat, many days out at sea, the life of the whole team depended on a good helmsman.',
    ),
    SightSection(
      SightTopic.festival,
      'Lễ thế lính của dòng họ khác lễ lớn ở đình: đây là việc trong nhà. Xưa kia, thầy cúng nặn hình nhân '
      'bằng bột gạo hoặc đất sét, trong họ có bao nhiêu người đi lính thì có bấy nhiêu hình nhân, đặt cạnh tấm '
      'linh vị ghi tên. Buổi lễ kéo dài 2 ngày.\nMuốn vào xem ngày lễ, hãy hỏi người trong họ trước.',
      'The family ceremony is not like the big one at the communal house. It is a family matter. In the past a '
      'priest shaped figures from rice flour or clay, one for each man of the family who went to sea, and '
      'placed them next to a tablet with his name. The ceremony lasted 2 days.\nIf you would like to watch, '
      'please ask the family first.',
    ),
  ], sources: [ritualStory, borderStory]),
  'sight_haidang': SightMore([
    SightSection(
      SightTopic.story,
      'Khu Nhà Pha cạnh đèn từng là trụ sở của người Pháp, gồm nhà làm việc và nhà bếp. Dưới nền nhà là các bể '
      'chứa nước ngầm, nhờ vậy nhà mát vào mùa hè, ấm vào mùa đông.\nNăm 1951, quân Pháp trở lại đảo và biến '
      'nơi này thành khu tạm giam. Về sau, thời chiến tranh với Mỹ, nhiều người yêu nước cũng bị giam ở đây.',
      'The Nhà Pha buildings next to the light were once a French office, with a workplace and a kitchen. '
      'Water tanks lie under the floor, so the house is cool in summer and warm in winter.\nIn 1951 French '
      'troops came back to the island and turned it into a jail. Later, during the war with the United States, '
      'many patriots were held here too.',
    ),
    SightSection(
      SightTopic.see,
      'Tháp hình lục giác, đường kính 3,6 m. Đèn ở độ cao 50,4 m so với mặt biển và chiếu xa 21 hải lý, tức '
      'gần 39 km. Trên cao có lối đi vòng quanh tháp, có lan can.\nCẩm nang Lý Sơn xem đây là một trong ba chỗ '
      'nhìn được toàn cảnh đảo, cùng với Thới Lới và Giếng Tiền. Bình minh và hoàng hôn đều đẹp.',
      'The tower has six sides and is 3.6 m across. The light is 50.4 m above the sea and reaches 21 nautical '
      'miles, almost 39 km. At the top there is a walkway around the tower with a railing.\nThe Lý Sơn '
      'handbook lists it as one of three places to see the whole island, with Thới Lới and Giếng Tiền. Both '
      'sunrise and sunset are beautiful.',
    ),
    SightSection(
      SightTopic.visit,
      'Hòn Mù Cu cách đây chưa tới 1 km theo đường chim bay. Bạn có thể ngắm bình minh ở đó trước, rồi qua hải '
      'đăng khi có người trực.',
      'Hòn Mù Cu is less than 1 km away in a straight line. You can watch the sunrise there first, then come '
      'to the lighthouse when the keeper is on duty.',
    ),
  ]),
  'sight_xola': SightMore([
    SightSection(
      SightTopic.story,
      'Chuyện vua Gia Long kể thêm rằng vua lập đàn cầu mưa trước khi sai lính đào. Lính chỉ đào hơn 1 m đã '
      'gặp nước ngọt.\nĐó là chuyện dân gian. Theo tiến sĩ khảo cổ Đoàn Ngọc Khôi, giếng có từ trước đó khá '
      'lâu và do người Chăm đào. Người Chăm giỏi nghề biển, biết tìm mạch nước ngọt ngay sát bờ.',
      'The story of Emperor Gia Long adds that he prayed for rain at an altar before his soldiers dug. They '
      'dug only a little more than 1 m and found fresh water.\nThat is a folk tale. According to the '
      'archaeologist Dr. Đoàn Ngọc Khôi, the well is much older and was dug by the Cham. They were good '
      'sailors who knew how to find fresh water right by the shore.',
    ),
    SightSection(
      SightTopic.see,
      'Nhìn vào lòng giếng, bạn sẽ thấy hai loại đá. Phần trên xây bằng đá ong. Từ khoảng 3,5 m trở xuống là '
      'đá núi lửa.',
      'Look into the well and you will see two kinds of stone. The upper part is laterite. From about 3.5 m '
      'down it is volcanic rock.',
    ),
    SightSection(
      SightTopic.life,
      'Giếng này nuôi sống cả một nghề: phu nước, tức người chở nước thuê. VnExpress từng kể về một cặp vợ '
      'chồng chở khoảng 600 lít mỗi ngày tới các nhà. Mùa khô, họ ra giếng từ 3h sáng. Nhiều nhà chuộng nước '
      'giếng này để nấu cơm và pha trà.',
      'A whole job grew up around this well: the water carrier. VnExpress once wrote about a couple who took '
      'about 600 liters a day to people\'s homes. In the dry season they were at the well from 3:00 in the '
      'morning. Many families prefer this water for cooking rice and making tea.',
    ),
  ]),
  'sight_cangca': SightMore([
    SightSection(
      SightTopic.see,
      'Đến lúc trời vừa sáng để thấy tàu về, cá được phân loại và bán ngay trên bến. Chợ tỏi còn sớm hơn, họp '
      'khoảng từ 3h đến 6h sáng.\nNhững món dễ gặp: cua huỳnh đế, nhum biển, cá tà ma và nhiều loại ốc. Hãy '
      'hỏi người bán cách chế biến.',
      'Come at first light to see the boats return and the fish sorted and sold right on the quay. The garlic '
      'market is even earlier, from about 3:00 to 6:00 in the morning.\nYou will often see local crab, sea '
      'urchin, reef fish and many kinds of sea snails. Ask the sellers how to cook them.',
    ),
    SightSection(
      SightTopic.life,
      'Ngư dân cùng xóm lập thành "vạn", tức phường nghề của người đi biển. Vạn lo việc nghề và cả việc thờ '
      'cúng ở lăng cá Ông. Lễ xuống nghề đầu năm là lúc cả vạn cùng cầu cho một mùa biển bình an.',
      'Fishermen of one neighborhood form a "vạn", a kind of guild. It looks after the work at sea and also '
      'the whale temple. At the start of the year the whole guild holds a ceremony and prays for a safe season.',
    ),
  ], sources: [handbook, vneMaldives]),
  'sight_suoichinh': SightMore([
    SightSection(
      SightTopic.story,
      'Suối Chình là suối nước ngọt chảy từ chân núi Thới Lới ra biển. Người Sa Huỳnh chọn ở đây vì gần nước '
      'ngọt, gần biển và gần núi để kiếm ăn. Món thường ngày của họ là ốc, sò và cá.\nTiến sĩ Đoàn Ngọc Khôi '
      'cho biết họ sống trên đảo từ khoảng thế kỷ 5 trước Công nguyên đến thế kỷ 2. Lớp đất phía trên còn dấu '
      'vết của người Chăm, những cư dân đến sau.',
      'Suối Chình is a freshwater stream that runs from the foot of Thới Lới to the sea. The Sa Huỳnh people '
      'chose this place because fresh water, the sea and the mountain were all close by. They ate sea snails, '
      'shellfish and fish every day.\nAccording to Dr. Đoàn Ngọc Khôi, they lived on the island from about the '
      '5th century BC to the 2nd century AD. The layer of earth above holds traces of the Cham, who came later.',
    ),
    SightSection(
      SightTopic.see,
      'Đợt đào năm 2018 chỉ rộng 10 m² mà gặp 6 ngôi mộ, thuộc thế kỷ 1 và 2. Có mộ là hai chiếc nồi gốm úp '
      'miệng vào nhau, bên trong là xương trẻ nhỏ.\nCó mộ chôn theo hạt cườm đá, hạt cườm thủy tinh, khuyên '
      'tai và chuỗi hạt làm từ vỏ ốc. Có mộ lại không có gì. Các nhà khảo cổ cho rằng khi ấy đã có người giàu, '
      'người nghèo.',
      'The dig in 2018 covered only 10 m² but found 6 graves from the 1st and 2nd centuries. In some, two clay '
      'pots were set mouth to mouth with the bones of a child inside.\nSome graves held stone and glass beads, '
      'earrings and strings of beads cut from shells. Others held nothing. Archaeologists take this as a sign '
      'that there were already rich and poor.',
    ),
  ], sources: [gravesNews, portalHistory]),
};
