import '../../help/data/help_topics.dart';

/// Nội dung cho trợ lý chat.
///
/// Chỉ ghi điều có nguồn trong app (điểm đến, danh sách cơ sở, lịch cảng) hoặc
/// lời khuyên chung. Lịch tàu, cơ sở và số khẩn cấp KHÔNG viết cứng ở đây mà
/// lấy từ dữ liệu thật, xem [LiveTopic].
enum LiveTopic { ferry, stay, eat, tour, bike, emergency, sight }

class KnowledgeEntry {
  final List<String> keywords;
  final String answer;

  /// Nếu có, câu trả lời được tạo từ dữ liệu trong app thay cho [answer].
  final LiveTopic? live;

  /// Id điểm đến khi [live] là [LiveTopic.sight].
  final String? sightId;
  final String? route;
  final List<String> followUps;

  const KnowledgeEntry({
    required this.keywords,
    this.answer = '',
    this.live,
    this.sightId,
    this.route,
    this.followUps = const [],
  });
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
        '• Ruộng tỏi: hình ảnh quen thuộc của đảo\n\n'
        'Xem ảnh và mô tả từng điểm ở Trang chủ.',
    route: '/home',
    followUps: ['Chùa Hang', 'Đỉnh Thới Lới', 'Tour Đảo Bé'],
  ),
  KnowledgeEntry(
    keywords: ['Chùa Hang'],
    live: LiveTopic.sight,
    sightId: 'sight_chuahang',
    route: '/sight/sight_chuahang',
    followUps: ['Hang Câu', 'Thuê xe máy ở đâu?'],
  ),
  KnowledgeEntry(
    keywords: ['Thới Lới', 'đỉnh Thới Lới', 'núi lửa'],
    live: LiveTopic.sight,
    sightId: 'sight_thoiloi',
    route: '/sight/sight_thoiloi',
    followUps: ['Cổng Tò Vò', 'Thuê xe máy ở đâu?'],
  ),
  KnowledgeEntry(
    keywords: ['Hoàng Sa', 'hải đội Hoàng Sa', 'đội Hoàng Sa', 'lính Hoàng Sa', 'khao lề', 'khao lề thế lính', 'mộ gió'],
    answer: 'Từ thế kỷ 17, chúa Nguyễn lập đội Hoàng Sa, trong đó có nhiều người dân Lý Sơn. '
        'Hằng năm vào tháng 2, tháng 3 âm lịch, người dân làm lễ khao lề thế lính để tưởng nhớ họ.\n\n'
        'Bạn nghe trọn câu chuyện trong app.',
    route: '/listen/story_hoangsa',
    followUps: ['Câu chuyện của đảo', 'Đi đâu trên đảo?'],
  ),
  KnowledgeEntry(
    keywords: ['câu chuyện', 'câu chuyện của đảo', 'kể chuyện', 'lịch sử đảo'],
    answer: 'App có ba câu chuyện để nghe hoặc đọc: núi lửa Lý Sơn, nghề trồng hành tỏi và những người lính Hoàng Sa.',
    route: '/listen',
    followUps: ['Hải đội Hoàng Sa', 'Đỉnh Thới Lới'],
  ),
  KnowledgeEntry(
    keywords: ['Tò Vò', 'cổng Tò Vò', 'hoàng hôn'],
    live: LiveTopic.sight,
    sightId: 'sight_tovo',
    route: '/sight/sight_tovo',
    followUps: ['Đi đâu trên đảo?'],
  ),
  KnowledgeEntry(
    keywords: ['Hang Câu'],
    live: LiveTopic.sight,
    sightId: 'sight_hangcau',
    route: '/sight/sight_hangcau',
    followUps: ['Chùa Hang'],
  ),
  KnowledgeEntry(
    keywords: ['Đảo Bé', 'An Bình'],
    live: LiveTopic.sight,
    sightId: 'sight_daobe',
    route: '/sight/sight_daobe',
    followUps: ['Tour Đảo Bé', 'Lịch tàu hôm nay'],
  ),

  // --- CƠ SỞ (lấy từ danh sách trong app) ---
  KnowledgeEntry(
    keywords: ['tour', 'tour Đảo Bé', 'đặt tour', 'lặn', 'san hô', 'cano', 'ca nô', 'thuyền thúng', 'câu cá'],
    live: LiveTopic.tour,
    route: '/booking?seg=tour',
    followUps: ['Đảo Bé', 'Mùa nào đẹp nhất?'],
  ),
  KnowledgeEntry(
    keywords: ['ăn', 'ăn gì', 'ăn uống', 'quán', 'quán ăn', 'quán nào', 'hải sản', 'nhà hàng', 'gỏi tỏi', 'món ngon'],
    live: LiveTopic.eat,
    route: '/booking?seg=eat',
    followUps: ['Đặc sản nào nên mua?', 'Thuê xe máy ở đâu?'],
  ),
  KnowledgeEntry(
    keywords: ['homestay', 'phòng', 'đặt phòng', 'giá phòng', 'nghỉ', 'khách sạn', 'lưu trú', 'chỗ ở', 'ngủ', 'ở lại'],
    live: LiveTopic.stay,
    route: '/booking?seg=stay',
    followUps: ['Thuê xe máy ở đâu?', 'Lần đầu đến Lý Sơn'],
  ),
  KnowledgeEntry(
    keywords: ['xe máy', 'thuê xe', 'thuê xe máy', 'xe điện', 'di chuyển', 'đi lại'],
    live: LiveTopic.bike,
    route: '/booking?seg=bike',
    followUps: ['Đỉnh Thới Lới', 'Đổ xăng ở đâu?'],
  ),
  KnowledgeEntry(
    keywords: ['tỏi', 'đặc sản', 'quà', 'mua quà', 'hành tím', 'mang về'],
    answer: 'Tỏi là đặc sản nổi tiếng nhất của đảo. Tỏi cô đơn là loại củ chỉ có một tép.\n\n'
        'Ngoài ra có tỏi đen, hành tím, rong biển, hải sản khô và nước mắm.\n\n'
        'Khi mua:\n'
        '• Hỏi rõ giá theo kg trước\n'
        '• Hỏi nguồn gốc, vì tỏi Lý Sơn đã được bảo hộ chỉ dẫn địa lý',
    route: '/specialties',
    followUps: ['Quán ăn trên đảo', 'Đi đâu trên đảo?'],
  ),

  KnowledgeEntry(
    keywords: ['chia tiền', 'tính tiền nhóm', 'chi tiêu nhóm', 'ai trả tiền'],
    answer: 'App có sổ chia tiền. Bạn ghi ai trả khoản nào, app tính ai chuyển cho ai.',
    route: '/trip/money',
    followUps: ['Lập lịch trình 2 ngày', 'Mua đặc sản gì?'],
  ),

  // --- THỜI TIẾT ---
  KnowledgeEntry(
    keywords: ['mưa', 'thời tiết', 'nắng', 'gió', 'mùa nào', 'mùa đẹp', 'tháng mấy', 'khi nào đi'],
    answer: 'Biển thường êm hơn vào khoảng tháng 4 đến tháng 8. '
        'Cuối năm và đầu năm hay có biển động, tàu có thể dừng nhiều ngày.\n\n'
        'Thời tiết hiện tại (nhiệt độ, gió, sóng) có ở đầu Trang chủ.',
    route: '/home',
    followUps: ['Lịch tàu hôm nay', 'Trời mưa đi đâu?'],
  ),
  KnowledgeEntry(
    keywords: ['trời mưa', 'chiều mưa', 'mưa đi đâu', 'trời mưa đi đâu', 'chiều mưa đi đâu'],
    answer: 'Khi trời mưa, bạn có thể:\n\n'
        '• Ghé Chùa Hang, phần thờ nằm trong hang đá\n'
        '• Ngồi quán ăn hoặc quán nước\n\n'
        'Đường và đá ướt rất trơn: đi xe chậm, tránh ghềnh đá sát biển.',
    followUps: ['Chùa Hang', 'Quán ăn trên đảo'],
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
  ),
  KnowledgeEntry(
    keywords: ['bao lâu', 'mấy ngày', 'đi mấy ngày', 'lịch trình', 'kế hoạch', '2 ngày 1 đêm', '3 ngày'],
    answer: 'App có lịch trình mẫu 1 ngày, 2 ngày 1 đêm và 3 ngày 2 đêm. '
        'Bạn cũng có thể lập chuyến đi riêng theo ngày đi, số người và sở thích.\n\n'
        'Giờ trong lịch trình chỉ để tham khảo. Giờ tàu thật xem ở mục Lịch tàu.',
    route: '/itinerary',
    followUps: ['Lịch tàu hôm nay', 'Đi đâu trên đảo?'],
  ),
  KnowledgeEntry(
    keywords: ['giá', 'bao nhiêu tiền', 'chi phí', 'ngân sách', 'tốn bao nhiêu'],
    answer: 'Bạn muốn hỏi giá mục nào? Mình có giá tham khảo của một số nơi ở, quán ăn, tour và xe. '
        'Giá có thể thay đổi, nên hỏi lại trước khi đặt.',
    followUps: ['Giá phòng', 'Thuê xe máy', 'Tour Đảo Bé', 'Giá vé tàu'],
  ),
  KnowledgeEntry(
    keywords: ['Lý Sơn ở đâu', 'giới thiệu', 'bao xa', 'dân số', 'thuộc tỉnh nào'],
    answer: 'Lý Sơn là đặc khu thuộc tỉnh Quảng Ngãi, gồm Đảo Lớn và Đảo Bé. '
        'Đảo hình thành từ núi lửa, nổi tiếng với cây tỏi.\n\n'
        'Từ đất liền, khách đi tàu cao tốc tại cảng Sa Kỳ.',
    route: '/home',
    followUps: ['Lịch tàu hôm nay', 'Lần đầu đến Lý Sơn'],
  ),

  // --- KHẨN CẤP ---
  KnowledgeEntry(
    keywords: [
      'SOS', 'cấp cứu', 'bệnh viện', 'trạm y tế', 'công an', 'khẩn cấp', 'số khẩn cấp', 'cứu',
      'tai nạn', 'đuối nước', 'hỏa hoạn', 'bị cháy', 'cháy nhà', 'mất tích',
    ],
    live: LiveTopic.emergency,
    route: '/account',
  ),

  KnowledgeEntry(
    keywords: ['cách dùng', 'cách dùng app', 'hướng dẫn', 'trợ giúp', 'sử dụng app', 'dùng app'],
    answer: 'Trang Trợ giúp chỉ cách dùng từng chức năng, kèm nút mở thẳng: đặt chuông nhắc giờ ra cảng, '
        'dùng khi mất mạng, chỉ đường, chia tiền, nghe thuyết minh.\n\n'
        'Ở đó cũng có cách xử lý khi mất đồ, hỏng xe hoặc tàu ngừng.',
    route: '/help',
    followUps: ['Đặt chuông nhắc', 'Dùng app khi mất mạng', 'Mất đồ thì sao?'],
  ),

  // --- XĂNG, ATM ---
  KnowledgeEntry(
    keywords: ['xăng', 'đổ xăng', 'cây xăng'],
    answer: 'Có cây xăng trên Đảo Lớn, cạnh ngã ba phía đông bắc núi Hòn Vung. '
        'Mở Bản đồ, chọn nhóm Tiện ích để xem đường đi. Nên đổ đủ xăng trước khi đi vòng đảo.',
    route: '/map?layer=util',
    followUps: ['Thuê xe máy ở đâu?'],
  ),
  KnowledgeEntry(
    keywords: ['ATM', 'rút tiền', 'ngân hàng', 'tiền mặt'],
    answer: 'Trên đảo ít cây ATM và có lúc hết tiền. Nên mang đủ tiền mặt cho cả chuyến, '
        'nhất là khi sang Đảo Bé.',
    route: '/handbook',
    followUps: ['Lần đầu đến Lý Sơn'],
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
    ),
];

const defaultSuggestions = [
  'Lịch tàu hôm nay',
  'Lần đầu đến Lý Sơn',
  'Quán ăn trên đảo',
  'Tour Đảo Bé',
  'Thuê xe máy ở đâu?',
  'Đi đâu trên đảo?',
  'Cách dùng app',
];
