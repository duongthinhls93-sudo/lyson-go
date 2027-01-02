import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/data/contacts.dart';

/// Một mục trong trang Trợ giúp. Trợ lý chat cũng trả lời từ đây.
class HelpTopic {
  final IconData icon;
  final String title;
  final List<String> steps;

  /// Nút mở thẳng chức năng, hoặc số để gọi.
  final List<HelpAction> actions;

  /// Từ khóa để trợ lý chat nhận ra câu hỏi.
  final List<String> keywords;
  final List<String> englishKeywords;

  const HelpTopic({
    required this.icon,
    required this.title,
    required this.steps,
    this.actions = const [],
    required this.keywords,
    required this.englishKeywords,
  });

  String? get route => actions.map((a) => a.route).nonNulls.firstOrNull;
}

class HelpAction {
  final String label;
  final String? route;
  final String? phone;
  const HelpAction.open(this.label, String this.route) : phone = null;
  const HelpAction.call(this.label, String this.phone) : route = null;
}

/// Tổng đài của Bộ Công Thương, nguồn moit.gov.vn (tra ngày 23/12/2026).
const consumerHotline = '18006838';
const consumerHotlineLabel = '1800 6838';

const troubleTopics = <HelpTopic>[
  HelpTopic(
    icon: LucideIcons.briefcaseMedical,
    title: 'Bị thương, bị bệnh',
    steps: [
      'Gọi 115. Nói bạn đang ở đảo Lý Sơn, tỉnh Quảng Ngãi, và mốc dễ nhận ra gần đó.',
      'Nếu đi được, đến Trung tâm Y tế Quân dân y trên Đảo Lớn.',
      'Nhờ nơi đang ở gọi giúp.',
    ],
    actions: [
      HelpAction.call('Gọi 115', '115'),
      HelpAction.call('Gọi Trung tâm Y tế', IslandNumbers.medical),
      HelpAction.open('Đường tới Trung tâm Y tế', '/map?point=health_center'),
    ],
    keywords: ['bị thương', 'bị bệnh', 'bị ốm', 'bị sốt', 'sốt', 'đau bụng', 'tiêu chảy', 'dị ứng', 'đau răng', 'nhức đầu', 'đau đầu', 'khám bệnh', 'trầy xước', 'chuột rút'],
    englishKeywords: ['injured', 'hurt', 'sick', 'ill', 'fever', 'medical center', 'medicine', 'pharmacy'],
  ),
  HelpTopic(
    icon: LucideIcons.ship,
    title: 'Tàu ngừng khi đang ở đảo',
    steps: [
      'Xem lịch tàu và thông báo mới của cảng.',
      'Gọi cảng để hỏi đổi hoặc trả vé.',
      'Hỏi nơi đang ở về việc ở thêm đêm.',
      'Không thuê tàu cá hoặc ca nô nhỏ để vượt biển.',
    ],
    actions: [
      HelpAction.open('Xem lịch tàu', '/booking?seg=tau'),
      HelpAction.call('Gọi cảng Bến Đình', PortInfo.benDinhPhone),
    ],
    // Trợ lý đã có câu trả lời riêng cho "kẹt lại đảo".
    keywords: ['tàu ngừng khi đang ở đảo'],
    englishKeywords: ['ferries stop while i am on the island', 'ferry stopped while i am here'],
  ),
  HelpTopic(
    icon: LucideIcons.searchX,
    title: 'Mất đồ, bỏ quên đồ',
    steps: [
      'Quên trên tàu hoặc ở cảng: gọi cảng, nói giờ tàu và tên tàu.',
      'Quên ở nơi ở, quán ăn, xe thuê: gọi nơi đó trước.',
      'Mất giấy tờ, ví, điện thoại hoặc nghi bị lấy cắp: đến trụ sở Công an hoặc gọi 113.',
    ],
    actions: [
      HelpAction.call('Gọi cảng Bến Đình', PortInfo.benDinhPhone),
      HelpAction.call('Gọi cảng Sa Kỳ', PortInfo.saKyPhone),
      HelpAction.call('Gọi Công an Lý Sơn', IslandNumbers.police),
      HelpAction.open('Đường tới Công an', '/map?point=util_police'),
    ],
    keywords: ['mất đồ', 'bỏ quên', 'quên đồ', 'mất ví', 'mất điện thoại', 'mất giấy tờ', 'thất lạc', 'mất cắp', 'đánh rơi', 'mất hộ chiếu', 'mất căn cước', 'mất bóp', 'rơi ví', 'móc túi', 'giật đồ', 'giật túi', 'mất trộm', 'mất tiền', 'mất máy', 'mất chìa khóa'],
    englishKeywords: ['lost', 'i lost', 'lost my', 'lost wallet', 'lost phone', 'lost passport', 'stolen', 'left behind', 'forgot', 'lost and found'],
  ),
  HelpTopic(
    icon: LucideIcons.bike,
    title: 'Xe thuê bị hỏng, hết xăng',
    steps: [
      'Dừng xe ở chỗ an toàn, tránh khúc cua.',
      'Gọi chủ xe trước khi tự sửa. Nên lưu số chủ xe ngay lúc nhận xe.',
      'Chụp lại chỗ hỏng để hai bên dễ nói chuyện.',
    ],
    actions: [HelpAction.open('Đường tới trạm xăng', '/map?point=util_fuel')],
    keywords: ['xe hỏng', 'hỏng xe', 'hư xe', 'xe hư', 'hết xăng', 'thủng lốp', 'xẹp lốp'],
    englishKeywords: ['broke down', 'breakdown', 'broken bike', 'bike broke', 'flat tire', 'flat tyre', 'puncture', 'out of gas', 'ran out of gas', 'bike problem'],
  ),
  HelpTopic(
    icon: LucideIcons.receiptText,
    title: 'Giá hoặc dịch vụ không như đã hẹn',
    steps: [
      'Nói chuyện với chủ cơ sở trước, đưa lại tin nhắn hoặc bảng giá đã hẹn.',
      'Giữ hoá đơn, ảnh bảng giá và tin nhắn.',
      'Chưa giải quyết được: gọi $consumerHotlineLabel, tổng đài hỗ trợ người tiêu dùng của Bộ Công Thương.',
      'Có đe doạ hoặc xô xát: gọi 113.',
    ],
    actions: [HelpAction.call('Gọi $consumerHotlineLabel', consumerHotline)],
    keywords: ['chặt chém', 'phản ánh', 'khiếu nại', 'tố cáo', 'bị lừa', 'tính giá cao'],
    englishKeywords: ['overcharged', 'rip off', 'ripped off', 'scam', 'scammed', 'complain', 'complaint', 'price not as agreed', 'cheated'],
  ),
];

const howToTopics = <HelpTopic>[
  HelpTopic(
    icon: LucideIcons.alarmClock,
    title: 'Đặt chuông nhắc giờ ra cảng',
    steps: [
      'Mở Lịch tàu, chọn chiều đi và ngày.',
      'Ở chuyến của bạn, bấm "Nhắc tôi giờ ra cảng".',
      'Chọn lịch để lưu, rồi bấm Lưu trong lịch đó.',
      'Mở lịch của điện thoại xem chuông đã bật chưa.',
    ],
    actions: [HelpAction.open('Mở Lịch tàu', '/booking?seg=tau')],
    keywords: ['chuông', 'đặt chuông', 'chuông nhắc', 'nhắc giờ', 'nhắc tôi', 'giờ ra cảng', 'báo thức'],
    englishKeywords: ['reminder', 'set a reminder', 'remind me', 'alarm', 'calendar'],
  ),
  HelpTopic(
    icon: LucideIcons.bell,
    title: 'Nhận tin khi tàu ngừng chạy',
    steps: [
      'Mở tab Cá nhân, bấm "Thông báo lịch tàu", tìm ô "Báo khi tàu ngừng chạy" rồi bật lên.',
      'Tin "Có thể cấm tàu" là dự báo theo sóng, báo trước tối đa 3 ngày. Các tin tàu khác là theo cảng Sa Kỳ.',
      'Điện thoại hỏi quyền thông báo thì chọn Cho phép.',
      'Trên iPhone, phải đưa app ra màn hình chính trước. Xem mục "Đưa app ra màn hình chính" trong Trợ giúp.',
      'Trên Android, nên đưa app ra màn hình chính để tin hiện dưới tên Lý Sơn Go thay cho tên trình duyệt.',
    ],
    actions: [HelpAction.open('Mở phần Thông báo', '/alerts')],
    keywords: ['bật thông báo', 'nhận thông báo', 'nhận tin', 'báo khi tàu ngừng', 'báo khi có tàu'],
    englishKeywords: ['notification', 'notifications', 'alert', 'alerts', 'tell me when ferries stop', 'get a message'],
  ),
  HelpTopic(
    icon: LucideIcons.mapPinCheck,
    title: 'Tự báo khi đến gần điểm tham quan',
    steps: [
      'Mở tab Cá nhân, bấm "Thông báo lịch tàu", tìm ô "Báo khi gần điểm tham quan" rồi bật lên.',
      'Điện thoại hỏi quyền thông báo và quyền vị trí thì chọn Cho phép.',
      'Để app mở trên màn hình khi đi chơi. Tắt màn hình hoặc đóng app thì app không biết bạn đang ở đâu.',
      'Tới gần một nơi, app báo tên nơi đó. Chạm để xem hoặc nghe thuyết minh. Đang lái xe thì hãy dừng lại rồi mới xem.',
      'Mỗi nơi chỉ báo một lần trong 7 ngày. Muốn báo lại từ đầu thì tắt rồi bật lại.',
    ],
    actions: [HelpAction.open('Mở phần Thông báo', '/alerts')],
    keywords: ['đến gần', 'báo khi đến gần', 'gần điểm tham quan', 'nhận biết vị trí', 'tự nhận biết', 'tự báo'],
    englishKeywords: ['near a sight', 'when i am near', 'detect my location', 'nearby alert', 'nearby alerts'],
  ),
  HelpTopic(
    icon: LucideIcons.download,
    title: 'Dùng app khi mất mạng',
    steps: [
      'Lúc còn mạng khoẻ, mở tab Cá nhân, bấm nút bánh răng, tìm ô "Dùng khi mất mạng".',
      'Chọn giọng đọc trong một bài nghe bất kỳ. App chỉ tải giọng bạn đang chọn.',
      'Bấm "Tải về máy" và giữ app mở tới khi xong.',
      'Khi mất mạng vẫn nghe thuyết minh, xem bản đồ và chỉ đường được. Lịch tàu và thời tiết cần mạng để cập nhật.',
    ],
    actions: [HelpAction.open('Mở Cài đặt', '/settings')],
    keywords: ['mất mạng', 'không có mạng', 'offline', 'ngoại tuyến', 'mất sóng', 'tải về máy'],
    englishKeywords: ['offline', 'no internet', 'no signal', 'no connection', 'without internet', 'use the app offline', 'download the map'],
  ),
  HelpTopic(
    icon: LucideIcons.navigation,
    title: 'Chỉ đường tới một nơi',
    steps: [
      'Mở Bản đồ, bấm vào một điểm hoặc gõ tên nơi cần tới.',
      'Bấm "Chỉ đường" và cho phép app dùng vị trí.',
      'Chọn Xe máy hoặc Đi bộ. Bấm "Đi theo tôi" để bản đồ chạy theo bạn.',
    ],
    actions: [HelpAction.open('Mở Bản đồ', '/map')],
    keywords: ['chỉ đường', 'dẫn đường', 'tìm đường', 'lạc đường', 'bị lạc'],
    englishKeywords: ['directions', 'get directions', 'how do i get to', 'find the way', 'navigate', 'navigation', 'i am lost', 'got lost'],
  ),
  HelpTopic(
    icon: LucideIcons.luggage,
    title: 'Lập chuyến đi',
    steps: [
      'Chọn ngày ra đảo, số ngày, số người rồi bấm "Xếp lịch cho tôi".',
      'Chọn tàu đi và tàu về. App xếp lại lịch theo giờ tàu.',
      'Bấm "Gửi cho nhóm" để bạn đi cùng có lịch giống bạn.',
    ],
    actions: [HelpAction.open('Mở Chuyến đi', '/itinerary')],
    keywords: ['lập chuyến đi', 'gửi cho nhóm', 'gửi lịch cho nhóm'],
    englishKeywords: ['plan a trip', 'plan my trip', 'send to group', 'share the plan', 'send the plan'],
  ),
  HelpTopic(
    icon: LucideIcons.wallet,
    title: 'Chia tiền trong nhóm',
    steps: [
      'Thêm tên từng người trong nhóm.',
      'Mỗi khi có người trả tiền, ghi số tiền và ai cùng chia.',
      'App tính sẵn ai cần chuyển cho ai bao nhiêu.',
    ],
    actions: [HelpAction.open('Mở sổ chia tiền', '/trip/money')],
    // Trợ lý đã có câu trả lời riêng cho "chia tiền".
    keywords: ['chia tiền trong nhóm'],
    englishKeywords: ['split costs in my group', 'split costs in a group'],
  ),
  HelpTopic(
    icon: LucideIcons.headphones,
    title: 'Nghe thuyết minh',
    steps: [
      'Mở danh sách bài nghe và chọn điểm bạn muốn nghe. Mọi điểm đến trong app đều có bài.',
      'Tại điểm có bảng Lý Sơn Go, bấm nút quét ở ô tìm kiếm Trang chủ rồi quét mã trên bảng.',
      'Cuối danh sách có ba câu chuyện của đảo, nghe ở đâu cũng được.',
      'Chọn giọng nữ, giọng nam hoặc English ngay trong bài nghe.',
    ],
    actions: [HelpAction.open('Mở danh sách bài nghe', '/listen'), HelpAction.open('Quét mã', '/scan')],
    keywords: ['thuyết minh', 'nghe thuyết minh', 'quét mã', 'mã QR', 'giọng đọc', 'audio guide'],
    englishKeywords: ['audio', 'audio guide', 'audio guides', 'listen', 'qr', 'qr code', 'scan', 'scan a code', 'voice'],
  ),
  HelpTopic(
    icon: LucideIcons.languages,
    title: 'Đổi sang tiếng Anh (English)',
    steps: [
      'Bấm nút English trên ảnh đầu Trang chủ, cạnh chữ Dịch vụ, trong Cài đặt (nút bánh răng ở tab Cá nhân), hoặc ở góc trên trang điểm đến. Trên Bản đồ thì nằm trong nút bộ lọc.',
      'Cả app đã có tiếng Anh, trừ các trang dành cho quản trị viên.',
      'Bấm Tiếng Việt ở đúng chỗ đó để quay lại.',
    ],
    actions: [HelpAction.open('Mở Cài đặt', '/settings')],
    keywords: ['tiếng Anh', 'English', 'ngôn ngữ', 'language', 'foreigner', 'khách nước ngoài', 'khách tây'],
    englishKeywords: ['language', 'english', 'vietnamese', 'change the language', 'switch language'],
  ),
  HelpTopic(
    icon: LucideIcons.stamp,
    title: 'Con dấu, danh hiệu và ảnh kỷ niệm',
    steps: [
      'Đến điểm tham quan, mở Hộ chiếu, chọn điểm đó rồi bấm "Tôi đang ở đây" hoặc quét mã QR.',
      'Có 1 con dấu là tạo được ảnh kỷ niệm. Có 3 con dấu là tạo được giấy chứng nhận.',
      'Bấm Lưu ảnh hoặc Chia sẻ để đăng lên Facebook, Zalo, TikTok.',
    ],
    actions: [HelpAction.open('Mở Hộ chiếu', '/passport')],
    keywords: ['hộ chiếu', 'con dấu', 'đóng dấu', 'danh hiệu', 'huy hiệu', 'chứng nhận', 'ảnh kỷ niệm', 'check-in', 'tem'],
    englishKeywords: ['stamp', 'stamps', 'ly son passport', 'title', 'titles', 'certificate', 'souvenir photo'],
  ),
  HelpTopic(
    icon: LucideIcons.star,
    title: 'Viết đánh giá nơi ở, quán ăn, tour, chỗ thuê xe',
    steps: [
      'Mở trang của cơ sở, kéo xuống mục "Đánh giá của khách", bấm Viết đánh giá.',
      'Xác nhận bạn đã đến: bấm lúc đang ở đó, hoặc quét mã QR đánh giá ở quầy.',
      'Đăng nhập, chọn số sao rồi viết vài dòng.',
      'Muốn sửa hoặc xoá: mở lại trang đó, bấm Sửa đánh giá của bạn.',
    ],
    actions: [HelpAction.open('Mở danh sách nơi ở', '/booking?seg=stay')],
    keywords: ['đánh giá', 'viết đánh giá', 'sửa đánh giá', 'mã đánh giá', 'nhận xét', 'bình luận', 'chấm sao', 'review'],
    englishKeywords: ['review', 'reviews', 'write a review', 'leave a review', 'rate', 'rating', 'ratings', 'stars'],
  ),
  HelpTopic(
    icon: LucideIcons.circleUserRound,
    title: 'Tạo tài khoản để không mất dữ liệu',
    steps: [
      'Không có tài khoản vẫn dùng được app. Tài khoản giúp bạn đổi điện thoại mà không mất địa điểm đã lưu, con dấu và chuyến đi.',
      'Mở Đăng nhập, chọn Tạo tài khoản, nhập email và mật khẩu. Có nút Google thì bấm nút đó là xong.',
      'Đăng ký bằng email thì mở thư xác minh. Không thấy thì xem mục Thư rác.',
      'Muốn xoá tài khoản: mở tab Cá nhân, bấm vào tên của bạn.',
    ],
    actions: [HelpAction.open('Mở Đăng nhập', '/login')],
    keywords: ['tạo tài khoản', 'đăng ký', 'đăng kí', 'đăng nhập', 'quên mật khẩu', 'đổi điện thoại', 'xoá tài khoản'],
    englishKeywords: ['account', 'create an account', 'sign up', 'register', 'sign in', 'log in', 'login', 'forgot password', 'password', 'change phones', 'new phone', 'delete my account', 'delete account'],
  ),
  HelpTopic(
    icon: LucideIcons.smartphone,
    title: 'Đưa app ra màn hình chính',
    steps: [
      'iPhone: mở app bằng Safari, bấm nút Chia sẻ, chọn "Thêm vào MH chính".',
      'Android: mở app bằng Chrome, bấm dấu ba chấm, chọn "Thêm vào màn hình chính" hoặc "Cài đặt ứng dụng".',
      'Lần sau mở app từ biểu tượng Lý Sơn Go.',
    ],
    keywords: ['màn hình chính', 'cài app', 'cài đặt app', 'tải app'],
    englishKeywords: ['home screen', 'install', 'install the app', 'add the app', 'download the app'],
  ),
];
