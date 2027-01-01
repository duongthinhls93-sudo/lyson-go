import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/map/screens/map_screen.dart';
import '../../features/booking/screens/booking_screen.dart';
import '../../features/itinerary/screens/itinerary_screen.dart';
import '../../features/account/screens/alerts_screen.dart';
import '../../features/account/screens/settings_screen.dart';
import '../../features/account/screens/account_screen.dart';
import '../../features/booking/screens/place_detail_screen.dart';
import '../../features/chat/screens/chat_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/admin/screens/admin_dashboard.dart';
import '../../features/account/screens/profile_screen.dart';
import '../../features/admin/screens/admin_people_screen.dart';
import '../../features/admin/screens/admin_push_screen.dart';
import '../../features/admin/screens/admin_info_screen.dart';
import '../../features/admin/screens/admin_features_screen.dart';
import '../../features/admin/screens/admin_plans_screen.dart';
import '../services/app_settings.dart';
import '../../features/admin/screens/admin_partners_screen.dart';
import '../../features/admin/screens/admin_place_screen.dart';
import '../../features/admin/screens/admin_places_screen.dart';
import '../../features/admin/screens/admin_reviews_screen.dart';
import '../../features/admin/screens/map_points_screen.dart';
import '../../features/partner/screens/partner_screen.dart';
import '../../features/home/screens/search_screen.dart';
import '../../features/itinerary/screens/itinerary_detail_screen.dart';
import '../../features/handbook/screens/handbook_screen.dart';
import '../../features/legal/screens/credits_screen.dart';
import '../../features/legal/screens/policy_screen.dart';
import '../../features/help/screens/help_screen.dart';
import '../widgets/app_shell.dart';
import 'browser_back.dart';
import '../../features/sights/data/sights.dart';
import '../../features/sights/screens/sight_detail_screen.dart';
import '../../features/sights/screens/sight_panorama_screen.dart';
import '../../features/sights/screens/sight_list_screen.dart';
import '../widgets/not_found_view.dart';
import '../../features/listen/screens/listen_list_screen.dart';
import '../../features/listen/data/audio_guides.dart';
import '../../features/listen/screens/listen_screen.dart';
import '../../features/listen/screens/scan_screen.dart';
import '../../features/passport/data/keepsake.dart';
import '../../features/passport/screens/keepsake_screen.dart';
import '../../features/passport/screens/passport_screen.dart';
import '../../features/reviews/screens/review_screen.dart';
import '../../features/trip/screens/trip_edit_screen.dart';
import '../../features/specialty/screens/specialty_screen.dart';
import '../../features/trip/screens/trip_ferries_screen.dart';
import '../../features/trip/screens/trip_money_screen.dart';
import '../../features/trip/screens/trip_screen.dart';
import '../../features/trip/screens/trip_share_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _openRoutes = OpenRoutes();

/// Bộ chia trang của app, đã nối với nút Back của trình duyệt.
final appRouterConfig = RouterConfig<Object>(
  routerDelegate: appRouter.routerDelegate,
  routeInformationParser: appRouter.routeInformationParser,
  routeInformationProvider: BrowserBack(appRouter.routeInformationProvider, root: _rootNavigatorKey, open: _openRoutes),
  backButtonDispatcher: appRouter.backButtonDispatcher,
);

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  observers: [_openRoutes.observer()],
  initialLocation: '/home',
  errorBuilder: (_, __) => const NotFoundView(),
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(navigationShell: shell),
      branches: [
        StatefulShellBranch(observers: [_openRoutes.observer()], routes: [
          GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
        ]),
        StatefulShellBranch(observers: [_openRoutes.observer()], routes: [
          GoRoute(path: '/map', builder: (_, __) => const MapScreen()),
        ]),
        StatefulShellBranch(observers: [_openRoutes.observer()], routes: [
          GoRoute(path: '/booking', builder: (_, __) => const BookingScreen()),
        ]),
        StatefulShellBranch(observers: [_openRoutes.observer()], routes: [
          GoRoute(path: '/itinerary', builder: (_, __) => const ItineraryScreen()),
        ]),
        StatefulShellBranch(observers: [_openRoutes.observer()], routes: [
          GoRoute(path: '/account', builder: (_, __) => const AccountScreen()),
        ]),
      ],
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/place/:id',
      builder: (_, state) => PlaceDetailScreen(
        placeId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/review/:id',
      builder: (_, state) => ReviewScreen(
        placeId: state.pathParameters['id']!,
        code: state.uri.queryParameters['ma'] ?? '',
      ),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/sight/:id',
      builder: (_, state) => SightDetailScreen(
        id: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/sight/:id/360',
      // Nơi chưa có ảnh 360° thì về trang của nơi đó.
      redirect: (_, state) => sightById(state.pathParameters['id']!)?.panorama == null || !featureOn(AppFeature.panorama) ? '/sight/${state.pathParameters['id']}' : null,
      builder: (_, state) => SightPanoramaScreen(id: state.pathParameters['id']!),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/sights',
      builder: (_, __) => const SightListScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/settings',
      builder: (_, __) => const SettingsScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/alerts',
      builder: (_, __) => const AlertsScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/saved',
      builder: (_, __) => const SightListScreen(savedOnly: true),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/listen',
      builder: (_, __) => const ListenListScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/listen/:id',
      builder: (_, state) => ListenScreen(
        sightId: state.pathParameters['id']!,
        fromApp: state.extra == listenFromApp,
      ),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/scan',
      builder: (_, __) => const ScanScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/ferry',
      // Địa chỉ cũ, còn dùng trong thông báo đẩy: mở mục Lịch tàu ở tab Dịch vụ.
      redirect: (_, __) {
        Future.microtask(() => BookingScreen.requestedSegment.value = 'tau');
        return '/booking';
      },
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/search',
      builder: (_, __) => const SearchScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/itinerary/:id',
      builder: (_, state) => ItineraryDetailScreen(
        itineraryId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/trip',
      builder: (_, __) => const TripScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/trip/ferries',
      builder: (_, __) => const TripFerriesScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/trip/edit',
      builder: (_, state) => TripEditScreen(query: state.uri.queryParameters),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/trip/share',
      builder: (_, __) => const TripShareScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/trip/join',
      builder: (_, state) => TripJoinScreen(code: state.uri.queryParameters['d'] ?? ''),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/trip/money',
      builder: (_, __) => const TripMoneyScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/specialties',
      builder: (_, __) => const SpecialtyScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/passport',
      builder: (_, __) => const PassportScreen(),
    ),
    for (final kind in KeepsakeKind.values)
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/passport/${kind.name}',
        builder: (_, __) => KeepsakeScreen(kind: kind),
      ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/handbook',
      builder: (_, __) => const HandbookScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/help',
      builder: (_, __) => const HelpScreen(),
    ),
    // Đường dẫn cố định, để gửi cho khách và khai báo với Google.
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/privacy',
      builder: (_, __) => const PolicyScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/terms',
      builder: (_, __) => const PolicyScreen(terms: true),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/credits',
      builder: (_, s) => CreditsScreen(of: s.uri.queryParameters['of']),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/chat',
      // Chủ app đang tắt trợ lý: đường dẫn cũ về Trang chủ.
      redirect: (_, __) => featureOn(AppFeature.assistant) ? null : '/home',
      builder: (_, __) => const ChatScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/login',
      builder: (_, __) => const LoginScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/admin',
      builder: (_, __) => const AdminDashboard(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/profile',
      builder: (_, __) => const ProfileScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/admin/people',
      builder: (_, __) => const AdminPeopleScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/admin/push',
      builder: (_, __) => const AdminPushScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/admin/info',
      builder: (_, __) => const AdminInfoScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/admin/features',
      builder: (_, __) => const AdminFeaturesScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/admin/plans',
      builder: (_, __) => const AdminPlansScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/admin/map',
      builder: (_, __) => const MapPointsScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/admin/partners',
      builder: (_, __) => const AdminPartnersScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/admin/places',
      builder: (_, s) => AdminPlacesScreen(category: s.uri.queryParameters['loai']),
    ),
    ...AdminPlaceScreen.routes(_rootNavigatorKey),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/admin/reviews',
      builder: (_, __) => const AdminReviewsScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/partner',
      builder: (_, __) => const PartnerScreen(),
    ),
  ],
);
