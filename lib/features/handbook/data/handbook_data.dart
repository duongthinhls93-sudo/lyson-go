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

final handbookSections = <HandbookSection>[
  HandbookSection(
    id: 'prepare',
    title: 'Chuẩn bị hành lý',
    icon: 'luggage',
    color: 'teal',
    items: [
      HandbookItem(
        title: 'Giấy tờ',
        content: 'Căn cước hoặc hộ chiếu, cần khi mua vé và khi lên tàu. Chụp ảnh lưu trong điện thoại phòng khi mất.',
      ),
      HandbookItem(
        title: 'Thuốc cá nhân',
        content: 'Thuốc say sóng (uống trước khi lên tàu 30 phút), thuốc tiêu hóa và thuốc bạn đang dùng hằng ngày.',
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
        content: 'Mang đủ tiền mặt. ATM trên đảo ít và có lúc hết tiền. Có nơi chỉ nhận tiền mặt.',
        warning: 'Sang Đảo Bé nhớ mang sẵn tiền mặt.',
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
        content: 'Chỉ tắm ở bãi có người. Hỏi người dân chỗ nào tắm được hôm đó. Tránh vùng đá ngầm, dòng chảy xiết.',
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
        content: 'Có nơi trên đảo sóng yếu hoặc mất sóng. Trước khi ra đảo, bạn mở tab Cá nhân, bấm nút bánh răng rồi bấm "Tải về máy" để dùng bản đồ và thuyết minh khi mất mạng.',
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
        warning: 'Mùa khô (tháng 3–8) nước ngọt rất khan hiếm, đặc biệt trên Đảo Bé.',
      ),
      HandbookItem(
        title: 'Rác thải',
        content: 'Mang túi đựng rác khi đi tham quan. Đảo nhỏ, bãi rác hạn chế. Hạn chế dùng đồ nhựa một lần.',
      ),
      HandbookItem(
        title: 'Điện',
        content: 'Cả Đảo Lớn và Đảo Bé đều có điện lưới quốc gia. Nên sạc đầy pin trước ngày mưa bão, phòng khi mất điện.',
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
        content: 'Agribank có chi nhánh và cây ATM trên Đảo Lớn. Máy có lúc hết tiền, nhất là cuối tuần và dịp lễ.',
      ),
      HandbookItem(
        title: 'Trạm xăng',
        content: 'Trên Đảo Lớn có trạm xăng, xem vị trí ở tab Bản đồ, nhóm Trạm xăng. Đổ đầy bình trước khi đi vòng đảo.',
      ),
      HandbookItem(
        title: 'Y tế',
        content: 'Trung tâm Y tế Quân dân y Lý Sơn nằm trên Đảo Lớn, xử lý được cấp cứu cơ bản. Ca nặng sẽ chuyển về đất liền bằng tàu hoặc trực thăng.',
      ),
      HandbookItem(
        title: 'Nhà vệ sinh công cộng',
        content: 'Ít nơi có nhà vệ sinh công cộng. Nên đi ở cảng hoặc nơi bạn nghỉ trước khi đi chơi xa, và mang theo giấy vệ sinh.',
      ),
      HandbookItem(
        title: 'Chợ',
        content: 'Chợ ở An Vĩnh, gần bưu điện, bán hải sản tươi, rau, tỏi, hành. Nên đi sáng sớm, hỏi người dân giờ họp chợ.',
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
    time: 'Đình An Hải: 19 và 20 tháng 2 âm lịch. Đình An Vĩnh: 15 và 16 tháng 3 âm lịch',
    description: 'Lễ hội lớn nhất Lý Sơn, tưởng nhớ những người lính Hải đội Hoàng Sa. Ngày sau là lễ chính. Người dân thả năm chiếc thuyền nhỏ ra biển. Có năm lễ dời một vài ngày, nên hỏi trước khi đi. Di sản văn hóa phi vật thể quốc gia từ năm 2013.',
    category: 'tradition',
  ),
  LySonEvent(
    name: 'Lễ hội đua thuyền Tứ linh',
    time: 'Mùng 4 đến mùng 7 Tết Nguyên đán',
    description: 'Mỗi làng An Hải, An Vĩnh có bốn thuyền mang tên Long, Lân, Quy, Phụng, mỗi thuyền 20–25 tay chèo. Mùng 8 Tết, thuyền hai làng đua chung. Di sản văn hóa phi vật thể quốc gia từ năm 2020.',
    category: 'tradition',
  ),
  LySonEvent(
    name: 'Hội dồi bòng An Hải',
    time: 'Chiều mùng 7 Tết Nguyên đán',
    description: 'Hai phe tranh nhau một quả bưởi to, gọi là quả bòng, rồi ném vào sọt tre treo trên cột cao của phe mình. Người dân tin ai giành được quả bòng sẽ gặp may cả năm.',
    category: 'tradition',
  ),
  LySonEvent(
    name: 'Mùa tỏi Lý Sơn',
    time: 'Thu hoạch: khoảng tháng 2–3',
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
