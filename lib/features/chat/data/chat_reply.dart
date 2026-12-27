import '../../../core/data/contacts.dart';
import '../../../core/services/language.dart';
import '../../booking/data/places.dart';
import '../../map/data/map_data.dart';
import '../../sights/data/sights.dart';

/// Nút gọi điện dưới câu trả lời.
typedef CallTo = ({String label, String phone});

/// Mọi câu trả lời theo cùng một khuôn: câu đầu trả lời thẳng điều khách hỏi, rồi các ý
/// chính, rồi một lưu ý ([note]), rồi nút mở trang ([route]) hoặc nút gọi ([calls]).
class Reply {
  final String body;
  final String? note;
  final String? route;
  final List<CallTo> calls;
  final List<String> followUps;

  /// Câu trả lời nói về cái gì ("Chùa Hang", "thuê xe máy") và khách hỏi điều gì của nó
  /// ("cao bao nhiêu"). Để hiểu câu hỏi nối tiếp như "còn Chùa Đục?".
  final String? about, asked;

  const Reply(this.body, {this.note, this.route, this.calls = const [], this.followUps = const [], this.about, this.asked});

  String get text => note == null ? body : '$body\n\n$note';

  Reply copyWith({String? body, String? about, String? asked, List<String>? followUps}) => Reply(body ?? this.body,
      note: note, route: route, calls: calls, //
      followUps: followUps ?? this.followUps, about: about ?? this.about, asked: asked ?? this.asked);
}

CallTo callPort() => (label: say('Gọi cảng Sa Kỳ', 'Call Sa Kỳ port'), phone: PortInfo.saKyPhone);
CallTo callIslandPort() => (label: say('Gọi cảng Bến Đình', 'Call Bến Đình port'), phone: PortInfo.benDinhPhone);
CallTo call115() => (label: say('Gọi 115', 'Call 115'), phone: '115');
CallTo callHealth() => (label: say('Gọi Trung tâm Y tế', 'Call the medical center'), phone: IslandNumbers.medical);
CallTo callBorderGuard() => (label: say('Gọi Đồn Biên phòng', 'Call the border guard'), phone: IslandNumbers.borderGuard);

/// Chữ trên nút, nói rõ bấm vào thì tới đâu.
String routeLabel(String route) {
  final uri = Uri.parse(route);
  final id = uri.pathSegments.length > 1 ? uri.pathSegments[1] : '';
  switch (uri.path) {
    case '/booking':
      return switch (uri.queryParameters['seg']) {
        'stay' => say('Xem nơi ở', 'See stays'),
        'eat' => say('Xem quán ăn', 'See places to eat'),
        'tour' => say('Xem tour', 'See tours'),
        'bike' => say('Xem chỗ thuê xe', 'See rentals'),
        _ => say('Xem lịch tàu', 'See ferry times'),
      };
    case '/map':
      final point = mapPoints.where((p) => p.id == uri.queryParameters['point']).firstOrNull;
      return point == null ? say('Mở bản đồ', 'Open the map') : say('Chỉ đường trên bản đồ', 'Show on the map');
    case '/home':
      return say('Xem ở Trang chủ', 'See on Home');
    case '/sights':
      return say('Xem mọi điểm đến', 'See all sights');
    case '/handbook':
      return say('Mở Cẩm nang', 'Open the handbook');
    case '/specialties':
      return say('Xem đặc sản', 'See local products');
    case '/itinerary':
      return say('Xem lịch trình', 'See itineraries');
    case '/trip/edit':
      return say('Xếp lịch cho tôi', 'Plan my trip');
    case '/trip/money':
      return say('Mở sổ chia tiền', 'Open shared expenses');
    case '/listen':
      return say('Mở danh sách bài nghe', 'Open the audio list');
    case '/help':
      return say('Mở trang Trợ giúp', 'Open Help');
    case '/privacy':
      return say('Xem Quyền riêng tư', 'See Privacy');
    case '/account':
      return say('Mở tab Cá nhân', 'Open the Profile tab');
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
