part of 'chat_lessons.dart';

// Bài dạy lấy từ báo chí, trang của đặc khu và sách Địa chí huyện Lý Sơn.
// Mỗi bài ghi rõ nguồn và thời điểm, vì giá và giờ trên báo cũ rất nhanh.

const _vnexpress = 'https://vnexpress.net/cam-nang-du-lich-ly-son-4114764.html';
const _fishers = 'https://baovanhoa.vn/ngu-dan-ly-son-lam-du-lich-tu-chinh-nghe-bien-271588.html';
const _stoneWalls =
    'https://baovanhoa.vn/bo-da-nui-lua-tao-nen-nhung-thua-ruong-bac-thang-doc-dao-o-ly-son-269958.html';
const _dolphins = 'https://baovanhoa.vn/dan-ca-heo-hon-10-con-bat-ngo-ghe-tham-gan-cang-ben-dinh-ly-son-256751.html';
const _classThree =
    'https://lyson.quangngai.gov.vn/tin-da-phuong-tien/cong-bo-quyet-dinh-cong-nhan-dac-khu-ly-son-dat-do-thi-loai-iii.html';
const _shallots =
    'https://baovanhoa.vn/dac-khu-ly-son-huong-den-san-xuat-hanh-tim-an-toan-nang-gia-tri-nong-san-270212.html';

const _byNews = (
  'Giá và giờ theo VnExpress, tháng 7/2026. Nên hỏi lại trước khi đi.',
  'Prices and times from VnExpress, July 2026. Please check again before you go.'
);
const _byBook = ('Theo sách Địa chí huyện Lý Sơn, 2024.', 'From the book Địa chí huyện Lý Sơn, 2024.');
const _byReport =
    ('Số liệu của UBND đặc khu Lý Sơn, tháng 8/2026.', 'Figures from the Lý Sơn authorities, August 2026.');

KnowledgeEntry _web({
  required List<String> vi,
  required List<String> en,
  String not = '',
  String englishNot = '',
  required (String, String) say,
  (String, String)? note,
  String? route,
  String? source,
  List<CallTo> Function()? calls,
  (String, String)? about,
  List<String> followUps = const ['Lịch tàu hôm nay', 'Đi đâu trên đảo?'],
  List<String> englishFollowUps = const ['Ferry times today', 'What should I see on the island?'],
}) =>
    _lesson(
      vi: vi, en: en, not: not, englishNot: englishNot, route: route ?? source, //
      reply: (_) => Reply(tr2(say),
          note: note == null ? null : tr2(note),
          route: route ?? source,
          more: [if (route != null && source != null) source],
          calls: calls?.call() ?? const [],
          followUps: AppLanguage.english ? englishFollowUps : followUps,
          about: about == null ? null : tr2(about)),
    );

String tr2((String, String) s) => AppLanguage.english ? s.$2 : s.$1;

List<KnowledgeEntry> _webLessons() => [
      // --- Lịch sử, hành chính, con số ---
      _web(
        vi: [
          'khai phá|khai hoang|lập làng|lập đảo|tiền hiền|ông tiền hiền|bát hiền|thất tộc|đầu tiên ra đảo|người đầu tiên|dòng họ|13 họ|bao nhiêu họ|mấy họ'
        ],
        en: ['first settled|first settlers|settlers|first people|founded the island|founders|who settled'],
        say: (
          'Người Việt ra khai phá Lý Sơn từ đầu thế kỷ 17: còn giữ được văn bản năm 1604 cho người họ Bùi ở xã Tư Cung ra đảo.\n\n'
              'Dân đảo nhớ ơn 15 vị tiền hiền, tức những người đi trước:\n\n• 8 vị từ làng An Hải, gọi là bát hiền\n• 7 vị từ làng An Vĩnh, gọi là thất tộc\n\nNgày nay đảo thờ tiền hiền của 13 dòng họ.',
          'Vietnamese settlers came in the early 17th century. A document from 1604 allowed people of the Bùi family to open up the island.\n\n'
              'Islanders honour 15 founders:\n\n• 8 from An Hải village\n• 7 from An Vĩnh village\n\nFounders of 13 families are worshipped today.'
        ),
        note: _byBook,
        route: '/listen',
        about: ('tiền hiền', 'founders'),
        followUps: const ['Đình làng An Hải', 'Tên cũ của đảo'],
        englishFollowUps: const ['An Hải Communal House', 'Old name of the island'],
      ),
      _web(
        vi: ['nhà cổ|nhà xưa|nhà rường|ngôi nhà cổ'],
        en: ['old house|old houses|ancient house|ancient houses|traditional house|traditional houses'],
        say: (
          'Lý Sơn còn 24 nhà cổ, tuổi từ 150 đến 200 năm, khung bằng gỗ.\n\nĐây là nhà người dân đang ở. Mình chưa biết nhà nào mở cửa đón khách, nên bạn nhờ nơi đang ở hỏi giúp trước khi vào.',
          'Lý Sơn still has 24 old wooden houses, 150 to 200 years old.\n\nFamilies live in them. I do not know which ones welcome visitors, so ask the place where you stay to check first.'
        ),
        note: _byBook,
        route: '/sights',
        about: ('nhà cổ', 'old houses'),
        followUps: const ['Đình làng An Vĩnh', 'Đi đâu trên đảo?'],
      ),
      _web(
        vi: ['hang cò'],
        en: ['hang co'],
        say: (
          'Hang Cò ở bờ nam Đảo Lớn, thôn Tây An Hải, gần đá Bàn Thạch.\n\nChuyện kể ngày xưa hai làng An Vĩnh và An Hải đua ghe để chia ranh. Một bên đi từ Hang Cò, một bên đi từ giếng Xó La, gặp nhau ở đâu thì lấy đó làm ranh.',
          'Hang Cò is a cave on the south shore of the main island, in Tây An Hải hamlet.\n\nIn a local story, the two villages set their border with a boat race. One side left from Hang Cò, the other from Xó La well, and the border was where they met.'
        ),
        note: _byBook,
        route: '/map',
        about: ('Hang Cò', 'Hang Cò'),
        followUps: const ['Giếng Xó La', 'Hang Câu'],
        englishFollowUps: const ['Xó La Well', 'Hang Câu'],
      ),
      _web(
        vi: [
          'đặc khu|là huyện|còn huyện|còn là huyện|lên huyện|xã an vĩnh|xã an hải|xã an bình|thuộc tỉnh nào|thuộc xã|thuộc huyện|sáp nhập'
        ],
        en: ['special zone|administrative|district|commune|province'],
        not: 'ở đâu|đường|công viên|lịch sử', //
        say: (
          'Từ ngày 1/7/2025, Lý Sơn là đặc khu của tỉnh Quảng Ngãi. Không còn huyện Lý Sơn. Các xã An Vĩnh, An Hải, An Bình đã giải thể từ năm 2020.\n\nNgười dân vẫn quen gọi An Vĩnh, An Hải, Đảo Bé, nên hỏi đường bằng các tên này là được.',
          'Since 1 July 2025 Lý Sơn is a special zone of Quảng Ngãi province. It is no longer a district. The communes An Vĩnh, An Hải and An Bình were dissolved in 2020.\n\nPeople still use those names, so you can use them to ask the way.'
        ),
        route: '/map', about: ('đặc khu Lý Sơn', 'Lý Sơn special zone'),
      ),
      _web(
        vi: ['đô thị loại|đô thị loại 3|đô thị loại iii|lên thành phố|thành phố chưa|là thành phố|thị xã|đô thị'],
        en: ['is ly son a city|a city|a town|urban'],
        not: 'từ thành phố|ngủ|phòng|cách thành phố', englishNot: 'from|hotel|quang ngai', //
        say: (
          'Lý Sơn chưa phải thành phố. Tháng 12/2026, đặc khu được công nhận đạt đô thị loại III, tức là một mức xếp hạng về dân số, đường sá, điện nước. Tên gọi vẫn là đặc khu Lý Sơn.',
          'Lý Sơn is not a city. In December 2026 it was recognised as a class III urban area, which is a rating of population and services. Its name is still Lý Sơn special zone.'
        ),
        source: _classThree,
      ),
      _web(
        vi: ['unesco|công viên địa chất|di sản thế giới|geopark|công viên địa chất toàn cầu'],
        en: ['unesco|geopark|world heritage'],
        say: (
          'Chưa. Tỉnh lập Công viên địa chất Lý Sơn – Sa Huỳnh năm 2015, rồi dừng việc đề nghị UNESCO công nhận. Lý Sơn vẫn có nhiều di tích quốc gia và cảnh núi lửa rất đặc biệt.',
          'No. The province set up the Lý Sơn – Sa Huỳnh Geopark in 2015, then stopped its request for UNESCO recognition. The island still has national heritage sites and striking volcanic scenery.'
        ),
        note: ('Theo Báo Việt Nam News và VietnamPlus.', 'Reported by Việt Nam News and VietnamPlus.'),
        route: '/sights',
        followUps: const ['Đảo hình thành thế nào?', 'Đi đâu trên đảo?'],
        englishFollowUps: const ['How was the island formed?', 'What should I see on the island?'],
      ),
      _web(
        vi: [
          'bao nhiêu khách|lượng khách|lượt khách|khách du lịch|du khách|bao nhiêu người du lịch',
          'năm|mỗi năm|đảo|lý sơn|bao nhiêu|lượng|lượt'
        ],
        en: [
          'how many tourists|how many visitors|tourists a year|visitors a year|visitors per year|number of tourists'
        ],
        not: 'nước ngoài|trên tàu|một tàu|mỗi tàu', //
        say: (
          'Năm 2025, Lý Sơn đón hơn 171.000 lượt khách. Bảy tháng đầu năm 2026 đón khoảng 131.000 lượt.',
          'Lý Sơn had over 171,000 visitors in 2025, and about 131,000 in the first seven months of 2026.'
        ),
        note: _byReport, route: '/sights', followUps: const ['Mùa nào đông khách?', 'Mùa nào đẹp nhất?'],
        englishFollowUps: const ['Is it crowded?', 'When is the best season?'],
      ),
      _web(
        vi: [
          'bao nhiêu|mấy',
          'khách sạn|cơ sở lưu trú|homestay|nhà nghỉ|nhà hàng|quán ăn|tàu cao tốc|ca nô|chiếc tàu',
          'đảo|lý sơn|có bao nhiêu|có mấy|tất cả'
        ],
        en: ['how many hotels|how many restaurants|how many ferries|how many boats|how many homestays'],
        not: 'tiền|giá|vé|phút|tiếng|giờ|đêm|người|chuyến', //
        say: (
          'Cả đặc khu có khoảng:\n\n• 120 cơ sở lưu trú\n• Hơn 20 nhà hàng, quán ăn\n• 7 tàu cao tốc và 11 ca nô\n• Gần 100 xe chở khách\n\nApp mới có một phần trong số này.',
          'The whole island has about:\n\n• 120 places to stay\n• Over 20 restaurants\n• 7 speedboat ferries and 11 small speedboats\n• Nearly 100 passenger vehicles\n\nThe app lists only some of them so far.'
        ),
        note: _byReport, route: '/booking?seg=stay', followUps: const ['Chỗ ở trên đảo', 'Quán hải sản'],
        englishFollowUps: const ['Places to stay', 'Seafood restaurants'],
      ),
      _web(
        vi: ['ocop|sản phẩm ocop'],
        en: ['ocop'],
        say: (
          'Lý Sơn có 36 sản phẩm OCOP: 1 sản phẩm 5 sao, 5 sản phẩm 4 sao và 30 sản phẩm 3 sao. OCOP là chương trình xếp sao cho đặc sản địa phương, số sao in trên bao bì.',
          'Lý Sơn has 36 OCOP products: one with 5 stars, five with 4 stars and thirty with 3 stars. OCOP rates local products, and the stars are printed on the pack.'
        ),
        note: _byReport,
        route: '/specialties',
        followUps: const ['Mua tỏi ở đâu?', 'Mua gì làm quà?'],
        englishFollowUps: const ['Where can I buy garlic?', 'What should I buy to take home?'],
      ),
      _web(
        vi: ['bờ đá|ruộng bậc thang|bậc thang|tường đá|hàng rào đá|bờ rào đá', 'ruộng|đá|đảo|lý sơn|là gì|ở đâu'],
        en: ['stone wall|stone walls|terraced|terraces'],
        not: 'chùa hang|cổng|bao nhiêu bậc|thới lới', //
        say: (
          'Các triền đồi ở Lý Sơn có ruộng bậc thang, bờ xếp bằng đá núi lửa. Có đoạn cao hơn 1,5 m và dài hàng trăm mét. Bờ đá giữ đất khi mưa lớn và chắn gió cho hành, tỏi.\n\nBạn đứng ngắm từ đường, đừng trèo lên bờ đá kẻo đá lở.',
          'The slopes of Lý Sơn have terraced fields with walls of stacked volcanic rock. Some are over 1.5 m high and run for hundreds of metres. They hold the soil in heavy rain and shelter the garlic from the wind.\n\nEnjoy them from the road. Do not climb on the walls, the stones are loose.'
        ),
        route: '/sight/sight_toi', source: _stoneWalls,
      ),
      _web(
        vi: ['ngập|lụt|lũ|mưa lũ|trận ngập', 'đảo|lý sơn|có|không|bị|lịch sử|khi nào|đường'],
        en: ['flood|floods|flooding|flooded'],
        say: (
          'Có lần. Mưa lớn từ chiều 25 đến sáng 26/11/2026 làm nhiều khu trên đảo ngập, có nơi 0,7 đến 1,5 m, nhất là ở An Hải. Nước lên rất nhanh.\n\nGặp mưa lớn: ở trong nhà, không chạy xe qua chỗ nước chảy xiết, và tránh xa vách núi.',
          'It has happened. Heavy rain on 25 and 26 November 2026 flooded parts of the island, 0.7 to 1.5 m deep in places, mostly in An Hải. The water rose fast.\n\nIn heavy rain, stay inside, do not ride through fast water, and keep away from cliffs.'
        ),
        source: 'https://baovanhoa.vn/ly-son-khan-truong-khac-phuc-hau-qua-tran-ngap-lich-su.html',
        followUps: const ['Thời tiết hôm nay', 'Số khẩn cấp'],
        englishFollowUps: const ['Weather today', 'Emergency numbers'],
      ),
      _web(
        vi: ['bão|áp thấp|siêu bão', 'đảo|lý sơn|có|không|vào|mùa|tháng|khi nào|thì sao|làm gì'],
        en: ['typhoon|typhoons|storm|storms|hurricane', 'ly son|island|season|when|are there|what if|do i|do they'],
        not: 'biển động', //
        say: (
          'Có. Lý Sơn nằm giữa biển miền Trung nên có năm bị bão, thường vào các tháng cuối năm. Khi có tin bão thì tàu nghỉ từ trước.\n\nĐừng ra đảo khi đã có tin bão. Nếu đang ở đảo, hãy về sớm hoặc ở lại nơi chắc chắn và làm theo hướng dẫn của địa phương.',
          'Yes. Lý Sơn is off central Vietnam, so some years bring typhoons, mostly late in the year. Ferries stop before one arrives.\n\nDo not travel here when a typhoon is forecast. If you are already on the island, leave early, or stay in a solid building and follow local instructions.'
        ),
        route: '/home', calls: () => [callPort()], followUps: const ['Thời tiết hôm nay', 'Kẹt lại đảo thì sao?'],
        englishFollowUps: const ['Weather today', 'What if I am stuck on the island?'],
      ),

      _web(
        vi: ['cầu ngư|lễ cầu ngư|xuống nghề|lễ xuống nghề|cúng cá ông|lễ cá ông|lễ tạ ơn'],
        en: ['whale festival|fishing ceremony|fishermen ceremony|cau ngu'],
        say: (
          'Ở Lăng Chánh, ngư dân làm lễ xuống nghề đầu mùa biển và lễ tạ ơn cuối mùa, cầu cho chuyến đi bình an. Ngày lễ do vạn chài chọn mỗi năm.\n\nMình chưa có ngày cụ thể. Muốn dự, bạn hỏi nơi đang ở hoặc người trông lăng.',
          'At Lăng Chánh, fishermen hold a ceremony when the season opens and another to give thanks when it ends. They choose the days each year.\n\nI do not have the exact dates yet. Ask the place where you stay or the keeper of the temple.'
        ),
        note: _byBook,
        route: '/sights',
        followUps: const ['Sắp tới có lễ hội gì?', 'Lăng Tân'],
        englishFollowUps: const ['Upcoming festivals', 'Lăng Tân'],
      ),

      // --- Đặc sản, món ăn ---
      _web(
        vi: ['tỏi', 'vì sao|tại sao|ngon|nổi tiếng|khác gì|đặc biệt|có gì đặc biệt'],
        en: ['garlic', 'why|famous|special|different|so good'],
        not: 'mua|ở đâu|giá|cô đơn|đen|rượu|gỏi|cách trồng|trồng',
        englishNot: 'buy|where|price|black|wine|lonely|salad', //
        say: (
          'Tỏi Lý Sơn củ nhỏ vừa, vỏ mỏng trắng, cay dịu và thơm riêng. Có được vị đó là nhờ đất núi lửa trộn cát, khí hậu biển và cách trồng lâu đời của bà con.\n\nNhãn hiệu tỏi Lý Sơn được bảo hộ từ năm 2009.',
          'Lý Sơn garlic has small to medium bulbs, thin white skin, a mild heat and its own smell. It comes from the volcanic soil and sand, the sea climate, and the way farmers have long grown it.\n\nThe name has been a protected trademark since 2009.'
        ),
        note: _byBook,
        route: '/specialties',
        about: ('tỏi', 'garlic'),
        followUps: const ['Mua tỏi ở đâu?', 'Làm sao biết tỏi Lý Sơn thật?'],
        englishFollowUps: const ['Where can I buy garlic?', 'How do I know real Lý Sơn garlic?'],
      ),
      _web(
        vi: ['trồng tỏi|cách trồng|tỏi trồng thế nào|trồng tỏi thế nào', 'tỏi|sao|thế nào|cách|như thế nào|ra sao'],
        en: ['grow garlic|how is garlic grown|garlic grown|plant garlic', 'how|sand|soil|garlic'],
        not: 'tháng mấy|khi nào|mùa nào', englishNot: 'when', //
        say: (
          'Bà con trải đất bazan, rồi phủ một lớp cát trắng lên trên, và cắm từng tép tỏi xuống. Cát giữ ẩm và cho củ trắng, thơm. Ruộng có bờ đá chắn gió biển.\n\nTỏi xuống giống khoảng tháng 9 âm lịch, thu hoạch khoảng tháng Giêng.',
          'Farmers spread basalt soil, cover it with white sand and push in each clove by hand. The sand keeps the moisture and gives white, fragrant bulbs. Stone walls keep off the sea wind.\n\nPlanting is around the 9th lunar month and harvest around the 1st.'
        ),
        route: '/sight/sight_toi', followUps: const ['Ruộng tỏi', 'Mùa tỏi khi nào?'],
        englishFollowUps: const ['Garlic fields', 'When is the garlic season?'],
      ),
      for (final (id, vi, en) in [
        (
          'toiden',
          'tỏi đen|rượu tỏi|kem tỏi|cao tỏi|tỏi ngâm|tinh dầu tỏi|nước ép tỏi|tỏi lên men',
          'black garlic|garlic wine|garlic cream|garlic ice cream|pickled garlic'
        ),
        ('banhit', 'bánh ít lá gai|bánh ít', 'ramie cake|ramie leaf cake|ramie leaf cakes'),
        ('rongbien', 'rong biển', 'seaweed'),
        ('hanh', 'hành tím|hành lý sơn|củ hành', 'shallot|shallots|purple onion|red onion'),
      ])
        _lesson(
          vi: [vi], en: [en],
          not:
              'gỏi|chả|quán|mua|ở đâu|giá|bao nhiêu|chữa|trị|bệnh|máy bay|tháng mấy|khi nào|mùa|thật|giả|công dụng|tác dụng',
          englishNot: 'salad|restaurant|buy|where|price|how much|cure|health|plane|when|real', //
          reply: (_) {
            final s = specialties.firstWhere((s) => s.id == id);
            return Reply('${tr(s.name)}: ${s.about.map(tr).join(' ')}',
                note: id == 'toiden'
                    ? say('Đây là thực phẩm, không thay thuốc chữa bệnh. App chưa có giá, bạn hỏi nơi bán.',
                        'These are food, not medicine. The app has no prices yet, ask the seller.')
                    : id != 'hanh'
                        ? say('App chưa có giá, bạn hỏi nơi bán.', 'The app has no prices yet, ask the seller.')
                        : say('Theo Báo Văn Hóa, mỗi vụ đảo trồng khoảng 185 ha hành tím.',
                            'Farmers plant about 185 hectares of shallots each season, Báo Văn Hóa reports.'),
                route: '/specialties',
                more: [if (id == 'hanh') _shallots],
                followUps: AppLanguage.english
                    ? const ['Where can I buy garlic?', 'What should I buy to take home?']
                    : const ['Mua tỏi ở đâu?', 'Mua gì làm quà?'],
                about: tr(s.name));
          },
        ),
      _web(
        vi: ['hải sản khô|cá khô|mực khô|tôm khô', 'có|bán|không|loại|gì'],
        en: ['dried seafood|dried squid|dried fish', 'have|sell|any|is there|what'],
        not: 'giá|bao nhiêu|máy bay', //
        say: (
          'Có. Hải sản khô bán ở chợ An Vĩnh, gần bưu điện, và ở các cửa hàng đặc sản. Chọn hàng có nhãn ghi nơi sản xuất và hạn dùng, hỏi giá theo kg.',
          'Yes. Dried seafood is sold at the market in An Vĩnh, near the post office, and in local product shops. Choose packs with the producer and use-by date, and ask the price per kilo.'
        ),
        route: '/specialties', followUps: const ['Chợ ở đâu?', 'Mang hải sản khô lên máy bay được không?'],
        englishFollowUps: const ['Where is the market?', 'What should I buy to take home?'],
      ),
      _web(
        vi: ['cua huỳnh đế', 'là gì|là con gì|con gì|mùa|tháng mấy|khi nào|có gì|ngon|thế nào|cua huỳnh đế'],
        en: ['huynh de crab|king crab|emperor crab|spanner crab|red frog crab'],
        not: 'ở đâu|quán|giá|bao nhiêu|kg|nhà hàng', englishNot: 'where|restaurant|price|how much', //
        say: (
          'Cua huỳnh đế là loại cua biển mai đỏ hồng, sống ở vùng nước sâu, thịt chắc và ngọt. Ngư dân Lý Sơn thường đánh bắt được nhiều từ sau Tết đến khoảng tháng 3 âm lịch.\n\nGiá cao và đổi theo ngày. Hỏi giá một kg trước khi gọi, và cân trước mặt.',
          'Huỳnh đế crab is a reddish-pink crab from deep water with firm, sweet meat. Fishermen here catch most of it from after Tết to about the 3rd lunar month.\n\nIt is expensive and the price changes daily. Ask the price per kilo first and have it weighed in front of you.'
        ),
        note: (
          'Mùa cua theo báo VnEconomy, mỗi năm có thể khác.',
          'The season is from VnEconomy and can change each year.'
        ),
        route: '/booking?seg=eat', followUps: const ['Quán hải sản', 'Nên thử món gì?'],
        englishFollowUps: const ['Seafood restaurants', 'What dishes should I try?'],
      ),
      _unknown((
        'giá cua huỳnh đế và tôm hùm hôm nay',
        'today\'s prices of huỳnh đế crab and lobster'
      ), (
        'Giá bán theo kg và đổi từng ngày. Bạn hỏi giá trước khi gọi món, và cân trước mặt.',
        'They are sold by the kilo and change every day. Ask before you order and have it weighed in front of you.'
      ), vi: [
        'cua huỳnh đế|tôm hùm',
        'giá|bao nhiêu|bao nhiêu tiền|mấy tiền|đắt'
      ], en: [
        'lobster|huynh de crab|king crab',
        'price|how much|cost'
      ], route: '/booking?seg=eat'),
      _web(
        vi: ['gỏi tỏi|gỏi tỏi non|gỏi rong biển', 'là gì|là món gì|làm từ|làm bằng|thế nào|có gì'],
        en: ['garlic salad|garlic shoot salad|seaweed salad', 'what|made'],
        say: (
          'Gỏi tỏi làm từ ngọn và cây tỏi non, trụng nhanh rồi trộn với đậu phộng và nước mắm chua ngọt. Vị thơm mùi tỏi nhưng không cay gắt. Gỏi rong biển trộn rong tươi theo cách gần giống.',
          'Garlic salad uses young garlic shoots, blanched and mixed with peanuts and a sweet and sour fish sauce. It smells of garlic but is not hot. Seaweed salad is made much the same way with fresh seaweed.'
        ),
        note: (
          'Mỗi quán làm một kiểu. Dị ứng đậu phộng thì hỏi trước.',
          'Every kitchen has its own way. Ask first if you are allergic to peanuts.'
        ),
        route: '/booking?seg=eat',
        followUps: const ['Quán có gỏi tỏi', 'Nên thử món gì?'],
        englishFollowUps: const ['Seafood restaurants', 'What dishes should I try?'],
      ),
      _web(
        vi: ['ốc cừ|ốc tượng|cá tà ma|chả cá|dưa hấu|dưa hấu hắc mỹ nhân|hắc mỹ nhân|món lạ'],
        en: ['watermelon|fish cake|fish cakes|sea snails to try'],
        not: 'giá|bao nhiêu', //
        say: (
          'Đây là các món báo giới thiệu khi tới Lý Sơn: ốc cừ, ốc tượng, cá tà ma, chả cá, gỏi tỏi, cua huỳnh đế, bánh ít lá gai và dưa hấu hắc mỹ nhân.\n\nMón có theo mùa và theo ngày. App chưa biết quán nào đang bán, bạn gọi hỏi quán trước.',
          'Newspapers suggest these on Lý Sơn: sea snails, tà ma fish, fish cakes, garlic salad, huỳnh đế crab, ramie leaf cakes and local black watermelon.\n\nThey depend on the season and the day. The app does not know who has them now, so call a restaurant first.'
        ),
        route: '/booking?seg=eat', source: _vnexpress, followUps: const ['Quán hải sản', 'Nên thử món gì?'],
        englishFollowUps: const ['Seafood restaurants', 'What dishes should I try?'],
      ),
      _web(
        vi: ['đảo bé|đảo nhỏ|an bình', 'ăn|ăn gì|gì ăn|có gì ăn|ăn uống|quán ăn|ăn trưa|đồ ăn|món gì|nhà hàng'],
        en: ['dao be|small island', 'eat|food|lunch|restaurant|restaurants'],
        not: 'ngủ|phòng|homestay|tour', englishNot: 'hotel|stay|room|tour', //
        say: (
          'App chưa có quán ăn nào trên Đảo Bé. Trên đảo có nhà dân nấu cơm, hải sản cho khách, nên nhờ người chạy ca nô hoặc nơi ở đặt trước khi sang.\n\nHỏi giá trước khi gọi món, và mang theo nước uống, tiền mặt.',
          'The app has no places to eat on Đảo Bé yet. Families there cook rice and seafood for visitors, so ask the boat owner or your stay to order before you cross.\n\nAsk the price first, and bring water and cash.'
        ),
        route: '/sight/sight_daobe',
        about: ('Đảo Bé', 'Đảo Bé'),
        followUps: const ['Đi Đảo Bé bằng gì?', 'Quán hải sản'],
        englishFollowUps: const ['How do I get to Đảo Bé?', 'Seafood restaurants'],
      ),
      _web(
        vi: ['đảo bé|đảo nhỏ|an bình', 'thuê xe|xe điện|tuk tuk|xe ôm|xe máy|đi lại|đi bằng xe gì|có xe'],
        en: ['dao be|small island', 'motorbike|electric cart|tuk tuk|scooter|get around|rent a bike'],
        say: (
          'Đảo Bé có xe điện, xe tuk tuk và xe ôm chờ ở bến, khoảng 50.000đ một lượt. Đảo nhỏ nên đi bộ cũng được, nhớ mang nước và mũ.',
          'Đảo Bé has electric carts, tuk tuks and motorbike taxis at the pier, about 50,000 VND a ride. It is small enough to walk too, with water and a hat.'
        ),
        note: _byNews,
        route: '/sight/sight_daobe',
        source: _vnexpress,
        about: ('Đảo Bé', 'Đảo Bé'),
        followUps: const ['Đi Đảo Bé bằng gì?', 'Đảo Bé có gì chơi?'],
        englishFollowUps: const ['How do I get to Đảo Bé?', 'What is there to do on Đảo Bé?'],
      ),
      _web(
        vi: [
          'tắm nước ngọt ở đảo bé|tắm nước ngọt đảo bé|nước ngọt ở đảo bé|tắm nước ngọt|tắm tráng|tráng nước ngọt|chỗ thay đồ|phòng thay đồ|thay đồ|nhà tắm|thuê đồ lặn|đồ lặn|kính lặn|thuê kính lặn'
        ],
        en: ['shower|showers|changing room|change clothes|snorkel gear|rent a mask|snorkeling gear'],
        not: 'homestay|khách sạn|phòng ngủ', englishNot: 'hotel|homestay|room with', //
        say: (
          'Ở Đảo Bé có nơi cho thuê đồ lặn kèm tắm nước ngọt, khoảng 110.000đ một người. Hỏi trước có chỗ thay đồ không.\n\nTrên Đảo Lớn mình chưa có địa chỉ tắm nước ngọt công cộng, bạn hỏi quán gần bãi. Nước ngọt trên đảo hiếm, dùng tiết kiệm nhé.',
          'On Đảo Bé you can rent snorkeling gear with a fresh water shower, about 110,000 VND per person. Ask first if there is a place to change.\n\nI have no public shower listed on the main island, so ask a shop near the beach. Fresh water is scarce here, please use little.'
        ),
        note: _byNews,
        route: '/sight/sight_daobe',
        source: _vnexpress,
        followUps: const ['Lặn ngắm san hô', 'Đi Đảo Bé bằng gì?'],
        englishFollowUps: const ['Snorkeling', 'How do I get to Đảo Bé?'],
      ),
      _web(
        vi: ['cầu tình yêu|cầu gỗ tình yêu'],
        en: ['love bridge|bridge of love'],
        say: (
          'Cầu Tình Yêu ở Đảo Bé là chỗ nhiều người chụp ảnh, có thu khoảng 5.000đ một người.',
          'The Love Bridge on Đảo Bé is a popular photo spot. It costs about 5,000 VND per person.'
        ),
        note: _byNews,
        route: '/sight/sight_daobe',
        source: _vnexpress,
        about: ('Đảo Bé', 'Đảo Bé'),
        followUps: const ['Đảo Bé có gì chơi?', 'Đi Đảo Bé bằng gì?'],
        englishFollowUps: const ['What is there to do on Đảo Bé?', 'How do I get to Đảo Bé?'],
      ),

      // --- Chơi gì ---
      _web(
        vi: ['kayak|chèo kayak|sup|chèo sup|ván chèo|chèo thuyền'],
        en: ['kayak|kayaking|sup|paddle board|paddleboard|paddling|stand up paddle'],
        not: 'ngủ', //
        say: (
          'Lý Sơn có chèo SUP và kayak, chủ yếu quanh Hang Câu và vùng biển êm. Các nơi cho thuê còn nhỏ lẻ, app chưa có số của nơi nào.\n\nBạn nhờ nơi ở giới thiệu, và chỉ chèo khi:\n\n• Biển êm, có người hướng dẫn\n• Được mặc áo phao đúng cỡ\n• Nơi cho thuê có giấy phép',
          'You can paddle a SUP or kayak on Lý Sơn, mostly around Hang Câu in calm water. The operators are small and the app has no number yet.\n\nAsk the place where you stay, and only go when:\n\n• The sea is calm and a guide is with you\n• You have a life jacket that fits\n• The operator has a licence'
        ),
        route: '/sight/sight_hangcau', source: _vnexpress, followUps: const ['Thời tiết hôm nay', 'Lặn ngắm san hô'],
        englishFollowUps: const ['Weather today', 'Snorkeling'],
      ),
      _web(
        vi: [
          'câu cá từ bờ|câu mực đêm|câu mực|câu cá đêm|câu đêm|đánh lưới|kéo lưới|gỡ lưới|bắt cua|soi cua|bắt ốc|làm ngư dân|trải nghiệm ngư dân|trải nghiệm nghề biển',
          'đêm|ban đêm|không|đi|tour|trải nghiệm|ở đâu|có|với|ngư dân|được'
        ],
        en: [
          'squid fishing|night fishing|fishing trip|crab hunting|with fishermen|go fishing|can i fish|fish from|fishing with locals'
        ],
        not: 'giá|bao nhiêu', //
        say: (
          'Có ngư dân nhận khách theo nhóm nhỏ: bắt cua đêm, câu đêm, đánh lưới, gỡ cá. Thường mỗi nhóm 3–5 hoặc 7–10 người.\n\nApp chưa có số liên hệ riêng cho loại tour này. Bạn hỏi nơi ở, hoặc xem các tour đang có trong app. Chỉ đi khi biển êm và có áo phao.',
          'Some fishermen take small groups for night crab hunting, night fishing and net fishing, usually 3 to 5 or 7 to 10 people.\n\nThe app has no contact for these trips yet. Ask the place where you stay, or see the tours in the app. Only go on a calm sea, with a life jacket.'
        ),
        route: '/booking?seg=tour', source: _fishers, followUps: const ['Các tour có trong app', 'Thời tiết hôm nay'],
        englishFollowUps: const ['Tours', 'Weather today'],
      ),
      _web(
        vi: ['ngắm sao|xem sao|dải ngân hà|ngân hà|chụp sao|săn sao'], en: ['stars|stargazing|milky way|see stars'],
        not: 'khách sạn|mấy sao|đánh giá', englishNot: 'hotel|rating|review', //
        say: (
          'Đêm trời quang, ít trăng thì ở đảo thấy sao rất rõ. Chọn chỗ xa đèn đường, gần nơi ở, như bờ biển hoặc đồng tỏi.\n\nĐừng chạy lên Thới Lới hay ra ghềnh đá ban đêm: đường dốc, tối và trơn. Mang đèn pin và áo khoác.',
          'On a clear night with little moon you can see the stars very well. Pick a dark spot close to where you stay, by the shore or the garlic fields.\n\nDo not ride up Thới Lới or walk on the rocks at night. It is steep, dark and slippery. Bring a torch and a jacket.'
        ),
        route: '/home', followUps: const ['Hôm nay âm lịch ngày mấy?', 'Hoàng hôn mấy giờ?'],
        englishFollowUps: const ['What time is sunset?', 'Weather today'],
      ),
      _web(
        vi: ['cá heo|xem cá heo', 'xem|thấy|có|không|ở đâu|ngắm|biển'], en: ['dolphin|dolphins'],
        not: 'lăng|xương|bộ xương|thờ', englishNot: 'skeleton|temple', //
        say: (
          'Thỉnh thoảng thấy. Sáng 17/8/2026 có đàn cá heo hơn 10 con bơi gần cảng Bến Đình, khách trên tàu cao tốc nhìn thấy. Không có tour xem cá heo, gặp được là may mắn.\n\nMuốn xem bộ xương cá voi thật thì tới Lăng Tân.',
          'Sometimes. On 17 August 2026 more than ten dolphins swam near Bến Đình port, and ferry passengers saw them. There is no dolphin tour, it is a matter of luck.\n\nTo see real whale skeletons, visit Lăng Tân.'
        ),
        route: '/sight/sight_langtan', source: _dolphins, followUps: const ['Lăng Tân', 'Lịch tàu hôm nay'],
        englishFollowUps: const ['Lăng Tân', 'Ferry times today'],
      ),
      _web(
        vi: ['cá mập'],
        en: ['shark|sharks'],
        say: (
          'Mình chưa có thông tin nào về cá mập ở bãi tắm Lý Sơn. Điều nên để ý hơn là sóng, dòng chảy, đá sắc, cầu gai và sứa.\n\nChỉ tắm ở bãi có người, và hỏi người dân trước khi xuống nước.',
          'I have no reports of sharks at the beaches here. Waves, currents, sharp rocks, sea urchins and jellyfish matter more.\n\nOnly swim where other people do, and ask local people first.'
        ),
        route: '/sight/sight_baihang',
        followUps: const ['Tắm biển ở đâu?', 'Thời tiết hôm nay'],
        englishFollowUps: const ['Where can I swim?', 'Weather today'],
      ),
      _web(
        vi: ['rêu|rêu xanh|mùa rêu|bãi rêu|thảm rêu'],
        en: ['moss|green moss|algae'],
        say: (
          'Mùa rêu xanh từ khoảng cuối tháng 12 đến tháng 4. Đẹp nhất là ở Hang Câu, lúc nước rút và nắng sớm.\n\nRêu rất trơn: mang giày bám tốt, đi sát bờ, đừng quay lưng ra biển khi chụp ảnh.',
          'The green moss season runs from about late December to April. Hang Câu is the best place, at low tide in the early sun.\n\nMoss is very slippery. Wear shoes with a good grip, stay close to the shore and never turn your back to the sea for a photo.'
        ),
        route: '/sight/sight_hangcau',
        source: _vnexpress,
        about: ('Hang Câu', 'Hang Câu'),
        followUps: const ['Hang Câu', 'Thời tiết hôm nay'],
        englishFollowUps: const ['Hang Câu', 'Weather today'],
      ),
      _web(
        vi: ['đi bộ|cuốc bộ|chạy bộ|trekking|dạo bộ', 'quanh đảo|vòng đảo|hết đảo|được không|đảo|xa không|ở đâu'],
        en: ['walk|walking|hike|hiking|jogging|run', 'around the island|island|possible|can i|where'],
        not: 'phố đi bộ|đảo bé|chùa|hang|cảng|lặn', englishNot: 'dao be|small island|walking street|cave|from', //
        say: (
          'Đi bộ được, nhưng hết một vòng Đảo Lớn thì dài và nắng. Nên đi từng đoạn ven biển, sáng sớm hoặc chiều mát, rồi đi xe cho các nơi xa.\n\nĐường ven biển không có vỉa hè ở mọi chỗ: đi sát lề, mang nước và mũ.',
          'You can walk, but the whole loop of the main island is long and sunny. Walk parts of the coast early or late in the day and ride to the far places.\n\nThe coast road does not have a pavement everywhere, so keep to the side and bring water and a hat.'
        ),
        route: '/map', followUps: const ['Đi vòng đảo bao xa?', 'Thuê xe máy ở đâu?'],
        englishFollowUps: const ['How far around the island?', 'Where can I rent a motorbike?'],
      ),
      _web(
        vi: ['chợ đêm|phố đi bộ|phố ẩm thực'],
        en: ['night market|walking street|food street'],
        say: (
          'Chưa có chợ đêm hay phố đi bộ cố định. Đặc khu dự định làm khu này gần bến cảng, phương án tính trong năm 2027.\n\nBuổi tối bạn có thể ăn hải sản, dạo bờ kè. Ban ngày có chợ An Vĩnh, gần bưu điện.',
          'There is no regular night market or walking street yet. The authorities plan one near the port and expect to draw it up in 2027.\n\nIn the evening you can eat seafood and walk along the sea wall. By day there is the market in An Vĩnh, near the post office.'
        ),
        note: ('Theo kế hoạch của UBND đặc khu, tháng 7/2026.', 'From a plan of the Lý Sơn authorities, July 2026.'),
        route: '/map?point=shop_market',
        followUps: const ['Quán hải sản', 'Chợ ở đâu?'],
        englishFollowUps: const ['Seafood restaurants', 'Where is the market?'],
      ),

      // --- Việc hằng ngày ---
      _web(
        vi: [
          'siêu thị|cửa hàng tiện lợi|tiện lợi|tạp hóa|bách hóa|mua nước suối|nước suối|nước đóng chai|mua đồ ăn vặt|đồ ăn vặt|bánh mì|áo mưa|đồ bơi|mua kem|mua dép|mua nón|mua mũ|tã|bỉm|mua sữa'
        ],
        en: [
          'supermarket|convenience store|minimart|grocery|groceries|bottled water|bakery|raincoat|swimsuit|diapers|snacks'
        ],
        not: 'giá', //
        say: (
          'App chưa có địa chỉ siêu thị hay tạp hóa nào đã xác minh. Bạn tới khu chợ An Vĩnh, gần bưu điện, quanh đó có nhiều tiệm nhỏ bán đồ dùng hằng ngày.\n\nĐồ riêng như kem chống nắng, áo mưa, sữa, tã cho bé nên mang sẵn, trên đảo ít lựa chọn.',
          'The app has no verified supermarket or shop yet. Go to the market area in An Vĩnh, near the post office, where small shops sell daily goods.\n\nBring special items such as sunscreen, a raincoat, baby milk or diapers, as the choice here is small.'
        ),
        route: '/map?point=shop_market', followUps: const ['Chợ ở đâu?', 'Cần mang theo gì?'],
        englishFollowUps: const ['Where is the market?', 'What should I pack?'],
      ),
      _web(
        vi: ['ổ cắm|ổ điện|phích cắm|220v|điện áp|máy sấy|sấy tóc|bao nhiêu vôn|bao nhiêu volt'],
        en: ['plug|plugs|socket|sockets|outlet|adapter|voltage|volts|hair dryer'],
        say: (
          'Đảo dùng điện 220V như đất liền, ổ cắm hai chân. Máy sấy, sạc điện thoại dùng bình thường. Nên mang thêm sạc dự phòng, phòng khi cúp điện.\n\nCần máy sấy tóc thì hỏi trước nơi ở có sẵn không.',
          'The power is 220 V, 50 Hz, the same as the rest of Vietnam. Sockets take two-pin plugs (types A and C), so bring an adapter for other plugs. A power bank helps in a power cut.\n\nAsk your stay if it has a hair dryer.'
        ),
        route: '/handbook',
        followUps: const ['Cần mang theo gì?', 'Đảo có điện không?'],
        englishFollowUps: const ['What should I pack?', 'Is there electricity?'],
      ),
      _web(
        vi: ['sạc xe điện|trạm sạc|sạc ô tô|sạc vinfast|sạc xe'],
        en: ['charging station|charge my electric|ev charger'],
        say: (
          'Mình chưa có địa chỉ trạm sạc xe điện nào trên đảo. Xe thuê thì hỏi chủ xe sạc ở đâu, chạy được bao nhiêu km một lần sạc.',
          'I do not have a charging station on the island. For a rented electric bike, ask the owner where to charge it and how far it goes.'
        ),
        route: '/booking?seg=bike',
        followUps: const ['Thuê xe máy ở đâu?', 'Đổ xăng ở đâu?'],
        englishFollowUps: const ['Where can I rent a motorbike?', 'Where can I get gas?'],
      ),
      _web(
        vi: ['uống nước máy|nước máy uống|nước uống được|uống được không|nước giếng uống|nước có uống'],
        en: ['water safe to drink|drink the water|drink tap water|safe to drink|tap water safe'],
        not: 'rượu|bia|thuốc', //
        say: (
          'Không uống thẳng nước máy hay nước giếng. Dùng nước đóng chai hoặc nước đun sôi. Nhiều nơi ở có bình nước cho khách, bạn hỏi để đỡ dùng chai nhựa.',
          'Do not drink water from the tap or a well. Use bottled or boiled water. Many stays have a water dispenser, so ask and save a plastic bottle.'
        ),
        route: '/handbook', followUps: const ['Cần mang theo gì?', 'Chợ ở đâu?'],
        englishFollowUps: const ['What should I pack?', 'Where is the market?'],
      ),
      _unknown((
        'tiệm giặt ủi',
        'laundry services'
      ), (
        'Bạn hỏi nơi đang ở, nhiều nhà nhận giặt hoặc cho mượn máy giặt. Nước ngọt trên đảo hiếm nên có thể tính phí.',
        'Ask the place where you stay. Many wash clothes or lend a machine. Fresh water is scarce, so they may charge for it.'
      ), vi: [
        'giặt ủi|giặt đồ|giặt là|tiệm giặt|giặt quần áo|giặt sấy'
      ], en: [
        'laundry|wash my clothes|washing clothes'
      ], route: '/booking?seg=stay'),
      for (final (what, vi, en) in [
        (('phòng gym', 'gyms'), 'phòng gym|tập gym|gym|phòng tập|yoga', 'gym|gyms|fitness|yoga'),
        (
          ('tiệm cắt tóc, làm đẹp', 'hairdressers or beauty salons'),
          'cắt tóc|gội đầu|làm tóc|tiệm tóc|làm nail|spa|massage|mát xa|xông hơi',
          'haircut|hairdresser|barber|spa|massage|salon'
        ),
        (
          ('chỗ hát karaoke, quán bar', 'karaoke or bars'),
          'karaoke|quán bar|bar|pub|vũ trường|hát',
          'karaoke|bar|bars|pub|nightclub|nightlife'
        ),
        (
          ('chỗ xem bóng đá', 'places to watch football'),
          'bóng đá|xem đá banh|đá bóng|đá banh|sân bóng',
          'football|soccer|sports bar'
        ),
        (('rạp phim', 'cinemas'), 'rạp phim|xem phim|rạp chiếu', 'cinema|movie theater|movies'),
        (('hồ bơi công cộng', 'public swimming pools'), 'hồ bơi|bể bơi', 'swimming pool|pool'),
      ])
        _unknown(
            what,
            (
              'Bạn hỏi nơi đang ở, người trên đảo sẽ chỉ nhanh nhất.',
              'Ask the place where you stay. People on the island know best.'
            ),
            vi: [vi],
            en: [en],
            not: 'homestay|khách sạn|phòng nào|resort|chỗ ở',
            englishNot: 'hotel|hotels|homestay|homestays|stay'),
      _web(
        vi: [
          'nhận phòng|trả phòng|check in|checkin|check out|checkout|trả phòng muộn|nhận phòng sớm',
          'mấy giờ|sớm|muộn|trễ|giờ nào|lúc nào|được không|giờ|gửi đồ|gửi hành lý'
        ],
        en: ['check in|check out|checkin|checkout', 'room|hotel|homestay|late|early|what time|when'],
        not: 'tàu|vé|đánh giá', englishNot: 'ferry|boat|ticket|port', //
        say: (
          'Mỗi nơi một giờ. Nhiều chỗ ở Việt Nam nhận phòng từ 14 giờ và trả trước 12 giờ, nên bạn gọi hỏi nơi mình đặt.\n\nTới sớm hoặc về chuyến chiều thì hỏi gửi hành lý. Nhà ít khách thường cho nhận phòng sớm.',
          'Every place is different. Many stays in Vietnam check in from 2 pm and check out by noon, so call the one you booked.\n\nIf you arrive early or take an afternoon ferry, ask to leave your bags. Small homestays are often flexible.'
        ),
        route: '/booking?seg=stay', followUps: const ['Chỗ ở trên đảo', 'Lịch tàu hôm nay'],
        englishFollowUps: const ['Places to stay', 'Ferry times today'],
      ),
      _web(
        vi: ['đăng ký tạm trú|khai báo tạm trú|tạm trú|khai báo lưu trú|trình báo|đăng ký lưu trú|khai báo'],
        en: ['register with the police|temporary residence|police registration|register my stay'],
        say: (
          'Nơi bạn ở sẽ khai báo lưu trú với công an. Bạn chỉ cần đưa căn cước hoặc hộ chiếu khi nhận phòng.\n\nỞ nhà người quen thì nhờ chủ nhà khai báo, hoặc hỏi Công an Lý Sơn.',
          'The place where you stay reports your stay to the police. You only need to show your passport or ID when you check in.\n\nIf you stay with friends, ask the owner of the house to report it, or ask Lý Sơn police.'
        ),
        route: '/handbook',
        calls: () => [(label: say('Gọi Công an Lý Sơn', 'Call Lý Sơn police'), phone: IslandNumbers.police)],
        followUps: const ['Chỗ ở trên đảo', 'Cần mang theo gì?'],
        englishFollowUps: const ['Places to stay', 'What should I pack?'],
      ),
      _web(
        vi: ['giấy phép|xin phép|thủ tục', 'ra đảo|ra lý sơn|đi lý sơn|lên đảo|vào đảo'],
        en: ['permit|permission', 'visit|island|ly son'],
        not: 'nước ngoài|khách tây|flycam|lái xe|việt kiều', englishNot: 'foreign|foreigner|drone|driving', //
        say: (
          'Người Việt đi du lịch Lý Sơn không phải xin giấy phép. Bạn mang căn cước để mua vé và lên tàu.\n\nKhách nước ngoài nên gọi hỏi Đồn Biên phòng trước khi đi.',
          'Vietnamese visitors do not need a permit, only an ID card for the ferry.\n\nForeign visitors should bring a passport with a valid visa and ask the border guard before the trip.'
        ),
        route: '/booking?seg=tau', calls: () => [callBorderGuard()],
      ),
      _web(
        vi: [
          'phí tham quan|vé tham quan|phí vào đảo|phí ra đảo|phí môi trường|thu phí tham quan|mất phí tham quan|vé vào cổng|phí vào cửa|tham quan có mất tiền'
        ],
        en: ['entrance fee|entrance fees|entry fee|entry fees|admission|tourist fee|island fee'],
        not: 'chùa|hang|cổng tò vò|nhà trưng bày|bảo tàng|app', englishNot: 'chua|museum|gate|app', //
        say: (
          'Các điểm ngoài trời và đình, chùa trong app không ghi vé vào cửa. Ở nơi thờ tự có thùng công đức, tùy bạn.\n\nVài chỗ tư nhân dựng để chụp ảnh có thu vài nghìn đồng, như cầu Tình Yêu ở Đảo Bé. Thấy bảng giá thì hỏi trước khi vào.',
          'The outdoor sights and temples in the app list no entrance fee. Temples have a donation box, it is up to you.\n\nA few private photo spots charge a small fee, such as the Love Bridge on Đảo Bé. Ask first if you see a price board.'
        ),
        note: ('Phí có thể thay đổi, hỏi lại khi tới nơi.', 'Fees can change, so ask when you arrive.'),
        route: '/sights',
      ),
      _web(
        vi: ['áo khoác|áo ấm|áo lạnh|có lạnh không|lạnh không|áo gió'], en: ['jacket|warm clothes|sweater|coat'],
        not: 'máy lạnh|phòng|homestay|khách sạn|nhà nghỉ|nước lạnh|hôm nay|ngày mai', //
        say: (
          'Nên mang một áo khoác mỏng chắn gió. Đảo không rét sâu, nhưng từ tháng 12 đến tháng 2 có gió mạnh, ngồi tàu và chạy xe buổi tối sẽ lạnh.\n\nMùa hè chỉ cần áo dài tay chống nắng.',
          'Bring a light windproof jacket. It never gets very cold, but from December to February the wind is strong, and the ferry and evening rides feel chilly.\n\nIn summer a long-sleeved sun shirt is enough.'
        ),
        route: '/home', followUps: const ['Thời tiết hôm nay', 'Cần mang theo gì?'],
        englishFollowUps: const ['Weather today', 'What should I pack?'],
      ),
      _web(
        vi: [
          'ong đốt|ong chích|bị ong|côn trùng cắn|côn trùng đốt|sứa|bị sứa|nhum đâm|cầu gai|đạp cầu gai|dị ứng hải sản'
        ],
        en: ['bee sting|wasp sting|insect bite|jellyfish|stung|sea urchin spine|seafood allergy'],
        not: 'món|ăn nhum|cháo|gỏi', englishNot: 'eat|salad|porridge', //
        say: (
          'Rời khỏi chỗ đó, giữ yên vết đau và tới Trung tâm Y tế gần cảng Bến Đình để được xử lý. Đừng tự rạch hay chà mạnh lên vết thương.\n\nKhó thở, sưng mặt, choáng hoặc nổi mề đay khắp người: gọi 115 ngay.',
          'Move away, keep the sore spot still and go to the Medical Center near Bến Đình port. Do not cut or rub the wound.\n\nTrouble breathing, a swollen face, dizziness or a rash all over: call 115 now.'
        ),
        route: '/map?point=health_center',
        calls: () => [call115(), callHealth()],
        followUps: const ['Bệnh viện ở đâu?', 'Số khẩn cấp'],
        englishFollowUps: const ['Where is the hospital?', 'Emergency numbers'],
      ),
      _web(
        vi: ['túi ni lông|túi nilon|nilon|nhựa|đồ nhựa'],
        en: ['plastic|plastic bag|plastic bags'],
        say: (
          'Đảo Bé đang thử hạn chế túi ni lông. Bạn mang bình nước và túi vải, rồi đem rác về Đảo Lớn bỏ đúng chỗ.',
          'Đảo Bé is trying to cut down on plastic bags. Bring a water bottle and a cloth bag, and take your trash back to the main island.'
        ),
        note: _byReport,
        route: '/sight/sight_daobe',
      ),

      // --- Đường tới cảng ---
      _ferry(FerryPart.access,
          vi: [
            'chu lai|đà nẵng|hội an|sài gòn|hồ chí minh|hcm|tphcm|tp hcm|hà nội|sân bay|tàu hỏa|xe lửa|ga quảng ngãi|xe khách|xe buýt|xe bus|quảng ngãi|huế|nha trang|đà lạt|quy nhơn',
            'taxi|xe khách|xe buýt|xe bus|tàu hỏa|xe lửa|bay|đi sao|đi thế nào|đi tiếp|rồi sao|tới|đến|ra|về|bao nhiêu|bao xa|từ|cách|xe'
          ],
          en: [
            'chu lai|da nang|danang|hoi an|hanoi|saigon|ho chi minh|hue|nha trang|quang ngai|airport',
            'taxi|bus|train|fly|flight|how|from|to the port|far|get'
          ],
          not:
              'tỏi|nước mắm|giờ tàu|lịch tàu|mấy giờ tàu|ở quảng ngãi|thuộc|tỉnh nào|gửi xe|kịp|công viên|quê|món|hành lý',
          englishNot: 'garlic|ferry times|province|park|special zone|catch my flight|make my flight|plane to ly son'),
      _web(
        vi: ['chuyến bay|sân bay|bay|máy bay', 'kịp|trễ|lỡ|sát giờ|cách mấy tiếng|trước mấy tiếng'],
        en: ['flight|plane|airport', 'catch|make my|miss|in time|same day|connect'],
        say: (
          'Cảng Sa Kỳ cách sân bay Chu Lai khoảng 42 km. Nên chọn chuyến bay muộn hơn giờ tàu cập cảng vài tiếng.\n\nTừ tháng 9 đến tháng 2 tàu hay dừng vì sóng. Mùa này nên về đất liền trước ngày bay một hôm.',
          'Sa Kỳ port is about 42 km from Chu Lai airport. Choose a flight several hours after your ferry arrives.\n\nFrom September to February ferries often stop because of waves. In that season, return to the mainland the day before you fly.'
        ),
        note: ('Giờ tàu cần kiểm tra lại với cảng Sa Kỳ.', 'Please check with Sa Kỳ port for ferry times.'),
        route: '/booking?seg=tau',
        source: _vnexpress,
        calls: () => [callPort()],
        followUps: const ['Lịch tàu hôm nay', 'Kẹt lại đảo thì sao?'],
        englishFollowUps: const ['Ferry times today', 'What if I am stuck on the island?'],
      ),

      // --- Chuyện khách hay hỏi thêm ---
      _unknown((
        'trên tàu có nhà vệ sinh, Wi-Fi, đồ ăn hay không',
        'toilets, Wi-Fi or food on the ferry'
      ), (
        'Chuyến đi khoảng 35 phút, nên đi vệ sinh ở cảng trước khi lên tàu và mang theo nước. Muốn chắc thì hỏi cảng.',
        'The trip takes about 35 minutes, so use the toilet at the port first and bring water. Ask the port to be sure.'
      ),
          vi: [
            'tàu|trên tàu',
            'wifi|wi fi|vệ sinh|toilet|nhà vệ sinh|wc|đồ ăn|ăn uống|nước uống|căng tin|máy lạnh|điều hòa|ổ cắm|giường nằm|ghế nằm'
          ],
          en: [
            'ferry|boat|ferries',
            'wifi|toilet|toilets|restroom|bathroom|snacks|food on|air conditioning|power outlet'
          ],
          not: 'quán|ở đâu ngon|say',
          englishNot: 'restaurant|dao be',
          route: '/booking?seg=tau',
          calls: () => [callPort()]),
      _web(
        vi: [
          'cấm tàu|ngưng tàu|ngừng tàu|tàu nghỉ|tàu dừng|không xuất bến|tàu không chạy|cấm biển',
          'sóng|gió|cấp mấy|cấp bao nhiêu|mấy mét|khi nào|vì sao|tại sao|ai quyết|lúc nào'
        ],
        en: [
          'ferry stop|ferries stop|ferry cancelled|ferries cancelled|cancel the ferry',
          'wave|waves|wind|when|why|who decides'
        ],
        not: 'hôm nay|ngày mai|mai', englishNot: 'today|tomorrow', //
        say: (
          'Cảng vụ và cảng Sa Kỳ quyết định, không có một con số cố định cho khách.\n\nTheo dõi của app trong tháng 12/2026: những ngày cảng cho tàu nghỉ, sóng dự báo đều từ 2,3 m trở lên. Những ngày tàu chạy, sóng từ 2 m trở xuống.',
          'The port authorities decide, and there is no single number published for passengers.\n\nWhat the app saw in December 2026: on days without ferries the forecast waves were 2.3 m or more, and on days with ferries they were 2 m or less.'
        ),
        note: ('Chỉ để tham khảo. Cần kiểm tra lại với cảng Sa Kỳ.', 'Only a guide. Please check with Sa Kỳ port.'),
        route: '/booking?seg=tau', calls: () => [callPort()],
        followUps: const ['3 ngày tới biển có động không?', 'Lịch tàu hôm nay'],
        englishFollowUps: const ['Will the sea be rough in the next 3 days?', 'Ferry times today'],
      ),
      _web(
        vi: [
          'cá tươi|hải sản tươi|cá sống|đồ đông lạnh|thùng xốp|hải sản về|mang hải sản|mang cá|đem cá|đem hải sản|gửi hải sản'
        ],
        en: ['fresh fish|fresh seafood|frozen seafood|carry seafood|bring seafood'],
        not: 'quán|ăn ở|nhà hàng|máy bay', englishNot: 'restaurant|eat|plane', //
        say: (
          'Nhiều người mua hải sản mang về. Nhờ nơi bán đóng thùng xốp kín với đá, dán băng keo kỹ để không chảy nước.\n\nMình chưa có quy định riêng của tàu cho hàng tươi. Bạn hỏi cảng về thùng hàng và phí trước khi mua nhiều.',
          'Many people take seafood home. Ask the seller to pack it in a sealed foam box with ice, taped well so that it does not leak.\n\nI do not have the ferry rule for fresh goods. Ask the port about boxes and fees before you buy a lot.'
        ),
        route: '/booking?seg=tau',
        calls: () => [callPort()],
        followUps: const ['Hành lý được mang bao nhiêu?', 'Mua gì làm quà?'],
        englishFollowUps: const ['Luggage on the ferry', 'What should I buy to take home?'],
      ),
      _web(
        vi: ['cần bằng lái|có cần bằng lái|cần bằng lái không|thuê xe máy có cần bằng', 'xe|thuê|lái|chạy'],
        en: ['rent without a licence'],
        say: (
          'Có. Chạy xe máy phải có giấy phép lái xe hợp với loại xe và đội mũ bảo hiểm. Đã uống rượu bia thì không lái.\n\nKhông có bằng thì đi xe điện có tài xế, hoặc xe ôm ở cổng cảng.',
          'Yes. You need a licence that is valid in Vietnam for that kind of bike, and a helmet.'
        ),
        route: '/booking?seg=bike',
        followUps: const ['Có xe điện không?', 'Thuê xe máy ở đâu?'],
      ),
      _lesson(
        vi: [
          'đón ở cảng|đón tại cảng|đón khách|đưa đón|ra cảng đón|đón mình|đón tận cảng|đón em|xe đón|đón cảng|đón ra cảng'
        ],
        en: ['pick me up|pick us up|pickup|pick up|transfer from the port|port transfer'],
        not: 'xe buýt|đà nẵng|chu lai|sân bay', englishNot: 'airport|da nang|chu lai', //
        reply: (_) {
          final list = [
            for (final p in allPlaces)
              if (p.category == 'stay' &&
                  p.availability != Availability.closed &&
                  RegExp('đón (?:khách )?(?:ở |tại |tận )?cảng').hasMatch('${p.description} ${p.tags}'.toLowerCase()))
                p,
          ].take(3).toList();
          return Reply(
              '${list.isEmpty ? '' : '${say('Nơi ở ghi là có hỗ trợ đón ở cảng', 'Stays that say they help with pickup at the port')}:\n\n${[
                  for (final p in list) '• ${tr(p.name)}${p.hasPhone ? ', ${say('ĐT', 'phone')} ${p.phone}' : ''}'
                ].join('\n')}\n\n'}'
              '${say('Chỗ khác thì bạn hỏi khi đặt phòng: có đón không, có tính tiền không, và gửi giờ tàu cập bến. Không có ai đón thì cổng cảng Bến Đình có xe ôm.', 'For other places, ask when you book if they pick you up and if it is free, and send your arrival time. If nobody meets you, there are motorbike taxis at the gate of Bến Đình port.')}',
              route: '/booking?seg=stay',
              followUps: AppLanguage.english
                  ? const ['Places to stay', 'Where can I rent a motorbike?']
                  : const ['Chỗ ở trên đảo', 'Thuê xe máy ở đâu?']);
        },
      ),
      _web(
        vi: [
          'chặt chém|bị chém|hét giá|nói thách|mặc cả|trả giá|bị lừa|lừa đảo|đắt không|có đắt|mắc không|giá trên trời'
        ],
        en: ['rip off|ripped off|overcharge|overcharged|scam|scams|bargain|haggle|expensive'],
        not: 'vé|phòng', englishNot: 'ticket|room|hotel', //
        say: (
          'Để khỏi bất ngờ khi tính tiền:\n\n• Xem bảng giá trước, hỏi giá theo kg với hải sản\n• Cân trước mặt, chốt giá rồi mới cho nấu\n• Hỏi có tính thêm tiền chế biến, khăn, nước không\n• Giữ hóa đơn\n\nNói chuyện không xong thì gọi 1800 6838, tổng đài hỗ trợ người tiêu dùng, hoặc Công an Lý Sơn.',
          'To avoid surprises on the bill:\n\n• Look at the price list, and ask the price per kilo for seafood\n• Have it weighed in front of you and agree on the price before cooking\n• Ask about extra charges for cooking, towels and drinks\n• Keep the receipt\n\nIf you cannot settle it, call 1800 6838, the consumer hotline, or Lý Sơn police.'
        ),
        route: '/booking?seg=eat',
        calls: () => [
          (label: tr('Gọi $consumerHotlineLabel'), phone: consumerHotlineLabel),
          (label: say('Gọi Công an Lý Sơn', 'Call Lý Sơn police'), phone: IslandNumbers.police)
        ],
        followUps: const ['Quán hải sản', 'Nên thử món gì?'],
        englishFollowUps: const ['Seafood restaurants', 'What dishes should I try?'],
      ),
      _web(
        vi: ['trường học|đi học|học sinh|trường cấp 3|trường tiểu học|trường mầm non|nhà trẻ|trường nào|có trường'],
        en: ['school|schools|kindergarten|students'],
        not: 'vé|giảm giá|tàu', englishNot: 'ticket|discount|ferry', //
        say: (
          'Có. Năm 2020, đảo có 1 trường trung học phổ thông, 2 trường trung học cơ sở, 3 trường tiểu học và 3 trường mầm non.',
          'Yes. In 2020 the island had one high school, two lower secondary schools, three primary schools and three kindergartens.'
        ),
        note: _byBook, route: '/map',
      ),
      _web(
        vi: [
          'có từ bao giờ|có từ khi nào|bao nhiêu tuổi|hình thành khi nào|người xưa|người cổ|sa huỳnh|người chăm|ai sống đầu tiên|có người ở từ',
          'đảo|lý sơn|có|sống|ở|người'
        ],
        en: ['how old is|ancient people|sa huynh culture|cham people|first lived|oldest'],
        not: 'công viên địa chất|nhà cổ|chùa|đình|trẻ|bé|em', englishNot: 'geopark|temple|pagoda|house', //
        say: (
          'Núi lửa tạo nên đảo khoảng 1 triệu năm trước. Khoảng 2.500 năm trước đã có người Sa Huỳnh sống ở Xóm Ốc và Suối Chình, sau đó là người Chăm. Người Việt ra khai phá từ đầu thế kỷ 17.',
          'Volcanoes built the island about a million years ago. People of the Sa Huỳnh culture lived at Xóm Ốc and Suối Chình about 2,500 years ago, and the Cham came after them. Vietnamese settlers arrived in the early 17th century.'
        ),
        note: _byBook, route: '/listen', followUps: const ['Ai là người khai phá đảo?', 'Đảo hình thành thế nào?'],
        englishFollowUps: const ['Who first settled the island?', 'How was the island formed?'],
      ),
      _web(
        vi: [
          'giọng gì|giọng nói|nói giọng|tiếng địa phương|nói tiếng gì|ngôn ngữ|người dân nói|có nói tiếng anh|biết tiếng anh'
        ],
        en: ['what language|language do|english spoken|speak english|languages'],
        not: 'giọng đọc|thuyết minh|đổi|chuyển|bạn nói|app', englishNot: 'audio|change|switch|app|you speak', //
        say: (
          'Người đảo nói tiếng Việt, giọng miền Trung. Nghe chưa kịp thì nhờ bà con nói chậm lại.\n\nKhách nước ngoài: ít nơi nói tiếng Anh, nên lưu sẵn tên và địa chỉ bằng tiếng Việt. App có tiếng Anh và dùng được khi mất mạng.',
          'People speak Vietnamese with a central accent. Not many people speak English, so keep names and addresses in Vietnamese on your phone.\n\nA translation app helps. This app has English and Vietnamese, and place names stay in Vietnamese so that you can show them.'
        ),
        route: '/settings', followUps: const ['Người nước ngoài ra đảo cần gì?', 'Đi đâu trên đảo?'],
        englishFollowUps: const ['Do foreigners need a permit?', 'What should I see on the island?'],
      ),
      _web(
        vi: ['hòn nào|những hòn|các hòn|tên các đảo|mấy hòn'],
        en: ['islets|which islands'],
        say: (
          'Lý Sơn có hai đảo có người ở là Đảo Lớn và Đảo Bé. Đảo Bé nằm phía tây bắc, cách khoảng 5 km. Sát Đảo Lớn còn có Hòn Mù Cu, chỉ là một mỏm đá nhỏ.',
          'Lý Sơn has two islands where people live: the main island and Đảo Bé, about 5 km to the north-west. Close to the main island there is also Hòn Mù Cu, a small rocky islet.'
        ),
        route: '/map',
        followUps: const ['Đi Đảo Bé bằng gì?', 'Hòn Mù Cu'],
        englishFollowUps: const ['How do I get to Đảo Bé?', 'Hòn Mù Cu'],
      ),
      _web(
        vi: ['rớt ví|rơi ví|mất ví|rớt điện thoại|rơi điện thoại|mất giấy tờ|mất căn cước|mất hộ chiếu|rớt đồ|làm rơi'],
        en: ['lost my passport|lost passport|dropped my'],
        say: (
          'Quay lại ngay nơi vừa đi qua, và gọi chỗ ở, quán, chủ xe hoặc cảng để hỏi. Không thấy thì báo Công an Lý Sơn.\n\nMất thẻ ngân hàng: gọi ngân hàng khóa thẻ trước. Mất giấy tờ: xin công an xác nhận để còn mua vé tàu về.',
          'Go back to where you last were, and call your stay, the restaurant, the bike owner or the port. If it is not found, tell Lý Sơn police.\n\nLost bank card: call the bank to block it first. Lost passport: get a police report and call your embassy. You need papers to buy the ferry ticket back.'
        ),
        route: '/map?point=util_police',
        calls: () =>
            [(label: say('Gọi Công an Lý Sơn', 'Call Lý Sơn police'), phone: IslandNumbers.police), callPort()],
        followUps: const ['Số khẩn cấp', 'Lịch tàu hôm nay'],
        englishFollowUps: const ['Emergency numbers', 'Ferry times today'],
      ),
      _web(
        vi: ['chó', 'dữ|cắn|đuổi|thả rông|sợ|nhiều|trên đảo'],
        en: ['dogs|stray dogs|dog bite', 'island|bite|bit|dangerous|safe|are there'],
        not: 'mang|đem|tàu|nhận', englishNot: 'bring|ferry|my dog|allow', //
        say: (
          'Nhà dân có nuôi chó, mình chưa có tin báo chó dữ. Gặp chó lạ thì đi chậm, đừng chạy, đừng trêu.\n\nBị cắn: rửa vết cắn bằng xà phòng dưới vòi nước 15 phút, rồi tới Trung tâm Y tế ngay để được tư vấn tiêm dại, dù vết nhỏ.',
          'Families keep dogs, and I have no reports of dangerous ones. Walk slowly past a strange dog, do not run or tease it.\n\nIf you are bitten, wash the wound with soap under running water for 15 minutes and go to the Medical Center at once to ask about a rabies shot, even for a small bite.'
        ),
        route: '/map?point=health_center',
        calls: () => [callHealth()],
        followUps: const ['Bệnh viện ở đâu?', 'Số khẩn cấp'],
        englishFollowUps: const ['Where is the hospital?', 'Emergency numbers'],
      ),
      _web(
        vi: ['tiền đô|đô la|usd|đổi đô|đổi ngoại tệ|ngoại tệ|tiền nước ngoài'],
        en: ['dollars|usd|foreign currency|exchange money|currency exchange|change money|currency'],
        say: (
          'Trên đảo trả bằng tiền Việt. Mình chưa có địa chỉ đổi ngoại tệ nào ở đảo, nên đổi ở ngân hàng trong đất liền trước khi ra.',
          'You pay in Vietnamese đồng here. I have no money exchange listed on the island, so change money at a bank on the mainland first. Bring enough cash in small notes.'
        ),
        route: '/handbook',
        followUps: const ['ATM ở đâu?', 'Trả thẻ được không?'],
        englishFollowUps: const ['Are there ATMs?', 'Do they accept credit cards?'],
      ),
      _web(
        vi: ['sạc điện thoại|sạc pin|hết pin|sạc nhờ|pin dự phòng|sạc dự phòng'],
        en: ['charge my phone|charge phone|phone charging|power bank|battery died|out of battery'],
        say: (
          'Bạn sạc ở nơi đang ở, hoặc xin sạc nhờ khi ngồi quán. Đi cả ngày thì mang sạc dự phòng, đừng để đèn màn hình sáng quá.\n\nApp có bản đồ và thuyết minh dùng khi mất mạng, nhưng máy vẫn cần pin.',
          'Charge at your stay, or ask at a café while you sit there. For a full day out, carry a power bank and turn the screen brightness down.\n\nThe map and audio guides work offline, but the phone still needs battery.'
        ),
        route: '/handbook',
        followUps: const ['Cần mang theo gì?', 'Dùng app khi mất mạng?'],
        englishFollowUps: const ['What should I pack?', 'Use the app offline'],
      ),
      _web(
        vi: ['muỗi|kiến|côn trùng|rắn|thuốc muỗi|chống muỗi'], en: ['mosquito|mosquitoes|insects|snakes|bugs'],
        not: 'đốt|cắn', englishNot: 'bite|bitten|sting', //
        say: (
          'Buổi chiều tối có thể có muỗi, nhất là sau mưa. Mang kem chống muỗi và áo dài tay, hỏi nơi ở có màn không.\n\nĐi bụi rậm, khe đá thì mang giày kín, nhìn chỗ đặt tay.',
          'There can be mosquitoes at dusk, mostly after rain. Bring repellent and long sleeves, and ask if the room has a net.\n\nWear closed shoes near bushes and rocks, and look where you put your hands.'
        ),
        route: '/handbook', followUps: const ['Cần mang theo gì?', 'Bệnh viện ở đâu?'],
        englishFollowUps: const ['What should I pack?', 'Where is the hospital?'],
      ),
      _web(
        vi: ['nhặt san hô|lấy san hô|san hô về|nhặt đá|lấy đá|lấy cát|bẻ san hô|nhặt vỏ ốc|đá về nhà|mang đá'],
        en: ['take coral|collect coral|pick up coral|take rocks|collect shells|take shells|take sand'],
        say: (
          'Đừng bẻ hay mang san hô về: pháp luật bảo vệ san hô, và san hô mọc lại rất chậm. Đá núi lửa và cát cũng nên để lại cho đảo.\n\nMuốn có quà, bạn mua tỏi, hành, rong biển hoặc bánh ít lá gai.',
          'Do not break or take coral home. It is protected by law and grows back very slowly. Please leave the volcanic rock and sand on the island too.\n\nFor a souvenir, buy garlic, shallots, seaweed or ramie leaf cakes.'
        ),
        route: '/specialties',
        followUps: const ['Mua gì làm quà?', 'Lặn ngắm san hô'],
        englishFollowUps: const ['What should I buy to take home?', 'Snorkeling'],
      ),
      for (final (what, vi, en, route) in [
        (
          ('thợ chụp ảnh và chỗ thuê áo dài, trang phục', 'photographers or costume rental'),
          'thợ chụp|thuê thợ ảnh|chụp thuê|thuê áo dài|thuê trang phục|thuê váy|chụp ảnh cưới|quay phim cưới|chụp hình cưới',
          'photographer|wedding photos|rent a dress',
          '/sights'
        ),
        (
          ('hướng dẫn viên', 'tour guides'),
          'hướng dẫn viên|người dẫn đường|thuê người dẫn|người dẫn đoàn',
          'tour guide|local guide|private guide',
          '/booking?seg=tour'
        ),
        (
          ('dịch vụ tổ chức tiệc, đốt lửa trại', 'party or campfire services'),
          'đốt lửa trại|lửa trại|team building|teambuilding|tiệc nướng|bbq|thuê loa|tổ chức sinh nhật|cầu hôn',
          'campfire|bonfire|bbq|barbecue|party|proposal',
          '/booking?seg=stay'
        ),
        (
          ('thuyền thúng cho khách', 'basket boat rides'),
          'thuyền thúng|thúng chai|đi thúng|chèo thúng',
          'basket boat|coracle',
          '/booking?seg=tour'
        ),
        (
          ('bảng giờ thủy triều', 'tide times'),
          'thủy triều|triều cường|nước lớn|nước ròng|giờ nước|con nước',
          'tide|tides|low tide|high tide',
          '/home'
        ),
      ])
        _unknown(
            what,
            (
              'Bạn hỏi nơi đang ở, người trên đảo sẽ chỉ nhanh nhất.',
              'Ask the place where you stay. People on the island know best.'
            ),
            vi: [vi],
            en: [en],
            not: 'nhà thờ tổ|nhà thờ họ|rêu',
            englishNot: 'moss',
            route: route),

      _web(
        vi: [
          'đạo gì|tôn giáo|theo đạo|phật giáo|công giáo|thiên chúa|cao đài|tin lành|nhà thờ công giáo|nhà thờ thiên chúa|nhà thờ|thánh thất'
        ],
        en: ['religion|religions|church|catholic|buddhist|believe in'],
        not: 'nhà thờ họ|nhà thờ tổ|nhà thờ tộc|phạm quang|võ văn', //
        say: (
          'Trên đảo có bốn tôn giáo: Phật giáo đông tín đồ nhất, rồi đến Cao Đài, Công giáo và Tin Lành. Nhiều nhà còn thờ tổ tiên, cá Ông và các vị tiền hiền.\n\nĐảo có 6 ngôi chùa. Nhà thờ Công giáo duy nhất ở thôn Đông An Hải, xong năm 1966. App chưa có giờ lễ.',
          'The island has four religions: Buddhism has the most followers, then Cao Đài, Catholicism and Protestantism. Many families also worship their ancestors, the whale god and the village founders.\n\nThere are 6 pagodas. The only Catholic church is in Đông An Hải hamlet, finished in 1966. The app does not have the times of mass.'
        ),
        note: _byBook, route: '/sights', followUps: const ['Chùa nào nên đi?', 'Mặc gì khi vào chùa?'],
        englishFollowUps: const ['Temples and pagodas', 'What should I wear in a temple?'],
      ),
      _ferry(FerryPart.ride,
          vi: [
            'mấy tiếng|bao lâu|mất bao lâu|bao nhiêu phút|mấy phút',
            'tới đảo|ra đảo|ra tới|đến đảo|tới lý sơn|ra lý sơn|tới nơi'
          ],
          en: ['how long to the island'],
          not: 'đảo bé|vòng|trước',
          englishNot: 'dao be'),
      _web(
        vi: [
          'tàu|chuyến|vé',
          'hủy chuyến|bị hủy|tàu hủy|hủy thì|tàu nghỉ|không chạy|cấm biển',
          'hoàn tiền|trả tiền|lấy lại tiền|đền|làm sao|thì sao|hoàn|hoàn vé'
        ],
        en: [
          'ferry|boat|ferries|sailing',
          'cancelled|canceled|cancels',
          'what if|refund|money back|what happens|what should'
        ],
        say: (
          'Cảng cho tàu nghỉ thì bạn gọi hoặc tới phòng vé hỏi cách trả vé, đổi chuyến. Giữ vé và giấy tờ đã dùng khi mua.\n\nMình chưa có quy định hoàn tiền riêng cho lúc tàu nghỉ. Báo luôn cho nơi ở để đổi ngày hoặc ở thêm.',
          'If the port stops the ferries, call or go to the ticket office and ask about a refund or another sailing. Keep the ticket and the ID you used.\n\nI do not have the exact refund rule for that case. Tell your stay as well, so that you can move the date or stay longer.'
        ),
        note: ('Cần kiểm tra lại với cảng Sa Kỳ.', 'Please check with Sa Kỳ port.'),
        route: '/booking?seg=tau',
        calls: () => [callPort()],
        followUps: const ['Kẹt lại đảo thì sao?', 'Lịch tàu hôm nay'],
        englishFollowUps: const ['What if I am stuck on the island?', 'Ferry times today'],
      ),
      _web(
        vi: [
          'đặt phòng trước|đặt trước phòng|cần đặt phòng|phải đặt phòng|đặt phòng trước bao lâu|book phòng|book trước'
        ],
        en: ['book a room in advance|book in advance|need to book|book ahead|reserve a room'],
        not: 'vé|tàu', englishNot: 'ticket|ferry', //
        say: (
          'Nên đặt trước, nhất là cuối tuần, dịp lễ và các tháng 4 đến 8. Ngày thường ngoài mùa thì gọi trước một hai hôm là được.\n\nKhi gọi, hỏi luôn: tàu nghỉ thì có đổi ngày hay trả cọc không.',
          'Yes, mostly for weekends, holidays and April to August. On other weekdays a call one or two days ahead is enough.\n\nAsk on the phone if you can move the date or get the deposit back when the ferries stop.'
        ),
        route: '/booking?seg=stay', followUps: const ['Chỗ ở trên đảo', 'Lịch tàu hôm nay'],
        englishFollowUps: const ['Places to stay', 'Ferry times today'],
      ),
      _web(
        vi: ['bảo quản|để được bao lâu|giữ được bao lâu|cất sao|cất thế nào|để lâu|bị mọc mầm|mọc mầm'],
        en: ['store garlic|keep garlic|how long does garlic|storage'],
        not: 'hải sản|cá|mực|xe|hành lý', //
        say: (
          'Để tỏi, hành khô ở nơi thoáng, mát, tránh nắng. Cho vào túi lưới hoặc rổ, không buộc kín trong túi ni lông và không để chỗ ẩm.\n\nLấy ra củ mốc, củ mềm để khỏi lây. Tỏi đen, rượu tỏi thì xem cách giữ ghi trên bao bì.',
          'Keep garlic and shallots dry, cool and out of the sun, in a net bag or a basket. Do not seal them in plastic or leave them in a damp place.\n\nTake out soft or mouldy bulbs. For black garlic and garlic wine, follow the label.'
        ),
        route: '/specialties',
        about: ('tỏi', 'garlic'),
        followUps: const ['Mua tỏi ở đâu?', 'Làm sao biết tỏi Lý Sơn thật?'],
        englishFollowUps: const ['Where can I buy garlic?', 'How do I know real Lý Sơn garlic?'],
      ),
      _web(
        vi: ['gửi tỏi|gửi hàng|gửi quà|ship tỏi|ship về|gửi về|gửi bưu điện|ship hàng|chuyển phát|gửi đồ về'],
        en: ['ship garlic|send garlic|mail|send home|ship home|shipping|courier'],
        not: 'hành lý|phòng', englishNot: 'ferry', //
        say: (
          'Bạn nhờ người bán gửi, nhiều nơi nhận chuyển hàng vào đất liền, hoặc tự gửi ở bưu điện trên đường chính An Vĩnh, gần chợ.\n\nHỏi phí và số ngày trước khi gửi. Biển động thì hàng đi chậm.',
          'Ask the seller to send it, as many ship to the mainland, or send it yourself at the post office on the main road in An Vĩnh, near the market.\n\nAsk about the fee and the number of days. Parcels are slow when the sea is rough.'
        ),
        route: '/map?point=util_post', followUps: const ['Mua tỏi ở đâu?', 'Mua gì làm quà?'],
        englishFollowUps: const ['Where can I buy garlic?', 'What should I buy to take home?'],
      ),
      _web(
        vi: ['chứng chỉ lặn|bằng lặn|cần chứng chỉ|có cần bằng|chứng chỉ', 'lặn|lặn bình'],
        en: ['diving licence|diving license|certificate|certified|padi'],
        say: (
          'Lặn ngắm san hô bằng kính và ống thở thì không cần chứng chỉ. Lặn bình hơi mà chưa có chứng chỉ thì phải có huấn luyện viên kèm suốt buổi.\n\nHỏi nơi tổ chức: người kèm có chứng chỉ không, có giấy phép không, có bảo hiểm không. Bệnh tim, huyết áp, viêm tai thì hỏi bác sĩ trước.',
          'You do not need a certificate to snorkel. To scuba dive without one, an instructor must stay with you the whole time.\n\nAsk the operator about the instructor\'s certificate, the licence and insurance. If you have heart, blood pressure or ear problems, ask a doctor first.'
        ),
        route: '/booking?seg=tour',
        followUps: const ['Lặn ngắm san hô', 'Thời tiết hôm nay'],
        englishFollowUps: const ['Snorkeling', 'Weather today'],
      ),
      _web(
        vi: ['phỏng nắng|cháy nắng|bỏng nắng|rát da|da bị đỏ'],
        en: ['sunburn|sunburned|sunburnt'],
        say: (
          'Vào chỗ mát, làm dịu da bằng nước mát hoặc khăn ướt, uống nhiều nước. Bôi kem dưỡng ẩm hoặc nha đam, đừng bôi kem đánh răng và đừng làm vỡ chỗ phồng.\n\nPhồng nhiều, sốt, chóng mặt thì tới Trung tâm Y tế.',
          'Get into the shade, cool the skin with water or a wet towel, and drink plenty. Use a moisturiser or aloe, and do not break the blisters.\n\nIf you have many blisters, a fever or feel dizzy, go to the Medical Center.'
        ),
        route: '/map?point=health_center',
        calls: () => [callHealth()],
        followUps: const ['Bệnh viện ở đâu?', 'Cần mang theo gì?'],
        englishFollowUps: const ['Where is the hospital?', 'What should I pack?'],
      ),
      _web(
        vi: ['trời nóng|nóng quá|nắng quá|nắng nóng|đi đâu mát|chỗ nào mát|tránh nắng'],
        en: ['too hot|so hot|hot day|cool place|escape the heat'],
        say: (
          'Nắng gắt thì chia ngày làm hai:\n\n• Sáng sớm và sau 15 giờ 30: đi Thới Lới, Hang Câu, Cổng Tò Vò\n• Trưa: vào Chùa Hang nằm trong hang đá, Nhà trưng bày Hoàng Sa, hoặc ngồi quán nước\n\nMang nước, mũ và áo dài tay.',
          'On a hot day, split your plan:\n\n• Early morning and after 3:30 pm: Thới Lới, Hang Câu, Tò Vò Gate\n• Midday: Chùa Hang inside its cave, the Hoàng Sa museum, or a drinks shop\n\nBring water, a hat and long sleeves.'
        ),
        route: '/sight/sight_chuahang',
        followUps: const ['Chùa Hang', 'Quán nước'],
        englishFollowUps: const ['Chùa Hang', 'Coffee and drinks'],
      ),
      _web(
        vi: ['an toàn không|có an toàn|an ninh|trộm cắp|có trộm|mất trộm không|nguy hiểm không|tệ nạn'],
        en: [
          'is it safe|is the island safe|safe island|crime|theft|dangerous',
          'island|ly son|it|there|road|at night|crime|theft'
        ],
        not: 'tắm|bơi|lặn|một mình|1 mình|tàu|nước|hang|núi|giếng|đi đêm|chó',
        englishNot: 'swim|alone|solo|ferry|water|food|drink|dogs|dog', //
        say: (
          'Mình chưa có số liệu về trộm cắp trên đảo. Cứ giữ đồ như ở nơi khác: khóa xe, rút chìa, không để ví và điện thoại trên xe hay trên bãi.\n\nĐiều dễ gặp nguy hơn là đường dốc, đá trơn, sóng và leo trèo ở mép vách. Cần giúp thì gọi công an 113.',
          'I have no crime figures for the island. Look after your things as anywhere else: lock the bike, take the key, and leave no wallet or phone on the bike or the beach.\n\nThe bigger dangers are steep roads, slippery rocks, waves and cliff edges. Ride slowly and call the police at 113 if you need help.'
        ),
        route: '/handbook',
        calls: () => [(label: say('Gọi Công an Lý Sơn', 'Call Lý Sơn police'), phone: IslandNumbers.police)],
        followUps: const ['Số khẩn cấp', 'Đi một mình được không?'],
        englishFollowUps: const ['Emergency numbers', 'Is it safe to travel alone?'],
      ),
      _web(
        vi: ['nước biển|biển', 'sạch không|có sạch|ô nhiễm|trong không|có trong|nhiều rác'],
        en: ['sea|beach|water', 'clean|dirty|polluted|clear'],
        not: 'uống|giếng', englishNot: 'drink|tap|well', //
        say: (
          'Nước trong nhất là quanh Đảo Bé, vào mùa biển êm từ tháng 3 đến tháng 8. Sau mưa lớn hoặc biển động thì nước đục, có khi rác trôi vào bờ.\n\nMình chưa có số đo chất lượng nước.',
          'The water is clearest around Đảo Bé in the calm season, March to August. After heavy rain or rough sea it turns cloudy, and some trash may wash ashore.\n\nI have no water quality figures.'
        ),
        route: '/sight/sight_daobe', followUps: const ['Tắm biển ở đâu?', 'Thời tiết hôm nay'],
        englishFollowUps: const ['Where can I swim?', 'Weather today'],
      ),
      _web(
        vi: ['ai cai quản|ai quản lý đảo|chủ tịch đảo|chủ tịch đặc khu|bí thư|ủy ban nhân dân|ubnd|chính quyền'],
        en: ['who runs the island|government office|mayor|authorities|people s committee'],
        say: (
          'Đảo do Ủy ban nhân dân đặc khu Lý Sơn quản lý, thuộc tỉnh Quảng Ngãi. Tên người đứng đầu có thể thay đổi, bạn xem trên trang của đặc khu.',
          'The People\'s Committee of Lý Sơn special zone runs the island, under Quảng Ngãi province. The names of its leaders can change, so see the official website.'
        ),
        source: 'https://lyson.quangngai.gov.vn/',
      ),
      _web(
        vi: ['cặp đôi|hai vợ chồng|người yêu|vợ chồng|lãng mạn|tuần trăng mật|trăng mật|hẹn hò|bạn gái|bạn trai'],
        en: ['couple|couples|romantic|honeymoon|girlfriend|boyfriend'],
        not: 'phòng|ngủ|homestay|khách sạn|bao nhiêu|chi phí', englishNot: 'room|hotel|homestay|cost', //
        say: (
          'Một ngày cho hai người:\n\n• Đón bình minh ở Hòn Mù Cu\n• Chạy xe vòng đảo, dừng ở Hang Câu và ruộng tỏi\n• Ngắm hoàng hôn ở Cổng Tò Vò, rồi ăn hải sản\n\nCó thêm một ngày thì sang Đảo Bé tắm biển, ngủ lại một đêm cho yên tĩnh.',
          'A day for two:\n\n• Sunrise at Hòn Mù Cu\n• A ride around the island with stops at Hang Câu and the garlic fields\n• Sunset at Tò Vò Gate, then seafood\n\nWith one more day, cross to Đảo Bé for a swim and a quiet night.'
        ),
        route: '/itinerary', followUps: const ['Hoàng hôn mấy giờ?', 'Nơi ở trên Đảo Bé'],
        englishFollowUps: const ['What time is sunset?', 'Places to stay on Đảo Bé'],
      ),
      _web(
        vi: ['xóa tài khoản|xoá tài khoản|hủy tài khoản|xóa dữ liệu|xoá dữ liệu|xóa thông tin'],
        en: ['delete my account|delete account|remove my account|delete my data'],
        say: (
          'Mở tab Cá nhân, bấm vào tên của bạn, rồi bấm "Xoá tài khoản". Bản sao trên máy chủ bị xoá, dữ liệu trên máy này vẫn còn.',
          'Open the Profile tab, tap your name, then tap "Delete account". The copy on the server is removed, and the data on this phone stays.'
        ),
        route: '/account',
        followUps: const ['App có theo dõi vị trí không?', 'Cách dùng app'],
        englishFollowUps: const ['Does the app track me?', 'How to use the app'],
      ),
      _web(
        vi: [
          'theo dõi vị trí|lấy vị trí|lưu vị trí|theo dõi tôi|theo dõi mình|thu thập thông tin|thu thập dữ liệu|bảo mật|riêng tư|lộ thông tin|bán thông tin'
        ],
        en: ['track me|tracking|my location|privacy|collect data|my data|personal data'],
        not: 'xóa|xoá', englishNot: 'delete|remove', //
        say: (
          'App chỉ dùng vị trí khi bạn cho phép, để chỉ đường, tính khoảng cách, đóng dấu và báo khi gần điểm tham quan. Vị trí không lưu lại và không gửi đi.\n\nCâu bạn hỏi mình cũng chỉ nằm trên máy này, đóng app là mất.',
          'The app uses your location only if you allow it: for directions, distances, stamps and the note when a sight is near. It is not stored or sent.\n\nWhat you ask me also stays on this phone and is gone when you close the app.'
        ),
        route: '/privacy', followUps: const ['Xoá tài khoản', 'Cách dùng app'],
        englishFollowUps: const ['Delete my account', 'How to use the app'],
      ),
      _web(
        vi: ['không nên làm gì|đừng làm gì|cấm gì|điều cấm|kiêng gì|kiêng kỵ|lưu ý gì|cần lưu ý'],
        en: ['should i not do|not do on|what to avoid|rules on the island|taboo|etiquette'],
        not: 'tàu|vé|máy bay', englishNot: 'ferry', //
        say: (
          'Vài điều nên tránh trên đảo:\n\n• Leo lên Cổng Tò Vò, đã cấm từ 15/4/2026\n• Giẫm vào ruộng tỏi, trèo lên bờ đá\n• Bẻ san hô, xả rác, xả nước ngọt phí\n• Nói to, mặc hở trong đình chùa\n• Tắm ở chỗ vắng, đứng sát mép đá khi có sóng\n• Bay flycam khi chưa hỏi Biên phòng',
          'A few things to avoid:\n\n• Climbing Tò Vò Gate, banned since 15 April 2026\n• Stepping into garlic fields or climbing on stone walls\n• Breaking coral, littering or wasting fresh water\n• Loud voices or revealing clothes in temples\n• Swimming where nobody else does, or standing at the rock edge in waves\n• Flying a drone before you ask the border guard'
        ),
        route: '/handbook', followUps: const ['Mặc gì khi vào chùa?', 'Cần mang theo gì?'],
        englishFollowUps: const ['What should I wear in a temple?', 'What should I pack?'],
      ),
      _web(
        vi: ['sốt rét|sốt xuất huyết|dịch bệnh|tiêm phòng|tiêm vắc xin|vắc xin'],
        en: ['malaria|dengue|vaccine|vaccination|vaccinations'],
        say: (
          'Mình chưa có tin về dịch bệnh trên đảo. Chống muỗi bằng kem và áo dài tay, và hỏi bác sĩ trước chuyến đi nếu bạn lo về tiêm phòng.',
          'I do not have information about diseases on the island. Protect yourself from mosquitoes with repellent and long sleeves, and ask your doctor about vaccines before the trip.'
        ),
        route: '/handbook',
        calls: () => [callHealth()],
        followUps: const ['Bệnh viện ở đâu?', 'Cần mang theo gì?'],
        englishFollowUps: const ['Where is the hospital?', 'What should I pack?'],
      ),
      _web(
        vi: ['vì sao tên là lý sơn|sao gọi là lý sơn|tên lý sơn|lý sơn nghĩa là|nghĩa của tên'],
        en: ['called ly son|name ly son|ly son mean|meaning of ly son|name of the island'],
        say: (
          'Mình chưa có giải nghĩa chắc chắn cho tên Lý Sơn. Tên xưa dân gian quen gọi là Cù Lao Ré, tức hòn đảo có nhiều cây ré.',
          'I do not have a sure meaning for the name Lý Sơn. The old folk name is Cù Lao Ré, the island of ré plants.'
        ),
        route: '/listen',
        followUps: const ['Tên cũ của đảo', 'Ai là người khai phá đảo?'],
        englishFollowUps: const ['Old name of the island', 'Who first settled the island?'],
      ),

      _web(
        vi: ['hóc xương|mắc xương|hóc|bị nghẹn|nghẹn'],
        en: ['fish bone|fishbone|choking|choke|stuck in my throat'],
        say: (
          'Ngưng ăn, bình tĩnh. Đừng nuốt cơm, đừng móc họng, vì xương có thể cắm sâu hơn. Tới Trung tâm Y tế Quân dân y để bác sĩ gắp ra.\n\nKhó thở, tím tái, không nói được: gọi 115 ngay và nhờ người bên cạnh vỗ lưng, ép bụng nếu họ biết cách.',
          'Stop eating and stay calm. Do not swallow rice or reach into your throat, as the bone can go deeper. Go to the Medical Center so that a doctor can remove it.\n\nIf you cannot breathe or speak, call 115 now and ask somebody who knows first aid for back blows and abdominal thrusts.'
        ),
        route: '/map?point=health_center',
        calls: () => [call115(), callHealth()],
        followUps: const ['Bệnh viện ở đâu?', 'Số khẩn cấp'],
        englishFollowUps: const ['Where is the hospital?', 'Emergency numbers'],
      ),
      _web(
        vi: ['tiểu đường|bệnh nền|hen suyễn|suyễn|động kinh|chạy thận|người bệnh|bệnh mãn tính|dị ứng'],
        en: ['diabetes|diabetic|asthma|allergy|allergies|epilepsy|chronic'],
        not: 'hải sản', englishNot: 'seafood', //
        say: (
          'Hỏi bác sĩ trước chuyến đi. Mang đủ thuốc cho cả chuyến và thêm vài ngày, phòng khi tàu nghỉ. Để thuốc trong túi xách tay, kèm đơn thuốc.\n\nNói trước với nơi ở và quán về món phải kiêng. Trên đảo có Trung tâm Y tế, gần cảng Bến Đình.',
          'Ask your doctor before the trip. Bring enough medicine for the whole trip and a few extra days in case the ferries stop, and keep it in your hand bag with the prescription.\n\nTell your stay and the restaurants what you cannot eat. The island has a Medical Center near Bến Đình port.'
        ),
        route: '/map?point=health_center',
        calls: () => [callHealth()],
        followUps: const ['Bệnh viện ở đâu?', 'Kẹt lại đảo thì sao?'],
        englishFollowUps: const ['Where is the hospital?', 'What if I am stuck on the island?'],
      ),
      _web(
        vi: ['bảo hiểm du lịch|mua bảo hiểm|bảo hiểm'],
        en: ['travel insurance|insurance'],
        say: (
          'Nên có, nhất là khi đi biển, lặn hoặc đi vào mùa sóng. Xem hợp đồng có trả cho: tai nạn, lặn biển, đưa người bệnh vào đất liền, và trễ chuyến vì thời tiết.\n\nApp không bán bảo hiểm và chưa có thông tin về bảo hiểm trong vé tàu, bạn hỏi cảng.',
          'It is a good idea, mostly for sea trips, diving or the rough season. Check that it covers accidents, diving, transport to a hospital on the mainland and delays from weather.\n\nThe app does not sell insurance.'
        ),
        route: '/handbook',
        followUps: const ['Kẹt lại đảo thì sao?', 'Số khẩn cấp'],
        englishFollowUps: const ['What if I am stuck on the island?', 'Emergency numbers'],
      ),
      _web(
        vi: ['bia|rượu|nhậu', 'bán|có|giá|uống|bao nhiêu|không'],
        en: ['beer|alcohol|wine|cocktail', 'much|where|buy|sell|have|price|is there|can i'],
        not: 'rượu tỏi|lên tàu|máy bay|lái', englishNot: 'garlic|ferry|plane|ride', //
        say: (
          'Các quán hải sản thường có bia. App chưa có giá, bạn xem bảng giá ở quán.\n\nĐã uống thì đừng chạy xe và đừng xuống biển. Đường đảo tối và hẹp, nhờ xe ôm chở về.',
          'Seafood restaurants usually have beer. The app has no prices, so look at the price list.\n\nDo not ride or swim after drinking. The roads are dark and narrow, so take a motorbike taxi back.'
        ),
        route: '/booking?seg=eat', followUps: const ['Quán hải sản', 'Quán nào mở khuya?'],
        englishFollowUps: const ['Seafood restaurants', 'What is open late?'],
      ),
      _web(
        vi: ['đảo lớn hay đảo bé|đảo bé hay đảo lớn|đảo nào đẹp|đảo nào hơn|đảo nào vui|nên đi đảo nào|so sánh đảo'],
        en: ['which island|main island or|better island'],
        say: (
          'Hai đảo hợp hai kiểu đi:\n\n• Đảo Lớn: núi lửa, Cổng Tò Vò, chùa, đình, ruộng tỏi, nhiều chỗ ăn ở\n• Đảo Bé: biển trong, tắm và lặn ngắm san hô, yên tĩnh, ít dịch vụ\n\nCó một ngày thì ở Đảo Lớn. Có từ hai ngày và biển êm thì thêm Đảo Bé.',
          'The two islands suit different trips:\n\n• Main island: volcanoes, Tò Vò Gate, temples, garlic fields, most places to eat and stay\n• Đảo Bé: clear water, swimming and snorkeling, quiet, few services\n\nWith one day, stay on the main island. With two days or more and a calm sea, add Đảo Bé.'
        ),
        route: '/sights',
        followUps: const ['Đi Đảo Bé bằng gì?', 'Đi 2 ngày nên đi đâu?'],
        englishFollowUps: const ['How do I get to Đảo Bé?', 'Plan a 2 day trip'],
      ),
      _web(
        vi: ['ít người|vắng người|ít khách|yên tĩnh|không đông|tránh đông', 'chỗ|nơi|điểm|đâu|bãi'],
        en: ['least crowded|less crowded|quiet place|quiet spot|avoid crowds|hidden gem|hidden gems'],
        not: 'ngủ|phòng|homestay|khách sạn|ở lại', englishNot: 'stay|hotel|homestay|room', //
        say: (
          'App chưa đếm khách ở từng nơi. Muốn vắng thì đi sớm trước 7 giờ hoặc ngày thường, và chọn nơi ít tên tuổi hơn như Giếng Xó La, khu di tích Suối Chình, Bãi Sau trên Đảo Bé.\n\nChỗ vắng thì đừng xuống tắm một mình.',
          'The app does not count visitors. For quiet, go before 7 am or on weekdays, and choose lesser-known places such as Xó La Well, the Suối Chình site, or Bãi Sau beach on Đảo Bé.\n\nDo not swim alone at an empty beach.'
        ),
        route: '/sights', followUps: const ['Giếng Xó La', 'Bãi Sau'],
        englishFollowUps: const ['Xó La Well', 'Bãi Sau'],
      ),
      _web(
        vi: ['hôm nay có gì|có gì vui|có gì chơi|hôm nay chơi gì|hôm nay đi đâu|chán quá|giờ đi đâu'],
        en: ['what is on today|what to do today|i am bored|bored'],
        not: 'đảo bé|tối|mưa|tàu|lễ|sự kiện|ăn', englishNot: 'evening|rain|ferry|dao be', //
        say: (
          'Bạn xem trời và sóng trước, rồi chọn:\n\n• Trời đẹp, biển êm: sang Đảo Bé tắm biển\n• Trời đẹp, có sóng: vòng Đảo Lớn, lên Thới Lới, chiều ra Cổng Tò Vò\n• Mưa: Chùa Hang, Nhà trưng bày Hoàng Sa, quán nước',
          'Check the sky and the waves first, then choose:\n\n• Fine day, calm sea: cross to Đảo Bé for a swim\n• Fine day, some waves: ride around the main island, go up Thới Lới, and see the sunset at Tò Vò Gate\n• Rain: Chùa Hang, the Hoàng Sa museum, a drinks shop'
        ),
        route: '/sights', followUps: const ['Thời tiết hôm nay', 'Sắp tới có lễ hội gì?'],
        englishFollowUps: const ['Weather today', 'Upcoming festivals'],
      ),
      _web(
        vi: ['mất vé|rớt vé|làm mất vé|quên vé|vé bị ướt'],
        en: ['lost my ticket|lost ticket|lost the ticket'],
        say: (
          'Tới phòng vé ngay, đưa giấy tờ đã dùng khi mua để nhân viên tìm lại. Mình chưa có quy định cấp lại vé, nên đi sớm và gọi cảng trước.',
          'Go to the ticket office at once with the ID you used, so that the staff can look you up. I do not have the rule for a new ticket, so come early and call the port first.'
        ),
        note: ('Cần kiểm tra lại với cảng Sa Kỳ.', 'Please check with Sa Kỳ port.'),
        route: '/booking?seg=tau',
        calls: () => [callPort()],
        followUps: const ['Lịch tàu hôm nay', 'Đổi vé thế nào?'],
        englishFollowUps: const ['Ferry times today', 'Can I change my ticket?'],
      ),
      _unknown((
        'số chỗ của từng tàu',
        'the number of seats on each ferry'
      ), (
        'Trang Lịch tàu có ghi số ghế còn khi cảng đưa lên. Muốn chắc thì gọi cảng.',
        'The ferry page shows the seats left when the port lists them. Call the port to be sure.'
      ), vi: [
        'tàu',
        'chở được bao nhiêu|bao nhiêu người|bao nhiêu chỗ|bao nhiêu ghế|mấy chỗ|sức chứa'
      ], en: [
        'how many people|how many seats|capacity',
        'ferry|boat'
      ], not: 'giá|tiền', route: '/booking?seg=tau', calls: () => [callPort()]),
      _unknown((
        'đường cấm xe trên đảo',
        'roads closed to vehicles'
      ), (
        'Để ý biển báo, nhất là ở dốc Thới Lới, khu quân sự và lối vào ruộng. Thấy biển cấm thì để xe bên ngoài rồi đi bộ.',
        'Watch for signs, mostly on the Thới Lới road, near military areas and on field paths. Where vehicles are banned, park outside and walk.'
      ), vi: [
        'cấm xe|đường cấm|cấm đường|đường bị chặn|đường nào cấm'
      ], en: [
        'closed road|closed roads|road closed|no vehicles'
      ], route: '/map'),
      _unknown((
        'lịch cúp nước',
        'water cuts'
      ), (
        'Đảo thiếu nước ngọt, nhất là mùa khô. Hỏi nơi ở có bồn chứa không, và tắm nhanh để dành nước.',
        'Fresh water is scarce, mostly in the dry season. Ask if your stay has a water tank, and take short showers.'
      ), vi: [
        'cúp nước|mất nước|hết nước|thiếu nước|nước yếu'
      ], en: [
        'water cut|water cuts|no water|run out of water'
      ], not: 'người|cơ thể|say nắng', route: '/handbook'),
      _unknown((
        'phòng ngủ tập thể',
        'dorm beds'
      ), (
        'Bạn gọi các homestay hỏi, có nhà nhận khách đi lẻ hoặc nhóm ngủ chung.',
        'Call the homestays and ask, some take single travellers or groups in a shared room.'
      ), vi: [
        'dorm|giường tầng|phòng tập thể|ngủ tập thể|phòng chung'
      ], en: [
        'dorm|dorms|bunk bed|shared room|hostel bed'
      ], route: '/booking?seg=stay'),
      _unknown((
        'thực đơn tiếng Anh của từng quán',
        'which restaurants have an English menu'
      ), (
        'Chỉ vào món khách khác đang ăn, hoặc dùng ứng dụng dịch để chụp thực đơn.',
        'Use a translation app to take a photo of the menu, or point at a dish. Ask the price before you order.'
      ), vi: [
        'thực đơn tiếng anh|menu tiếng anh'
      ], en: [
        'english menu|english menus|menu in english|menus in english'
      ], route: '/booking?seg=eat'),
      _web(
        vi: ['chụp hình với ruộng tỏi|chụp ảnh ruộng tỏi|vào ruộng tỏi|xuống ruộng|ruộng tỏi chụp|chụp ruộng tỏi'],
        en: ['photo in the garlic|walk in the garlic|photos of garlic fields'],
        say: (
          'Được, nhưng đứng trên đường hoặc bờ ruộng. Đừng giẫm lên luống tỏi, đừng nhổ tỏi. Muốn vào ruộng thì xin phép người đang làm.',
          'Yes, from the road or the edge of the field. Do not step on the rows or pull up garlic. Ask the farmer before you walk in.'
        ),
        route: '/sight/sight_toi',
        about: ('ruộng tỏi', 'garlic fields'),
        followUps: const ['Mùa tỏi khi nào?', 'Ruộng tỏi'],
        englishFollowUps: const ['When is the garlic season?', 'Garlic fields'],
      ),
      _web(
        vi: ['khóa app|khoá app|mật khẩu app|đặt mật khẩu cho app|khóa bằng vân tay'],
        en: ['lock the app|app password|passcode'],
        say: (
          'App chưa có khóa riêng. Bạn đặt mật khẩu hoặc vân tay cho điện thoại, và đăng xuất ở tab Cá nhân khi dùng máy của người khác.',
          'The app has no lock of its own. Set a passcode on your phone, and sign out on the Profile tab when you use somebody else\'s phone.'
        ),
        route: '/account',
        followUps: const ['App có theo dõi vị trí không?', 'Cách dùng app'],
        englishFollowUps: const ['Does the app track me?', 'How to use the app'],
      ),
      _web(
        vi: ['chùa', 'đẹp nhất|linh thiêng nhất|nên đi|nổi tiếng nhất|nào đẹp|nào nổi tiếng'],
        en: ['pagoda|temple', 'best|most beautiful|famous|which'],
        say: (
          'Chùa Hang là ngôi chùa nổi tiếng nhất đảo, phần thờ nằm trong hang đá, trước mặt là biển. Chùa Đục nằm lưng chừng vách núi Giếng Tiền, nhìn thẳng ra biển.\n\nMặc kín đáo và giữ yên lặng khi vào.',
          'Chùa Hang is the best known, with its shrine inside a cave facing the sea. Chùa Đục sits halfway up the cliff of Giếng Tiền and looks straight out to sea.\n\nDress modestly and keep quiet inside.'
        ),
        route: '/sight/sight_chuahang',
        followUps: const ['Chùa Hang', 'Chùa Đục'],
        englishFollowUps: const ['Chùa Hang', 'Chùa Đục'],
      ),

      // --- Trợ lý học thêm ---
      _web(
        vi: [
          'bạn có học|có học thêm|học mỗi ngày|học hằng ngày|học từ đâu|được dạy|ai dạy bạn|ai dạy em|biết từ đâu|dữ liệu từ đâu|nguồn từ đâu|lấy tin ở đâu|thông tin từ đâu|cập nhật khi nào'
        ],
        en: [
          'do you learn|learn new|learn every day|who taught you|where do you get|your sources|data come from|how often updated'
        ],
        say: (
          'Mình được người làm app dạy từng bài, lấy từ sách Địa chí huyện Lý Sơn, trang của đặc khu, trang của cảng và báo chí.\n\nMỗi sáng máy chủ tìm tin mới về Lý Sơn cho mình: chỉ tên bài, ngày và đường dẫn. Lịch tàu thì cập nhật nhiều lần trong ngày.',
          'The people who make the app teach me, using the book Địa chí huyện Lý Sơn, the official Lý Sơn and port websites, and newspapers.\n\nEvery morning a server looks for news about Lý Sơn for me: only titles, dates and links. Ferry times update many times a day.'
        ),
        note: (
          'Mình không lưu và không gửi câu hỏi của bạn đi đâu.',
          'I do not save your questions or send them anywhere.'
        ),
        route: '/credits',
        followUps: const ['Có tin gì mới?', 'Bạn làm được gì?'],
        englishFollowUps: const ['Any news?', 'What can you do?'],
      ),
    ];
