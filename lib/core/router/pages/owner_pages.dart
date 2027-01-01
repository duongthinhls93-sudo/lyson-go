import 'dart:async';
import '../../../features/admin/screens/admin_dashboard.dart';
import '../../../features/admin/screens/admin_people_screen.dart';
import '../../../features/admin/screens/admin_push_screen.dart';
import '../../../features/admin/screens/admin_info_screen.dart';
import '../../../features/admin/screens/admin_features_screen.dart';
import '../../../features/admin/screens/admin_plans_screen.dart';
import '../../../features/admin/screens/admin_partners_screen.dart';
import '../../../features/admin/screens/admin_place_screen.dart';
import '../../../features/admin/screens/admin_places_screen.dart';
import '../../../features/admin/screens/admin_reviews_screen.dart';
import '../../../features/admin/screens/map_points_screen.dart';
import '../../../features/partner/screens/partner_screen.dart';
import '../later_pages.dart';

/// Trang của chủ app và cơ sở dịch vụ: khách không cần, nên không tải sẵn.
/// Chỉ app_router.dart nhập file này, và nhập kiểu "deferred": nhập ở nơi khác thì phần này quay lại gói đầu.
final pages = <String, PageMaker>{
  '/admin': (_) => const AdminDashboard(),
  '/admin/people': (_) => const AdminPeopleScreen(),
  '/admin/push': (_) => const AdminPushScreen(),
  '/admin/info': (_) => const AdminInfoScreen(),
  '/admin/features': (_) => const AdminFeaturesScreen(),
  '/admin/plans': (_) => const AdminPlansScreen(),
  '/admin/map': (_) => const MapPointsScreen(),
  '/admin/partners': (_) => const AdminPartnersScreen(),
  '/admin/places': (s) => AdminPlacesScreen(category: s.uri.queryParameters['loai']),
  '/admin/place': AdminPlaceScreen.of,
  '/admin/place/pin': AdminPlaceScreen.pinOf,
  '/admin/reviews': (_) => const AdminReviewsScreen(),
  '/partner': (_) => const PartnerScreen(),
};

/// Rời trang sửa cơ sở: còn chữ chưa lưu thì hỏi lại.
FutureOr<bool> mayLeavePlace() => AdminPlaceScreen.mayLeave();
