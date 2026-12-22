import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/map/screens/map_screen.dart';
import '../../features/booking/screens/booking_screen.dart';
import '../../features/itinerary/screens/itinerary_screen.dart';
import '../../features/account/screens/account_screen.dart';
import '../../features/detail/screens/homestay_detail_screen.dart';
import '../../features/detail/screens/food_detail_screen.dart';
import '../../features/detail/screens/tour_detail_screen.dart';
import '../../features/booking/screens/place_detail_screen.dart';
import '../../features/chat/screens/chat_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/admin/screens/admin_dashboard.dart';
import '../../features/ferry/screens/ferry_screen.dart';
import '../../features/home/screens/search_screen.dart';
import '../../features/itinerary/screens/itinerary_detail_screen.dart';
import '../../features/handbook/screens/handbook_screen.dart';
import '../widgets/app_shell.dart';
import '../../features/sights/screens/sight_detail_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(navigationShell: shell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/map', builder: (_, __) => const MapScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/booking', builder: (_, __) => const BookingScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/itinerary', builder: (_, __) => const ItineraryScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/account', builder: (_, __) => const AccountScreen()),
        ]),
      ],
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/homestay/:id',
      builder: (_, state) => HomestayDetailScreen(
        id: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/food/:id',
      builder: (_, state) => FoodDetailScreen(
        id: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/tour/:id',
      builder: (_, state) => TourDetailScreen(
        id: state.pathParameters['id']!,
      ),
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
      path: '/sight/:id',
      builder: (_, state) => SightDetailScreen(
        id: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/ferry',
      builder: (_, __) => const FerryScreen(),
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
      path: '/handbook',
      builder: (_, __) => const HandbookScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/chat',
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
  ],
);
