import '../../../features/listen/data/audio_guides.dart';
import '../../../features/listen/screens/listen_list_screen.dart';
import '../../../features/listen/screens/listen_screen.dart';
import '../../../features/listen/screens/scan_screen.dart';
import '../later_pages.dart';

/// Nghe thuyết minh và quét mã.
/// Chỉ app_router.dart nhập file này, và nhập kiểu "deferred": nhập ở nơi khác thì phần này quay lại gói đầu.
final pages = <String, PageMaker>{
  '/listen': (_) => const ListenListScreen(),
  '/listen/:id': (s) => ListenScreen(sightId: s.pathParameters['id']!, fromApp: s.extra == listenFromApp),
  '/scan': (_) => const ScanScreen(),
};
