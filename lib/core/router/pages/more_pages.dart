import '../../../features/account/screens/profile_screen.dart';
import '../../../features/auth/screens/login_screen.dart';
import '../../../features/handbook/screens/handbook_screen.dart';
import '../../../features/help/screens/help_screen.dart';
import '../../../features/itinerary/screens/itinerary_detail_screen.dart';
import '../../../features/legal/screens/credits_screen.dart';
import '../../../features/legal/screens/policy_screen.dart';
import '../../../features/passport/data/keepsake.dart';
import '../../../features/passport/screens/keepsake_screen.dart';
import '../../../features/passport/screens/passport_screen.dart';
import '../../../features/reviews/screens/review_screen.dart';
import '../../../features/sights/screens/sight_panorama_screen.dart';
import '../../../features/specialty/screens/specialty_screen.dart';
import '../../../features/trip/screens/trip_edit_screen.dart';
import '../../../features/trip/screens/trip_ferries_screen.dart';
import '../../../features/trip/screens/trip_money_screen.dart';
import '../../../features/trip/screens/trip_screen.dart';
import '../../../features/trip/screens/trip_share_screen.dart';
import '../later_pages.dart';

/// Các trang khách mở thêm từ năm tab.
/// Chỉ app_router.dart nhập file này, và nhập kiểu "deferred": nhập ở nơi khác thì phần này quay lại gói đầu.
final pages = <String, PageMaker>{
  '/review/:id': (s) => ReviewScreen(placeId: s.pathParameters['id']!, code: s.uri.queryParameters['ma'] ?? ''),
  '/sight/:id/360': (s) => SightPanoramaScreen(id: s.pathParameters['id']!),
  '/itinerary/:id': (s) => ItineraryDetailScreen(itineraryId: s.pathParameters['id']!),
  '/trip': (_) => const TripScreen(),
  '/trip/ferries': (_) => const TripFerriesScreen(),
  '/trip/edit': (s) => TripEditScreen(query: s.uri.queryParameters),
  '/trip/share': (_) => const TripShareScreen(),
  '/trip/join': (s) => TripJoinScreen(code: s.uri.queryParameters['d'] ?? ''),
  '/trip/money': (_) => const TripMoneyScreen(),
  '/specialties': (_) => const SpecialtyScreen(),
  '/passport': (_) => const PassportScreen(),
  for (final kind in KeepsakeKind.values) '/passport/${kind.name}': (_) => KeepsakeScreen(kind: kind),
  '/handbook': (_) => const HandbookScreen(),
  '/help': (_) => const HelpScreen(),
  '/privacy': (_) => const PolicyScreen(),
  '/terms': (_) => const PolicyScreen(terms: true),
  '/credits': (s) => CreditsScreen(of: s.uri.queryParameters['of']),
  '/login': (_) => const LoginScreen(),
  '/profile': (_) => const ProfileScreen(),
};
