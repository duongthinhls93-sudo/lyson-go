class KnowledgeEntry {
  final List<String> keywords;
  final String answer;
  final String? route;
  final List<String> followUps;

  const KnowledgeEntry({
    required this.keywords,
    required this.answer,
    this.route,
    this.followUps = const [],
  });
}

const knowledgeBase = [
  // --- LỊCH TÀU ---
  KnowledgeEntry(
    keywords: ['tàu', 'lịch tàu', 'giờ tàu', 'vé tàu', 'Sa Kỳ', 'cảng', 'cao tốc', 'khởi hành', 'tau', 'lich tau', 've tau', 'sa ky'],
    answer: 'Tàu cao tốc Sa Kỳ – Lý Sơn chạy mỗi ngày, thường 2 chuyến:\n\n'
        '• Sáng: 08:00 (45 phút)\n'
        '• Chiều: 15:00 (45 phút)\n\n'
        'Giá vé: 180.000đ/lượt. Có mặt tại cảng trước 1 giờ.\n\n'
        'Lịch có thể thay đổi theo thời tiết — kiểm tra lại với cảng Sa Kỳ trước khi đi.',
    route: '/booking?seg=tau',
    followUps: ['Biển động thì sao?', 'Mua vé ở đâu?'],
  ),
  KnowledgeEntry(
    keywords: ['biển động', 'tạm dừng', 'hoãn', 'hủy chuyến', 'sóng'],
    answer: 'Khi biển động (gió cấp 6+), tàu tạm dừng. App sẽ cảnh báo ngay khi có thông tin.\n\n'
        'Nếu bị kẹt lại đảo:\n'
        '• Gia hạn phòng — hầu hết homestay hỗ trợ giá tốt\n'
        '• Liên hệ homestay hoặc dùng nút SOS trong app\n'
        '• Thường biển lặng lại trong 1–2 ngày',
    followUps: ['Lịch tàu hôm nay', 'SOS liên hệ ai?'],
  ),

  // --- THAM QUAN ---
  KnowledgeEntry(
    keywords: ['đi đâu', 'tham quan', 'chơi gì', 'nên đi', 'điểm đẹp', 'check-in', 'chụp ảnh', 'di dau', 'tham quan', 'choi gi', 'nen di'],
    answer: 'Top điểm tham quan Lý Sơn:\n\n'
        '1. Đảo Bé — bãi cát trắng, lặn san hô (nửa ngày)\n'
        '2. Chùa Hang — ngôi chùa trong hang đá núi lửa\n'
        '3. Đỉnh Thới Lới — miệng núi lửa, view toàn đảo\n'
        '4. Cổng Tò Vò — vòm đá tự nhiên, ngắm hoàng hôn\n'
        '5. Hang Câu — hang đá ven biển, nước trong\n\n'
        'Nên dành ít nhất 2 ngày 1 đêm để khám phá.',
    route: '/map',
    followUps: ['Tour Đảo Bé bao nhiêu?', 'Chiều mưa đi đâu?'],
  ),
  KnowledgeEntry(
    keywords: ['Chùa Hang', 'chùa'],
    answer: 'Chùa Hang nằm trong hang đá núi lửa sát biển, cách trung tâm khoảng 3 km.\n\n'
        '• Miễn phí tham quan\n'
        '• Có mái che nên đi được cả ngày mưa\n'
        '• Nên đi buổi sáng, kết hợp với Hang Câu gần đó\n'
        '• Đường đi dễ, xe máy tới được',
    route: '/map',
    followUps: ['Hang Câu ở đâu?', 'Thuê xe máy ở đâu?'],
  ),
  KnowledgeEntry(
    keywords: ['Thới Lới', 'đỉnh', 'núi lửa', 'miệng'],
    answer: 'Đỉnh Thới Lới — điểm cao nhất Lý Sơn (169m), là miệng núi lửa đã tắt.\n\n'
        '• View toàn cảnh đảo, rất đẹp\n'
        '• Có cột cờ Tổ quốc\n'
        '• Nên đi lúc 15:00–16:30 để tránh nắng và ngắm hoàng hôn\n'
        '• Đường lên dốc, nên đi xe máy',
    route: '/map',
    followUps: ['Cổng Tò Vò ở đâu?', 'Thuê xe máy ở đâu?'],
  ),
  KnowledgeEntry(
    keywords: ['Tò Vò', 'cổng', 'hoàng hôn'],
    answer: 'Cổng Tò Vò — vòm đá tự nhiên hình thành từ dung nham núi lửa.\n\n'
        '• Điểm ngắm hoàng hôn đẹp nhất Lý Sơn\n'
        '• Nên đến trước 17:00 để chọn góc chụp\n'
        '• Miễn phí, có bãi đỗ xe\n'
        '• Kết hợp Đỉnh Thới Lới gần đó',
    route: '/map',
  ),
  KnowledgeEntry(
    keywords: ['Hang Câu'],
    answer: 'Hang Câu — hang đá lớn ven biển dưới chân núi Thới Lới.\n\n'
        '• Nước trong xanh, phong cảnh hoang sơ\n'
        '• Nên đi buổi sáng khi thủy triều rút\n'
        '• Gần Chùa Hang, đi chung một lộ trình\n'
        '• Cẩn thận đá trơn khi xuống sát biển',
    route: '/map',
  ),

  // --- ĐẢO BÉ / TOUR ---
  KnowledgeEntry(
    keywords: ['Đảo Bé', 'tour', 'lặn', 'san hô', 'cano', 'thuyền thúng'],
    answer: 'Tour Đảo Bé nửa ngày — trải nghiệm không thể bỏ lỡ!\n\n'
        '• Giá: 60.000 – 300.000đ/người\n'
        '• Khởi hành: 06:30 hoặc 07:00\n'
        '• Gồm: cano khứ hồi + thuyền thúng + lặn san hô\n'
        '• Thời gian: 4–5 giờ\n'
        '• Mùa đẹp nhất: tháng 4 – 8\n\n'
        'Mang kem chống nắng, kính bơi. Không chạm vào san hô.',
    route: '/place/t1',
    followUps: ['Đặt tour ở đâu?', 'Mùa nào đẹp nhất?'],
  ),

  // --- ĂN UỐNG ---
  KnowledgeEntry(
    keywords: ['ăn', 'quán', 'hải sản', 'nhà hàng', 'ăn gì', 'quán nào', 'ngon', 'an gi', 'hai san', 'nha hang', 'quan an'],
    answer: 'Gợi ý quán ăn trên đảo:\n\n'
        '1. Nhà hàng Long Hiền — hải sản tươi, gỏi tỏi non (★4.3, 55–120k/món)\n'
        '2. Quán Xuân Truyền — gỏi tỏi Lý Sơn, view biển (★4.4, 30–150k/món)\n\n'
        'Món nên thử: gỏi tỏi non, cháo nhum, tôm sú biển, sò điệp nướng.\n'
        'Giá hải sản niêm yết trong app — kiểm tra trước khi gọi.',
    route: '/booking?seg=eat',
    followUps: ['Đặc sản gì phải thử?', 'Giá hải sản bao nhiêu?'],
  ),
  KnowledgeEntry(
    keywords: ['tỏi', 'đặc sản', 'mua', 'quà', 'hành', 'mang về'],
    answer: 'Đặc sản Lý Sơn nên mua:\n\n'
        '• Tỏi một nhánh — đặc biệt chỉ Lý Sơn có, 150–300k/kg\n'
        '• Hành tím Lý Sơn — ngọt, thơm hơn hành thường\n'
        '• Rong biển khô — nấu canh hoặc gỏi\n'
        '• Nước mắm nhĩ — đặc sản địa phương\n\n'
        'Mua tại chợ An Vĩnh hoặc đặt giao về nhà qua app.',
    followUps: ['Chợ ở đâu?', 'Có giao hàng không?'],
  ),

  // --- LƯU TRÚ ---
  KnowledgeEntry(
    keywords: ['homestay', 'phòng', 'nghỉ', 'khách sạn', 'lưu trú', 'ở đâu', 'ngủ', 'book phòng', 'phong', 'khach san', 'luu tru', 'o dau'],
    answer: 'Chỗ ở gợi ý:\n\n'
        '1. Homestay Cô Thuần — ★4.9, 250k/đêm, Đảo Lớn\n'
        '   Thân thiện, đón cảng, có bữa sáng\n\n'
        '2. BeEcolodge — ★4.5, 400–600k/đêm, Đảo Bé\n'
        '   Bungalow sát biển, lặn san hô trước nhà\n\n'
        'Nên đặt trước, nhất là dịp lễ 30/4 và hè.',
    route: '/booking?seg=stay',
    followUps: ['Đảo Lớn hay Đảo Bé?', 'Giá phòng bao nhiêu?'],
  ),

  // --- THUÊ XE ---
  KnowledgeEntry(
    keywords: ['xe máy', 'thuê xe', 'xe điện', 'di chuyển', 'đi lại', 'xe', 'grab', 'xe may', 'thue xe', 'di chuyen'],
    answer: 'Thuê xe trên đảo:\n\n'
        '1. Xe Võ Gia — ★4.8, 100–150k/ngày, giao tận cảng\n'
        '2. Xe Thanh Châu — ★4.6, 80–150k/ngày, gần cảng\n'
        '3. Xe điện tham quan — 50–80k/người, có tài xế\n\n'
        'Lý Sơn không có Grab. Xe máy là cách đi lại chính.\n'
        'Đảo nhỏ, vòng quanh Đảo Lớn chỉ mất 30–40 phút.',
    route: '/booking?seg=bike',
    followUps: ['Có cần bằng lái không?', 'Đổ xăng ở đâu?'],
  ),

  // --- THỜI TIẾT ---
  KnowledgeEntry(
    keywords: ['mưa', 'thời tiết', 'nắng', 'gió', 'mùa', 'tháng mấy', 'khi nào', 'mua', 'thoi tiet', 'nang', 'gio'],
    answer: 'Thời tiết Lý Sơn:\n\n'
        '• Mùa đẹp: tháng 3 – 8 (biển lặng, nắng đẹp)\n'
        '• Mùa mưa: tháng 9 – 2 (có thể biển động)\n'
        '• Nhiệt độ: 25–32°C quanh năm\n\n'
        'Mưa trên đảo thường tạnh nhanh (1–2 giờ).\n'
        'Mang kem chống nắng SPF50+, mũ rộng vành.',
    followUps: ['Chiều mưa đi đâu?', 'Biển động thì sao?'],
  ),
  KnowledgeEntry(
    keywords: ['chiều mưa', 'mưa đi đâu', 'trời mưa'],
    answer: 'Chiều mưa trên đảo, bạn có thể:\n\n'
        '1. Chùa Hang — hang đá có mái che, cách trung tâm 3 km\n'
        '2. Nhà trưng bày Hải đội Hoàng Sa — trong nhà, miễn phí\n'
        '3. Cà phê view biển — ngắm mưa, thư giãn\n'
        '4. Ăn hải sản — quán có mái che, trải nghiệm ngày mưa\n\n'
        'Mưa thường tạnh sau 1–2 giờ, sau đó có thể ra Cổng Tò Vò ngắm hoàng hôn.',
    followUps: ['Quán cà phê nào đẹp?', 'Lịch tàu có ảnh hưởng?'],
  ),

  // --- MẸO DU LỊCH ---
  KnowledgeEntry(
    keywords: ['mẹo', 'lần đầu', 'chuẩn bị', 'mang gì', 'lưu ý', 'kinh nghiệm', 'tips', 'meo', 'lan dau', 'chuan bi', 'kinh nghiem'],
    answer: 'Mẹo cho người lần đầu đến Lý Sơn:\n\n'
        '1. Mua vé tàu trước 2–3 ngày, nhất là dịp lễ\n'
        '2. Có mặt tại cảng Sa Kỳ trước 1 giờ\n'
        '3. Mang kem chống nắng, kính bơi, dép chống trơn\n'
        '4. Thuê xe máy ngay khi tới — giao tận cảng\n'
        '5. Đổi tiền mặt sẵn — ATM trên đảo ít\n'
        '6. Tải app Lý Sơn Go để xem bản đồ offline\n'
        '7. Dành ít nhất 2 ngày 1 đêm\n'
        '8. Thử gỏi tỏi và hải sản tươi!',
    followUps: ['Thuê xe ở đâu?', 'Nên ở homestay nào?'],
  ),

  // --- LỊCH TRÌNH ---
  KnowledgeEntry(
    keywords: ['bao lâu', 'mấy ngày', 'lịch trình', 'nên ở', 'kế hoạch'],
    answer: 'Lịch trình gợi ý 2 ngày 1 đêm:\n\n'
        'Ngày 1:\n'
        '• 08:00 – Tàu Sa Kỳ → Lý Sơn\n'
        '• 09:00 – Nhận xe, gửi đồ homestay\n'
        '• 10:00 – Chùa Hang + Hang Câu\n'
        '• 12:00 – Ăn trưa hải sản\n'
        '• 15:30 – Đỉnh Thới Lới\n'
        '• 17:30 – Hoàng hôn ở Cổng Tò Vò\n\n'
        'Ngày 2:\n'
        '• 06:30 – Tour Đảo Bé (nửa ngày)\n'
        '• 11:30 – Ăn trưa\n'
        '• 13:00 – Mua tỏi, đặc sản\n'
        '• 15:00 – Tàu về Sa Kỳ',
    route: '/itinerary',
    followUps: ['Nếu có 3 ngày thì sao?', 'Tour Đảo Bé bao nhiêu?'],
  ),

  // --- GIÁ CẢ ---
  KnowledgeEntry(
    keywords: ['giá', 'bao nhiêu', 'tiền', 'chi phí', 'ngân sách', 'budget', 'tốn'],
    answer: 'Chi phí tham khảo cho 2 ngày 1 đêm:\n\n'
        '• Vé tàu: 360.000đ (khứ hồi)\n'
        '• Homestay: 250–600k/đêm\n'
        '• Thuê xe: 100–150k/ngày\n'
        '• Ăn uống: 150–300k/ngày\n'
        '• Tour Đảo Bé: 60–300k\n\n'
        'Tổng: khoảng 1 – 1.5 triệu/người (tiết kiệm)\n'
        'Giá trong app luôn niêm yết minh bạch.',
    followUps: ['Thuê xe ở đâu rẻ?', 'Quán nào giá tốt?'],
  ),

  // --- TỔNG QUAN ---
  KnowledgeEntry(
    keywords: ['Lý Sơn', 'ở đâu', 'thuộc', 'cách', 'bao xa', 'giới thiệu'],
    answer: 'Lý Sơn — huyện đảo thuộc tỉnh Quảng Ngãi, cách đất liền 15 hải lý.\n\n'
        '• Gồm Đảo Lớn và Đảo Bé\n'
        '• Hình thành từ núi lửa, có địa chất độc đáo\n'
        '• Nổi tiếng với tỏi một nhánh và hải sản\n'
        '• Di tích Hải đội Hoàng Sa\n'
        '• Dân số khoảng 22.000 người\n\n'
        'Từ TP.HCM: bay đến Chu Lai (1h15) hoặc Đà Nẵng, rồi xe đến cảng Sa Kỳ.',
    followUps: ['Đi tàu mất bao lâu?', 'Mẹo cho người lần đầu'],
  ),

  // --- SOS ---
  KnowledgeEntry(
    keywords: ['SOS', 'cấp cứu', 'bệnh viện', 'công an', 'khẩn cấp', 'giúp'],
    answer: 'Liên hệ khẩn cấp trên đảo:\n\n'
        '• Trạm y tế Lý Sơn: 0255 3862 115\n'
        '• Công an huyện: 0255 3862 113\n'
        '• Đồn biên phòng: 0255 3862 118\n'
        '• Cảng vụ Sa Kỳ: 0255 3845 999\n\n'
        'Dùng nút SOS trong tab Tài khoản để gọi nhanh.',
    route: '/account',
  ),

  // --- XĂNG ---
  KnowledgeEntry(
    keywords: ['xăng', 'đổ xăng', 'cây xăng'],
    answer: 'Trên Đảo Lớn có vài cây xăng nhỏ, chủ yếu ở khu An Vĩnh gần cảng.\n\n'
        '• Giá xăng trên đảo cao hơn đất liền khoảng 2–3k/lít\n'
        '• Đảo nhỏ, đổ đầy bình đi cả ngày được\n'
        '• Hỏi homestay nếu không tìm thấy cây xăng',
  ),

  // --- ATM ---
  KnowledgeEntry(
    keywords: ['ATM', 'rút tiền', 'ngân hàng', 'tiền mặt'],
    answer: 'ATM trên đảo rất ít và hay hết tiền:\n\n'
        '• Có 1–2 cây ATM Agribank ở An Vĩnh\n'
        '• Nên đổi tiền mặt sẵn trước khi ra đảo\n'
        '• Nhiều chỗ chưa nhận chuyển khoản\n'
        '• Mang đủ tiền mặt cho cả chuyến',
    followUps: ['Chi phí khoảng bao nhiêu?'],
  ),
];

const defaultSuggestions = [
  'Lần đầu đến Lý Sơn',
  'Quán hải sản nào ngon?',
  'Lịch tàu hôm nay',
  'Tour Đảo Bé bao nhiêu?',
  'Thuê xe máy ở đâu?',
  'Chiều mưa đi đâu?',
];
