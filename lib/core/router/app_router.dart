import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/booking/screens/booking_screen.dart';
import '../../features/itinerary/screens/itinerary_screen.dart';
import '../../features/account/screens/alerts_screen.dart';
import '../../features/account/screens/settings_screen.dart';
import '../../features/account/screens/account_screen.dart';
import '../../features/booking/screens/place_detail_screen.dart';
import '../services/app_settings.dart';
import '../../features/home/screens/search_screen.dart';
import '../widgets/app_shell.dart';
import 'browser_back.dart';
import 'later_pages.dart';
import 'pages/chat_pages.dart' deferred as chat;
import 'pages/listen_pages.dart' deferred as listen;
import 'pages/map_pages.dart' deferred as map;
import 'pages/more_pages.dart' deferred as more;
import 'pages/owner_pages.dart' deferred as owner;
import '../../features/sights/data/sights.dart';
import '../../features/sights/screens/sight_detail_screen.dart';
import '../../features/sights/screens/sight_list_screen.dart';
import '../widgets/not_found_view.dart';
import '../../features/passport/data/keepsake.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _openRoutes = OpenRoutes();

// Các trang không kèm trong phần tải đầu tiên.
final mapPages = LaterPages(map.loadLibrary, () => map.pages);
final morePages = LaterPages(more.loadLibrary, () => more.pages);
final listenPages = LaterPages(listen.loadLibrary, () => listen.pages);
final chatPages = LaterPages(chat.loadLibrary, () => chat.pages);
final ownerPages = LaterPages(owner.loadLibrary, () => owner.pages);
final laterPages = [mapPages, morePages, listenPages, chatPages, ownerPages];

GoRouterWidgetBuilder _make(String path, LaterPages group) =>
    (_, state) => LaterPage(group, (_) => group.at(path)(state));

GoRoute _later(String path, LaterPages group, {GoRouterRedirect? redirect, ExitCallback? onExit}) => GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: path,
      redirect: redirect,
      onExit: onExit,
      builder: _make(path, group),
    );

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
        StatefulShellBranch(observers: [
          _openRoutes.observer()
        ], routes: [
          GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
        ]),
        StatefulShellBranch(observers: [
          _openRoutes.observer()
        ], routes: [
          GoRoute(path: '/map', builder: _make('/map', mapPages)),
        ]),
        StatefulShellBranch(observers: [
          _openRoutes.observer()
        ], routes: [
          GoRoute(path: '/booking', builder: (_, __) => const BookingScreen()),
        ]),
        StatefulShellBranch(observers: [
          _openRoutes.observer()
        ], routes: [
          GoRoute(path: '/itinerary', builder: (_, __) => const ItineraryScreen()),
        ]),
        StatefulShellBranch(observers: [
          _openRoutes.observer()
        ], routes: [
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
    _later('/review/:id', morePages),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/sight/:id',
      builder: (_, state) => SightDetailScreen(
        id: state.pathParameters['id']!,
      ),
    ),
    _later(
      '/sight/:id/360', morePages,
      // Nơi chưa có ảnh 360° thì về trang của nơi đó.
      redirect: (_, state) =>
          sightById(state.pathParameters['id']!)?.panorama == null || !featureOn(AppFeature.panorama)
              ? '/sight/${state.pathParameters['id']}'
              : null,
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
    _later('/listen', listenPages),
    _later('/listen/:id', listenPages),
    _later('/scan', listenPages),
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
    _later('/itinerary/:id', morePages),
    _later('/trip', morePages),
    _later('/trip/ferries', morePages),
    _later('/trip/edit', morePages),
    _later('/trip/share', morePages),
    _later('/trip/join', morePages),
    _later('/trip/money', morePages),
    _later('/specialties', morePages),
    _later('/passport', morePages),
    for (final kind in KeepsakeKind.values) _later('/passport/${kind.name}', morePages),
    _later('/handbook', morePages),
    _later('/help', morePages),
    // Đường dẫn cố định, để gửi cho khách và khai báo với Google.
    _later('/privacy', morePages),
    _later('/terms', morePages),
    _later('/credits', morePages),
    _later(
      '/chat', chatPages,
      // Chủ app đang tắt trợ lý: đường dẫn cũ về Trang chủ.
      redirect: (_, __) => featureOn(AppFeature.assistant) ? null : '/home',
    ),
    _later('/login', morePages),
    _later('/admin', ownerPages),
    _later('/profile', morePages),
    _later('/admin/people', ownerPages),
    _later('/admin/push', ownerPages),
    _later('/admin/info', ownerPages),
    _later('/admin/features', ownerPages),
    _later('/admin/plans', ownerPages),
    _later('/admin/map', ownerPages),
    _later('/admin/partners', ownerPages),
    _later('/admin/places', ownerPages),
    _later('/admin/place', ownerPages, onExit: (_, __) => ownerPages.ready ? owner.mayLeavePlace() : true),
    _later('/admin/place/pin', ownerPages),
    _later('/admin/reviews', ownerPages),
    _later('/partner', ownerPages),
  ],
);
