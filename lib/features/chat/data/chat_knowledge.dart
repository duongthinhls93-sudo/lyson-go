import '../../../core/l10n/english.dart';
import '../../../core/services/language.dart';
import '../../help/data/help_topics.dart';

/// Nội dung cho trợ lý chat.
///
/// Chỉ ghi điều có nguồn trong app (điểm đến, danh sách cơ sở, lịch cảng) hoặc
/// lời khuyên chung. Lịch tàu, cơ sở và số khẩn cấp KHÔNG viết cứng ở đây mà
/// lấy từ dữ liệu thật, xem [LiveTopic].
enum LiveTopic { ferry, stay, eat, tour, bike, emergency, sight }

typedef EnglishKnowledge = ({List<String> keywords, String answer, List<String> followUps});

class KnowledgeEntry {
  final List<String> keywords;
  final String answer;

  /// Nếu có, câu trả lời được tạo từ dữ liệu trong app thay cho [answer].
  final LiveTopic? live;

  /// Id điểm đến khi [live] là [LiveTopic.sight].
  final String? sightId;
  final String? route;
  final List<String> followUps;

  /// Phần tiếng Anh: từ khóa viết không dấu, chữ thường.
  final EnglishKnowledge english;

  const KnowledgeEntry({
    required this.keywords,
    this.answer = '',
    this.live,
    this.sightId,
    this.route,
    this.followUps = const [],
    required this.english,
  });

  String get shownAnswer => say(answer, english.answer);
  List<String> get shownFollowUps => AppLanguage.english ? english.followUps : followUps;
}

const knowledgeBase = [
  // --- LỊCH TÀU ---
  KnowledgeEntry(
    keywords: [
      'tàu', 'lịch tàu', 'giờ tàu', 'vé tàu', 'giá vé tàu', 'có tàu không', 'tàu chạy',
      'Sa Kỳ', 'cảng', 'cao tốc', 'khởi hành', 'mua vé', 'đi tàu', 'cấm tàu',
      'biển động', 'tạm dừng', 'hoãn', 'hủy chuyến', 'sóng',
    ],
    live: LiveTopic.ferry,
    route: '/booking?seg=tau',
    followUps: ['Kẹt lại đảo thì sao?', 'Thuê xe máy ở đâu?'],
    english: (
      keywords: ['ferry', 'ferries', 'boat', 'boats', 'speedboat', 'speedboats', 'ferry times', 'boat times', 'schedule', 'timetable', 'ferry ticket', 'ferry tickets', 'ferry price', 'sa ky', 'port', 'departure', 'departures', 'rough sea', 'waves', 'cancelled', 'canceled'],
      answer: '',
      followUps: ['What if I am stuck on the island?', 'Where can I rent a motorbike?'],
    ),
  ),
  KnowledgeEntry(
    keywords: ['kẹt lại đảo', 'kẹt lại', 'kẹt đảo', 'bị kẹt', 'mắc kẹt'],
    answer: 'Nếu tàu tạm dừng và bạn chưa về được:\n\n'
        '• Hỏi nơi đang ở về việc ở thêm đêm\n'
        '• Gọi cảng để hỏi đổi hoặc trả vé\n'
        '• Bật "Báo khi tàu ngừng chạy" ở tab Cá nhân để nhận tin mới\n'
        '• Không thuê tàu cá hoặc ca nô nhỏ để vượt biển',
    route: '/booking?seg=tau',
    followUps: ['Lịch tàu hôm nay', 'Số khẩn cấp'],
    english: (
      keywords: ['stuck', 'stuck on the island', 'stranded', 'cannot leave', 'can t leave'],
      answer: 'If the ferries stop and you cannot leave yet:\n'
          '\n'
          '• Ask the place where you are staying about extra nights\n'
          '• Call the port to ask about changing or returning your ticket\n'
          '• Turn on "Tell me when ferries stop" on the Profile tab to get news\n'
          '• Do not hire a fishing boat or a small speedboat to cross the sea',
      followUps: ['Ferry times today', 'Emergency numbers'],
    ),
  ),

  // --- THAM QUAN ---
  KnowledgeEntry(
    keywords: ['đi đâu', 'tham quan', 'chơi gì', 'nên đi', 'điểm đẹp', 'check in', 'chụp ảnh', 'điểm đến'],
    answer: 'Các điểm đến nổi bật ở Lý Sơn:\n\n'
        '• Đảo Bé: biển trong, bãi cát nhỏ giữa ghềnh đá\n'
        '• Cổng Tò Vò: vòm đá núi lửa sát biển, ngắm hoàng hôn\n'
        '• Chùa Hang: chùa nằm trong hang đá\n'
        '• Đỉnh Thới Lới: miệng núi lửa cao nhất đảo\n'
        '• Hang Câu: hang đá ven biển\n'
        '• Hòn Mù Cu: đón bình minh\n'
        '• Âm Linh Tự, đình An Vĩnh, Nhà trưng bày Hải đội Hoàng Sa: dấu tích lính Hoàng Sa\n'
        '• Ruộng tỏi: hình ảnh quen thuộc của đảo\n\n'
        'Trang Điểm đến nổi bật có đủ mọi nơi, chia theo nhóm.',
    route: '/sights',
    followUps: ['Chùa Hang', 'Đỉnh Thới Lới', 'Hòn Mù Cu', 'Tour Đảo Bé'],
    english: (
      keywords: ['where to go', 'what to do', 'what to see', 'should i see', 'things to do', 'sightseeing', 'sights', 'sight', 'places to see', 'places to visit', 'visit', 'attractions', 'photo spots', 'beach', 'beaches'],
      answer: 'The main sights on Lý Sơn:\n'
          '\n'
          '• Đảo Bé: clear sea, small sandy beaches between the rocks\n'
          '• Tò Vò Gate: a volcanic rock arch by the sea, good for sunset\n'
          '• Chùa Hang: a pagoda inside a cave\n'
          '• Thới Lới Peak: the crater of the highest volcano on the island\n'
          '• Hang Câu: a seaside cave\n'
          '• Hòn Mù Cu: watch the sunrise\n'
          '• Âm Linh Tự, An Vĩnh Communal House and the Hoàng Sa Fleet Museum: the story of the Hoàng Sa sailors\n'
          '• Garlic fields: a familiar sight on the island\n'
          '\n'
          'The page Places to see lists every place by group.',
      followUps: ['Chùa Hang', 'Thới Lới Peak', 'Hòn Mù Cu', 'Đảo Bé tour'],
    ),
  ),
  KnowledgeEntry(
    keywords: ['Chùa Hang'],
    live: LiveTopic.sight,
    sightId: 'sight_chuahang',
    route: '/sight/sight_chuahang',
    followUps: ['Hang Câu', 'Thuê xe máy ở đâu?'],
    english: (
      keywords: ['chua hang', 'cave pagoda'],
      answer: '',
      followUps: ['Hang Câu', 'Where can I rent a motorbike?'],
    ),
  ),
  KnowledgeEntry(
    keywords: ['Thới Lới', 'đỉnh Thới Lới', 'núi lửa'],
    live: LiveTopic.sight,
    sightId: 'sight_thoiloi',
    route: '/sight/sight_thoiloi',
    followUps: ['Cổng Tò Vò', 'Thuê xe máy ở đâu?'],
    english: (
      keywords: ['thoi loi', 'thoi loi peak', 'volcano', 'volcanoes', 'crater'],
      answer: '',
      followUps: ['Tò Vò Gate', 'Where can I rent a motorbike?'],
    ),
  ),
  KnowledgeEntry(
    keywords: ['Hoàng Sa', 'hải đội Hoàng Sa', 'đội Hoàng Sa', 'lính Hoàng Sa', 'khao lề', 'khao lề thế lính', 'mộ gió'],
    answer: 'Đầu thế kỷ 17, chúa Nguyễn Phúc Nguyên lập đội Hoàng Sa. Đội có 70 người, lấy từ xã An Vĩnh. '
        'Người dân làm lễ khao lề thế lính để tưởng nhớ họ: ngày 19 và 20 tháng 2 âm lịch ở đình An Hải, '
        'ngày 15 và 16 tháng 3 ở đình An Vĩnh. Có năm lễ dời một vài ngày, nên hỏi trước.\n\n'
        'Bạn nghe trọn câu chuyện trong app.',
    route: '/listen/story_hoangsa',
    followUps: ['Câu chuyện của đảo', 'Đi đâu trên đảo?'],
    english: (
      keywords: ['hoang sa', 'hoang sa fleet', 'hoang sa sailors', 'paracel', 'paracels', 'khao le', 'wind tomb', 'wind tombs'],
      answer: 'In the early 17th century the Nguyễn lords set up the Hoàng Sa fleet, with 70 men from An Vĩnh. The Khao lề thế lính ceremony is held in their memory: on the 19th and 20th of the 2nd lunar month in An Hải, and on the 15th and 16th of the 3rd in An Vĩnh. Some years the dates move by a few days, so ask first.\n'
          '\n'
          'You can hear the whole story in the app.',
      followUps: ['Island stories', 'What should I see on the island?'],
    ),
  ),
  KnowledgeEntry(
    keywords: ['lễ hội', 'hội', 'đua thuyền', 'tứ linh', 'dồi bòng', 'lễ hội Lý Sơn', 'lễ hội đầu năm'],
    answer: 'Các lễ hội chính trên đảo, tính theo âm lịch:\n\n'
        '• Mùng 4 đến mùng 7 Tết: đua thuyền tứ linh ở hai làng An Hải và An Vĩnh. Mùng 8 hai làng đua chung\n'
        '• Chiều mùng 7 Tết: hội dồi bòng ở An Hải\n'
        '• 19 và 20 tháng 2: lễ khao lề thế lính Hoàng Sa ở đình An Hải\n'
        '• 15 và 16 tháng 3: lễ khao lề thế lính Hoàng Sa ở đình An Vĩnh\n\n'
        'Có năm ngày lễ thay đổi, nên hỏi trước khi đặt vé.',
    route: '/handbook',
    followUps: ['Hải đội Hoàng Sa', 'Lịch tàu hôm nay'],
    english: (
      keywords: ['festival', 'festivals', 'boat race', 'pomelo game', 'events'],
      answer: 'The main festivals, by the lunar calendar:\n\n'
          '• Days 4 to 7 of Tết: the boat race in An Hải and An Vĩnh. On day 8 the two villages race together\n'
          '• Afternoon of day 7 of Tết: the pomelo game in An Hải\n'
          '• 19th and 20th of month 2: the Khao lề thế lính ceremony in An Hải\n'
          '• 15th and 16th of month 3: the Khao lề thế lính ceremony in An Vĩnh\n\n'
          'Some years the dates change, so ask before you buy tickets.',
      followUps: ['Hoàng Sa fleet', 'Ferry times today'],
    ),
  ),
  KnowledgeEntry(
    keywords: ['câu chuyện', 'câu chuyện của đảo', 'kể chuyện', 'lịch sử đảo'],
    answer: 'App có ba câu chuyện để nghe hoặc đọc: núi lửa Lý Sơn, nghề trồng hành tỏi và những người lính Hoàng Sa.',
    route: '/listen',
    followUps: ['Hải đội Hoàng Sa', 'Đỉnh Thới Lới'],
    english: (
      keywords: ['story', 'stories', 'island stories', 'history', 'history of the island'],
      answer: 'The app has three stories to hear or read: the volcanoes of Lý Sơn, growing shallots and garlic, and the sailors of Hoàng Sa.',
      followUps: ['Hoàng Sa fleet', 'Thới Lới Peak'],
    ),
  ),
  KnowledgeEntry(
    keywords: ['Tò Vò', 'cổng Tò Vò', 'hoàng hôn'],
    live: LiveTopic.sight,
    sightId: 'sight_tovo',
    route: '/sight/sight_tovo',
    followUps: ['Đi đâu trên đảo?'],
    english: (
      keywords: ['to vo', 'to vo gate', 'rock arch', 'sunset'],
      answer: '',
      followUps: ['What should I see on the island?'],
    ),
  ),
  KnowledgeEntry(
    keywords: ['Hang Câu'],
    live: LiveTopic.sight,
    sightId: 'sight_hangcau',
    route: '/sight/sight_hangcau',
    followUps: ['Chùa Hang'],
    english: (
      keywords: ['hang cau', 'hang cau cave'],
      answer: '',
      followUps: ['Chùa Hang'],
    ),
  ),
  KnowledgeEntry(
    keywords: ['Đảo Bé', 'An Bình'],
    live: LiveTopic.sight,
    sightId: 'sight_daobe',
    route: '/sight/sight_daobe',
    followUps: ['Tour Đảo Bé', 'Lịch tàu hôm nay'],
    english: (
      keywords: ['dao be', 'small island', 'an binh'],
      answer: '',
      followUps: ['Đảo Bé tour', 'Ferry times today'],
    ),
  ),

  // --- CƠ SỞ (lấy từ danh sách trong app) ---
  KnowledgeEntry(
    keywords: ['tour', 'tour Đảo Bé', 'đặt tour', 'lặn', 'san hô', 'cano', 'ca nô', 'thuyền thúng', 'câu cá'],
    live: LiveTopic.tour,
    route: '/booking?seg=tour',
    followUps: ['Đảo Bé', 'Mùa nào đẹp nhất?'],
    english: (
      keywords: ['tour', 'tours', 'dao be tour', 'book a tour', 'snorkel', 'snorkeling', 'snorkelling', 'diving', 'dive', 'scuba', 'coral', 'basket boat', 'fishing'],
      answer: '',
      followUps: ['Đảo Bé', 'When is the best season?'],
    ),
  ),
  KnowledgeEntry(
    keywords: ['ăn', 'ăn gì', 'ăn uống', 'quán', 'quán ăn', 'quán nào', 'hải sản', 'nhà hàng', 'gỏi tỏi', 'món ngon'],
    live: LiveTopic.eat,
    route: '/booking?seg=eat',
    followUps: ['Đặc sản nào nên mua?', 'Thuê xe máy ở đâu?'],
    english: (
      keywords: ['eat', 'food', 'eating', 'restaurant', 'restaurants', 'places to eat', 'seafood', 'garlic salad', 'lunch', 'dinner', 'breakfast', 'hungry', 'cafe', 'coffee'],
      answer: '',
      followUps: ['What should I buy to take home?', 'Where can I rent a motorbike?'],
    ),
  ),
  KnowledgeEntry(
    keywords: ['homestay', 'phòng', 'đặt phòng', 'giá phòng', 'nghỉ', 'khách sạn', 'lưu trú', 'chỗ ở', 'ngủ', 'ở lại'],
    live: LiveTopic.stay,
    route: '/booking?seg=stay',
    followUps: ['Thuê xe máy ở đâu?', 'Lần đầu đến Lý Sơn'],
    english: (
      keywords: ['homestay', 'homestays', 'hotel', 'hotels', 'room', 'rooms', 'place to stay', 'places to stay', 'where to stay', 'accommodation', 'sleep', 'book a room', 'stay overnight'],
      answer: '',
      followUps: ['Where can I rent a motorbike?', 'First time on Lý Sơn'],
    ),
  ),
  KnowledgeEntry(
    keywords: ['xe máy', 'thuê xe', 'thuê xe máy', 'xe điện', 'di chuyển', 'đi lại'],
    live: LiveTopic.bike,
    route: '/booking?seg=bike',
    followUps: ['Đỉnh Thới Lới', 'Đổ xăng ở đâu?'],
    english: (
      keywords: ['motorbike', 'motorbikes', 'scooter', 'scooters', 'bike', 'bikes', 'rent a motorbike', 'rent a bike', 'rental', 'electric cart', 'electric carts', 'electric car', 'getting around', 'get around', 'transport'],
      answer: '',
      followUps: ['Thới Lới Peak', 'Where can I get gas?'],
    ),
  ),
  KnowledgeEntry(
    keywords: ['tỏi', 'đặc sản', 'quà', 'mua quà', 'hành tím', 'mang về'],
    answer: 'Tỏi là đặc sản nổi tiếng nhất của đảo. Tỏi cô đơn là loại củ chỉ có một tép.\n\n'
        'Ngoài ra có hành tím, bánh ít lá gai, rong biển, hải sản khô và nước mắm.\n\n'
        'Khi mua:\n'
        '• Hỏi rõ giá theo kg trước\n'
        '• Hỏi nguồn gốc, vì tỏi Lý Sơn đã được bảo hộ chỉ dẫn địa lý',
    route: '/specialties',
    followUps: ['Quán ăn trên đảo', 'Đi đâu trên đảo?'],
    english: (
      keywords: ['garlic', 'specialty', 'specialties', 'souvenir', 'souvenirs', 'gift', 'gifts', 'what to buy', 'should i buy', 'shallot', 'shallots', 'take home', 'seaweed'],
      answer: 'Garlic is the best-known product of the island. Lonely garlic is a bulb with only one clove.\n'
          '\n'
          'There are also shallots, ramie leaf cakes, seaweed, dried seafood and fish sauce.\n'
          '\n'
          'When you buy:\n'
          '• Ask for the price per kilo first\n'
          '• Ask where it was grown, because Lý Sơn garlic has a protected geographical indication',
      followUps: ['Places to eat', 'What should I see on the island?'],
    ),
  ),

  KnowledgeEntry(
    keywords: ['chia tiền', 'tính tiền nhóm', 'chi tiêu nhóm', 'ai trả tiền'],
    answer: 'App có sổ chia tiền. Bạn ghi ai trả khoản nào, app tính ai chuyển cho ai.',
    route: '/trip/money',
    followUps: ['Lập lịch trình 2 ngày', 'Mua đặc sản gì?'],
    english: (
      keywords: ['split', 'split the bill', 'split money', 'split costs', 'shared expenses', 'group expenses', 'who pays'],
      answer: 'The app has a page for shared expenses. Write down who paid for what, and the app works out who pays whom.',
      followUps: ['Plan 2 days', 'What should I buy to take home?'],
    ),
  ),

  // --- THỜI TIẾT ---
  KnowledgeEntry(
    keywords: ['mưa', 'thời tiết', 'nắng', 'gió', 'mùa nào', 'mùa đẹp', 'tháng mấy', 'khi nào đi'],
    answer: 'Mùa khô từ tháng 3 đến tháng 8, biển thường êm hơn. '
        'Cuối năm và đầu năm hay có biển động, tàu có thể dừng nhiều ngày.\n\n'
        'Thời tiết hiện tại (nhiệt độ, gió, sóng) có ở đầu Trang chủ.',
    route: '/home',
    followUps: ['Lịch tàu hôm nay', 'Trời mưa đi đâu?'],
    english: (
      keywords: ['weather', 'rain', 'raining', 'sunny', 'wind', 'windy', 'season', 'best season', 'best time', 'best month', 'which month', 'when to go'],
      answer: 'The dry season is from March to August, and the sea is usually calmer then. At the end and the start of the year it is often rough, and ferries may stop for many days.\n'
          '\n'
          'The current weather (temperature, wind, waves) is at the top of Home.',
      followUps: ['Ferry times today', 'What to do when it rains?'],
    ),
  ),
  KnowledgeEntry(
    keywords: ['trời mưa', 'chiều mưa', 'mưa đi đâu', 'trời mưa đi đâu', 'chiều mưa đi đâu'],
    answer: 'Khi trời mưa, bạn có thể:\n\n'
        '• Ghé Chùa Hang, phần thờ nằm trong hang đá\n'
        '• Ngồi quán ăn hoặc quán nước\n\n'
        'Đường và đá ướt rất trơn: đi xe chậm, tránh ghềnh đá sát biển.',
    followUps: ['Chùa Hang', 'Quán ăn trên đảo'],
    english: (
      keywords: ['when it rains', 'rainy day', 'rainy', 'if it rains', 'in the rain'],
      answer: 'When it rains, you can:\n'
          '\n'
          '• Visit Chùa Hang, where the shrine is inside a cave\n'
          '• Sit in a restaurant or a drinks shop\n'
          '\n'
          'Wet roads and rocks are very slippery: ride slowly and keep away from the rocks by the sea.',
      followUps: ['Chùa Hang', 'Places to eat'],
    ),
  ),

  // --- MẸO DU LỊCH ---
  KnowledgeEntry(
    keywords: ['mẹo', 'lần đầu', 'lần đầu đến Lý Sơn', 'chuẩn bị', 'mang gì', 'lưu ý', 'kinh nghiệm', 'cẩm nang'],
    answer: 'Cho người lần đầu đến Lý Sơn:\n\n'
        '• Kiểm tra lịch tàu ngay trước ngày đi, biển động là tàu dừng\n'
        '• Mang giấy tờ tùy thân để mua vé tàu\n'
        '• Mang đủ tiền mặt\n'
        '• Mang kem chống nắng, mũ, giày bám tốt\n'
        '• Người dễ say sóng nên chuẩn bị thuốc\n\n'
        'Cẩm nang trong app có hướng dẫn chi tiết hơn.',
    route: '/handbook',
    followUps: ['Lịch tàu hôm nay', 'Đi mấy ngày là đủ?'],
    english: (
      keywords: ['tips', 'tip', 'first time', 'first time on ly son', 'prepare', 'pack', 'packing', 'what to bring', 'bring', 'advice', 'handbook', 'id card'],
      answer: 'For your first time on Lý Sơn:\n'
          '\n'
          '• Check the ferry times right before you go, ferries stop in rough sea\n'
          '• Bring your passport or ID card to buy ferry tickets\n'
          '• Bring enough cash\n'
          '• Bring sunscreen, a hat and shoes with a good grip\n'
          '• If you get seasick, bring medicine\n'
          '\n'
          'The handbook in the app has more details.',
      followUps: ['Ferry times today', 'How many days do I need?'],
    ),
  ),
  KnowledgeEntry(
    keywords: ['bao lâu', 'mấy ngày', 'đi mấy ngày', 'lịch trình', 'kế hoạch', '2 ngày 1 đêm', '3 ngày'],
    answer: 'App có lịch trình mẫu 1 ngày, 2 ngày 1 đêm và 3 ngày 2 đêm. '
        'Bạn cũng có thể lập chuyến đi riêng theo ngày đi, số người và sở thích.\n\n'
        'Giờ trong lịch trình chỉ để tham khảo. Giờ tàu thật xem ở mục Lịch tàu.',
    route: '/itinerary',
    followUps: ['Lịch tàu hôm nay', 'Đi đâu trên đảo?'],
    english: (
      keywords: ['how long', 'how many days', 'itinerary', 'itineraries', '2 days 1 night', '1 day', '2 days', 'plan', '3 days', 'sample plan'],
      answer: 'The app has sample itineraries for 1 day, 2 days and 3 days. You can also plan your own trip by date, number of people and interests.\n'
          '\n'
          'Times in the itineraries are only a guide. For the real ferry times, see Ferries.',
      followUps: ['Ferry times today', 'What should I see on the island?'],
    ),
  ),
  KnowledgeEntry(
    keywords: ['giá', 'bao nhiêu tiền', 'chi phí', 'ngân sách', 'tốn bao nhiêu'],
    answer: 'Bạn muốn hỏi giá mục nào? Mình có giá tham khảo của một số nơi ở, quán ăn, tour và xe. '
        'Giá có thể thay đổi, nên hỏi lại trước khi đặt.',
    followUps: ['Giá phòng', 'Thuê xe máy', 'Tour Đảo Bé', 'Giá vé tàu'],
    english: (
      keywords: ['price', 'prices', 'how much', 'cost', 'costs', 'budget', 'expensive', 'cheap'],
      answer: 'Which prices would you like to know? I have guide prices for some stays, places to eat, tours and rentals. Prices can change, so please ask again before you book.',
      followUps: ['Room prices', 'Motorbike rental', 'Đảo Bé tour', 'Ferry price'],
    ),
  ),
  KnowledgeEntry(
    keywords: ['Lý Sơn ở đâu', 'giới thiệu', 'bao xa', 'dân số', 'thuộc tỉnh nào'],
    answer: 'Lý Sơn là đặc khu thuộc tỉnh Quảng Ngãi, gồm Đảo Lớn và Đảo Bé, rộng khoảng 10,4 km². '
        'Đảo do núi lửa tạo nên khoảng 1 triệu năm trước, nổi tiếng với cây hành, cây tỏi. '
        'Tên cũ của đảo là Cù Lao Ré.\n\n'
        'Đảo cách cảng Sa Kỳ khoảng 15 hải lý, gần 28 km. Từ đất liền, khách đi tàu cao tốc tại cảng này.',
    route: '/home',
    followUps: ['Lịch tàu hôm nay', 'Lần đầu đến Lý Sơn'],
    english: (
      keywords: ['where is ly son', 'about ly son', 'how far', 'population', 'which province', 'quang ngai'],
      answer: 'Lý Sơn is a special zone of Quảng Ngãi province, made up of the main island and Đảo Bé, about 10.4 km² in all. Volcanoes built it about 1 million years ago, and it is known for its shallots and garlic. Its old name is Cù Lao Ré.\n'
          '\n'
          'It is about 15 nautical miles, almost 28 km, from Sa Kỳ port, where the speedboats leave.',
      followUps: ['Ferry times today', 'First time on Lý Sơn'],
    ),
  ),

  // --- KHẨN CẤP ---
  KnowledgeEntry(
    keywords: [
      'SOS', 'cấp cứu', 'bệnh viện', 'trạm y tế', 'công an', 'khẩn cấp', 'số khẩn cấp', 'cứu',
      'tai nạn', 'đuối nước', 'hỏa hoạn', 'bị cháy', 'cháy nhà', 'mất tích',
    ],
    live: LiveTopic.emergency,
    route: '/account',
    english: (
      keywords: ['sos', 'emergency', 'emergencies', 'emergency numbers', 'ambulance', 'hospital', 'doctor', 'police', 'accident', 'drowning', 'fire', 'missing person', 'rescue'],
      answer: '',
      followUps: [],
    ),
  ),

  KnowledgeEntry(
    keywords: ['quyền riêng tư', 'riêng tư', 'dữ liệu cá nhân', 'dữ liệu của tôi', 'điều khoản', 'bảo mật', 'xoá dữ liệu', 'xóa dữ liệu'],
    answer: 'Dùng app không cần tài khoản. Vị trí chỉ dùng trên máy bạn, không lưu và không gửi đi. '
        'App không quảng cáo và không bán dữ liệu.\n\n'
        'Trang Quyền riêng tư và điều khoản ghi rõ app giữ gì, ở đâu, và có nút để bạn xoá dữ liệu trên máy này.',
    route: '/privacy',
    followUps: ['Cách dùng app'],
    english: (
      keywords: ['privacy', 'personal data', 'my data', 'terms', 'delete my data', 'delete data'],
      answer: 'You can use the app without an account. Your location is only used on your phone. It is not saved or sent. '
          'The app has no ads and does not sell data.\n'
          '\n'
          'The Privacy and terms page shows what the app keeps and where, and has a button to delete the data on this phone.',
      followUps: ['How to use the app'],
    ),
  ),

  KnowledgeEntry(
    keywords: ['cách dùng', 'cách dùng app', 'hướng dẫn', 'trợ giúp', 'sử dụng app', 'dùng app'],
    answer: 'Trang Trợ giúp chỉ cách dùng từng chức năng, kèm nút mở thẳng: đặt chuông nhắc giờ ra cảng, '
        'dùng khi mất mạng, chỉ đường, chia tiền, nghe thuyết minh.\n\n'
        'Ở đó cũng có cách xử lý khi mất đồ, hỏng xe hoặc tàu ngừng.',
    route: '/help',
    followUps: ['Đặt chuông nhắc', 'Dùng app khi mất mạng', 'Mất đồ thì sao?'],
    english: (
      keywords: ['how to use', 'how to use the app', 'use the app', 'using the app', 'help', 'guide to the app'],
      answer: 'The Help page shows how to use each feature, with a button that opens it: setting a reminder for the port, using the app offline, directions, splitting costs and the audio guides.\n'
          '\n'
          'It also explains what to do if you lose something, your rental breaks down or the ferries stop.',
      followUps: ['Set a reminder', 'Use the app offline', 'I lost something'],
    ),
  ),

  // --- XĂNG, ATM ---
  KnowledgeEntry(
    keywords: ['xăng', 'đổ xăng', 'cây xăng'],
    answer: 'Có cây xăng trên Đảo Lớn, cạnh ngã ba phía đông bắc núi Hòn Vung. '
        'Mở Bản đồ, chọn nhóm Tiện ích để xem đường đi. Nên đổ đủ xăng trước khi đi vòng đảo.',
    route: '/map?layer=util',
    followUps: ['Thuê xe máy ở đâu?'],
    english: (
      keywords: ['gas', 'petrol', 'fuel', 'gas station', 'petrol station'],
      answer: 'There is a gas station on the main island, by the junction northeast of Hòn Vung mountain. Open the Map and choose Useful places to see the way. Fill up before you ride around the island.',
      followUps: ['Where can I rent a motorbike?'],
    ),
  ),
  KnowledgeEntry(
    keywords: ['ATM', 'rút tiền', 'ngân hàng', 'tiền mặt'],
    answer: 'Trên đảo ít cây ATM và có lúc hết tiền. Nên mang đủ tiền mặt cho cả chuyến, '
        'nhất là khi sang Đảo Bé.',
    route: '/handbook',
    followUps: ['Lần đầu đến Lý Sơn'],
    english: (
      keywords: ['atm', 'atms', 'withdraw', 'bank', 'banks', 'cash', 'money exchange', 'exchange money', 'credit card', 'cards'],
      answer: 'There are few ATMs on the island, and they sometimes run out of money. Bring enough cash for the whole trip, especially if you go to Đảo Bé.',
      followUps: ['First time on Lý Sơn'],
    ),
  ),
];

/// Các mục của trang Trợ giúp, để trợ lý chỉ được cách dùng app và cách xử lý sự cố.
final helpEntries = [
  for (final t in [...troubleTopics, ...howToTopics])
    KnowledgeEntry(
      keywords: t.keywords,
      answer: '${t.title}:\n\n${t.steps.map((s) => '• $s').join('\n')}',
      route: t.route ?? '/help',
      followUps: const ['Cách dùng app', 'Số khẩn cấp'],
      english: (
        keywords: t.englishKeywords,
        answer: '${englishTexts[t.title]}:\n\n${t.steps.map((s) => '• ${englishTexts[s]}').join('\n')}',
        followUps: const ['How to use the app', 'Emergency numbers'],
      ),
    ),
];

List<String> get defaultSuggestions => AppLanguage.english ? englishSuggestions : vietnameseSuggestions;

const englishSuggestions = [
  'Ferry times today',
  'First time on Lý Sơn',
  'Places to eat',
  'Đảo Bé tour',
  'Where can I rent a motorbike?',
  'What should I see on the island?',
  'How to use the app',
];

const vietnameseSuggestions = [
  'Lịch tàu hôm nay',
  'Lần đầu đến Lý Sơn',
  'Quán ăn trên đảo',
  'Tour Đảo Bé',
  'Thuê xe máy ở đâu?',
  'Đi đâu trên đảo?',
  'Cách dùng app',
];
