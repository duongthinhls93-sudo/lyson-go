import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../features/booking/data/places.dart';
import '../../features/booking/screens/booking_screen.dart';
import '../../features/listen/data/audio_guides.dart';
import '../../features/map/data/map_focus.dart';
import '../data/spots.dart';

/// Mở một địa chỉ trong app ghi dạng chữ, dùng cho trợ lý và trang Trợ giúp.
/// Hiểu thêm: /booking?seg=stay&island=small, /map?layer=util, /map?point=sight_cang,
/// /map?list=stay&island=small (đúng những nơi tab Dịch vụ đang có trong mục đó), và trang web ngoài (https).
void openAppRoute(BuildContext context, String route) {
  final uri = Uri.parse(route);
  if (uri.scheme == 'https') {
    launchUrl(uri.removeFragment(), mode: LaunchMode.externalApplication);
    return;
  }
  final seg = uri.queryParameters['seg'];
  final small = switch (uri.queryParameters['island']) { 'small' => true, 'main' => false, _ => null };
  const tabs = ['/home', '/map', '/booking', '/itinerary', '/account'];
  if (uri.path == '/booking' && seg != null) {
    BookingScreen.open(context, seg, smallIsland: small);
  } else if (uri.path == '/map' && uri.hasQuery) {
    if (uri.queryParameters['layer'] case final layer?) MapFocus.layer.value = layer;
    if (uri.queryParameters['list'] case final category?) {
      MapFocus.picked.value = PickedPlaces(category: category, smallIsland: small, placeIds: [
        for (final p in allPlaces)
          if (p.category == category &&
              (small == null || Spot(place: p, point: pointOf(p.id)).isOn(smallIsland: small)))
            p.id,
      ]);
    }
    if (uri.queryParameters['point'] case final point?) MapFocus.pointId.value = point;
    context.go('/map');
  } else if (tabs.contains(uri.path)) {
    context.go(route);
  } else {
    // Trang nghe chỉ phát khi biết là mở từ trong app.
    context.push(route, extra: uri.path.startsWith('/listen/') ? listenFromApp : null);
  }
}
