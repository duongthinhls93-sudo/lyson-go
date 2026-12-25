import 'sight.dart';
import 'sight_sections.dart';
import 'sights_nature.dart';
import 'sights_temples.dart';

/// Nội dung đọc thêm của các điểm thiên nhiên và Đảo Bé.
const natureSections = <String, SightMore>{
  'sight_daobe': SightMore([
    SightSection(
      SightTopic.see,
      'Đảo chỉ rộng 0,69 km² nên đi bộ hoặc đạp xe là đủ. Gần cầu tàu là làng bích họa và đường hoa giấy. Phía '
      'sau đảo là Bãi Hang, nơi tắm và ngắm san hô. Hòn Đụn và Mom Tàu hợp với người thích xem dấu vết núi '
      'lửa.\nNăm 2014, thợ lặn tìm thấy một vòm đá dung nham dưới biển gần đảo. Vòm dài khoảng 20 m, san hô '
      'mọc dày, đỉnh vòm cách mặt nước khoảng 6 m.',
      'The island covers only 0.69 km², so walking or cycling is enough. The painted village and a lane of '
      'paper flowers are near the pier. Bãi Hang, the place to swim and see coral, is on the far side. Hòn Đụn '
      'and Mom Tàu are for people who like volcanic rocks.\nIn 2014 divers found a lava arch under the sea '
      'near the island. It is about 20 m long and covered with coral, and its top is about 6 m below the '
      'surface.',
    ),
    SightSection(
      SightTopic.life,
      'Người dân sống bằng nghề đánh bắt, nuôi trồng thủy sản, trồng hành tỏi và làm du lịch. Ruộng ở đây chia '
      'thành bậc thang, bờ ruộng xếp bằng đá núi lửa. Tiến sĩ Nguyễn Đăng Vũ, nhà nghiên cứu văn hóa Quảng '
      'Ngãi, thấy cảnh này giống đảo Jeju của Hàn Quốc.\nMón nên thử: cua huỳnh đế, nhum biển, cá tà ma, ốc cừ '
      'và các món làm từ tỏi.',
      'People live from fishing, fish farming, onions and garlic, and tourism. The fields are cut into '
      'terraces with walls of volcanic stone. Dr. Nguyễn Đăng Vũ, who studies the culture of Quảng Ngãi, says '
      'they look like the fields on Jeju Island in South Korea.\nTry the local crab, sea urchin, reef fish and '
      'sea snails, and anything cooked with garlic.',
    ),
    SightSection(
      SightTopic.visit,
      'Mùa đẹp nhất là từ tháng 4 đến tháng 8, khi biển êm và nước trong. Mùa đông gió lớn, ca nô có thể '
      'nghỉ.\nVnExpress (2026) ghi ca nô rời cảng Lý Sơn từ 7h đến 11h20, chuyến về từ 10h đến 14h30, vé khứ '
      'hồi 100.000–120.000 đồng. Giờ và giá hay đổi, cần kiểm tra lại tại cảng trước khi đi.\nNếu ngủ lại một '
      'đêm, bạn có thể đi câu mực, chèo ván đón bình minh, đạp xe ngắm hoàng hôn ở bến tàu. Buổi tối trên đảo '
      'rất yên, ít chỗ vui chơi.',
      'The best months are April to August, when the sea is calm and clear. In winter the wind is strong and '
      'boats may stop.\nVnExpress (2026) says speedboats leave Lý Sơn harbor from 7:00 to 11:20 and come back '
      'from 10:00 to 14:30, with a return ticket at 100,000–120,000 VND. Times and prices change often, so '
      'please check at the harbor before you go.\nIf you stay one night, you can go squid fishing, paddle a '
      'board at sunrise or cycle along the pier at sunset. Evenings are very quiet, with little to do.',
    ),
  ], sources: [vneMaldives, smallIslandNews, garlicStory, undersea, vneSummer]),
  'sight_tovo': SightMore([
    SightSection(
      SightTopic.nature,
      'Cổng là phần còn lại của dải dung nham bazan từ núi lửa Giếng Tiền. Theo tài liệu xếp hạng mà VnExpress '
      'dẫn lại, khoảng 6.000 năm trước nước biển dâng lên và sóng bắt đầu phá tầng đá này. Sau đó biển rút, '
      'sóng tiếp tục đánh vỡ lớp đá yếu ở giữa, còn phần trên thành vòm.\nViệc này vẫn đang tiếp diễn: ngay '
      'mực nước hôm nay, sóng đang mài thêm một thềm đá mới.',
      'The arch is what is left of a basalt lava flow from the Giếng Tiền volcano. According to the heritage '
      'file quoted by VnExpress, the sea rose about 6,000 years ago and waves began to break this layer of '
      'rock. When the sea went down again, the waves kept breaking the weaker rock in the middle, and the top '
      'became an arch.\nIt is still going on: at today\'s sea level the waves are cutting a new rock shelf.',
    ),
    SightSection(
      SightTopic.see,
      'Nhiều người tới đây ngắm hoàng hôn. Khi chụp, hãy đứng dưới bãi đá và hướng máy lên, vòm đá sẽ trông '
      'rất lớn. Đêm quang mây, có thể thấy dải Ngân Hà vào khoảng nửa đêm.\nTừ cuối tháng 12 đến tháng 4, rêu '
      'xanh phủ các bãi đá ven biển Lý Sơn.',
      'Many people come here for the sunset. To take photos, stand on the rocks below and point the camera up, '
      'and the arch will look huge. On a clear night you may see the Milky Way around midnight.\nFrom late '
      'December to April, green moss covers the rocky shores of Lý Sơn.',
    ),
    SightSection(
      SightTopic.visit,
      'Khu vực được bảo vệ rộng 26.000 m², gồm cổng, thềm đá, bãi đá và rạn san hô chung quanh. Đừng lấy đá '
      'hay san hô làm kỷ niệm.\nCó thể đi cùng buổi với Chùa Đục và núi Giếng Tiền, vì ba nơi ở gần nhau.',
      'The protected area covers 26,000 m². It includes the arch, the rock shelf, the rocky shore and the '
      'coral around it. Do not take stones or coral home.\nYou can see it together with Chùa Đục and the Giếng '
      'Tiền volcano, as the three places are close to each other.',
    ),
  ], sources: [archNews, safetyNews, vneSummer, vneGuide]),
  'sight_thoiloi': SightMore([
    SightSection(
      SightTopic.nature,
      'Núi lửa này phun lên từ vùng biển nông. Tro và đá vụn rơi xuống, lắng thành từng lớp mà ngày nay thấy '
      'rõ ở Hang Câu và Chùa Hang. Sườn phía bắc bị sóng ăn mòn dần, tạo nên những vách đá và hang động '
      'ấy.\nTuổi của núi được ghi rất khác nhau. Cẩm nang Lý Sơn ghi khoảng 11 triệu năm. Nghiên cứu đo tuổi '
      'đá năm 2025 cho kết quả trẻ hơn nhiều, khoảng 1 triệu năm.',
      'This volcano rose from a shallow sea. Ash and broken rock fell and settled in layers, which you can see '
      'today at Hang Câu and Chùa Hang. Waves slowly cut into the northern side and made those cliffs and '
      'caves.\nSources give very different ages. The Lý Sơn handbook says about 11 million years. A study that '
      'dated the rocks in 2025 found them much younger, about 1 million years.',
    ),
    SightSection(
      SightTopic.see,
      'Từ trên núi nhìn được gần hết đảo: ruộng hành tỏi chia ô, làng chài và biển ở mọi phía. Trên sườn núi '
      'thường có bò gặm cỏ và cò trắng.\nMột gợi ý từ khách du lịch: mua cốc xu xoa, món thạch mát nấu từ rau '
      'câu, mang lên đây ngồi ngắm biển.',
      'From the top you can see almost the whole island: squares of onions and garlic, fishing villages, and '
      'the sea on every side. Cows often graze on the slopes, with white egrets around them.\nAn idea from a '
      'visitor: buy a cup of xu xoa, a cool jelly made from seaweed, and bring it up here to look at the sea.',
    ),
    SightSection(
      SightTopic.visit,
      'Xe máy và ô tô đều lên được. Con đường có một bên là sườn núi, một bên là biển, và có lan can dọc '
      'đường.\nỞ độ cao khoảng 100 m có một bãi đất rộng nằm ngoài lan can. Đá ở đó đã mục, dễ vỡ vụn, gió lại '
      'mạnh nên rất dễ trượt chân. Hãy đứng bên trong lan can.',
      'Motorbikes and cars can both drive up. The road has the slope on one side and the sea on the other, '
      'with a guard rail along it.\nAt a height of about 100 m there is a wide open space outside the rail. '
      'The rock there is weathered and breaks into small pieces, and the wind is strong, so it is very easy to '
      'slip. Please stay inside the rail.',
    ),
  ], sources: [safetyNews, vne3days, vneSummer]),
  'sight_toi': SightMore([
    SightSection(
      SightTopic.story,
      'Năm 2017, tỏi Lý Sơn được chọn vào Top 10 đặc sản quà tặng Việt Nam. Năm 2025, tỏi đạt OCOP 5 sao, hạng '
      'cao nhất của chương trình "mỗi xã một sản phẩm".\nĐảo có hơn 300 ha tỏi, mỗi năm thu khoảng 2.000 đến '
      '3.000 tấn.',
      'In 2017 Lý Sơn garlic was named one of the Top 10 gift foods of Vietnam. In 2025 it earned 5 OCOP '
      'stars, the highest level of the "one commune, one product" program.\nThe island grows more than 300 ha '
      'of garlic and harvests about 2,000 to 3,000 tonnes a year.',
    ),
    SightSection(
      SightTopic.see,
      'Ruộng được chia ô bằng bờ đá núi lửa, xếp bậc theo sườn đất. Tiến sĩ Nguyễn Hoàng, chuyên gia làm việc '
      'tại Nhật Bản, gọi những bờ đá trồng tỏi này là "độc nhất vô nhị" ở Việt Nam.\nTỏi thường trồng vào '
      'tháng 9, tháng 10 và thu hoạch vào tháng 2, tháng 3 năm sau. Khoảng giữa hai mùa đó là lúc ruộng xanh.',
      'The fields are divided by walls of volcanic stone that step down the slopes. Dr. Nguyễn Hoàng, an '
      'expert who works in Japan, calls these garlic terraces one of a kind in Vietnam.\nGarlic is usually '
      'planted in September and October and harvested in February and March. Between the two, the fields are '
      'green.',
    ),
    SightSection(
      SightTopic.life,
      'Cách nhận ra tỏi Lý Sơn: củ nhỏ, trung bình chỉ nặng gần 8 g, vỏ trắng như vôi, ruột trắng ngà. Mùi '
      'thơm dịu, ít cay, hơi ngọt ở đầu lưỡi.\nTừ tỏi, người dân làm tỏi đen, rượu tỏi, tỏi ngâm mật ong. Cuối '
      'năm âm lịch có thêm món gỏi tỏi non.',
      'How to know Lý Sơn garlic: the bulbs are small, on average just under 8 g, with skin as white as lime '
      'and ivory flesh. The smell is gentle, and the taste is mild and a little sweet.\nPeople also make black '
      'garlic, garlic wine and garlic in honey. At the end of the lunar year there is a salad of young garlic '
      'too.',
    ),
  ], sources: [garlicStory, garlicMark, vneGuide]),
  'sight_hangcau': SightMore([
    SightSection(
      SightTopic.nature,
      'Vách đá là sườn ngoài của núi lửa Thới Lới, hình thành hơn 1 triệu năm trước. Các lớp mỏng trên vách là '
      'tro và đá vụn của núi lửa rơi xuống rồi lắng lại. Sóng khoét vào chân vách, nên phần đá phía trên nhô '
      'ra ngoài.',
      'The cliff is the outer side of the Thới Lới volcano, formed more than 1 million years ago. The thin '
      'layers are volcanic ash and broken rock that fell and settled. Waves cut into the foot of the cliff, so '
      'the rock above hangs over.',
    ),
    SightSection(
      SightTopic.life,
      'Nước trong thì đứng trên ghềnh cũng thấy rong biển đung đưa trên rạn san hô. Người Quảng Ngãi nấu rau '
      'câu thành xu xoa, món thạch mát của mùa hè. Đây cũng là chỗ câu cá quen thuộc của người dân.',
      'When the water is clear, you can see seaweed moving on the coral from the rocks above. People in Quảng '
      'Ngãi cook it into xu xoa, a cool summer jelly. Local people also come here to fish.',
    ),
    SightSection(
      SightTopic.visit,
      'Giữa trưa mùa hè ở đây rất nóng, nên đến vào sáng sớm hoặc xế chiều. Chùa Hang ở ngay bên cạnh, có thể '
      'đi cả hai nơi trong một buổi.\nTrước khi lặn hay chèo kayak, hãy hỏi người cho thuê về sóng, con nước '
      'và chỗ nào sâu.',
      'It is very hot here at noon in summer, so come early in the morning or late in the afternoon. Chùa Hang '
      'is right next to it, so you can see both in half a day.\nBefore you snorkel or paddle, ask the rental '
      'people about the waves, the tide and where it gets deep.',
    ),
  ], sources: [wonderNews, vneGuide, vneSummer]),
  'sight_giengtien': SightMore([
    SightSection(
      SightTopic.nature,
      'Trên đảo có 5 ngọn núi, tất cả đều là dấu tích núi lửa. Giếng Tiền đứng thứ hai về độ lớn, miệng núi '
      'còn rất tròn. Rìa phía bắc của núi giáp biển. Người dân đục vào vách ở phía này để làm Chùa Đục, vì vậy '
      'chùa mới có tên như thế.',
      'There are 5 mountains on the island, all of them old volcanoes. Giếng Tiền is the second largest, and '
      'its crater is still very round. Its northern edge meets the sea. People cut into the rock wall on this '
      'side to make Chùa Đục, and that is where the temple gets its name: "đục" means to carve.',
    ),
    SightSection(
      SightTopic.story,
      'Trên núi còn chuyện về nước ngọt: ngày xưa, thuyền buôn đi qua thường ghé vào đây mua nước.\nTrận bão '
      'số 12 năm 2017 làm núi bị nứt nhiều chỗ, hàng chục mét khối đất đá đổ xuống trước Chùa Đục. Vài khối đá '
      'lớn đã bắt đầu xê dịch. Vì vậy Lý Sơn đặt biển cảnh báo và cấm vào những chỗ dễ sạt lở, trong lúc chờ '
      'cơ quan chuyên môn khảo sát.',
      'There is also a story about fresh water: trading ships used to stop here to buy it.\nStorm No. 12 in '
      '2017 cracked the mountain in many places, and tens of cubic meters of earth and rock fell in front of '
      'Chùa Đục. Some large rocks have started to move. So Lý Sơn put up warning signs and closed the places '
      'where rocks may fall, while experts study what to do.',
    ),
    SightSection(
      SightTopic.see,
      'Khi lối lên được mở lại, đỉnh Liêm Tự là chỗ nhìn trọn lòng núi hình chảo phủ cỏ xanh, Đảo Bé và những '
      'cánh đồng hành tỏi. VnExpress xếp đây vào những chỗ ngắm bình minh và hoàng hôn đẹp nhất đảo.',
      'When the path opens again, Đỉnh Liêm Tự is the place to see the whole green crater, Đảo Bé and the '
      'fields of onions and garlic. VnExpress lists it among the best places on the island for sunrise and '
      'sunset.',
    ),
  ], sources: [pagodaNews]),
  'sight_mucu': SightMore([
    SightSection(
      SightTopic.see,
      'Hòn Mù Cu nằm ở cực đông của Đảo Lớn, quay mặt thẳng ra hướng mặt trời mọc. VnExpress gọi khu này là '
      'điểm đón bình minh đẹp nhất đảo. Cẩm nang Lý Sơn thì gợi ý thêm một lần ghé vào buổi chiều để ngắm '
      'hoàng hôn.',
      'Hòn Mù Cu lies at the eastern end of the main island and faces the rising sun. VnExpress calls this '
      'area the best place on the island for sunrise. The Lý Sơn handbook also suggests a second visit in the '
      'late afternoon for sunset.',
    ),
    SightSection(
      SightTopic.visit,
      'Hãy có mặt trước giờ mặt trời mọc khoảng nửa giờ, vì trời đổi màu đẹp nhất vào lúc đó.\nNgắm xong, bạn '
      'có thể đi tiếp Hải đăng Lý Sơn, Hang Câu rồi Chùa Hang. Các nơi này nằm nối nhau ở phía đông và đông '
      'bắc đảo, vừa đủ một buổi sáng.',
      'Be there about half an hour before sunrise, as the sky has the best colors then.\nAfter that you can go '
      'on to the Lý Sơn Lighthouse, Hang Câu and Chùa Hang. They follow one another along the east and '
      'northeast of the island and make a good morning.',
    ),
  ], sources: [vneSummer]),
  'sight_baihang': SightMore([
    SightSection(
      SightTopic.nature,
      'Lớp đá đen phía trên là dung nham loãng. Khi chảy qua các khe, dung nham nhỏ xuống rồi đông lại thành '
      'những giọt đá, nhìn kỹ trên vách sẽ thấy.\nLớp đá vàng đỏ bên dưới cổ hơn nhiều, có thể đã vài triệu '
      'năm tuổi. Theo cẩm nang Lý Sơn, chỉ vùng Ba Làng An trong đất liền mới có lớp đá giống vậy.',
      'The black rock on top is thin, runny lava. As it flowed through cracks it dripped and set into stone '
      'drops, which you can find if you look closely at the wall.\nThe yellow and red rock below is much '
      'older, maybe several million years. According to the Lý Sơn handbook, only Ba Làng An on the mainland '
      'has a similar layer.',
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
      'Ở đây có hai chóp núi lửa: Hòn Đụn và một chóp nhỏ hơn, cách khoảng 100 m về phía đông bắc. Đáy miệng '
      'núi nay gần như ngang mực nước biển.\nSóng đang ăn dần vào Hòn Đụn. Nhờ vậy bạn thấy được cả mặt trong '
      'lẫn mặt ngoài của thành miệng núi lửa, thứ mà ở núi khác thường bị đất và cỏ che kín.',
      'There are two volcanic cones here: Hòn Đụn, and a smaller one about 100 m to the northeast. The floor '
      'of the crater is now almost at sea level.\nWaves are slowly cutting into Hòn Đụn. That is why you can '
      'see both the inside and the outside of the crater wall, which soil and grass usually hide on other '
      'volcanoes.',
    ),
    SightSection(
      SightTopic.visit,
      'Nên đi cùng Mom Tàu, bãi đá cách đây khoảng 200 m về phía đông. Xem xỉ núi lửa đỏ ở Hòn Đụn trước, rồi '
      'ra xem dung nham đen ở Mom Tàu, bạn sẽ thấy cùng một vùng núi lửa mà có hai loại đá khác hẳn nhau.',
      'See it together with Mom Tàu, the rock field about 200 m to the east. Look at the red cinders of Hòn '
      'Đụn first, then the black lava of Mom Tàu: one volcanic area, two very different rocks.',
    ),
  ]),
  'sight_momtau': SightMore([
    SightSection(
      SightTopic.nature,
      'Bãi đá rộng hơn 100 m². Dung nham ở đây đặc, dày và chảy rất chậm. Lớp vỏ ngoài nguội trước, bị phần '
      'nóng bên dưới đẩy đi nên nhăn lại thành từng nếp như sợi thừng. Kiểu đá này được mô tả lần đầu ở '
      'Hawaii.\nKhi dung nham chảy ra, nơi đây còn là đất khô, khoảng 3.000 đến 4.000 năm trước. Về sau nước '
      'biển dâng lên, bãi đá mới thành một mỏm riêng ngoài bờ.',
      'The rock field covers more than 100 m². The lava here was thick and moved very slowly. Its skin cooled '
      'first and was pushed along by the hot part below, so it wrinkled into folds like rope. This kind of '
      'rock was first described in Hawaii.\nWhen the lava came out, this was still dry land, about 3,000 to '
      '4,000 years ago. Later the sea rose, and the rocks were cut off from the shore.',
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
      'Chữ khắc trên đá trong chùa kể rằng dưới thời vua Lê Kính Tông, khoảng 400 năm trước, vị quan Trần Công '
      'Thành được cử ra giữ đảo rồi lập chùa. Chừng 100 năm sau, con cháu ông là Trần Châu và Trần Tiềm sửa '
      'sang thêm.\nSách Đại Nam nhất thống chí ghi nơi đây ban đầu là đền của người Chăm, thờ các vị thần Bà '
      'La Môn. Ngày trước, khi có cướp biển hoặc giông bão, người dân vào các hang quanh chùa để ẩn nấp.',
      'Words carved in the rock say that about 400 years ago, under King Lê Kính Tông, an official named Trần '
      'Công Thành was sent to guard the island and founded the temple. About 100 years later his descendants '
      'Trần Châu and Trần Tiềm repaired it.\nThe old book Đại Nam nhất thống chí says it was first a Cham '
      'temple to Hindu gods. In the past, people hid in the caves around it from pirates and storms.',
    ),
    SightSection(
      SightTopic.worship,
      'Giữa hang là bàn thờ ba vị Phật: A Di Đà, Như Lai và Di Lặc. Bên trái là bàn thờ tổ sư Đạt Ma. Chùa còn '
      'thờ những người lập chùa và các vị mở đất của làng An Hải.\nNgoài sân, tượng Phật Bà Quan Âm nhìn ra '
      'biển. Ngư dân tin Phật Bà che chở cho những chuyến ra khơi.',
      'In the middle of the cave is an altar to three Buddhas: Amitabha, Shakyamuni and Maitreya. On the left '
      'is an altar to the master Bodhidharma. The temple also honors its founders and the first settlers of An '
      'Hải.\nIn the yard, a statue of Quan Âm looks out to sea. Fishermen believe she protects them on every '
      'trip.',
    ),
    SightSection(
      SightTopic.see,
      'Trên vách đá trước cửa hang, từng lớp tro núi lửa xếp chồng lên nhau, có chỗ còn lẫn mảnh san hô. Sân '
      'chùa được đắp đất cao gần tới trần hang, để chắn sóng và che mắt cướp biển.\nBuổi chiều nước rút, những '
      'dải san hô trước sân lộ ra. Có thể đi dạo ngắm hoàng hôn, nhưng đừng giẫm lên san hô sống.',
      'On the cliff in front of the cave, layers of volcanic ash lie one on another, in places with pieces of '
      'coral inside. The yard was raised with earth almost to the roof of the cave, to stop the waves and to '
      'hide it from pirates.\nIn the late afternoon the tide goes out and strips of coral appear in front of '
      'the yard. You can walk there at sunset, but do not step on living coral.',
    ),
  ], sources: [borderStory]),
};
