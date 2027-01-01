import '../../../features/map/screens/map_screen.dart';
import '../later_pages.dart';

/// Bản đồ.
/// Chỉ app_router.dart nhập file này, và nhập kiểu "deferred": nhập ở nơi khác thì phần này quay lại gói đầu.
final pages = <String, PageMaker>{'/map': (_) => const MapScreen()};
