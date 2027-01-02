import '../services/language.dart';

/// Bản tiếng Anh của phần nội dung viết sẵn trong app: cẩm nang, trợ giúp, cơ sở,
/// lịch trình mẫu, đặc sản. Tra theo đúng câu tiếng Việt, nên khi sửa một câu
/// tiếng Việt thì sửa luôn câu đó ở đây; test/english_test.dart sẽ báo nếu quên.
String tr(String vietnamese) => AppLanguage.english ? englishTexts[vietnamese] ?? vietnamese : vietnamese;

const englishTexts = <String, String>{
  'Tìm kiếm cứu nạn': 'Search and rescue',
  'Tai nạn trên biển, mất tích, thiên tai': 'Accidents at sea, missing people, natural disasters',
  'Công an': 'Police',
  'An ninh, trật tự': 'Safety and public order',
  'Chữa cháy, cứu hộ': 'Fire and rescue',
  'Cháy nổ, cứu người mắc kẹt': 'Fires, explosions, trapped people',
  'Cấp cứu y tế': 'Ambulance',
  'Tai nạn, bệnh nặng': 'Accidents, serious illness',
  'Cảng Sa Kỳ': 'Sa Kỳ port',
  'Lịch tàu, vé tàu từ đất liền': 'Ferry times and tickets from the mainland',
  'Cảng Bến Đình (Lý Sơn)': 'Bến Đình port (Lý Sơn)',
  'Lịch tàu, vé tàu từ đảo': 'Ferry times and tickets from the island',
  'Trung tâm Y tế Quân dân y': 'Lý Sơn medical center',
  'Bệnh viện trên đảo': 'The hospital on the island',
  'Công an Lý Sơn': 'Lý Sơn police',
  'Mất giấy tờ, mất cắp, an ninh trật tự': 'Lost documents, theft, public order',
  'Đồn Biên phòng Lý Sơn': 'Lý Sơn border guard station',
  'Sự cố ở cảng, trên biển quanh đảo': 'Problems at the port or at sea near the island',
  'Gọi Trung tâm Y tế': 'Call the medical center',
  'Gọi Công an Lý Sơn': 'Call Lý Sơn police',
  'Homestay Cô Thuần': 'Homestay Cô Thuần',
  'An Vĩnh, Đảo Lớn': 'An Vĩnh, main island',
  'Homestay bình dân trên Đảo Lớn. Chủ nhà nhiệt tình, hỗ trợ đón cảng, mua vé tàu khứ hồi, cho thuê xe máy. Vị trí gần cảng và chợ, tiện đi lại. Có bữa sáng.':
      'A simple homestay on the main island. The host is helpful and can meet you at the port, buy return ferry tickets and rent you a motorbike. Close to the port and the market, so it is easy to get around. Breakfast available.',
  'Thân thiện · Đón cảng · Bữa sáng': 'Friendly · Port pickup · Breakfast',
  'Nhận phòng từ 13:00': 'Check-in from 13:00',
  'An Bình, Đảo Bé': 'An Bình, Đảo Bé',
  'Khu bungalow sinh thái nằm ngay sát biển Đảo Bé. Các căn tách biệt, thoáng mát, có wifi và điều hòa. Bếp phục vụ hải sản tươi. Thuận tiện đi lặn san hô, thuyền thúng ngay trước nhà.':
      'Eco bungalows right by the sea on Đảo Bé. Separate, airy units with Wi-Fi and air conditioning. The kitchen serves fresh seafood. Snorkeling and basket boats are right in front.',
  'Bungalow sát biển · Lặn san hô': 'Seaside bungalows · Snorkeling',
  'Nhận phòng từ 14:00': 'Check-in from 14:00',
  'Khách sạn Central Lý Sơn': 'Central Lý Sơn Hotel',
  'Khách sạn tiêu chuẩn trên Đảo Lớn. Phòng có điều hòa, wifi, nước nóng, TV. Phù hợp gia đình.':
      'A standard hotel on the main island. Rooms have air conditioning, Wi-Fi, hot water and TV. Good for families.',
  'Tiện nghi · Gia đình': 'Comfortable · Family',
  'Đảo Lớn': 'Main island',
  'Vị trí theo OpenStreetMap. Nên hỏi lại trước khi đến.': 'Location from OpenStreetMap. Please check before you go.',
  'Khách sạn Mường Thanh': 'Mường Thanh Hotel',
  'Khách sạn Lý Sơn': 'Lý Sơn Hotel',
  'Khách sạn Hiệp Sĩ': 'Hiệp Sĩ Hotel',
  'An Hải, Đảo Lớn': 'An Hải, main island',
  'Khách sạn mới xây với view biển đẹp phía Nam đảo. Phòng rộng, có ban công hướng biển, bể bơi. Nhà hàng phục vụ hải sản và bữa sáng.':
      'A newly built hotel with a lovely sea view on the south side of the island. Spacious rooms with sea-facing balconies, and a swimming pool. The restaurant serves seafood and breakfast.',
  'View biển · Bể bơi · Mới xây': 'Sea view · Swimming pool · New',
  'Homestay Đảo Bé - Nhà Lâm': 'Homestay Đảo Bé - Nhà Lâm',
  'Nhà dân cải tạo thành homestay trên Đảo Bé. Phòng sạch sẽ, bữa tối hải sản do chủ nhà nấu. Thích hợp trải nghiệm cuộc sống đảo nhỏ, yên tĩnh.':
      'A family house turned into a homestay on Đảo Bé. Clean rooms, with a seafood dinner cooked by the hosts. A good choice for quiet life on a small island.',
  'Đảo Bé · Hải sản nhà làm · Yên tĩnh': 'Đảo Bé · Home-cooked seafood · Quiet',
  'Nhà hàng Long Hiền': 'Nhà hàng Long Hiền (restaurant)',
  'Quán hải sản bình dân. Hải sản tươi sống chọn tại chỗ, có gỏi tỏi non, cháo nhum, tôm sú biển, sò điệp nướng mỡ hành. Không gian rộng, nên đặt bàn trước vì đông khách buổi tối.':
      'A simple seafood place. Pick your live seafood on the spot. They have young garlic salad, sea urchin porridge, tiger prawns and grilled scallops with scallion oil. Plenty of space, but book ahead because evenings are busy.',
  'Hải sản tươi · Gỏi tỏi non · Món nướng': 'Fresh seafood · Young garlic salad · Grilled dishes',
  'Quán Xuân Truyền': 'Quán Xuân Truyền (restaurant)',
  'Quán có gỏi tỏi Lý Sơn, hải sản tươi, có view biển đẹp. Nhân viên phục vụ nhiệt tình, giá cả phải chăng. Nên thử thêm gỏi rong biển và chả cuốn rau câu.':
      'They serve Lý Sơn garlic salad and fresh seafood, with a lovely sea view. Friendly staff and fair prices. Also try the seaweed salad and the seaweed rolls.',
  'Gỏi tỏi Lý Sơn · View biển · Giá tốt': 'Lý Sơn garlic salad · Sea view · Good value',
  'Quán ốc Chị Tư': 'Quán ốc Chị Tư (snail eatery)',
  'Gần chợ Lý Sơn, An Vĩnh, Lý Sơn': 'Near Lý Sơn market, An Vĩnh, Lý Sơn',
  'Quán ốc bình dân ngay gần chợ. Có ốc hương nướng, ốc nhảy xào sả ớt, nghêu hấp. Giá rẻ, phần lượng nhiều. Đông khách buổi chiều tối.':
      'A simple snail eatery right by the market. Grilled sweet snails, snails stir-fried with lemongrass and chili, steamed clams. Cheap, with big portions. Busy in the late afternoon and evening.',
  'Ốc hương · Bình dân · Gần chợ': 'Sweet snails · Simple · Near the market',
  'Quán cơm Bà Hai': 'Quán cơm Bà Hai (rice eatery)',
  'Quán cơm bình dân cho bữa trưa nhanh gọn. Nhiều món chọn sẵn: cá kho, canh chua, rau luộc, trứng chiên. Giá bình dân, phù hợp khách du lịch tiết kiệm.':
      'A simple rice eatery for a quick lunch. Many ready dishes to choose from: braised fish, sour soup, boiled vegetables, fried eggs. Low prices, good for travelers on a budget.',
  'Cơm bình dân · Giá rẻ · Nhanh gọn': 'Rice meals · Cheap · Quick',
  'Trà sữa & Sinh tố Đảo': 'Trà sữa & Sinh tố Đảo (drinks)',
  'Gần UBND xã An Vĩnh, Lý Sơn': 'Near the An Vĩnh commune office, Lý Sơn',
  'Quán nước giải khát phong cách trẻ trên đảo. Sinh tố trái cây tươi, trà sữa, nước ép. Nước mía tỏi Lý Sơn là đặc sản nên thử. Có wifi.':
      'A young-style drinks shop on the island. Fresh fruit smoothies, milk tea and juice. Try the local specialty, sugarcane juice with Lý Sơn garlic. Wi-Fi available.',
  'Sinh tố · Nước mía tỏi · Wifi': 'Smoothies · Garlic sugarcane juice · Wi-Fi',
  'Tour Đảo Bé nửa ngày': 'Đảo Bé half-day tour',
  'Đảo Bé, An Bình': 'Đảo Bé, An Bình',
  'Xuất phát từ cảng Bến Đình, Đảo Lớn': 'Leaves from Bến Đình port, main island',
  'Đi cano ra Đảo Bé (30 phút), ngồi thuyền thúng ngắm san hô với nước trong vắt. Có thể lặn tự do hoặc lặn bình hơi có hướng dẫn viên. Mùa đẹp nhất: tháng 4 – 8, biển lặng, nước trong.':
      'Take a boat to Đảo Bé (30 minutes) and ride a basket boat to see coral in very clear water. You can snorkel, or scuba dive with a guide. Best season: April to August, when the sea is calm and clear.',
  'Cano khứ hồi · Thuyền thúng · Lặn san hô': 'Return boat · Basket boat · Snorkeling',
  'Khởi hành 06:30 hoặc 07:00': 'Leaves at 06:30 or 07:00',
  'Lặn bình hơi ngắm san hô': 'Scuba diving to see coral',
  'Đảo Bé, có hướng dẫn viên': 'Đảo Bé, with a guide',
  'Lặn bình hơi (scuba diving) với hướng dẫn viên chuyên nghiệp. Không cần biết bơi, được trang bị đầy đủ. Ngắm san hô, cá Nemo, nhum biển ở độ sâu 3-8m. Chụp ảnh dưới nước có phụ thu.':
      'Scuba diving with a professional guide. You do not need to know how to swim, and all equipment is provided. See coral, clownfish and sea urchins at a depth of 3-8 m. Underwater photos cost extra.',
  'Lặn bình hơi · Có hướng dẫn · Chụp ảnh': 'Scuba diving · With a guide · Photos',
  'Theo lịch cano ra Đảo Bé': 'Follows the boat times to Đảo Bé',
  'Tour vòng quanh Đảo Lớn': 'Main island tour',
  'Xuất phát từ cảng hoặc homestay': 'Leaves from the port or your homestay',
  'Tour tham quan các điểm nổi bật trên Đảo Lớn bằng xe điện hoặc xe máy. Các điểm: Chùa Hang, Hang Câu, Đỉnh Thới Lới, Cổng Tò Vò, Nhà trưng bày Hải đội Hoàng Sa, ruộng tỏi (mùa tỏi tháng 10-3).':
      'A tour of the main sights on the main island by electric cart or motorbike. Stops: Chùa Hang, Hang Câu, Thới Lới Peak, Tò Vò Gate, the Hoàng Sa Fleet museum and the garlic fields (garlic season, October to March).',
  'Vòng đảo · Xe điện · Nửa ngày': 'Around the island · Electric cart · Half day',
  '07:00 – 11:00 hoặc 14:00 – 17:00': '07:00 – 11:00 or 14:00 – 17:00',
  'Câu cá & Ngắm hoàng hôn': 'Fishing and sunset',
  'Xuất phát từ cảng Bến Đình': 'Leaves from Bến Đình port',
  'Lên thuyền câu cá quanh đảo vào buổi chiều. Dụng cụ câu có sẵn, hướng dẫn viên chỉ cách câu. Cá câu được có thể mang về nhờ nhà hàng chế biến. Ngắm hoàng hôn trên biển cực đẹp.':
      'Go fishing by boat around the island in the afternoon. Fishing gear is provided, and a guide shows you how. You can take your catch to a restaurant to have it cooked. The sunset at sea is beautiful.',
  'Câu cá · Hoàng hôn · Trải nghiệm': 'Fishing · Sunset · Activity',
  'Cho thuê xe Võ Gia': 'Cho thuê xe Võ Gia (motorbike rental)',
  'Cho thuê xe máy. Xe số và xe ga đời mới, bảo dưỡng thường xuyên. Giao xe tận cảng Bến Đình miễn phí. Có nón bảo hiểm, bản đồ đảo đi kèm.':
      'Motorbike rental. Newer manual and automatic bikes, serviced regularly. Free delivery to Bến Đình port. Comes with helmets and an island map.',
  'Giao tận cảng · Xe đời mới · Có nón bảo hiểm': 'Port delivery · Newer bikes · Helmets included',
  'Cho thuê xe Thanh Châu': 'Cho thuê xe Thanh Châu (motorbike rental)',
  'Cho thuê xe máy giá rẻ gần cảng. Xe số Honda Wave, xe ga Vision, Air Blade đầy đủ. Nhận xe và trả xe linh hoạt. Hỗ trợ sửa xe miễn phí nếu hỏng trên đường.':
      'Cheap motorbike rental near the port. Manual Honda Wave bikes, and Vision and Air Blade automatics. Flexible pickup and return. Free repairs if the bike breaks down on the road.',
  'Giá rẻ · Gần cảng · Sửa xe miễn phí': 'Cheap · Near the port · Free repairs',
  'Xe điện tham quan đảo': 'Electric cart island tour',
  'Cảng Bến Đình, Đảo Lớn': 'Bến Đình port, main island',
  'Dịch vụ xe điện chở khách tham quan vòng quanh Đảo Lớn. Phù hợp gia đình có trẻ nhỏ, người lớn tuổi hoặc nhóm bạn. Tài xế kiêm hướng dẫn viên, dừng chụp ảnh tại các điểm đẹp. Lộ trình: Cảng, Chùa Hang, Hang Câu, Đỉnh Thới Lới, Cổng Tò Vò.':
      'Electric carts that take you around the main island. Good for families with small children, older people or groups of friends. The driver is also your guide and stops for photos at the best spots. Route: port, Chùa Hang, Hang Câu, Thới Lới Peak, Tò Vò Gate.',
  'Có tài xế · Vòng quanh đảo · Gia đình': 'With a driver · Around the island · Family',
  'Tỏi Lý Sơn': 'Lý Sơn garlic',
  'Tỏi nhiều tép và tỏi cô đơn': 'Garlic with many cloves, and single-clove garlic',
  'Chọn hàng ghi rõ tên và địa chỉ nơi bán, có mã tra nguồn gốc.':
      "Choose packs with the seller's name and address and a code to trace the origin.",
  'Hỏi giá theo kg và cân trước mặt.': 'Ask the price per kilo and have it weighed in front of you.',
  'Xem hạn dùng, nơi sản xuất và số sao OCOP trên bao bì.':
      'Check the use-by date, the place of production and the OCOP stars on the pack.',
  'Đây là thực phẩm, không thay thuốc chữa bệnh.': 'This is food and does not replace medicine.',
  'Chai rượu, cao lỏng: hỏi hãng bay trước khi để vào hành lý xách tay.':
      'Bottles of wine or liquid extract: ask your airline before you put them in your carry-on bag.',
  'Hành tím': 'Shallots',
  'Chọn củ chắc, khô vỏ, chưa mọc mầm.': 'Choose firm bulbs with dry skin and no sprouts.',
  'Để nơi thoáng, đừng buộc kín trong túi ni lông.': 'Keep them in an airy place. Do not tie them up in a plastic bag.',
  'Rong biển': 'Seaweed',
  'Hỏi rõ rong đã phơi khô hay còn tươi ướp muối.': 'Ask whether the seaweed is dried, or fresh and salted.',
  'Mua của người dân, không tự hái hay nhổ gốc ở bãi đá.':
      'Buy from islanders. Do not pick it yourself or pull it off the rocks.',
  'Hỏi ngày phơi. Hàng tốt khô đều, không ẩm mốc.':
      'Ask when it was dried. Good products are evenly dry, with no damp or mold.',
  'Hỏi giá theo kg trước khi cân.': 'Ask the price per kilo before it is weighed.',
  'Nước mắm và đồ nặng mùi: hỏi hãng tàu, hãng bay trước khi mang.':
      'Fish sauce and strong-smelling food: ask the ferry company and your airline before you bring them.',
  'Tiền Phong: Nhặt san hô chết có thể bị phạt':
      'Tiền Phong: you can be fined for picking up dead coral (in Vietnamese)',
  'Tỏi chế biến sẵn': 'Garlic products',
  'Hàng đóng gói, làm từ tỏi của đảo': 'Packed products made from island garlic',
  'Trồng từ tháng 9 âm lịch, thu hoạch khoảng tháng Giêng.':
      'Planted from the 9th lunar month, harvested around the first.',
  'Bánh ít lá gai': 'Ramie leaf cakes',
  'Món bánh ngày lễ, ngày Tết': 'Cakes for festivals and Tết',
  'Hỏi ngày làm và giữ được mấy ngày. Bánh tươi nên ăn sớm.':
      'Ask when they were made and how long they keep. Fresh cakes are best eaten soon.',
  'Món ăn từ biển của người đảo': 'Food from the sea',
  'Nước mắm, hải sản khô': 'Fish sauce and dried seafood',
  'Vị biển trong bếp của người đảo': 'The taste of the sea in island kitchens',
  'Hỏi người bán tỏi trồng ở đâu.': 'Ask the seller where the garlic was grown.',
  'Vị cay dịu, không gắt. Củ nhỏ vừa, vỏ mỏng và trắng, thơm nhẹ.':
      'A mild heat, not harsh. Small bulbs with thin white skin and a gentle smell.',
  'Tỏi cô đơn, còn gọi là tỏi một, chỉ có một tép trong mỗi củ.':
      'Single-clove garlic, called tỏi cô đơn, has just one clove in each bulb.',
  'Được bảo hộ nhãn hiệu tập thể năm 2009 và chỉ dẫn địa lý năm 2020.':
      'It became a protected trademark in 2009 and a protected geographical indication in 2020.',
  'Người dân trên đảo chế biến tỏi thành hàng đóng gói. Nhiều loại đạt chuẩn OCOP.':
      'People on the island make packed products from their garlic. Many of them have an OCOP rating.',
  'Hành tím Lý Sơn có tiếng trong cả nước. Năm 2018, đảo thu hoạch 10.371 tấn.':
      'Lý Sơn shallots are known all over the country. In 2018 the island harvested 10,371 tons.',
  'Cũng như tỏi, hành được trồng trên lớp cát biển rải mặt ruộng.':
      'Like garlic, shallots grow on a layer of sea sand spread over the field.',
  'Vỏ bánh bằng bột nếp và lá gai. Nhân bằng dừa và đậu phộng, hoặc đậu xanh, thơm mùi gừng.':
      'The outside is sticky rice flour and ramie leaf. The filling is coconut and peanut, or mung bean, with ginger.',
  'Người Lý Sơn gói bánh bằng lá chuối khô, một nét riêng của đảo.':
      'People here wrap the cakes in dry banana leaves, in their own island style.',
  'Vùng biển Lý Sơn có 133 loài rong biển.': 'There are 133 kinds of seaweed in the sea around Lý Sơn.',
  'Có loại để ăn tươi, có loại phơi khô. Rau câu dùng nấu sương sa, một món thạch mát.':
      'Some are eaten fresh and some are dried. Rau câu is cooked into a cool jelly.',
  'Hầu như nhà nào trên đảo cũng biết làm nước mắm: cứ 3 kg cá thì 1 kg muối, ủ 6 tháng.':
      'Almost every family on the island knows how to make fish sauce: 1 kg of salt for every 3 kg of fish, left for 6 months.',
  'Ngày xưa, mắm cá Lý Sơn là đặc sản phải nộp về triều đình hằng năm.':
      'Long ago, salted fish from Lý Sơn was sent to the royal court every year as a tax.',
  'Loại hành có tiếng trong cả nước': 'Shallots known all over the country',
  'San hô, dù còn sống hay đã chết. Tự lấy san hô có thể bị phạt.':
      'Coral, living or dead. You can be fined for taking it.',
  'OCOP là chương trình xếp hạng đặc sản địa phương từ 3 đến 5 sao.':
      'OCOP is a program that rates local specialties from 3 to 5 stars.',
  'Chuẩn bị hành lý': 'What to pack',
  'Giấy tờ': 'ID and papers',
  'Căn cước hoặc hộ chiếu, cần khi mua vé và khi lên tàu. Chụp ảnh lưu trong điện thoại phòng khi mất.':
      'Your passport (or Vietnamese ID card). You need it to buy ferry tickets and to board. Keep a photo of it on your phone in case you lose it.',
  'Thuốc cá nhân': 'Your own medicine',
  'Thuốc say sóng (uống trước khi lên tàu 30 phút), thuốc tiêu hóa và thuốc bạn đang dùng hằng ngày.':
      'Seasickness pills (take them 30 minutes before boarding), stomach medicine and any medicine you take every day.',
  'Người có bệnh nền nên mang đủ thuốc cho cả chuyến, không trông chờ mua trên đảo.':
      'If you have a health condition, bring enough medicine for the whole trip. Do not count on buying it on the island.',
  'Chống nắng': 'Sun protection',
  'Kem chống nắng SPF50+, mũ rộng vành, kính râm, áo chống nắng dài tay. Nắng trên đảo rất gắt, nhất là 10h–15h.':
      'SPF50+ sunscreen, a wide hat, sunglasses and a long-sleeved sun shirt. The sun is very strong, especially from 10:00 to 15:00.',
  'Giày dép': 'Shoes',
  'Dép sandal bám tốt cho đi biển và leo đá. Giày thể thao cho leo Đỉnh Thới Lới. Tránh giày cao gót hoặc dép trơn.':
      'Sandals with a good grip for the beach and rocks. Sports shoes for climbing Thới Lới Peak. Avoid high heels and slippery sandals.',
  'Tiền mặt': 'Cash',
  'Mang đủ tiền mặt. ATM trên đảo ít và có lúc hết tiền. Có nơi chỉ nhận tiền mặt.':
      'Bring enough cash. There are few ATMs on the island and they sometimes run out. Some places only take cash.',
  'Sang Đảo Bé nhớ mang sẵn tiền mặt.': 'Bring cash with you when you go to Đảo Bé.',
  'Túi chống nước': 'Waterproof bag',
  'Túi chống nước cho điện thoại (bắt buộc khi lặn, chèo SUP). Túi ni-lông zip cho giấy tờ và tiền.':
      'A waterproof pouch for your phone (a must for snorkeling or SUP). Zip bags for your papers and money.',
  'Sạc dự phòng': 'Power bank',
  'Pin sạc dự phòng 10.000–20.000 mAh. Một số khu vực sóng yếu, điện thoại tìm sóng nhanh hết pin.':
      'A power bank of 10,000–20,000 mAh. The signal is weak in some places, which drains your phone battery quickly.',
  'An toàn biển đảo': 'Sea and island safety',
  'Tắm biển an toàn': 'Swim safely',
  'Chỉ tắm ở bãi có người. Hỏi người dân chỗ nào tắm được hôm đó. Tránh vùng đá ngầm, dòng chảy xiết.':
      'Only swim where there are other people. Ask islanders where it is safe to swim that day. Avoid submerged rocks and strong currents.',
  'Không tắm biển khi sóng lớn trên 1,5m hoặc khi có cờ đỏ cảnh báo.':
      'Do not swim when waves are over 1.5 m or when a red flag is up.',
  'Dòng chảy xa bờ (rip current)': 'Rip currents',
  'Nếu bị dòng nước kéo ra xa: KHÔNG bơi ngược dòng. Bơi song song bờ biển để thoát dòng, rồi mới bơi vào bờ. Giơ tay kêu cứu nếu kiệt sức.':
      'If a current pulls you out: do NOT swim against it. Swim along the shore until you are out of the current, then swim back in. Raise your arm and call for help if you are exhausted.',
  'Đi tàu khi sóng lớn': 'On the ferry in rough sea',
  'Ngồi giữa tàu ít lắc nhất. Uống thuốc say sóng trước 30 phút. Nhìn ra đường chân trời thay vì nhìn điện thoại.':
      'The middle of the boat moves the least. Take seasickness pills 30 minutes before. Look at the horizon, not at your phone.',
  'Khi cảng thông báo tạm dừng tàu: KHÔNG thuê tàu cá hoặc cano nhỏ để vượt biển.':
      'When the port stops the ferries: do NOT hire a fishing boat or a small speedboat to cross the sea.',
  'Lặn ngắm san hô': 'Snorkeling and diving',
  'Mặc áo phao, không đi một mình. Kiểm tra kính lặn trước khi xuống nước. Không lặn khi mệt hoặc vừa uống rượu.':
      'Wear a life jacket and do not go alone. Check your mask before you get in the water. Do not dive when you are tired or have been drinking.',
  'Sóng điện thoại': 'Phone signal',
  'Có nơi trên đảo sóng yếu hoặc mất sóng. Trước khi ra đảo, bạn mở tab Cá nhân, bấm nút bánh răng rồi bấm "Tải về máy" để dùng bản đồ và thuyết minh khi mất mạng.':
      'Some places on the island have a weak signal or none. Before you go, open the Profile tab, tap the gear and then "Download" to use the map and audio guides offline.',
  'Thời tiết thay đổi': 'Changing weather',
  'Thời tiết biển thay đổi nhanh. Luôn kiểm tra dự báo trước khi đi Đảo Bé hoặc lặn. Mùa gió (tháng 9–11) sóng lớn, nhiều tour biển tạm dừng.':
      'The weather at sea changes fast. Always check the forecast before you go to Đảo Bé or go diving. In the windy season (September–November) waves are high and many sea tours stop.',
  'Bảo vệ san hô': 'Protect the coral',
  'Không chạm, không đứng lên san hô': 'Do not touch or stand on coral',
  'San hô là sinh vật sống, mất hàng chục năm để phát triển. Một lần đạp có thể phá hủy cả mảng san hô.':
      'Coral is alive and takes decades to grow. One step can destroy a whole patch.',
  'Vi phạm quy định bảo vệ san hô có thể bị phạt theo Nghị định về bảo tồn biển.':
      'Breaking the coral protection rules can lead to a fine under the marine conservation decree.',
  'Dùng kem chống nắng sinh học': 'Use reef-safe sunscreen',
  'Kem chống nắng hóa học (chứa oxybenzone, octinoxate) làm san hô bị tẩy trắng. Dùng kem chống nắng khoáng chất hoặc mặc áo chống nắng thay thế.':
      'Chemical sunscreens (with oxybenzone or octinoxate) bleach the coral. Use a mineral sunscreen or wear a sun shirt instead.',
  'Không lấy san hô, vỏ ốc': 'Do not take coral or shells',
  'Không mang san hô, vỏ ốc, sao biển về làm kỷ niệm. Chúng là phần của hệ sinh thái biển.':
      'Do not take coral, shells or starfish home as souvenirs. They are part of the sea.',
  'Không xả rác xuống biển': 'No litter in the sea',
  'Mang rác về bờ. Nhựa và ni-lông phân hủy hàng trăm năm, gây hại cho rùa biển và cá.':
      'Bring your rubbish back to shore. Plastic takes hundreds of years to break down and harms sea turtles and fish.',
  'Giữ khoảng cách khi chụp ảnh dưới nước': 'Keep your distance when taking underwater photos',
  'Đừng đuổi theo cá hoặc rùa biển. Giữ chân vịt cách đáy ít nhất 50cm để không khuấy cát lên san hô.':
      'Do not chase fish or sea turtles. Keep your fins at least 50 cm above the bottom so you do not stir sand onto the coral.',
  'Sống trên đảo': 'Life on the island',
  'Tiết kiệm nước ngọt': 'Save fresh water',
  'Lý Sơn thiếu nước ngọt quanh năm, phụ thuộc nước mưa và hồ chứa. Tắm nhanh, không xả nước lãng phí. Một số homestay tính phí nước riêng.':
      'Lý Sơn is short of fresh water all year and depends on rain and reservoirs. Take short showers and do not waste water. Some homestays charge for water separately.',
  'Mùa khô (tháng 3–8) nước ngọt rất khan hiếm, đặc biệt trên Đảo Bé.':
      'In the dry season (March–August) fresh water is very scarce, especially on Đảo Bé.',
  'Rác thải': 'Rubbish',
  'Mang túi đựng rác khi đi tham quan. Đảo nhỏ, bãi rác hạn chế. Hạn chế dùng đồ nhựa một lần.':
      'Bring a bag for your rubbish when you go out. It is a small island with little space for waste. Use fewer single-use plastics.',
  'Điện': 'Electricity',
  'Cả Đảo Lớn và Đảo Bé đều có điện lưới quốc gia. Nên sạc đầy pin trước ngày mưa bão, phòng khi mất điện.':
      'Both the main island and Đảo Bé are on the national grid. Charge your devices before a storm in case the power goes out.',
  'Đi lại trên đảo': 'Getting around',
  'Xe máy là phương tiện chính. Đường hẹp, nhiều dốc. Đi chậm, bật đèn, không uống rượu khi lái xe. Mũ bảo hiểm bắt buộc.':
      'Most people ride motorbikes. Roads are narrow with many slopes. Go slowly, use your lights and never drink and ride. Helmets are required.',
  'Đường lên Đỉnh Thới Lới dốc, cua gấp. Người mới lái xe máy nên thuê xe điện an toàn hơn.':
      'The road up Thới Lới Peak is steep with sharp bends. If you are new to motorbikes, an electric cart is safer.',
  'Tôn trọng văn hóa địa phương': 'Respect local culture',
  'Lý Sơn là nơi thờ cúng Hải đội Hoàng Sa. Ăn mặc lịch sự khi vào đình, chùa. Hỏi phép trước khi chụp ảnh người dân.':
      'Lý Sơn honors the sailors of the Hoàng Sa fleet. Dress modestly in temples and pagodas. Ask before you take photos of people.',
  'Giá cả': 'Prices',
  'Hải sản: hỏi giá trước khi gọi, nhất là tôm hùm, mực, ốc bán theo kg. Thuê xe: thỏa thuận giá trước. Dùng app Lý Sơn Go để kiểm tra giá tham khảo.':
      'Seafood: ask the price before you order, especially lobster, squid and snails sold by the kilo. Motorbikes: agree on the price first. Check guide prices in the Lý Sơn Go app.',
  'Thông tin hữu ích': 'Useful information',
  'ATM & ngân hàng': 'ATMs and banks',
  'Agribank có chi nhánh và cây ATM trên Đảo Lớn. Máy có lúc hết tiền, nhất là cuối tuần và dịp lễ.':
      'Agribank has a branch and an ATM on the main island. It sometimes runs out of cash, mostly on weekends and holidays.',
  'Trạm xăng': 'Fuel stations',
  'Cạnh ngã ba phía đông bắc núi Hòn Vung. Nên đổ đủ xăng trước khi đi vòng đảo.':
      'By the junction northeast of Hòn Vung mountain. Fill up before you ride around the island.',
  'Trên Đảo Lớn có trạm xăng, xem vị trí ở tab Bản đồ, nhóm Trạm xăng. Đổ đầy bình trước khi đi vòng đảo.':
      'There is fuel on the main island. See where on the Map tab, under Fuel stations. Fill up before you ride around the island.',
  'Y tế': 'Medical care',
  'Trung tâm Y tế Quân dân y Lý Sơn nằm trên Đảo Lớn, xử lý được cấp cứu cơ bản. Ca nặng sẽ chuyển về đất liền bằng tàu hoặc trực thăng.':
      'The Lý Sơn military-civilian medical center is on the main island and can handle basic emergencies. Serious cases are taken to the mainland by boat or helicopter.',
  'Nhà vệ sinh công cộng': 'Public toilets',
  'Ít nơi có nhà vệ sinh công cộng. Nên đi ở cảng hoặc nơi bạn nghỉ trước khi đi chơi xa, và mang theo giấy vệ sinh.':
      'There are few public toilets. Go at the port or where you are staying before a long trip, and bring toilet paper.',
  'Chợ': 'Markets',
  'Chợ ở An Vĩnh, gần bưu điện, bán hải sản tươi, rau, tỏi, hành. Nên đi sáng sớm, hỏi người dân giờ họp chợ.':
      'The market in An Vĩnh, near the post office, sells fresh seafood, vegetables, garlic and shallots. Go early, and ask islanders for the market hours.',
  'Hầu hết homestay có Wi-Fi. Tốc độ trung bình, có thể chậm giờ cao điểm. Quán cà phê gần cảng thường có Wi-Fi mạnh.':
      'Most homestays have Wi-Fi. The speed is average and can be slow at peak hours. Cafés near the port often have good Wi-Fi.',
  'Lễ Khao lề thế lính Hoàng Sa': 'Khao lề thế lính ceremony for the Hoàng Sa sailors',
  'Đình An Hải: 19 và 20 tháng 2 âm lịch. Đình An Vĩnh: 15 và 16 tháng 3 âm lịch':
      'An Hải: 19th and 20th of the 2nd lunar month. An Vĩnh: 15th and 16th of the 3rd lunar month',
  'Lễ hội lớn nhất Lý Sơn, tưởng nhớ những người lính Hải đội Hoàng Sa. Ngày sau là lễ chính. Người dân thả năm chiếc thuyền nhỏ ra biển. Có năm lễ dời một vài ngày, nên hỏi trước khi đi. Di sản văn hóa phi vật thể quốc gia từ năm 2013.':
      'The biggest festival on Lý Sơn, in memory of the sailors of the Hoàng Sa fleet. The second day is the main one. People send five small boats out to sea. Some years the dates move by a few days, so ask before you go. National intangible cultural heritage since 2013.',
  'Lễ hội đua thuyền Tứ linh': 'Boat race of the Four Sacred Animals',
  'Mùng 4 đến mùng 7 Tết Nguyên đán': '4th to 7th day of the Lunar New Year (Tết)',
  'Mỗi làng An Hải, An Vĩnh có bốn thuyền mang tên Long, Lân, Quy, Phụng, mỗi thuyền 20–25 tay chèo. Mùng 8 Tết, thuyền hai làng đua chung. Di sản văn hóa phi vật thể quốc gia từ năm 2020.':
      'The villages of An Hải and An Vĩnh each have four boats, the Dragon, Unicorn, Turtle and Phoenix, with 20–25 rowers each. On the 8th day of Tết the boats of both villages race together. National intangible cultural heritage since 2020.',
  'Hội dồi bòng An Hải': 'Dồi bòng, the pomelo game of An Hải',
  'Chiều mùng 7 Tết Nguyên đán': 'Afternoon of the 7th day of the Lunar New Year (Tết)',
  'Hai phe tranh nhau một quả bưởi to, gọi là quả bòng, rồi ném vào sọt tre treo trên cột cao của phe mình. Người dân tin ai giành được quả bòng sẽ gặp may cả năm.':
      'Two teams fight for a large pomelo and throw it into their own bamboo basket on a tall pole. People believe that whoever wins the fruit will have good luck all year.',
  'Mùa tỏi Lý Sơn': 'Lý Sơn garlic season',
  'Thu hoạch: khoảng tháng 2–3': 'Harvest: around February–March',
  'Cánh đồng tỏi xanh mướt chuyển vàng, nông dân nhổ tỏi phơi trên bãi cát. Cơ hội trải nghiệm trồng và thu hoạch tỏi cùng người dân.':
      'The green garlic fields turn yellow, and farmers pull up the garlic and dry it on the sand. A chance to plant and harvest garlic with local people.',
  'Mùa hè du lịch': 'Summer season',
  'Tháng 4–8': 'April–August',
  'Biển lặng, nước trong, lý tưởng cho lặn ngắm san hô và tour Đảo Bé. Cao điểm nhất là 30/4–1/5 và tháng 6–7. Đặt phòng và vé tàu trước 2–4 tuần.':
      'Calm, clear sea, ideal for snorkeling and Đảo Bé tours. The busiest times are 30 April–1 May and June–July. Book rooms and ferry tickets 2–4 weeks ahead.',
  'Mùa gió': 'Windy season',
  'Tháng 9–11': 'September–November',
  'Sóng lớn, gió mạnh. Nhiều tour biển và tàu ra Đảo Bé tạm dừng. Vẫn tham quan được Đảo Lớn. Giá phòng thấp, ít khách.':
      'High waves and strong wind. Many sea tours and boats to Đảo Bé stop. You can still visit the main island. Room prices are low and there are few visitors.',
  'Mùa biển động': 'Rough sea season',
  'Tháng 12–2': 'December–February',
  'Tàu cao tốc có thể tạm dừng nhiều ngày liên tiếp. Chỉ nên đi nếu linh hoạt về lịch trình. Cảnh đẹp hoang sơ, trải nghiệm cuộc sống đảo thật.':
      'Speedboats may stop for many days in a row. Only come if your plans are flexible. Wild scenery and a taste of real island life.',
  'Bị thương, bị bệnh': 'Injured or ill',
  'Gọi 115. Nói bạn đang ở đảo Lý Sơn, tỉnh Quảng Ngãi, và mốc dễ nhận ra gần đó.':
      'Call 115. Say that you are on Lý Sơn island, Quảng Ngãi province, and name a landmark near you.',
  'Nếu đi được, đến Trung tâm Y tế Quân dân y trên Đảo Lớn.':
      'If you can travel, go to the military-civilian medical center on the main island.',
  'Nhờ nơi đang ở gọi giúp.': 'Ask the place where you are staying to call for you.',
  'Gọi 115': 'Call 115',
  'Đường tới Trung tâm Y tế': 'Way to the medical center',
  'Tàu ngừng khi đang ở đảo': 'Ferries stop while you are on the island',
  'Xem lịch tàu và thông báo mới của cảng.': 'See the ferry times and the latest port notice.',
  'Gọi cảng để hỏi đổi hoặc trả vé.': 'Call the port to ask about changing or returning your ticket.',
  'Hỏi nơi đang ở về việc ở thêm đêm.': 'Ask the place where you are staying about extra nights.',
  'Không thuê tàu cá hoặc ca nô nhỏ để vượt biển.': 'Do not hire a fishing boat or a small speedboat to cross the sea.',
  'Xem lịch tàu': 'Ferry times',
  'Gọi cảng Bến Đình': 'Call Bến Đình port',
  'Mất đồ, bỏ quên đồ': 'Lost or forgotten things',
  'Quên trên tàu hoặc ở cảng: gọi cảng, nói giờ tàu và tên tàu.':
      'Left on the ferry or at the port: call the port and give the ferry time and the boat name.',
  'Quên ở nơi ở, quán ăn, xe thuê: gọi nơi đó trước.':
      'Left at your stay, a restaurant or in a rental: call them first.',
  'Mất giấy tờ, ví, điện thoại hoặc nghi bị lấy cắp: đến trụ sở Công an hoặc gọi 113.':
      'Lost papers, wallet or phone, or you think they were stolen: go to the police station or call 113.',
  'Gọi cảng Sa Kỳ': 'Call Sa Kỳ port',
  'Đường tới Công an': 'Way to the police station',
  'Xe thuê bị hỏng, hết xăng': 'Rental broke down or out of gas',
  'Dừng xe ở chỗ an toàn, tránh khúc cua.': 'Stop in a safe place, away from bends.',
  'Gọi chủ xe trước khi tự sửa. Nên lưu số chủ xe ngay lúc nhận xe.':
      "Call the owner before you repair anything. Save the owner's number when you pick up the bike.",
  'Chụp lại chỗ hỏng để hai bên dễ nói chuyện.': 'Take photos of the damage so it is easier to sort out later.',
  'Đường tới trạm xăng': 'Way to the fuel station',
  'Giá hoặc dịch vụ không như đã hẹn': 'Price or service not as agreed',
  'Nói chuyện với chủ cơ sở trước, đưa lại tin nhắn hoặc bảng giá đã hẹn.':
      'Talk to the owner first and show the messages or price list you agreed on.',
  'Giữ hoá đơn, ảnh bảng giá và tin nhắn.': 'Keep receipts, photos of the price list and messages.',
  'Chưa giải quyết được: gọi 1800 6838, tổng đài hỗ trợ người tiêu dùng của Bộ Công Thương.':
      'Still not solved: call 1800 6838, the consumer hotline of the Ministry of Industry and Trade.',
  'Có đe doạ hoặc xô xát: gọi 113.': 'If there are threats or violence: call 113.',
  'Gọi 1800 6838': 'Call 1800 6838',
  'Đặt chuông nhắc giờ ra cảng': 'Set a reminder to leave for the port',
  'Mở Lịch tàu, chọn chiều đi và ngày.': 'Open Ferries, choose your direction and day.',
  'Ở chuyến của bạn, bấm "Nhắc tôi giờ ra cảng".': 'On your ferry, tap "Remind me to go to the port".',
  'Chọn lịch để lưu, rồi bấm Lưu trong lịch đó.': 'Choose a calendar to save to, then tap Save in that calendar.',
  'Mở lịch của điện thoại xem chuông đã bật chưa.': 'Open your phone calendar and check that the reminder is on.',
  'Mở Lịch tàu': 'Open Ferries',
  'Nhận tin khi tàu ngừng chạy': 'Get a message when ferries stop',
  'Tự báo khi đến gần điểm tham quan': 'Get told when you are near a sight',
  'Mở tab Cá nhân, bấm "Thông báo lịch tàu", tìm ô "Báo khi gần điểm tham quan" rồi bật lên.':
      'Open the Profile tab, tap "Ferry alerts", find "Tell me when I am near a sight" and turn it on.',
  'Điện thoại hỏi quyền thông báo và quyền vị trí thì chọn Cho phép.':
      'When your phone asks about notifications and location, choose Allow.',
  'Để app mở trên màn hình khi đi chơi. Tắt màn hình hoặc đóng app thì app không biết bạn đang ở đâu.':
      'Keep the app open on your screen while you explore. It cannot see where you are when the screen is off or the app is closed.',
  'Tới gần một nơi, app báo tên nơi đó. Chạm để xem hoặc nghe thuyết minh. Đang lái xe thì hãy dừng lại rồi mới xem.':
      'When you get close to a place, the app tells you its name. Tap to read or listen. If you are riding, stop first.',
  'Mỗi nơi chỉ báo một lần trong 7 ngày. Muốn báo lại từ đầu thì tắt rồi bật lại.':
      'Each place is announced once in 7 days. To start over, turn it off and on again.',
  'Mở tab Cá nhân, bấm "Thông báo lịch tàu", tìm ô "Báo khi tàu ngừng chạy" rồi bật lên.':
      'Open the Profile tab, tap "Ferry alerts", find "Tell me when ferries stop" and turn it on.',
  'Tin "Có thể cấm tàu" là dự báo theo sóng, báo trước tối đa 3 ngày. Các tin tàu khác là theo cảng Sa Kỳ.':
      'The alert "Ferries may stop" is a wave forecast, up to 3 days ahead. All other ferry alerts follow Sa Kỳ port.',
  'Điện thoại hỏi quyền thông báo thì chọn Cho phép.': 'When your phone asks about notifications, choose Allow.',
  'Trên iPhone, phải đưa app ra màn hình chính trước. Xem mục "Đưa app ra màn hình chính" trong Trợ giúp.':
      'On iPhone, add the app to your home screen first. See "Add the app to your home screen" in Help.',
  'Trên Android, nên đưa app ra màn hình chính để tin hiện dưới tên Lý Sơn Go thay cho tên trình duyệt.':
      'On Android, add the app to your home screen so alerts appear under Lý Sơn Go instead of your browser.',
  'Mở phần Thông báo': 'Open Alerts',
  'Mở Cài đặt': 'Open Settings',
  'Dùng app khi mất mạng': 'Use the app offline',
  'Lúc còn mạng khoẻ, mở tab Cá nhân, bấm nút bánh răng, tìm ô "Dùng khi mất mạng".':
      'While you have a good connection, open the Profile tab, tap the gear and find "Use offline".',
  'Chọn giọng đọc trong một bài nghe bất kỳ. App chỉ tải giọng bạn đang chọn.':
      'Choose a voice in any audio guide. The app downloads only the voice you have chosen.',
  'Bấm "Tải về máy" và giữ app mở tới khi xong.': 'Tap "Download" and keep the app open until it is done.',
  'Khi mất mạng vẫn nghe thuyết minh, xem bản đồ và chỉ đường được. Lịch tàu và thời tiết cần mạng để cập nhật.':
      'Offline you can still listen to the audio guides, see the map and get directions. Ferry times and weather need a connection to update.',
  'Chỉ đường tới một nơi': 'Get directions to a place',
  'Mở Bản đồ, bấm vào một điểm hoặc gõ tên nơi cần tới.':
      'Open the Map and tap a point, or type the name of the place.',
  'Bấm "Chỉ đường" và cho phép app dùng vị trí.': 'Tap "Directions" and allow the app to use your location.',
  'Chọn Xe máy hoặc Đi bộ. Bấm "Đi theo tôi" để bản đồ chạy theo bạn.':
      'Choose Motorbike or Walk. Tap "Follow me" and the map moves with you.',
  'Mở Bản đồ': 'Open the Map',
  'Lập chuyến đi': 'Plan a trip',
  'Chọn ngày ra đảo, số ngày, số người rồi bấm "Xếp lịch cho tôi".':
      'Choose the day you go to the island, how many days and how many people, then tap "Plan it for me".',
  'Chọn tàu đi và tàu về. App xếp lại lịch theo giờ tàu.':
      'Choose your ferries out and back. The app plans the days around the ferry times.',
  'Bấm "Gửi cho nhóm" để bạn đi cùng có lịch giống bạn.': 'Tap "Send to group" so your friends have the same plan.',
  'Mở Chuyến đi': 'Open My trip',
  'Chia tiền trong nhóm': 'Split costs in your group',
  'Thêm tên từng người trong nhóm.': 'Add the name of each person in the group.',
  'Mỗi khi có người trả tiền, ghi số tiền và ai cùng chia.':
      'Each time someone pays, enter the amount and who shares it.',
  'App tính sẵn ai cần chuyển cho ai bao nhiêu.': 'The app works out who needs to pay whom and how much.',
  'Mở sổ chia tiền': 'Open shared expenses',
  'Nghe thuyết minh': 'Listen to the audio guides',
  'Mở danh sách bài nghe và chọn điểm bạn muốn nghe. Mọi điểm đến trong app đều có bài.':
      'Open the list of audio guides and choose a place. Every sight in the app has one.',
  'Tại điểm có bảng Lý Sơn Go, bấm nút quét ở ô tìm kiếm Trang chủ rồi quét mã trên bảng.':
      'At a sight with a Lý Sơn Go sign, tap the scan button in the search box on Home and scan the code.',
  'Cuối danh sách có ba câu chuyện của đảo, nghe ở đâu cũng được.':
      'At the end of the list are three island stories. You can listen to them anywhere.',
  'Chọn giọng nữ, giọng nam hoặc English ngay trong bài nghe.':
      'Choose the female voice, the male voice or English while you listen.',
  'Mở danh sách bài nghe': 'Open the audio guides',
  'Quét mã': 'Scan a code',
  'Đổi sang tiếng Anh (English)': 'Change the language',
  'Bấm nút English trên ảnh đầu Trang chủ, cạnh chữ Dịch vụ, trong Cài đặt (nút bánh răng ở tab Cá nhân), hoặc ở góc trên trang điểm đến. Trên Bản đồ thì nằm trong nút bộ lọc.':
      'Tap the language button on the photo at the top of Home, next to Services, in Settings (the gear on the Profile tab), or at the top of a sight page. On the Map it is inside the filter button.',
  'Cả app đã có tiếng Anh, trừ các trang dành cho quản trị viên.':
      'The whole app is in English, except the pages for administrators.',
  'Bấm Tiếng Việt ở đúng chỗ đó để quay lại.': 'Tap Tiếng Việt in the same place to go back to Vietnamese.',
  'Con dấu, danh hiệu và ảnh kỷ niệm': 'Stamps, titles and souvenir images',
  'Đến điểm tham quan, mở Hộ chiếu, chọn điểm đó rồi bấm "Tôi đang ở đây" hoặc quét mã QR.':
      'Go to a sight, open the Passport, choose the place and tap "I am here", or scan the QR code.',
  'Có 1 con dấu là tạo được ảnh kỷ niệm. Có 3 con dấu là tạo được giấy chứng nhận.':
      'With 1 stamp you can make a souvenir photo. With 3 stamps you can make a certificate.',
  'Bấm Lưu ảnh hoặc Chia sẻ để đăng lên Facebook, Zalo, TikTok.':
      'Tap Save image or Share to post it on Facebook, Zalo or TikTok.',
  'Mở Hộ chiếu': 'Open the Passport',
  'Viết đánh giá nơi ở, quán ăn, tour, chỗ thuê xe': 'Review a stay, restaurant, tour or bike rental',
  'Mở trang của cơ sở, kéo xuống mục "Đánh giá của khách", bấm Viết đánh giá.':
      'Open the page of the place, scroll down to "Guest reviews" and tap Write a review.',
  'Xác nhận bạn đã đến: bấm lúc đang ở đó, hoặc quét mã QR đánh giá ở quầy.':
      'Confirm your visit: tap while you are there, or scan the review QR code at the desk.',
  'Đăng nhập, chọn số sao rồi viết vài dòng.': 'Sign in, choose the stars and write a few lines.',
  'Muốn sửa hoặc xoá: mở lại trang đó, bấm Sửa đánh giá của bạn.':
      'To change or delete it, open that page again and tap Edit your review.',
  'Mở danh sách nơi ở': 'See places to stay',
  'Tạo tài khoản để không mất dữ liệu': 'Create an account to keep your data',
  'Không có tài khoản vẫn dùng được app. Tài khoản giúp bạn đổi điện thoại mà không mất địa điểm đã lưu, con dấu và chuyến đi.':
      'You can use the app without an account. With one, you can change phones and keep your saved places, stamps and trip.',
  'Mở Đăng nhập, chọn Tạo tài khoản, nhập email và mật khẩu. Có nút Google thì bấm nút đó là xong.':
      'Open Sign in, choose Create account, and enter an email and password. If there is a Google button, just tap that.',
  'Đăng ký bằng email thì mở thư xác minh. Không thấy thì xem mục Thư rác.':
      'If you signed up by email, open the verification email. If you do not see it, check your spam folder.',
  'Muốn xoá tài khoản: mở tab Cá nhân, bấm vào tên của bạn.':
      'To delete your account: open the Profile tab and tap your name.',
  'Mở Đăng nhập': 'Open Sign in',
  'Đưa app ra màn hình chính': 'Add the app to your home screen',
  'iPhone: mở app bằng Safari, bấm nút Chia sẻ, chọn "Thêm vào MH chính".':
      'iPhone: open the app in Safari, tap Share, then choose "Add to Home Screen".',
  'Android: mở app bằng Chrome, bấm dấu ba chấm, chọn "Thêm vào màn hình chính" hoặc "Cài đặt ứng dụng".':
      'Android: open the app in Chrome, tap the three dots, then choose "Add to Home screen" or "Install app".',
  'Lần sau mở app từ biểu tượng Lý Sơn Go.': 'Next time, open the app from the Lý Sơn Go icon.',
  'Lý Sơn 1 ngày': 'Lý Sơn in 1 day',
  'Đi về trong ngày, trải nghiệm nhanh': 'There and back in a day, a quick visit',
  'Tiết kiệm': 'Budget',
  'Khách ít thời gian, đi từ Quảng Ngãi': 'Short on time, coming from Quảng Ngãi',
  'Tàu Sa Kỳ – Lý Sơn': 'Ferry Sa Kỳ – Lý Sơn',
  'Chuyến sớm nhất, có mặt trước 1 tiếng': 'The earliest ferry, be there 1 hour early',
  'Mua vé trước qua cangsaky.com.vn': 'Buy tickets ahead on cangsaky.com.vn',
  'Thuê xe máy tại cảng': 'Rent a motorbike at the port',
  'Nhận xe và bắt đầu vòng đảo': 'Pick up your bike and start around the island',
  'Chùa Hang & Hang Câu': 'Chùa Hang & Hang Câu',
  'Vách đá núi lửa, hang động tự nhiên': 'Volcanic cliffs and natural caves',
  'Đi sớm tránh nắng, mang giày bám': 'Go early to avoid the sun, wear shoes with a good grip',
  'Cổng Tò Vò': 'Tò Vò Gate',
  'Vòm đá bazan biểu tượng Lý Sơn': 'The basalt arch that is the symbol of Lý Sơn',
  'Đỉnh Thới Lới': 'Thới Lới Peak',
  'Ăn trưa hải sản': 'Seafood lunch',
  'Gỏi tỏi Lý Sơn, cá biển tươi': 'Lý Sơn garlic salad and fresh sea fish',
  'Chọn quán có giá niêm yết': 'Choose a place with prices on display',
  'Mua tỏi và đặc sản': 'Buy garlic and specialties',
  'Tỏi cô đơn, hành Lý Sơn, rong biển': 'Single-clove garlic, Lý Sơn shallots, seaweed',
  'Hỏi rõ nguồn gốc, tránh tỏi giả': 'Ask where it was grown, beware of fake garlic',
  'Tàu Lý Sơn – Sa Kỳ': 'Ferry Lý Sơn – Sa Kỳ',
  'Chuyến chiều, kiểm tra giờ trước': 'Afternoon ferry, check the time first',
  'Cần kiểm tra lại với cảng Sa Kỳ': 'Please check with Sa Kỳ port',
  'Vé tàu khứ hồi': 'Return ferry tickets',
  'Thuê xe máy 1 ngày': 'Motorbike for 1 day',
  'Ăn trưa': 'Lunch',
  'Giờ ở đây tính theo tàu ra khoảng 8:00 và tàu về khoảng 15:00. Tàu ra muộn hơn thì bớt điểm':
      'These times assume a ferry out at about 8:00 and back at about 15:00. If your ferry is later, skip a stop',
  'Còn thời gian thì lên Đỉnh Thới Lới, gần Chùa Hang': 'If you have time, go up Thới Lới Peak, near Chùa Hang',
  'Mang kem chống nắng và mũ': 'Bring sunscreen and a hat',
  'Kiểm tra lịch tàu chiều để không lỡ chuyến về': 'Check the afternoon ferry so you do not miss it',
  'Khám phá Lý Sơn': 'Discover Lý Sơn',
  'Trải nghiệm đầy đủ Đảo Lớn + Đảo Bé': 'The main island and Đảo Bé',
  'Phổ biến nhất': 'Most popular',
  'Nhóm bạn, cặp đôi, khách lần đầu': 'Friends, couples, first-time visitors',
  'Tàu cao tốc 35–45 phút': 'Speedboat, 35–45 minutes',
  'Có mặt tại cảng trước 1 tiếng': 'Be at the port 1 hour early',
  'Nhận phòng & thuê xe': 'Check in & rent a motorbike',
  'Gửi đồ ở nơi nghỉ rồi nhận xe máy': 'Drop your bags, then pick up the motorbike',
  'Vách đá núi lửa, cảnh biển tuyệt đẹp': 'Volcanic cliffs and beautiful sea views',
  'Đi sớm tránh nắng gắt': 'Go early to avoid the strong sun',
  'Ăn trưa gỏi tỏi': 'Garlic salad for lunch',
  'Món đặc sản phải thử ở Lý Sơn': 'A local dish you must try on Lý Sơn',
  'Cổng Tò Vò & Đỉnh Giếng Tiền': 'Tò Vò Gate & Giếng Tiền Peak',
  'Chụp ảnh vòm đá, leo núi nhẹ': 'Photos at the rock arch, an easy climb',
  'Miệng núi lửa, view hoàng hôn tuyệt đẹp': 'A volcanic crater with a beautiful sunset view',
  'Ở lại ngắm hoàng hôn': 'Stay for the sunset',
  'Ăn tối hải sản': 'Seafood dinner',
  'Tôm hùm, ốc, cá tươi từ biển': 'Lobster, snails and fresh fish from the sea',
  'Hỏi giá trước khi gọi hải sản theo kg': 'Ask the price before you order seafood by the kilo',
  'Bình minh tại cảng': 'Sunrise at the port',
  'Ngắm bình minh trên biển': 'Watch the sun rise over the sea',
  'Cano ra Đảo Bé': 'Boat to Đảo Bé',
  'Tour nửa ngày Đảo Bé gồm cano + lặn': 'Half-day Đảo Bé tour with boat and snorkeling',
  'Đặt tour trước, phụ thuộc thời tiết': 'Book the tour ahead, it depends on the weather',
  'Hệ san hô nguyên sơ, nước trong vắt': 'Untouched coral and very clear water',
  'Không chạm, không bẻ san hô. Mang kính bơi riêng nếu có':
      'Do not touch or break the coral. Bring your own goggles if you have them',
  'Khám phá Đảo Bé': 'Explore Đảo Bé',
  'Bãi biển hoang sơ, đường làng': 'Wild beaches and village lanes',
  'Ăn trưa trên Đảo Bé': 'Lunch on Đảo Bé',
  'Hải sản tươi, cơm gia đình': 'Fresh seafood and home cooking',
  'Về Đảo Lớn': 'Back to the main island',
  'Cano về, nghỉ trưa tại homestay': 'Boat back and a rest at the homestay',
  'Tỏi cô đơn, hành, rong biển, mực khô': 'Single-clove garlic, shallots, seaweed, dried squid',
  'Có thể đặt giao về nhà sau chuyến đi': 'You may be able to have it sent home after your trip',
  'Chuyến chiều, kết thúc hành trình': 'Afternoon ferry, end of the trip',
  'Vé tàu khứ hồi Sa Kỳ ⇄ Lý Sơn': 'Return ferry tickets Sa Kỳ ⇄ Lý Sơn',
  '1 đêm homestay': '1 night in a homestay',
  'Thuê xe máy 2 ngày': 'Motorbike for 2 days',
  'Tour Đảo Bé (cano + lặn + ăn trưa)': 'Đảo Bé tour (boat + snorkeling + lunch)',
  'Đặt tour Đảo Bé trước ít nhất 1 ngày': 'Book the Đảo Bé tour at least 1 day ahead',
  'Mang giày dép bám tốt cho leo núi': 'Bring shoes with a good grip for climbing',
  'Check thời tiết: sóng lớn thì Đảo Bé có thể hoãn': 'Check the weather: Đảo Bé trips may be put off in high waves',
  'Tiền mặt vẫn cần vì nhiều quán chưa có chuyển khoản':
      'You still need cash, many places do not take bank transfers yet',
  'Lý Sơn tâm linh': 'Sacred Lý Sơn',
  'Chùa, đình, di tích Hoàng Sa': 'Pagodas, communal houses and Hoàng Sa heritage',
  'Tâm linh': 'Spiritual',
  'Người lớn tuổi, gia đình, quan tâm lịch sử': 'Older travelers, families, history lovers',
  'Đình làng An Vĩnh': 'An Vĩnh Communal House',
  'Di tích quốc gia, nơi tổ chức Lễ Khao lề thế lính Hoàng Sa':
      'A national heritage site, where the Khao lề thế lính ceremony for the Hoàng Sa sailors is held',
  'Ăn mặc lịch sự khi vào đình': 'Dress modestly inside',
  'Nhà trưng bày Hải đội Hoàng Sa': 'Hoàng Sa Fleet Museum',
  'Hiện vật, tư liệu về Hải đội Hoàng Sa kiêm quản Bắc Hải':
      'Objects and documents about the Hoàng Sa fleet, which also looked after the northern sea',
  'Ăn trưa cơm gia đình': 'Home-style lunch',
  'Cơm quê với gỏi tỏi, canh rong biển': 'Country cooking with garlic salad and seaweed soup',
  'Âm Linh Tự': 'Âm Linh Tự Shrine',
  'Di tích quốc gia, nơi thờ những người lính Hoàng Sa': 'A national heritage site that honors the Hoàng Sa sailors',
  'Chùa Đục': 'Chùa Đục (pagoda)',
  'Chùa trên sườn núi Giếng Tiền, có tượng Quan Âm lớn nhìn ra biển':
      'A pagoda on the side of Giếng Tiền mountain, with a large statue of the Goddess of Mercy looking out to sea',
  'Phải leo hơn 100 bậc đá': 'There are over 100 stone steps to climb',
  'Chùa Hang': 'Chùa Hang (Cave Pagoda)',
  'Chùa trong hang đá tự nhiên, cảnh biển tuyệt đẹp': 'A pagoda in a natural cave, with beautiful sea views',
  'Hoàng hôn tại Cổng Tò Vò': 'Sunset at Tò Vò Gate',
  'Ngắm mặt trời lặn qua vòm đá': 'Watch the sun set through the rock arch',
  'Ăn tối & nghỉ ngơi': 'Dinner & rest',
  'Hải sản tươi, cà phê buổi tối': 'Fresh seafood and an evening coffee',
  'Cột cờ chủ quyền, nhìn ra Biển Đông': "The flagpole that marks Vietnam's sovereignty, looking out to the sea",
  'Khu mộ gió lính Hoàng Sa': 'Wind tombs of the Hoàng Sa sailors',
  'Nơi yên nghỉ tượng trưng của lính Hoàng Sa': 'Symbolic graves of the Hoàng Sa sailors',
  'Nơi linh thiêng, giữ im lặng': 'A sacred place, please keep quiet',
  'Đình làng An Hải': 'Đình làng An Hải (communal house)',
  'Đình cổ của làng An Hải': 'The old communal house of An Hải village',
  'Thăm ruộng tỏi': 'Visit the garlic fields',
  'Cánh đồng tỏi Lý Sơn, tìm hiểu cách trồng': 'The garlic fields of Lý Sơn and how garlic is grown',
  'Trồng từ khoảng tháng 9, thu hoạch khoảng tháng 2–3':
      'Planted from around September, harvested around February–March',
  'Ăn trưa & mua đặc sản': 'Lunch & specialties',
  'Ăn trưa nhẹ, mua tỏi Lý Sơn chính gốc': 'A light lunch, then buy real Lý Sơn garlic',
  'Kết thúc hành trình tâm linh': 'The end of the spiritual tour',
  'Thuê xe máy / xe điện': 'Motorbike or electric cart',
  '2 bữa trưa, 1 bữa tối': '2 lunches, 1 dinner',
  'Ăn mặc lịch sự khi thăm chùa và đình': 'Dress modestly when you visit pagodas and communal houses',
  'Lễ khao lề thế lính Hoàng Sa: ngày 20 tháng 2 âm lịch ở An Hải, ngày 16 tháng 3 ở An Vĩnh':
      'The Khao lề thế lính ceremony for the Hoàng Sa sailors: 20th of the 2nd lunar month in An Hải, 16th of the 3rd in An Vĩnh',
  'Mang theo nhang nến nếu muốn thắp hương': 'Bring incense and candles if you want to make an offering',
  'Lý Sơn trọn vẹn': 'Lý Sơn in full',
  'Khám phá sâu cả Đảo Lớn và Đảo Bé': 'Both islands in depth',
  'Trải nghiệm sâu': 'In depth',
  'Khách muốn trải nghiệm đầy đủ, nhóm bạn': 'Travelers who want to see it all, groups of friends',
  'Tàu cao tốc, bắt đầu hành trình 3 ngày': 'Speedboat, the start of 3 days',
  'Nhận phòng homestay': 'Check in at the homestay',
  'Gửi đồ, thuê xe máy': 'Drop your bags and rent a motorbike',
  'Vòng bờ Bắc Đảo Lớn': 'Along the north coast of the main island',
  'Hang Câu, Chùa Hang, Cổng Tò Vò': 'Hang Câu, Chùa Hang, Tò Vò Gate',
  'Thử gỏi tỏi và ốc biển': 'Try garlic salad and sea snails',
  'Tìm hiểu lịch sử oai hùng': 'Learn about a proud history',
  'Chùa Đục & Đỉnh Thới Lới': 'Chùa Đục & Thới Lới Peak',
  'Leo núi, ngắm miệng núi lửa': 'Climb up and see the volcanic crater',
  'Hoàng hôn & ăn tối': 'Sunset & dinner',
  'Ngắm hoàng hôn rồi thưởng thức hải sản': 'Watch the sunset, then enjoy seafood',
  'Bình minh & cà phê': 'Sunrise & coffee',
  'Ngắm bình minh tại bờ Đông': 'Watch the sunrise on the east shore',
  'Tour trọn ngày Đảo Bé': 'Full-day Đảo Bé tour',
  'Nước trong vắt, san hô nguyên sơ': 'Very clear water and untouched coral',
  'Dùng kem chống nắng sinh học để bảo vệ san hô': 'Use reef-safe sunscreen to protect the coral',
  'Bãi biển, ghềnh đá, đường làng': 'Beaches, rocky shore and village lanes',
  'Hải sản tươi ngay tại đảo': 'Fresh seafood right on the island',
  'Chèo SUP / Kayak': 'SUP / kayak',
  'Chèo quanh Đảo Bé, ngắm đáy biển': 'Paddle around Đảo Bé and look at the seabed',
  'Nghỉ ngơi tại homestay': 'Rest at the homestay',
  'Câu mực đêm': 'Night squid fishing',
  'Trải nghiệm đi thuyền câu mực với ngư dân': 'Go out by boat to fish for squid with local fishermen',
  'Đặt trước, phụ thuộc thời tiết': 'Book ahead, it depends on the weather',
  'Thăm ruộng tỏi & hành': 'Visit the garlic & shallot fields',
  'Tìm hiểu cách trồng tỏi Lý Sơn': 'Learn how Lý Sơn garlic is grown',
  'Di tích quốc gia, Lễ Khao lề thế lính': 'National heritage site, home of the Khao lề thế lính ceremony',
  'Cột cờ Tổ quốc': 'National flagpole',
  'Chụp ảnh, cảm nhận chủ quyền biển đảo': "Take photos at a landmark of Vietnam's sovereignty at sea",
  'Mua đặc sản': 'Buy specialties',
  'Ăn trưa cuối cùng': 'Last lunch',
  'Thưởng thức bữa cuối trên đảo': 'Enjoy one last meal on the island',
  'Trả phòng & ra cảng': 'Check out & go to the port',
  'Chào tạm biệt Lý Sơn': 'Say goodbye to Lý Sơn',
  'Kết thúc hành trình 3 ngày': 'The end of your 3-day trip',
  '2 đêm homestay': '2 nights in a homestay',
  'Thuê xe máy 3 ngày': 'Motorbike for 3 days',
  'Tour Đảo Bé trọn ngày (cano + lặn + ăn)': 'Full-day Đảo Bé tour (boat + snorkeling + food)',
  'Nên đi vào tháng 4–8 khi biển lặng nhất': 'Best from April to August, when the sea is calmest',
  'Mang theo thuốc say sóng nếu cần': 'Bring seasickness pills if you need them',
  'Tiền mặt vẫn rất cần trên đảo': 'You really do need cash on the island',
  'Kem chống nắng sinh học để bảo vệ san hô': 'Reef-safe sunscreen to protect the coral',
  'Giày dép bám tốt cho leo núi lửa': 'Shoes with a good grip for the volcano',
  'Gia đình vui vẻ': 'Happy family',
  'An toàn, thoải mái cho cả nhà': 'Safe and comfortable for everyone',
  'Gia đình': 'Family',
  'Gia đình có trẻ nhỏ, người lớn tuổi': 'Families with small children, older people',
  'Chọn tàu lớn, ít lắc hơn cho trẻ em': 'Choose a larger ferry, it moves less for children',
  'Trẻ từ 6 tuổi phải có vé riêng. Hỏi phòng vé về giá vé trẻ em':
      'Children aged 6 and over need their own ticket. Ask the ticket office about child fares',
  'Nhận phòng khách sạn': 'Check in at the hotel',
  'Chọn nơi có điều hòa, nước ngọt ổn định': 'Choose a place with air conditioning and a steady water supply',
  'Hỏi trước về nôi / giường phụ cho trẻ': 'Ask ahead about a cot or an extra bed',
  'Chùa Đục (xe điện)': 'Chùa Đục (by electric cart)',
  'Đi xe điện đến chân núi, rồi leo hơn 100 bậc đá':
      'Take the electric cart to the foot, then climb over 100 stone steps',
  'Có thể thuê xe điện cho cả gia đình': 'You can rent an electric cart for the whole family',
  'Chọn quán có chỗ ngồi rộng, phù hợp trẻ': 'Choose a place with plenty of space, good for children',
  'Tắm biển': 'Swim in the sea',
  'Hỏi nơi bạn nghỉ bãi nào nước nông và lặng sóng hôm đó':
      'Ask where you stay which beach is shallow and calm that day',
  'Người lớn luôn ở sát bên, trẻ mặc áo phao': 'Stay within reach of children, and put life jackets on them',
  'Cổng Tò Vò ngắm hoàng hôn': 'Sunset at Tò Vò Gate',
  'Chụp ảnh gia đình với vòm đá biểu tượng': 'Family photos at the famous rock arch',
  'Ăn tối sớm': 'Early dinner',
  'Hải sản tươi, để trẻ nghỉ sớm': 'Fresh seafood, and an early night for the children',
  'Ăn sáng tại chỗ': 'Breakfast where you stay',
  'Phở, bánh, sữa cho trẻ': 'Phở, bread and milk for the children',
  'Hang đá ven biển dưới chân núi Thới Lới': 'A seaside cave at the foot of Thới Lới mountain',
  'Đá trơn, nắm tay trẻ nhỏ': 'The rocks are slippery, hold small children by the hand',
  'Trẻ em thích thú khi nhổ tỏi, hành': 'Children love pulling up garlic and shallots',
  'Ăn nhẹ, mua quà về cho bà con': 'A light meal, then buy gifts for home',
  'Trả phòng, ra cảng': 'Check out & go to the port',
  'Từ từ, không vội, phù hợp nhịp gia đình': "Take it slowly, at the family's pace",
  'Về đất liền an toàn': 'Back safely to the mainland',
  'Mang thuốc say sóng cho trẻ nếu cần': 'Bring seasickness medicine for the children if needed',
  'Vé tàu khứ hồi (cả gia đình)': 'Return ferry tickets (whole family)',
  '1 đêm khách sạn / homestay có điều hòa': '1 night in a hotel or homestay with air conditioning',
  'Thuê xe điện': 'Electric cart',
  'Mang theo thuốc say sóng cho trẻ': 'Bring seasickness medicine for the children',
  'Chọn homestay / khách sạn có điều hòa và nước ngọt':
      'Choose a homestay or hotel with air conditioning and fresh water',
  'Tránh tour lặn sâu cho trẻ dưới 10 tuổi': 'Avoid deep diving tours for children under 10',
  'Mang kem chống nắng SPF50 và mũ rộng vành': 'Bring SPF50 sunscreen and a wide hat',
  'Người khám phá': 'Explorer',
  'Nhà thám hiểm': 'Adventurer',
  'Sứ giả biển đảo': 'Island Messenger',
  'Đại sứ Lý Sơn': 'Lý Sơn Ambassador',
  'Đạt cả ba danh hiệu trên': 'Earn all three titles above',
  'Ảnh kỷ niệm': 'Souvenir photo',
  'Ảnh đảo hoặc ảnh của bạn, kèm con dấu': 'An island photo or your own, with your stamps',
  'Chứng nhận khám phá': 'Explorer Certificate',
  'Tên bạn, danh hiệu và các nơi đã đến': 'Your name, your title and the places you visited',
  'Ngắm hoàng hôn ở Cổng Tò Vò': 'Sunset at Tò Vò Gate',
  'Đá trơn và sắc, giữ khoảng cách với mép sóng.': 'The rocks are slippery and sharp. Keep away from the waves.',
  'Đảo Bé: tắm biển, ngắm san hô': 'Đảo Bé: swimming and coral',
  'Ca nô phụ thuộc thời tiết. Hỏi giờ chạy ở cảng từ hôm trước.':
      'Boats depend on the weather. Ask at the port for the times the day before.',
  'Chỉ tắm khi biển êm. Hỏi người dân chỗ nước sâu.': 'Swim only when the sea is calm. Ask local people where it gets deep.',
  'Hòn Đụn': 'Hòn Đụn',
  'Đá núi lửa vụn và dễ trượt: đi giày kín, đừng đứng sát mép.': 'Loose volcanic rock. Wear closed shoes and stay back from the edge.',
  'Làng bích họa An Bình': 'An Bình Mural Village',
  'Tranh trên tường nhà dân: không vào sân khi chưa hỏi.': 'The paintings are on people\'s homes. Ask before you enter a yard.',
  'Bãi Sau': 'Bãi Sau Beach',
  'Chỉ tắm khi biển êm, không bơi một mình.': 'Swim only when the sea is calm, and never alone.',
  'Hỏi rõ giá theo kg trước khi mua.': 'Ask the price per kilo before you buy.',
  'Nơi thờ tự: mặc kín đáo, giữ yên lặng.': 'A place of worship: dress modestly and keep quiet.',
  'Hang Câu': 'Hang Câu Cave',
  'Đi giày bám tốt.': 'Wear shoes with a good grip.',
  'Đường dốc, nhiều khúc cua. Mang nước và mũ.': 'A steep road with many bends. Bring water and a hat.',
  'Hỏi giờ mở cửa trước khi đến.': 'Ask about opening hours before you go.',
  'Ngắm ruộng tỏi': 'See the garlic fields',
  'Chụp ảnh từ lối đi, không bước vào ruộng.': 'Take photos from the path, do not step into the fields.',
  'Nơi thờ tự: mặc kín đáo.': 'A place of worship: dress modestly.',
  'Đi chậm. Vách đá có vết nứt: làm theo biển báo.': 'Walk slowly. The cliff has cracks, so follow the signs.',
  'Biển, san hô': 'Sea and coral',
  'Núi lửa, hang đá': 'Volcanoes and caves',
  'Lịch sử, văn hoá': 'History and culture',
  'Chụp ảnh': 'Photography',
  'Có trẻ nhỏ': 'With small children',
  'Thuê xe máy': 'Rent a motorbike',
  'Xe điện có tài xế': 'Electric cart with a driver',
};
