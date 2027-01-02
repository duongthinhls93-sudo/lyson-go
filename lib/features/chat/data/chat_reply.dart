import '../../../core/data/contacts.dart';
import '../../../core/services/language.dart';
import '../../booking/data/places.dart';
import '../../map/data/map_data.dart';
import '../../sights/data/sights.dart';

/// Nút gọi điện dưới câu trả lời.
typedef CallTo = ({String label, String phone});

/// Mọi câu trả lời theo cùng một khuôn: câu đầu trả lời thẳng điều khách hỏi, rồi các ý
/// chính, rồi một lưu ý ([note]), rồi nút mở trang ([route], [more]) hoặc nút gọi ([calls]).
///
/// Câu hỏi nhiều ý thì [body] chia mục, dòng bắt đầu bằng "# " là tên mục.
class Reply {
  final String body;
  final String? note;
  final String? route;

  /// Các trang khác có ích cho câu này, sau [route]: bản đồ, nơi ở, lập lịch.
  final List<String> more;
  final List<CallTo> calls;
  final List<String> followUps;

  /// Câu trả lời nói về cái gì ("Chùa Hang", "thuê xe máy") và khách hỏi điều gì của nó
  /// ("cao bao nhiêu"). Để hiểu câu hỏi nối tiếp như "còn Chùa Đục?".
  final String? about, asked;

  /// Khách nhờ đổi thứ tiếng: true là sang tiếng Anh.
  final bool? toEnglish;

  const Reply(this.body,
      {this.note, this.route, this.more = const [], this.calls = const [], this.followUps = const [], this.about, this.asked, this.toEnglish});

  String get text => plainText(note == null ? body : '$body\n\n$note');

  Reply withRoutes(String Function(String) change) => Reply(body,
      note: note, route: route == null ? null : change(route!), more: more.map(change).toList(), //
      calls: calls, followUps: followUps, about: about, asked: asked, toEnglish: toEnglish);

  Reply copyWith({String? body, String? about, String? asked, List<String>? followUps, List<String>? more}) => Reply(body ?? this.body,
      note: note, route: route, calls: calls, toEnglish: toEnglish, more: more ?? this.more, //
      followUps: followUps ?? this.followUps, about: about ?? this.about, asked: asked ?? this.asked);
}

/// Bỏ dấu "# " ở đầu tên mục.
String plainText(String s) => s.replaceAll(RegExp(r'^# ', multiLine: true), '');

CallTo callPort() => (label: say('Gọi cảng Sa Kỳ', 'Call Sa Kỳ port'), phone: PortInfo.saKyPhone);
CallTo callIslandPort() => (label: say('Gọi cảng Bến Đình', 'Call Bến Đình port'), phone: PortInfo.benDinhPhone);
CallTo call115() => (label: say('Gọi 115', 'Call 115'), phone: '115');
CallTo callHealth() => (label: say('Gọi Trung tâm Y tế', 'Call the medical center'), phone: IslandNumbers.medical);
CallTo callBorderGuard() => (label: say('Gọi Đồn Biên phòng', 'Call the border guard'), phone: IslandNumbers.borderGuard);

/// Chữ trên nút, nói rõ bấm vào thì tới đâu.
String routeLabel(String route) {
  final uri = Uri.parse(route);
  if (uri.scheme == 'https') {
    // "#2" ở cuối đường dẫn là số thứ tự bài trong câu trả lời.
    if (uri.fragment.isNotEmpty) return say('Đọc bài ${uri.fragment}', 'Read article ${uri.fragment}');
    return switch (uri.host) {
      'vnexpress.net' => say('Đọc trên VnExpress', 'Read on VnExpress'),
      'baovanhoa.vn' => say('Đọc trên Báo Văn Hóa', 'Read on Báo Văn Hóa'),
      'lyson.quangngai.gov.vn' => say('Trang của đặc khu Lý Sơn', 'Official Lý Sơn website'),
      _ => say('Đọc bài gốc', 'Read the article'),
    };
  }
  final id = uri.pathSegments.length > 1 ? uri.pathSegments[1] : '';
  final small = uri.queryParameters['island'] == 'small';
  switch (uri.path) {
    case '/booking' when small && uri.queryParameters['seg'] == 'stay':
      return say('Nơi ở trên Đảo Bé', 'Stays on Đảo Bé');
    case '/booking':
      return switch (uri.queryParameters['seg']) {
        'stay' => say('Xem nơi ở', 'See stays'),
        'eat' => say('Xem quán ăn', 'See places to eat'),
        'tour' => say('Xem tour', 'See tours'),
        'bike' => say('Xem chỗ thuê xe', 'See rentals'),
        _ => say('Xem lịch tàu', 'See ferry times'),
      };
    case '/map' when uri.queryParameters.containsKey('list'):
      return say(small ? 'Bản đồ chỗ ở Đảo Bé' : 'Xem trên bản đồ', small ? 'Đảo Bé on the map' : 'See on the map');
    case '/map' when uri.queryParameters['point'] == 'sight_cang':
      return say('Đường ra cảng Bến Đình', 'Way to Bến Đình port');
    case '/map':
      final point = mapPoints.where((p) => p.id == uri.queryParameters['point']).firstOrNull;
      return point == null ? say('Mở bản đồ', 'Open the map') : say('Chỉ đường trên bản đồ', 'Show on the map');
    case '/home':
      return say('Xem ở Trang chủ', 'See on Home');
    case '/sights':
      return say('Xem mọi điểm đến', 'See all sights');
    case '/handbook':
      return say('Mở Cẩm nang', 'Open the guidebook');
    case '/specialties':
      return say('Xem đặc sản', 'See local products');
    case '/itinerary':
      return say('Xem lịch trình', 'See itineraries');
    case '/trip/edit' when uri.queryParameters.containsKey('days'):
      final days = int.parse(uri.queryParameters['days']!), nights = days - 1;
      return nights == 0
          ? say('Lập lịch 1 ngày', 'Plan 1 day')
          : say('Lập lịch $days ngày $nights đêm', 'Plan $days days, $nights ${nights == 1 ? 'night' : 'nights'}');
    case '/trip/edit':
      return say('Xếp lịch cho tôi', 'Plan my trip');
    case '/trip/money':
      return say('Mở sổ chia tiền', 'Open shared expenses');
    case '/listen':
      return say('Mở danh sách bài nghe', 'Open the audio list');
    case '/help':
      return say('Mở trang Trợ giúp', 'Open Help');
    case '/credits':
      return say('Xem nguồn tư liệu', 'See the sources');
    case '/privacy':
      return say('Xem Quyền riêng tư', 'See Privacy');
    case '/account':
      return say('Mở tab Cá nhân', 'Open the Profile tab');
    case '/alerts':
      return say('Mở phần Thông báo', 'Open Alerts');
    case '/settings':
      return say('Mở Cài đặt', 'Open Settings');
    case '/passport':
      return say('Mở Hộ chiếu', 'Open the Passport');
    case '/login':
      return say('Mở Đăng nhập', 'Open Sign in');
    case '/partner':
      return say('Mở trang cơ sở dịch vụ', 'Open the business page');
  }
  if (uri.path.startsWith('/listen/')) return say('Nghe bài này', 'Listen');
  final name = placeById(id)?.shownName ?? sightById(id)?.shownName.split(' (').first;
  return name != null && name.length <= 24 ? say('Xem $name', 'See $name') : say('Xem chi tiết', 'See details');
}
