import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../features/booking/screens/booking_screen.dart';
import '../../features/map/data/map_focus.dart';

/// Mở một địa chỉ trong app ghi dạng chữ, dùng cho trợ lý và trang Trợ giúp.
/// Hiểu thêm: /booking?seg=tau, /map?layer=util, /map?point=sight_cang.
void openAppRoute(BuildContext context, String route) {
  final uri = Uri.parse(route);
  final seg = uri.queryParameters['seg'];
  const tabs = ['/home', '/map', '/booking', '/itinerary', '/account'];
  if (uri.path == '/booking' && seg != null) {
    BookingScreen.open(context, seg);
  } else if (uri.path == '/map' && uri.hasQuery) {
    if (uri.queryParameters['layer'] case final layer?) MapFocus.layer.value = layer;
    if (uri.queryParameters['point'] case final point?) MapFocus.pointId.value = point;
    context.go('/map');
  } else if (tabs.contains(uri.path)) {
    context.go(route);
  } else {
    context.push(route);
  }
}
