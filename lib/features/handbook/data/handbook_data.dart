class HandbookSection {
  final String id;
  final String title;
  final String icon;
  final String color;
  final List<HandbookItem> items;

  const HandbookSection({
    required this.id,
    required this.title,
    required this.icon,
    required this.color,
    required this.items,
  });
}

class HandbookItem {
  final String title;
  final String content;
  final String? warning;

  const HandbookItem({required this.title, required this.content, this.warning});
}

class LySonEvent {
  final String name;
  final String time;
  final String description;
  final String category;

  const LySonEvent({
    required this.name,
    required this.time,
    required this.description,
    required this.category,
  });
}

class EmergencyContact {
  final String name;
  final String phone;
  final String description;
  final String icon;

  const EmergencyContact({
    required this.name,
    required this.phone,
    required this.description,
    required this.icon,
  });
}

final handbookSections = <HandbookSection>[
  HandbookSection(
    id: 'prepare',
    title: 'Chuẩn bị hành lý',
    icon: 'luggage',
    color: 'teal',
    items: [
      HandbookItem(
        title: 'Giấy tờ',
        content: 'CMND/CCCD hoặc hộ chiếu (bắt buộc khi mua vé tàu). Ảnh chụp lưu trên điện thoại phòng mất.',
      ),
      HandbookItem(
        title: 'Thuốc cá nhân',
        content: 'Thuốc say sóng (uống trước 30 phút lên tàu), thuốc chống nắng, thuốc tiêu hóa. Trạm y tế trên đảo chỉ có thuốc cơ bản.',
        warning: 'Người có bệnh nền nên mang đủ thuốc cho cả chuyến, không trông chờ mua trên đảo.',
      ),
      HandbookItem(
        title: 'Chống nắng',
        content: 'Kem chống nắng SPF50+, mũ rộng vành, kính râm, áo chống nắng dài tay. Nắng trên đảo rất gắt, nhất là 10h–15h.',
      ),
      HandbookItem(
        title: 'Giày dép',
        content: 'Dép sandal bám tốt cho đi biển và leo đá. Giày thể thao cho leo Đỉnh Thới Lới. Tránh giày cao gót hoặc dép trơn.',
      ),
      HandbookItem(
        title: 'Tiền mặt',
        content: 'Mang đủ tiền mặt. ATM trên đảo ít và hay hết tiền mùa cao điểm. Nhiều quán ăn, chợ chưa nhận chuyển khoản.',
        warning: 'Chỉ có 1–2 cây ATM trên Đảo Lớn, không có ATM trên Đảo Bé.',
      ),
      HandbookItem(
        title: 'Túi chống nước',
        content: 'Túi chống nước cho điện thoại (bắt buộc khi lặn, chèo SUP). Túi ni-lông zip cho giấy tờ và tiền.',
      ),
      HandbookItem(
        title: 'Sạc dự phòng',
        content: 'Pin sạc dự phòng 10.000–20.000 mAh. Một số khu vực sóng yếu, điện thoại tìm sóng nhanh hết pin.',
      ),
    ],
  ),
  HandbookSection(
    id: 'sea-safety',
    title: 'An toàn biển đảo',
    icon: 'waves',
    color: 'blue',
    items: [
      HandbookItem(
        title: 'Tắm biển an toàn',
        content: 'Chỉ tắm ở bãi có người. Bãi An Hải là bãi chính, nước nông, an toàn. Tránh tắm ở vùng đá ngầm, dòng chảy xiết.',
        warning: 'Không tắm biển khi sóng lớn trên 1,5m hoặc khi có cờ đỏ cảnh báo.',
      ),
      HandbookItem(
        title: 'Dòng chảy xa bờ (rip current)',
        content: 'Nếu bị dòng nước kéo ra xa: KHÔNG bơi ngược dòng. Bơi song song bờ biển để thoát dòng, rồi mới bơi vào bờ. Giơ tay kêu cứu nếu kiệt sức.',
      ),
      HandbookItem(
        title: 'Đi tàu khi sóng lớn',
        content: 'Ngồi giữa tàu ít lắc nhất. Uống thuốc say sóng trước 30 phút. Nhìn ra đường chân trời thay vì nhìn điện thoại.',
        warning: 'Khi cảng thông báo tạm dừng tàu: KHÔNG thuê tàu cá hoặc cano nhỏ để vượt biển.',
      ),
      HandbookItem(
        title: 'Lặn ngắm san hô',
        content: 'Mặc áo phao, không đi một mình. Kiểm tra kính lặn trước khi xuống nước. Không lặn khi mệt hoặc vừa uống rượu.',
      ),
      HandbookItem(
        title: 'Sóng điện thoại',
        content: 'Viettel phủ sóng tốt nhất. Đảo Bé sóng yếu hơn Đảo Lớn. Tải bản đồ offline trước khi ra đảo.',
      ),
      HandbookItem(
        title: 'Thời tiết thay đổi',
        content: 'Thời tiết biển thay đổi nhanh. Luôn kiểm tra dự báo trước khi đi Đảo Bé hoặc lặn. Mùa gió (tháng 9–11) sóng lớn, nhiều tour biển tạm dừng.',
      ),
    ],
  ),
  HandbookSection(
    id: 'coral',
    title: 'Bảo vệ san hô',
    icon: 'eco',
    color: 'green',
    items: [
      HandbookItem(
        title: 'Không chạm, không đứng lên san hô',
        content: 'San hô là sinh vật sống, mất hàng chục năm để phát triển. Một lần đạp có thể phá hủy cả mảng san hô.',
        warning: 'Vi phạm quy định bảo vệ san hô có thể bị phạt theo Nghị định về bảo tồn biển.',
      ),
      HandbookItem(
        title: 'Dùng kem chống nắng sinh học',
        content: 'Kem chống nắng hóa học (chứa oxybenzone, octinoxate) làm san hô bị tẩy trắng. Dùng kem chống nắng khoáng chất hoặc mặc áo chống nắng thay thế.',
      ),
      HandbookItem(
        title: 'Không lấy san hô, vỏ ốc',
        content: 'Không mang san hô, vỏ ốc, sao biển về làm kỷ niệm. Chúng là phần của hệ sinh thái biển.',
      ),
      HandbookItem(
        title: 'Không xả rác xuống biển',
        content: 'Mang rác về bờ. Nhựa và ni-lông phân hủy hàng trăm năm, gây hại cho rùa biển và cá.',
      ),
      HandbookItem(
        title: 'Giữ khoảng cách khi chụp ảnh dưới nước',
        content: 'Đừng đuổi theo cá hoặc rùa biển. Giữ chân vịt cách đáy ít nhất 50cm để không khuấy cát lên san hô.',
      ),
    ],
  ),
  HandbookSection(
    id: 'island-life',
    title: 'Sống trên đảo',
    icon: 'water_drop',
    color: 'orange',
    items: [
      HandbookItem(
        title: 'Tiết kiệm nước ngọt',
        content: 'Lý Sơn thiếu nước ngọt quanh năm, phụ thuộc nước mưa và hồ chứa. Tắm nhanh, không xả nước lãng phí. Một số homestay tính phí nước riêng.',
        warning: 'Mùa khô (tháng 4–8) nước ngọt rất khan hiếm, đặc biệt trên Đảo Bé.',
      ),
      HandbookItem(
        title: 'Rác thải',
        content: 'Mang túi đựng rác khi đi tham quan. Đảo nhỏ, bãi rác hạn chế. Hạn chế dùng đồ nhựa một lần.',
      ),
      HandbookItem(
        title: 'Điện',
        content: 'Lý Sơn đã có điện lưới quốc gia ổn định. Tuy nhiên, Đảo Bé vẫn hay cúp điện vào giờ cao điểm.',
      ),
      HandbookItem(
        title: 'Đi lại trên đảo',
        content: 'Xe máy là phương tiện chính. Đường hẹp, nhiều dốc. Đi chậm, bật đèn, không uống rượu khi lái xe. Mũ bảo hiểm bắt buộc.',
        warning: 'Đường lên Đỉnh Thới Lới dốc, cua gấp. Người mới lái xe máy nên thuê xe điện an toàn hơn.',
      ),
      HandbookItem(
        title: 'Tôn trọng văn hóa địa phương',
        content: 'Lý Sơn là nơi thờ cúng Hải đội Hoàng Sa. Ăn mặc lịch sự khi vào đình, chùa. Hỏi phép trước khi chụp ảnh người dân.',
      ),
      HandbookItem(
        title: 'Giá cả',
        content: 'Hải sản: hỏi giá trước khi gọi, nhất là tôm hùm, mực, ốc bán theo kg. Thuê xe: thỏa thuận giá trước. Dùng app Lý Sơn Go để kiểm tra giá tham khảo.',
      ),
    ],
  ),
  HandbookSection(
    id: 'useful',
    title: 'Thông tin hữu ích',
    icon: 'info',
    color: 'purple',
    items: [
      HandbookItem(
        title: 'ATM & ngân hàng',
        content: 'Agribank và BIDV có cây ATM gần trung tâm Đảo Lớn (khu vực An Vĩnh). Giới hạn rút: 2–5 triệu/lần. Hay hết tiền cuối tuần và lễ.',
      ),
      HandbookItem(
        title: 'Trạm xăng',
        content: 'Có 2 trạm xăng trên Đảo Lớn. Đảo Bé mua xăng lẻ tại nhà dân. Đổ đầy bình trước khi vòng đảo.',
      ),
      HandbookItem(
        title: 'Y tế',
        content: 'Trung tâm Y tế huyện Lý Sơn trên Đảo Lớn, xử lý được cấp cứu cơ bản. Ca nặng sẽ chuyển về đất liền bằng tàu hoặc trực thăng.',
      ),
      HandbookItem(
        title: 'Nhà vệ sinh công cộng',
        content: 'Có tại cảng Bến Đình, khu vực Chùa Hang, Đỉnh Thới Lới. Mang theo giấy vệ sinh dự phòng khi đi xa.',
      ),
      HandbookItem(
        title: 'Chợ',
        content: 'Chợ Lý Sơn (gần cảng Bến Đình): hải sản tươi, rau, tỏi, hành. Mở sáng sớm 5h–9h. Chợ chiều nhỏ hơn.',
      ),
      HandbookItem(
        title: 'Wi-Fi',
        content: 'Hầu hết homestay có Wi-Fi. Tốc độ trung bình, có thể chậm giờ cao điểm. Quán cà phê gần cảng thường có Wi-Fi mạnh.',
      ),
    ],
  ),
];

final lySonEvents = <LySonEvent>[
  LySonEvent(
    name: 'Lễ Khao lề thế lính Hoàng Sa',
    time: 'Tháng 3 âm lịch (khoảng tháng 4 dương lịch)',
    description: 'Lễ hội lớn nhất Lý Sơn, tưởng nhớ những người lính Hải đội Hoàng Sa. Tái hiện nghi lễ truyền thống tại Đình làng An Vĩnh. Di sản văn hóa phi vật thể quốc gia.',
    category: 'tradition',
  ),
  LySonEvent(
    name: 'Lễ hội Đua thuyền truyền thống',
    time: 'Mùng 4 Tết Nguyên đán',
    description: 'Đua thuyền trên vùng biển quanh đảo, thu hút đông đảo ngư dân và du khách. Không khí sôi động, nhiều hoạt động văn hóa đi kèm.',
    category: 'tradition',
  ),
  LySonEvent(
    name: 'Mùa tỏi Lý Sơn',
    time: 'Thu hoạch: tháng 1–3 dương lịch',
    description: 'Cánh đồng tỏi xanh mướt chuyển vàng, nông dân nhổ tỏi phơi trên bãi cát. Cơ hội trải nghiệm trồng và thu hoạch tỏi cùng người dân.',
    category: 'agriculture',
  ),
  LySonEvent(
    name: 'Mùa hè du lịch',
    time: 'Tháng 4–8',
    description: 'Biển lặng, nước trong, lý tưởng cho lặn ngắm san hô và tour Đảo Bé. Cao điểm nhất là 30/4–1/5 và tháng 6–7. Đặt phòng và vé tàu trước 2–4 tuần.',
    category: 'tourism',
  ),
  LySonEvent(
    name: 'Mùa gió',
    time: 'Tháng 9–11',
    description: 'Sóng lớn, gió mạnh. Nhiều tour biển và tàu ra Đảo Bé tạm dừng. Vẫn tham quan được Đảo Lớn. Giá phòng thấp, ít khách.',
    category: 'weather',
  ),
  LySonEvent(
    name: 'Mùa biển động',
    time: 'Tháng 12–2',
    description: 'Tàu cao tốc có thể tạm dừng nhiều ngày liên tiếp. Chỉ nên đi nếu linh hoạt về lịch trình. Cảnh đẹp hoang sơ, trải nghiệm cuộc sống đảo thật.',
    category: 'weather',
  ),
];

final emergencyContacts = <EmergencyContact>[
  EmergencyContact(
    name: 'Công an',
    phone: '113',
    description: 'Công an huyện Lý Sơn',
    icon: 'police',
  ),
  EmergencyContact(
    name: 'Cấp cứu',
    phone: '115',
    description: 'Xe cấp cứu, sơ cứu khẩn',
    icon: 'medical',
  ),
  EmergencyContact(
    name: 'Trung tâm Y tế Lý Sơn',
    phone: '02553862115',
    description: 'Khám chữa bệnh, cấp cứu trên đảo',
    icon: 'hospital',
  ),
  EmergencyContact(
    name: 'Cứu nạn hàng hải',
    phone: '02553822026',
    description: 'Cứu hộ trên biển, tai nạn tàu thuyền',
    icon: 'boat',
  ),
  EmergencyContact(
    name: 'Đồn Biên phòng Lý Sơn',
    phone: '02553862164',
    description: 'An ninh biên giới, hỗ trợ trên biển',
    icon: 'shield',
  ),
  EmergencyContact(
    name: 'Cảng vụ Sa Kỳ',
    phone: '02553842037',
    description: 'Lịch tàu, tình trạng cảng, vé tàu',
    icon: 'port',
  ),
];
