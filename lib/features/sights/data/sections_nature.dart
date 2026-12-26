import 'sight.dart';
import 'sight_sections.dart';
import 'sights_nature.dart';
import 'sights_temples.dart';

/// Nội dung đọc thêm của các điểm thiên nhiên và Đảo Bé.
const natureSections = <String, SightMore>{
  'sight_daobe': SightMore([
    SightSection(
      SightTopic.story,
      'Các nhà địa chất cho rằng xưa kia Đảo Bé nối liền với Đảo Lớn, về sau núi lửa và biến động của đất tách '
      'ra. Người dân thì kể chuyện khác: một ông khổng lồ mải xem tiên đánh cờ trên núi Giếng Tiền, lúc vội chạy '
      'đi thì trượt chân làm vỡ một mảng núi. Mảng ấy văng ra biển thành Đảo Bé.\nTừ thế kỷ 17 đến thế kỷ 19, '
      'cướp biển, dân gian gọi là giặc Tàu Ô, từng ẩn náu ở đây. Đến đầu thế kỷ 20 mới có người ra sống hẳn. Bốn '
      'họ Mai, Đặng, Trần, Lê là những họ chính trên đảo.',
      'Geologists think Đảo Bé was once joined to the main island, until volcanoes and moving ground split them. '
      'Local people tell it another way: a giant was watching fairies play chess on the Giếng Tiền volcano. When '
      'he ran off in a hurry he slipped and broke a piece off the mountain. It flew into the sea and became Đảo '
      'Bé.\nFrom the 17th to the 19th century pirates hid here. People only settled for good in the early 20th '
      'century. Mai, Đặng, Trần and Lê are the main families on the island.',
    ),
    SightSection(
      SightTopic.see,
      'Đảo nhỏ nên đi bộ hoặc đạp xe là đủ. Gần cầu tàu là làng bích họa và đường hoa giấy. Phía sau đảo là Bãi '
      'Hang và Bãi Sau, nơi tắm và ngắm san hô. Hòn Đụn và Mom Tàu hợp với người thích xem dấu vết núi lửa.\n'
      'Nhiều chỗ có tên rất vui tai: ao Tắm Tiên, hòn Hôn Lén, mũi Tình Yêu, vách Đá Dựng, đồi Gió Hú. Ngoài '
      'khơi còn có Cổng Tò Vò dưới nước, chỉ người lặn mới thấy được.',
      'The island is small, so walking or cycling is enough. The painted village and a lane of paper flowers are '
      'near the pier. Bãi Hang and Bãi Sau, the places to swim and see coral, are on the far side. Hòn Đụn and '
      'Mom Tàu are for people who like volcanic rocks.\nMany spots have playful names: Fairy Pool, Stolen Kiss '
      'Rock, Cape Love and Howling Wind Hill. Out at sea there is also an underwater arch that only divers can '
      'see.',
    ),
    SightSection(
      SightTopic.life,
      'Người dân sống bằng nghề đánh bắt, nuôi trồng thủy sản, trồng hành tỏi và làm du lịch. Ruộng ở đây chia '
      'thành bậc thang, bờ ruộng xếp bằng đá núi lửa. Tiến sĩ Nguyễn Đăng Vũ, nhà nghiên cứu văn hóa Quảng Ngãi, '
      'thấy cảnh này giống đảo Jeju của Hàn Quốc.\nMón nên thử: cua huỳnh đế, nhum biển, cá tà ma, ốc cừ và các '
      'món làm từ tỏi.',
      'People live from fishing, fish farming, onions and garlic, and tourism. The fields are cut into terraces '
      'with walls of volcanic stone. Dr. Nguyễn Đăng Vũ, who studies the culture of Quảng Ngãi, says they look '
      'like the fields on Jeju Island in South Korea.\nTry the local crab, sea urchin, reef fish and sea snails, '
      'and anything cooked with garlic.',
    ),
    SightSection(
      SightTopic.visit,
      'Mùa đẹp nhất là từ tháng 4 đến tháng 8, khi biển êm và nước trong. Mùa đông gió lớn, ca nô có thể nghỉ.\n'
      'VnExpress (2026) ghi ca nô rời cảng Lý Sơn từ 7h đến 11h20, chuyến về từ 10h đến 14h30, vé khứ hồi '
      '100.000–120.000 đồng. Giờ và giá hay đổi, cần kiểm tra lại tại cảng trước khi đi.\nNếu ngủ lại một đêm, '
      'bạn có thể đi câu mực, chèo ván đón bình minh, đạp xe ngắm hoàng hôn ở bến tàu. Buổi tối trên đảo rất '
      'yên, ít chỗ vui chơi.',
      'The best months are April to August, when the sea is calm and clear. In winter the wind is strong and '
      'boats may stop.\nVnExpress (2026) says speedboats leave Lý Sơn harbor from 7:00 to 11:20 and come back '
      'from 10:00 to 14:30, with a return ticket at 100,000–120,000 VND. Times and prices change often, so '
      'please check at the harbor before you go.\nIf you stay one night, you can go squid fishing, paddle a '
      'board at sunrise or cycle along the pier at sunset. Evenings are very quiet, with little to do.',
    ),
  ], sources: [vneMaldives, smallIslandNews, garlicStory, vneSummer]),
  'sight_tovo': SightMore([
    SightSection(
      SightTopic.nature,
      'Dung nham gặp nước biển thì đông cứng ngay. Các cột đá bazan ở đây kết dính yếu và không đều, nên sóng '
      'phá vỡ phần dưới trước, còn phần trên ở lại thành vòm.\nViệc này vẫn đang tiếp diễn: ngay mực nước hôm '
      'nay, sóng đang mài thêm một thềm đá mới.',
      'Lava turns hard as soon as it meets the sea. The basalt columns here hold together weakly and unevenly, '
      'so the waves broke the lower part first and the top stayed as an arch.\nIt is still going on: at today\'s '
      'sea level the waves are cutting a new rock shelf.',
    ),
    SightSection(
      SightTopic.story,
      'Người dân kể rằng xưa kia cả Lý Sơn là một hòn đảo. Một người mẹ ở đất liền nhờ ông khổng lồ ra đảo tìm '
      'các con. Ông mải xem tiên đánh cờ trên núi Giếng Tiền nên quên mất. Lúc sực nhớ, ông vội chạy và giẫm một '
      'chân lên Cổng Tò Vò. Vết lõm trên cổng được xem là dấu chân của ông.',
      'People say Lý Sơn was once a single island. A mother on the mainland asked a giant to go and find her '
      'children there. He stopped to watch fairies play chess on the Giếng Tiền volcano and forgot. When he '
      'remembered, he ran off and put one foot on Tò Vò Gate. The hollow on top is said to be his footprint.',
    ),
    SightSection(
      SightTopic.see,
      'Cổng đẹp nhất lúc hoàng hôn và bình minh. Khi chụp, hãy đứng dưới bãi đá và hướng máy lên, vòm đá sẽ '
      'trông rất lớn. Đêm quang mây, có thể thấy dải Ngân Hà vào khoảng nửa đêm.\nNhìn ra phía tây bắc là Đảo '
      'Bé. Từ cuối tháng 12 đến tháng 4, rêu xanh phủ các bãi đá ven biển Lý Sơn.',
      'The gate is at its best at sunset and sunrise. To take photos, stand on the rocks below and point the '
      'camera up, and the arch will look huge. On a clear night you may see the Milky Way around midnight.\nLook '
      'northwest and you will see Đảo Bé. From late December to April, green moss covers the rocky shores of Lý '
      'Sơn.',
    ),
    SightSection(
      SightTopic.visit,
      'Khu vực được bảo vệ rộng 26.000 m², gồm cổng, thềm đá, bãi đá và rạn san hô chung quanh. Đừng lấy đá hay '
      'san hô làm kỷ niệm.\nCó thể đi cùng buổi với Chùa Đục và núi Giếng Tiền, vì ba nơi ở gần nhau.',
      'The protected area covers 26,000 m². It includes the arch, the rock shelf, the rocky shore and the coral '
      'around it. Do not take stones or coral home.\nYou can see it together with Chùa Đục and the Giếng Tiền '
      'volcano, as the three places are close to each other.',
    ),
  ], sources: [archNews, safetyNews, vneSummer, vneGuide]),
  'sight_thoiloi': SightMore([
    SightSection(
      SightTopic.nature,
      'Núi có hai miệng chồng lên nhau. Miệng lớn phun khi nơi này còn là biển nông, miệng nhỏ phun sau đó, lúc '
      'đã là đất liền. Tro và đá vụn lắng thành từng lớp, ngày nay thấy rõ ở Hang Câu và Chùa Hang.\nNúi hình '
      'thành hơn 1 triệu năm trước, muộn hơn các núi lửa khác trên đảo. Khoảng 6.000 đến 7.000 năm trước, nước '
      'biển dâng cao nhất. Sóng ăn vào sườn phía bắc, để lại những vách đá và ngấn nước trên đó.',
      'The mountain has two craters, one on top of the other. The large one erupted when this was still a '
      'shallow sea, and the small one later, on dry land. Ash and broken rock settled in layers, which you can '
      'see today at Hang Câu and Chùa Hang.\nIt formed more than 1 million years ago, later than the other '
      'volcanoes of the island. About 6,000 to 7,000 years ago the sea was at its highest. Waves cut into the '
      'northern side and left the cliffs and the water lines on them.',
    ),
    SightSection(
      SightTopic.story,
      'Ngày trước, lòng núi là rừng già. Nước từ rừng theo suối Chình đổ xuống phía nam, nơi người Sa Huỳnh xưa '
      'từng ở.\nĐá Con Trâu cũng có chuyện vui. Các thầy đồ bảo học trò Lý Sơn học giỏi mà thi mãi không đỗ là '
      'vì trên núi cao nhất có con trâu đè xuống, dân chỉ lo cày bừa. Có người thi trượt đã leo lên đòi đập tảng '
      'đá. Nay nhiều người trên đảo đỗ đạt, nên không ai còn tin chuyện ấy.',
      'The crater was once full of old forest. Its water ran south down the Suối Chình stream, where the ancient '
      'Sa Huỳnh people lived.\nBuffalo Rock has a funny story. Teachers used to say that bright students from Lý '
      'Sơn never passed the royal exams because a buffalo sat on the highest mountain, so people could only '
      'plow. Some who failed climbed up to smash the rock. Many islanders pass their exams today, so nobody '
      'believes it any more.',
    ),
    SightSection(
      SightTopic.see,
      'Từ trên núi nhìn được gần hết đảo: ruộng hành tỏi chia ô, làng chài và biển ở mọi phía. Trên sườn núi '
      'thường có bò gặm cỏ và cò trắng.\nMột gợi ý từ khách du lịch: mua cốc xu xoa, món thạch mát nấu từ rau '
      'câu, mang lên đây ngồi ngắm biển.',
      'From the top you can see almost the whole island: squares of onions and garlic, fishing villages, and the '
      'sea on every side. Cows often graze on the slopes, with white egrets around them.\nAn idea from a '
      'visitor: buy a cup of xu xoa, a cool jelly made from seaweed, and bring it up here to look at the sea.',
    ),
    SightSection(
      SightTopic.visit,
      'Xe máy và ô tô đều lên được. Con đường có một bên là sườn núi, một bên là biển, và có lan can dọc đường.\n'
      'Ở độ cao khoảng 100 m có một bãi đất rộng nằm ngoài lan can. Đá ở đó đã mục, dễ vỡ vụn, gió lại mạnh nên '
      'rất dễ trượt chân. Hãy đứng bên trong lan can.',
      'Motorbikes and cars can both drive up. The road has the slope on one side and the sea on the other, with '
      'a guard rail along it.\nAt a height of about 100 m there is a wide open space outside the rail. The rock '
      'there is weathered and breaks into small pieces, and the wind is strong, so it is very easy to slip. '
      'Please stay inside the rail.',
    ),
  ], sources: [safetyNews, vne3days, vneSummer]),
  'sight_toi': SightMore([
    SightSection(
      SightTopic.story,
      'Ai đem tỏi ra đảo đầu tiên? Người dân kể hai chuyện. Một chuyện nói về ông Nguyễn Lâu, đầu thế kỷ 20: ông '
      'mua hành tỏi về ăn, để lâu thấy mọc mầm nên đem ra sân trồng. Chuyện kia nói về bà Nguyễn Thị Phới, những '
      'năm 1960: bà đi buôn, mua chừng 30 củ tỏi rồi trồng thử trong vườn. Một báo cáo năm 1951 đã kể tên hành, '
      'tỏi trong các cây trồng ở đảo.\nTrước năm 1975, mỗi nhà chỉ trồng ít trong vườn. Sau đó cả đảo mở ruộng. '
      'Năm 2025, tỏi đạt OCOP 5 sao, hạng cao nhất của chương trình "mỗi xã một sản phẩm".',
      'Who first brought garlic to the island? People tell two stories. One is about Nguyễn Lâu, in the early '
      '20th century: he bought onions and garlic to eat, saw them sprout and planted them in his yard. The other '
      'is about Nguyễn Thị Phới, a trader in the 1960s: she bought about 30 bulbs and tried them in her garden. '
      'A report from 1951 already lists onions and garlic among the crops.\nBefore 1975 families grew only a '
      'little at home. Then the whole island opened fields. In 2025 the garlic earned 5 OCOP stars, the highest '
      'level of the "one commune, one product" program.',
    ),
    SightSection(
      SightTopic.see,
      'Ruộng được chia ô bằng bờ đá núi lửa, xếp bậc theo sườn đất. Tiến sĩ Nguyễn Hoàng, chuyên gia làm việc '
      'tại Nhật Bản, gọi những bờ đá trồng tỏi này là "độc nhất vô nhị" ở Việt Nam.\nTỏi thường trồng vào tháng '
      '9, tháng 10 và thu hoạch vào tháng 2, tháng 3 năm sau. Khoảng giữa hai mùa đó là lúc ruộng xanh.',
      'The fields are divided by walls of volcanic stone that step down the slopes. Dr. Nguyễn Hoàng, an expert '
      'who works in Japan, calls these garlic terraces one of a kind in Vietnam.\nGarlic is usually planted in '
      'September and October and harvested in February and March. Between the two, the fields are green.',
    ),
    SightSection(
      SightTopic.life,
      'Cách nhận ra tỏi Lý Sơn: củ nhỏ, trung bình chỉ nặng gần 8 g, vỏ trắng như vôi, ruột trắng ngà. Mùi thơm '
      'dịu, ít cay, hơi ngọt ở đầu lưỡi.\nTừ tỏi, người dân làm tỏi đen, rượu tỏi, tỏi ngâm mật ong. Cuối năm âm '
      'lịch có thêm món gỏi tỏi non.',
      'How to know Lý Sơn garlic: the bulbs are small, on average just under 8 g, with skin as white as lime and '
      'ivory flesh. The smell is gentle, and the taste is mild and a little sweet.\nPeople also make black '
      'garlic, garlic wine and garlic in honey. At the end of the lunar year there is a salad of young garlic '
      'too.',
    ),
  ], sources: [garlicStory, garlicMark, vneGuide]),
  'sight_hangcau': SightMore([
    SightSection(
      SightTopic.nature,
      'Vách đá là sườn phía bắc của miệng núi lửa Thới Lới, hình thành hơn 1 triệu năm trước. Các lớp mỏng trên '
      'vách là tro và đá vụn của núi lửa rơi xuống rồi lắng lại. Khi biển dâng, sóng khoét vào chân vách, nên '
      'phần đá phía trên nhô ra ngoài.\nNhững ngày nắng, nước đọng trong hốc đá cạn dần, để lại một lớp tinh thể '
      'trắng mỏng như muối.',
      'The cliff is the northern side of the Thới Lới crater, formed more than 1 million years ago. The thin '
      'layers are volcanic ash and broken rock that fell and settled. When the sea rose, waves cut into the foot '
      'of the cliff, so the rock above hangs over.\nOn sunny days the water in the rock pools dries up and '
      'leaves a thin layer of white crystals, like salt.',
    ),
    SightSection(
      SightTopic.life,
      'Nước trong thì đứng trên ghềnh cũng thấy rong biển đung đưa trên rạn san hô. Người Quảng Ngãi nấu rau câu '
      'thành xu xoa, món thạch mát của mùa hè. Đây cũng là chỗ câu cá quen thuộc của người dân.',
      'When the water is clear, you can see seaweed moving on the coral from the rocks above. People in Quảng '
      'Ngãi cook it into xu xoa, a cool summer jelly. Local people also come here to fish.',
    ),
    SightSection(
      SightTopic.visit,
      'Giữa trưa mùa hè ở đây rất nóng, nên đến vào sáng sớm hoặc xế chiều. Chùa Hang ở ngay bên cạnh, có thể đi '
      'cả hai nơi trong một buổi.\nTrước khi lặn hay chèo kayak, hãy hỏi người cho thuê về sóng, con nước và chỗ '
      'nào sâu.',
      'It is very hot here at noon in summer, so come early in the morning or late in the afternoon. Chùa Hang '
      'is right next to it, so you can see both in half a day.\nBefore you snorkel or paddle, ask the rental '
      'people about the waves, the tide and where it gets deep.',
    ),
  ], sources: [wonderNews, vneGuide, vneSummer]),
  'sight_giengtien': SightMore([
    SightSection(
      SightTopic.nature,
      'Đảo Lớn có năm núi lửa: Giếng Tiền, Thới Lới, Hòn Sỏi, Hòn Tai và Hòn Vung. Người dân gọi chung là Ngũ '
      'hành sơn, tức năm núi ứng với kim, mộc, thủy, hỏa, thổ, và tin rằng chúng giữ bình yên cho đảo.\nGiếng '
      'Tiền phun nhiều đợt. Đợt đầu tạo nên các lớp tro bụi và sạn. Khoảng 1 triệu năm trước, một đợt nổ thổi '
      'bay một phần vách núi. Về sau biển dâng, sóng bào vách đá thành những ngấn thấy rõ ngày nay. Người dân '
      'đục vào vách phía bắc để làm chùa, nên chùa có tên Chùa Đục.',
      'The main island has five volcanoes: Giếng Tiền, Thới Lới, Hòn Sỏi, Hòn Tai and Hòn Vung. People see them '
      'as the five elements, metal, wood, water, fire and earth, and believe they keep the island at peace.\n'
      'Giếng Tiền erupted several times. The first eruptions laid down ash and grit. About 1 million years ago a '
      'blast blew away part of its wall. Later the sea rose, and waves cut the lines you can see on the cliffs. '
      'People carved a temple into the northern wall, and that is where Chùa Đục gets its name: "đục" means to '
      'carve.',
    ),
    SightSection(
      SightTopic.story,
      'Chuyện kể rằng những đêm trăng sáng, các vị tiên xuống tảng đá phẳng trên núi ngồi đánh cờ. Vì vậy tảng '
      'đá có tên Bàn cờ Tiên. Miệng núi giữ nước mưa, nuôi mạch nước ngầm cho người dân trên đảo.\nTrận bão số '
      '12 năm 2017 làm núi bị nứt nhiều chỗ, hàng chục mét khối đất đá đổ xuống trước Chùa Đục. Vì vậy Lý Sơn '
      'đặt biển cảnh báo và cấm vào những chỗ dễ sạt lở, trong lúc chờ cơ quan chuyên môn khảo sát.',
      'A legend says that on bright moonlit nights fairies come down to the flat rock on the mountain to play '
      'chess. That is why it is called the Fairy Chessboard. The crater also holds rain and feeds the '
      'groundwater of the island.\nStorm No. 12 in 2017 cracked the mountain in many places, and tens of cubic '
      'meters of earth and rock fell in front of Chùa Đục. So Lý Sơn put up warning signs and closed the places '
      'where rocks may fall, while experts study what to do.',
    ),
    SightSection(
      SightTopic.see,
      'Khi lối lên được mở lại, đỉnh Liêm Tự là chỗ nhìn trọn lòng núi hình chảo phủ cỏ xanh, Đảo Bé và những '
      'cánh đồng hành tỏi. VnExpress xếp đây vào những chỗ ngắm bình minh và hoàng hôn đẹp nhất đảo.',
      'When the path opens again, Đỉnh Liêm Tự is the place to see the whole green crater, Đảo Bé and the fields '
      'of onions and garlic. VnExpress lists it among the best places on the island for sunrise and sunset.',
    ),
  ], sources: [pagodaNews]),
  'sight_mucu': SightMore([
    SightSection(
      SightTopic.story,
      'Người dân kể rằng ông khổng lồ vội chạy trên đảo đã va chân vào núi Thới Lới. Một mảng núi lớn vỡ ra, bay '
      'xuống biển thành Hòn Mù Cu. Cùng lúc đó, một mảng của núi Giếng Tiền văng ra thành Đảo Bé. Từ một đảo, Lý '
      'Sơn thành ba đảo lớn nhỏ khác nhau.',
      'People say a giant who ran across the island hit Thới Lới with his foot. A large piece broke off, flew '
      'into the sea and became Hòn Mù Cu. At the same time a piece of the Giếng Tiền volcano became Đảo Bé. So '
      'one island turned into three.',
    ),
    SightSection(
      SightTopic.see,
      'Hòn Mù Cu nằm ở cực đông của Đảo Lớn, quay mặt thẳng ra hướng mặt trời mọc. VnExpress gọi khu này là điểm '
      'đón bình minh đẹp nhất đảo. Cẩm nang Lý Sơn thì gợi ý thêm một lần ghé vào buổi chiều để ngắm hoàng hôn.',
      'Hòn Mù Cu lies at the eastern end of the main island and faces the rising sun. VnExpress calls this area '
      'the best place on the island for sunrise. The Lý Sơn handbook also suggests a second visit in the late '
      'afternoon for sunset.',
    ),
    SightSection(
      SightTopic.visit,
      'Hãy có mặt trước giờ mặt trời mọc khoảng nửa giờ, vì trời đổi màu đẹp nhất vào lúc đó.\nNgắm xong, bạn có '
      'thể đi tiếp Hải đăng Lý Sơn, Hang Câu rồi Chùa Hang. Các nơi này nằm nối nhau ở phía đông và đông bắc '
      'đảo, vừa đủ một buổi sáng.',
      'Be there about half an hour before sunrise, as the sky has the best colors then.\nAfter that you can go '
      'on to the Lý Sơn Lighthouse, Hang Câu and Chùa Hang. They follow one another along the east and northeast '
      'of the island and make a good morning.',
    ),
  ], sources: [vneSummer]),
  'sight_baihang': SightMore([
    SightSection(
      SightTopic.nature,
      'Lớp đá đen phía trên là dung nham loãng. Khi chảy qua các khe, dung nham nhỏ xuống rồi đông lại thành '
      'những giọt đá, nhìn kỹ trên vách sẽ thấy.\nLớp đá vàng đỏ bên dưới cổ hơn nhiều, có thể đã vài triệu năm '
      'tuổi. Theo cẩm nang Lý Sơn, chỉ vùng Ba Làng An trong đất liền mới có lớp đá giống vậy.',
      'The black rock on top is thin, runny lava. As it flowed through cracks it dripped and set into stone '
      'drops, which you can find if you look closely at the wall.\nThe yellow and red rock below is much older, '
      'maybe several million years. According to the Lý Sơn handbook, only Ba Làng An on the mainland has a '
      'similar layer.',
    ),
    SightSection(
      SightTopic.story,
      'Tên hang Kẻ Cướp nhắc lại thời giặc Tàu Ô, tức cướp biển, quấy phá Lý Sơn từ thế kỷ 17 đến thế kỷ 19. Khi '
      'ấy Đảo Bé chưa có người ở hẳn, chúng dùng hang đá và Bãi Ngang làm chỗ trú.\nNgười dân còn kể về hang '
      'Thút Thít, nay đã chìm dưới nước.',
      'The name Robber Cave comes from the pirates who raided Lý Sơn from the 17th to the 19th century. Nobody '
      'lived on Đảo Bé for good at that time, and they used its caves and beaches as a hiding place.\nLocal '
      'people also tell of Thút Thít cave, which is now under water.',
    ),
    SightSection(
      SightTopic.see,
      'San hô ở ngay gần bờ, có cả loài cứng, loài mềm và những đàn cá nhiệt đới. Thuyền thúng đưa khách ra '
      'những chỗ xa hơn. Các hang nhỏ ven bãi là chỗ ngồi tránh nắng và ngắm biển.\nKhách ngủ lại đảo có thêm '
      'buổi chiều muộn: nắng dịu, ít người, hợp để tắm và chèo kayak.',
      'There is coral close to the shore, both hard and soft, with schools of tropical fish. Basket boats take '
      'visitors to places farther out. The small caves along the beach are good for sitting in the shade and '
      'watching the sea.\nIf you stay the night, you also get the late afternoon: soft light, few people, good '
      'for swimming and kayaking.',
    ),
  ], sources: [vneMaldives, smallIslandNews]),
  'sight_hondun': SightMore([
    SightSection(
      SightTopic.nature,
      'Đảo Bé có ba miệng núi lửa. Hòn Đụn là miệng còn rõ nhất, hai miệng kia đã được san lấp để trồng trọt. '
      'Dưới chân núi có đá bazan lỗ rỗng: dung nham cuốn theo nhiều thứ khác nhau, phần mềm bị sóng rửa trôi, để '
      'lại những lỗ nhỏ.\nSóng đang ăn dần vào Hòn Đụn. Nhờ vậy bạn thấy được cả mặt trong lẫn mặt ngoài của '
      'thành miệng núi lửa, thứ mà ở núi khác thường bị đất và cỏ che kín.',
      'Đảo Bé has three craters. Hòn Đụn is the clearest, and the other two have been filled in and farmed. At '
      'its foot is basalt full of holes: the lava carried different materials along, and the waves washed the '
      'soft parts out.\nWaves are slowly cutting into Hòn Đụn. That is why you can see both the inside and the '
      'outside of the crater wall, which soil and grass usually hide on other volcanoes.',
    ),
    SightSection(
      SightTopic.visit,
      'Nên đi cùng Mom Tàu, bãi đá cách đây khoảng 200 m về phía đông. Xem xỉ núi lửa đỏ ở Hòn Đụn trước, rồi ra '
      'xem dung nham đen ở Mom Tàu, bạn sẽ thấy cùng một vùng núi lửa mà có hai loại đá khác hẳn nhau.',
      'See it together with Mom Tàu, the rock field about 200 m to the east. Look at the red cinders of Hòn Đụn '
      'first, then the black lava of Mom Tàu: one volcanic area, two very different rocks.',
    ),
  ]),
  'sight_momtau': SightMore([
    SightSection(
      SightTopic.nature,
      'Bãi đá rộng hơn 100 m². Dung nham ở đây đặc, dày và chảy rất chậm. Lớp vỏ ngoài nguội trước, bị phần nóng '
      'bên dưới đẩy đi nên nhăn lại thành từng nếp như sợi thừng. Kiểu đá này được mô tả lần đầu ở Hawaii.\nVề '
      'sau nước biển dâng lên, bãi đá mới thành một mỏm riêng ngoài bờ.',
      'The rock field covers more than 100 m². The lava here was thick and moved very slowly. Its skin cooled '
      'first and was pushed along by the hot part below, so it wrinkled into folds like rope. This kind of rock '
      'was first described in Hawaii.\nLater the sea rose, and the rocks were cut off from the shore.',
    ),
    SightSection(
      SightTopic.see,
      'Tìm những nếp đá cong và xoắn trên mặt bãi. Buổi sáng, nắng chiếu xiên làm các nếp nổi rõ, dễ chụp hơn '
      'buổi trưa.',
      'Look for curved and twisted folds on the surface. In the morning the low sun makes them stand out, and '
      'they are easier to photograph than at noon.',
    ),
  ]),
  'sight_bichhoa': SightMore([
    SightSection(
      SightTopic.see,
      'Tranh do các bạn trẻ Việt Nam vẽ, nhiều bức về lặn biển và giữ gìn môi trường. Đi hết làng, bạn có thể '
      'đi tiếp đường hoa giấy, cầu Tình Yêu và bãi Tây. Trên đảo còn có cây phong ba đứng một mình bên biển, '
      'được nhiều người chụp ảnh.',
      'Young Vietnamese artists painted the walls, and many pictures are about diving and looking after '
      'nature. After the village you can go on to the lane of paper flowers, the Love Bridge and the west '
      'beach. There is also a lone tree by the sea that many people photograph.',
    ),
    SightSection(
      SightTopic.life,
      'Ngày trước, người dân đào hố để hứng nước mưa. Nay mỗi nhà có khoảng 3 đến 5 chiếc lu lớn, mỗi chiếc '
      'chứa vài mét khối nước.\nCông ty Doosan Việt Nam đã tặng đảo một nhà máy lọc nước biển, làm ra khoảng '
      '33 m³ nước ngọt mỗi ngày. Số đó vẫn chưa đủ, nhất là vào mùa khô và khi đông khách.',
      'In the past, people dug pits to catch the rain. Now each house has about 3 to 5 large jars, and each '
      'jar holds several cubic meters.\nThe company Doosan Vina gave the island a plant that turns seawater '
      'into about 33 m³ of fresh water a day. It is still not enough, above all in the dry season and when '
      'many visitors come.',
    ),
  ], sources: [vneMaldives]),
  'sight_chuahang': SightMore([
    SightSection(
      SightTopic.story,
      'Người mở chùa là họ Trần ở làng An Hải, cùng bảy vị mở đất của làng. Trong chùa có bàn thờ ba vị tổ: Trần '
      'Công Thành, Trần Công Hiền và Trần Công Quận. Chữ khắc trên đá kể rằng ông Trần Công Thành được cử ra giữ '
      'đảo khoảng 400 năm trước, thời vua Lê Kính Tông.\nDân gian kể các ông tu tiên ở đây có phép lạ: rải hạt '
      'đậu thành binh lính, thả nón xuống nước làm thuyền vào đất liền. Vua nghi làm loạn nên xử tội. Các ông '
      'xin nhận dải lụa đỏ, hóa thành thuyền rồng rồi bay đi mất.',
      'The Trần family of An Hải founded the temple, together with the seven first settlers of the village. An '
      'altar honors three masters: Trần Công Thành, Trần Công Hiền and Trần Công Quận. Words carved in the rock '
      'say that Trần Công Thành was sent to guard the island about 400 years ago, under King Lê Kính Tông.\nFolk '
      'tales say the masters had magic: they turned beans into soldiers and crossed the sea on a hat. The king '
      'feared a revolt and sentenced them. They asked for a strip of red silk, turned it into a dragon boat and '
      'flew away.',
    ),
    SightSection(
      SightTopic.worship,
      'Giữa hang là ba bàn thờ với tượng A Di Đà, Như Lai và Di Lặc ngồi trên tòa sen đá. Phía trước là tượng '
      'Chuẩn Đề, Quan Âm và Địa Tạng. Bên phải thờ bảy vị mở đất lập làng An Hải. Bên trái, sát vách động, thờ '
      'những linh hồn không người hương khói.\nNgoài sân, tượng Phật Bà Quan Âm nhìn ra biển. Ngư dân tin Phật '
      'Bà che chở cho những chuyến ra khơi.',
      'In the middle of the cave are three altars with statues of Amitabha, Shakyamuni and Maitreya on stone '
      'lotus seats. In front are Cundi, Quan Âm and Ksitigarbha. On the right the temple honors the seven first '
      'settlers of An Hải. On the left, by the cave wall, is an altar for souls with no family.\nIn the yard, a '
      'statue of Quan Âm looks out to sea. Fishermen believe she protects them on every trip.',
    ),
    SightSection(
      SightTopic.see,
      'Trên vách đá trước cửa hang, từng lớp tro núi lửa xếp chồng lên nhau, có chỗ còn lẫn mảnh san hô. Sân '
      'chùa được đắp đất cao gần tới trần hang, để chắn sóng và che mắt cướp biển.\nBuổi chiều nước rút, những '
      'dải san hô trước sân lộ ra. Có thể đi dạo ngắm hoàng hôn, nhưng đừng giẫm lên san hô sống.',
      'On the cliff in front of the cave, layers of volcanic ash lie one on another, in places with pieces of '
      'coral inside. The yard was raised with earth almost to the roof of the cave, to stop the waves and to '
      'hide it from pirates.\nIn the late afternoon the tide goes out and strips of coral appear in front of the '
      'yard. You can walk there at sunset, but do not step on living coral.',
    ),
  ], sources: [borderStory]),
  'sight_honsoi': SightMore([
    SightSection(
      SightTopic.nature,
      'Hòn Sỏi là kiểu núi lửa "nón sỏi". Dung nham bị bắn lên trời thành từng mảnh nhỏ, nguội trong không khí '
      'rồi rơi xuống quanh miệng, xếp thành một vòng tròn. Bọt khí trong đá làm những viên sỏi này rất nhẹ.\n'
      'Trong Ngũ hành sơn của đảo, người dân xem Hòn Sỏi là núi mang hành thổ, tức đất.',
      'Hòn Sỏi is a cinder cone. Lava was thrown up in small pieces, cooled in the air and fell back around the '
      'opening in a ring. Gas bubbles inside make the stones very light.\nAmong the five volcanoes that people '
      'match with the five elements, Hòn Sỏi stands for earth.',
    ),
    SightSection(
      SightTopic.see,
      'Nhìn từ xa, vành núi ôm lấy những ô ruộng vuông vức. Đẹp nhất là mùa tỏi, từ khoảng tháng 10 đến tháng 2, '
      'khi lòng núi xanh đều.\nCó thể đi cùng buổi với núi Giếng Tiền và Cổng Tò Vò, vì ba nơi ở gần nhau.',
      'From a distance, the ring of the mountain holds a set of neat square fields. It looks best in the garlic '
      'season, from about October to February, when the whole crater is green.\nYou can see it together with the '
      'Giếng Tiền volcano and Tò Vò Gate, as the three are close to each other.',
    ),
  ]),
  'sight_hontai': SightMore([
    SightSection(
      SightTopic.nature,
      'Núi hình thành trên một nền đất cũ hơn. Đợt phun đầu bắn đá lên cao, tạo thành cuội sỏi. Đợt sau, dung '
      'nham loãng tràn ra và chảy thành dòng. Lớp vỏ ngoài nguội trước rồi bị đẩy nhăn lại, tạo ra những nếp đá '
      'cong như dây thừng.',
      'The volcano grew on older ground. The first eruption threw rock into the air and made pebbles. In the '
      'second, thin lava ran out in streams. Its skin cooled first and was pushed into curved folds that look '
      'like rope.',
    ),
    SightSection(
      SightTopic.story,
      'Người xưa tin rằng thế đất ở đây giống một con rồng nằm: đầu rồng là gò đá có dinh Ông, thân rồng uốn tới '
      'một hang đá dưới chân núi Hòn Tai. Vì vậy nhiều đền thờ được dựng quanh núi.',
      'People long believed that the land here has the shape of a lying dragon. Its head is the rocky mound '
      'under the Dinh Ông shrine, and its body winds to a cave at the foot of Hòn Tai. That is why so many '
      'shrines stand around the mountain.',
    ),
  ]),
  'sight_honvung': SightMore([
    SightSection(
      SightTopic.nature,
      'Ở đây dung nham đặc, không chảy đi xa mà dồn lại ngay miệng, tạo thành một quả đồi hình vòm. Các nhà địa '
      'chất gọi kiểu này là "phun nghẹn". Đá bazan lâu ngày mục ra, sắt trong đá bị gỉ nên đất có màu nâu đỏ.',
      'The lava here was thick. It did not flow far but piled up at the opening and made a dome. As the basalt '
      'slowly broke down, the iron in it rusted and turned the soil red-brown.',
    ),
    SightSection(
      SightTopic.story,
      'Mộ ông Phạm Hữu Nhật, người năm 1836 chỉ huy chuyến đi cắm mốc ở Hoàng Sa, trước kia nằm ở Hòn Vung. Về '
      'sau mộ được dời về gần Nhà trưng bày Hải đội Hoàng Sa.',
      'The tomb of Phạm Hữu Nhật, who led the trip to set markers on Hoàng Sa in 1836, was once on Hòn Vung. It '
      'was later moved to a place near the Hoàng Sa museum.',
    ),
  ]),
  'sight_baisau': SightMore([
    SightSection(
      SightTopic.nature,
      'Các khối đá ở đây vốn là dung nham trào ra hàng triệu năm trước, chảy thoai thoải xuống biển. Chỗ chảy '
      'chậm, lớp vỏ ngoài nhăn lại thành nếp. Chỗ có nhiều khí, đá đầy lỗ như tổ ong.',
      'These rocks were lava that poured out millions of years ago and ran gently down to the sea. Where it '
      'moved slowly, its skin wrinkled into folds. Where there was a lot of gas, the rock is full of holes like '
      'a honeycomb.',
    ),
    SightSection(
      SightTopic.visit,
      'Có thể đi bộ hoặc đạp xe từ cầu tàu, ghé Bãi Hang và Bãi Sau trong cùng một buổi. Sáng sớm và chiều muộn '
      'ít nắng gắt.\nTrên bãi không có người cứu hộ thường trực mà app biết được, nên hãy tự trông chừng trẻ '
      'nhỏ.',
      'You can walk or cycle from the pier and see Bãi Hang and Bãi Sau in one trip. Early morning and late '
      'afternoon are not so hot.\nWe do not know of a regular lifeguard here, so please watch your children.',
    ),
  ]),
  'sight_tovonuoc': SightMore([
    SightSection(
      SightTopic.nature,
      'Vòm cũng là đá bazan như ngoài bờ. Nước và sóng len vào các khe nứt, phá dần phần đá yếu, để lại vòm đá '
      'này. Việc ấy diễn ra từ rất lâu.\nBáo VnExpress đưa tin thợ lặn gặp vòm đá này năm 2014. Số đo trên báo '
      'khi đó nhỏ hơn; app ghi theo Địa chí huyện Lý Sơn.',
      'The arch is basalt, like the rocks on the shore. Water and waves worked into the cracks and slowly broke '
      'the weak rock, leaving this arch. It took a very long time.\nVnExpress reported in 2014 that divers had '
      'found the arch. The numbers in the news were smaller. This app follows the Lý Sơn district book.',
    ),
    SightSection(
      SightTopic.see,
      'Trên mặt vòm là cả một vườn san hô nhiều màu. Càng xuống sâu, bạn càng gặp nhiều sinh vật sống ở đáy, và '
      'có thể đặt chân lên nền cát.\nKhông biết lặn thì ngắm Cổng Tò Vò trên Đảo Lớn, hai nơi do cùng một cách '
      'mà thành.',
      'The top of the arch is a garden of colorful coral. The deeper you go, the more bottom animals you meet, '
      'and you can stand on the sand.\nIf you do not dive, see Tò Vò Gate on the main island. The same forces '
      'made both.',
    ),
  ], sources: [undersea]),
};
