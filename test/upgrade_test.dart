import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lyson_go/core/router/app_router.dart';
import 'package:lyson_go/core/services/language.dart';
import 'package:lyson_go/core/services/search_keyword.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/core/widgets/empty_view.dart';
import 'package:lyson_go/features/account/screens/account_screen.dart';
import 'package:lyson_go/features/booking/data/places.dart';
import 'package:lyson_go/features/booking/screens/booking_screen.dart';
import 'package:lyson_go/features/booking/screens/place_detail_screen.dart';
import 'package:lyson_go/features/booking/widgets/place_card.dart';
import 'package:lyson_go/features/booking/widgets/place_facts.dart';
import 'package:lyson_go/features/home/screens/search_screen.dart';
import 'package:lyson_go/features/home/widgets/today_strip.dart';
import 'package:lyson_go/features/home/widgets/weather_card.dart';
import 'package:lyson_go/features/sights/screens/sight_list_screen.dart';
import 'package:lyson_go/features/trip/data/trip_plan.dart';
import 'package:lyson_go/features/account/widgets/sos.dart';
import 'package:lyson_go/features/trip/screens/trip_ferries_screen.dart';
import 'package:lyson_go/features/trip/screens/trip_screen.dart';
import 'package:lyson_go/features/trip/widgets/trip_view.dart';
import 'package:lyson_go/features/trip/screens/trip_share_screen.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:lyson_go/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void _size(WidgetTester t, Size size) {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

Widget _app(Widget screen, {double scale = 1}) => MaterialApp.router(
      theme: AppTheme.light,
      routerConfig: GoRouter(routes: [
        GoRoute(path: '/', builder: (_, __) => Scaffold(body: screen)),
        GoRoute(path: '/chat', builder: (_, __) => const Text('trang trợ lý')),
        GoRoute(path: '/map', builder: (_, __) => const Text('trang bản đồ')),
        GoRoute(path: '/sights', builder: (_, __) => const Text('trang điểm đến')),
        GoRoute(path: '/trip/edit', builder: (_, __) => const Text('trang lập chuyến')),
      ]),
      builder: (context, c) =>
          MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: c!),
    );

void main() {
  setUpAll(() => Future.wait(laterPages.map((g) => g.load())));
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    final loader = FontLoader(AppTheme.fontFamily);
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      loader.addFont(Future.value(ByteData.sublistView(File('assets/fonts/BeVietnamPro-$w.ttf').readAsBytesSync())));
    }
    await loader.load();
  });
  setUp(() {
    AppLanguage.useEnglish(false);
    TripStore.instance.clear();
    StorageService.remove('weather_cache_v1');
  });
  tearDown(() => AppLanguage.useEnglish(false));

  testWidgets('không có nút nổi che nội dung; dòng Hỏi trợ lý có ở Trang chủ, Chuyến đi, Tìm kiếm và Cài đặt', (t) async {
    _size(t, const Size(360, 3200));
    await t.pumpWidget(const LySonGoApp());
    await t.pump(const Duration(seconds: 1));
    final ask = find.text('Hỏi trợ lý');
    expect(ask, findsOneWidget);
    for (final tab in ['Chuyến đi', 'Hành trình', 'Cá nhân', 'Trang chủ']) {
      await t.tap(find.text(tab).last);
      await t.pump(const Duration(milliseconds: 700));
      if (tab == 'Cá nhân') {
        await t.tap(find.byTooltip('Cài đặt'));
        await t.pump();
        await t.pump(const Duration(milliseconds: 700));
        expect(ask, findsOneWidget, reason: 'Cài đặt');
        await t.tap(find.byTooltip('Quay lại'));
        await t.pump();
        await t.pump(const Duration(milliseconds: 700));
      } else {
        expect(ask, findsOneWidget, reason: tab);
      }
      expect(find.byType(FloatingActionButton), findsNothing, reason: tab);
    }
    appRouter.push('/search');
    await t.pump();
    await t.pump(const Duration(milliseconds: 700));
    await t.tap(ask);
    await t.pump();
    await t.pump(const Duration(milliseconds: 700));
    expect(find.text('Trợ lý Lý Sơn'), findsWidgets);
    appRouter.go('/home');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 1));
  });

  testWidgets('ô tìm trên bản đồ không có khung lồng khung; các ô nhập khác cùng một kiểu khung', (t) async {
    _size(t, const Size(390, 844));
    await t.pumpWidget(const LySonGoApp());
    await t.pump(const Duration(seconds: 1));
    InputDecoration shown() => t.widget<InputDecorator>(find.byType(InputDecorator).first).decoration;
    for (final (path, framed) in [('/map', false), ('/booking', true), ('/search', true), ('/chat', true), ('/trip/money', true)]) {
      appRouter.go(path);
      await t.pump();
      await t.pump(const Duration(milliseconds: 700));
      if (path == '/booking') {
        await t.tap(find.text('Chỗ ở').last);
        await t.pump(const Duration(milliseconds: 700));
      }
      expect(shown().enabledBorder, framed ? const OutlineInputBorder(borderRadius: AppCard.radius, borderSide: AppCard.line) : InputBorder.none,
          reason: path);
      expect(shown().border?.borderSide == BorderSide.none, !framed, reason: path);
    }
    appRouter.go('/home');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 1));
  });

  testWidgets('chưa đăng nhập: trang Tài khoản nói rõ và có nút Đăng nhập', (t) async {
    _size(t, const Size(320, 568));
    await t.pumpWidget(const LySonGoApp());
    await t.pump(const Duration(seconds: 1));
    appRouter.push('/profile');
    await t.pump();
    await t.pump(const Duration(milliseconds: 700));
    expect(find.text('Bạn chưa đăng nhập'), findsOneWidget);
    await t.tap(find.text('Đăng nhập').last);
    await t.pump();
    await t.pump(const Duration(milliseconds: 700));
    expect(find.text('Giữ dữ liệu khi đổi máy'), findsOneWidget);
    appRouter.go('/home');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 1));
  });

  testWidgets('dải gió, sóng, mặt trời: máy hẹp thì hình nằm trên số, máy rộng thì cùng hàng', (t) async {
    final client = MockClient((q) async => http.Response(
        q.url.path.contains('marine')
            ? '{"current":{"wave_height":0.7},"daily":{"wave_height_max":[0.7]}}'
            : '{"current":{"temperature_2m":26.0,"wind_speed_10m":1.5,"wind_direction_10m":306,"weather_code":0,"is_day":1},'
                '"daily":{"temperature_2m_max":[27.6],"temperature_2m_min":[25.6]}}',
        200));
    for (final (width, stacked) in [(320.0, true), (360.0, true), (390.0, false), (430.0, false)]) {
      _size(t, Size(width, 400));
      await http.runWithClient(() async {
        await t.pumpWidget(_app(Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18), child: Column(children: [TodayStrip(key: ValueKey(width))]))));
        await t.pump(const Duration(milliseconds: 100));
      }, () => client);
      final icon = t.getRect(find.byIcon(LucideIcons.waves)), value = t.getRect(find.text('0,7 m'));
      expect(icon.bottom <= value.top, stacked, reason: '$width');
      // Số của ô này không chạm hình của ô bên.
      if (!stacked) expect(t.getRect(find.byIcon(LucideIcons.sunrise)).left - value.right, greaterThan(6));
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    }
  });

  for (final english in [false, true]) {
    testWidgets('số khẩn cấp thấy ngay khi mở Cá nhân trên máy nhỏ, tiếng Anh: $english', (t) async {
      AppLanguage.useEnglish(english);
      _size(t, const Size(320, 568));
      await t.pumpWidget(_app(const AccountScreen()));
      await t.pump(const Duration(seconds: 1));
      // Nút SOS nằm ngay hàng tên trang, không phải cuộn.
      final semantics = t.ensureSemantics();
      await t.pump();
      expect(find.bySemanticsLabel(say('Gọi số khẩn cấp', 'Emergency numbers')), findsOneWidget);
      semantics.dispose();
      final sos = t.getRect(find.byType(SosButton));
      expect((sos.bottom < 90, sos.height >= 44), (true, true));
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(minutes: 1));
    });

    testWidgets('sắp xếp gọn trong một nút, ghi rõ đang xếp theo gì, tiếng Anh: $english', (t) async {
      AppLanguage.useEnglish(english);
      _size(t, const Size(320, 9000));
      BookingScreen.requestedSegment.value = 'bike';
      await t.pumpWidget(_app(const BookingScreen()));
      await t.pump();
      expect(find.text(say('Tên A–Z', 'Name A–Z')), findsOneWidget);
      expect(find.text(say('Giá thấp trước', 'Lowest price')), findsNothing);
      final semantics = t.ensureSemantics();
      await t.pump();
      final sort = t.getSemantics(find.text(say('Tên A–Z', 'Name A–Z')));
      expect((sort.hasFlag(SemanticsFlag.isButton), sort.getSemanticsData().hasAction(SemanticsAction.tap)), (true, true));
      semantics.dispose();
      await t.tap(find.byTooltip(say('Sắp xếp', 'Sort')));
      await t.pumpAndSettle();
      // Không nơi nào trong nhóm này có vị trí thì không mời xếp theo khoảng cách.
      final near = allPlaces.any((p) => p.category == 'bike' && pointOf(p.id) != null);
      expect(find.text(say('Gần nhất', 'Nearest')), near ? findsOneWidget : findsNothing);
      await t.tap(find.text(say('Giá thấp trước', 'Lowest price')));
      await t.pumpAndSettle();
      expect(find.text(say('Giá thấp trước', 'Lowest price')), findsOneWidget);
      final prices = [
        for (final c in t.widgetList<PlaceCard>(find.byType(PlaceCard)))
          if (c.place.minPrice case final v?) v,
      ];
      expect(prices, [...prices]..sort());
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('trang chi tiết: nút gọi và chỉ đường nằm ở thanh dưới, không có gì để bấm thì không có thanh', (t) async {
    _size(t, const Size(320, 640));
    final reachable = allPlaces.firstWhere(PlaceActions.any);
    final none = allPlaces.firstWhere((p) => !PlaceActions.any(p));
    for (final (p, bar) in [(reachable, true), (none, false)]) {
      await t.pumpWidget(_app(PlaceDetailScreen(placeId: p.id), scale: 1.3));
      await t.pump();
      expect(find.byType(PlaceActions), bar ? findsOneWidget : findsNothing, reason: p.id);
      if (bar) expect(t.getRect(find.byType(PlaceActions)).bottom, greaterThan(600));
      expect(find.text(p.shownPrice), findsOneWidget);
      expect(t.takeException(), isNull, reason: p.id);
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets('trang trống nói rõ vì sao và có nút đi tiếp', (t) async {
    _size(t, const Size(320, 640));
    SearchKeyword.text.value = 'zzzz';
    addTearDown(() => SearchKeyword.text.value = '');
    for (final (screen, title, button, next) in [
      (const SightListScreen(savedOnly: true), 'Bạn chưa lưu địa điểm nào', 'Xem điểm đến', 'trang điểm đến'),
      (const TripScreen(), 'Lập chuyến đi của bạn', 'Lập chuyến đi', 'trang lập chuyến'),
      (const TripFerriesScreen(), 'Lập chuyến đi của bạn', 'Lập chuyến đi', 'trang lập chuyến'),
      (const TripShareScreen(), 'Bạn chưa lập chuyến đi nào', 'Lập chuyến đi', 'trang lập chuyến'),
      (const SearchScreen(), 'Không tìm thấy kết quả', 'Hỏi trợ lý', 'trang trợ lý'),
    ]) {
      await t.pumpWidget(_app(screen, scale: 1.3));
      await t.pump(const Duration(milliseconds: 400));
      final place = title == 'Lập chuyến đi của bạn' ? find.byType(TripInvite) : find.byType(EmptyView);
      expect(find.descendant(of: place, matching: find.text(title)), findsOneWidget);
      expect(t.takeException(), isNull, reason: title);
      await t.tap(find.widgetWithText(ElevatedButton, button));
      await t.pumpAndSettle();
      expect(find.text(next), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    }
  });

  for (final (name, wind, wave) in [('biển êm', 1.54, 0.72), ('sóng gió lớn', 12.0, 2.6)]) {
    testWidgets('thẻ thời tiết: $name, máy hẹp và chữ to không tràn', (t) async {
      _size(t, const Size(320, 1200));
      final client = MockClient((q) async => http.Response(
          q.url.path.contains('marine')
              ? '{"current":{"wave_height":$wave},"daily":{"wave_height_max":[$wave]}}'
              : '{"current":{"temperature_2m":26.0,"wind_speed_10m":$wind,"wind_direction_10m":306,"weather_code":0,"is_day":1},'
                  '"daily":{"temperature_2m_max":[27.6],"temperature_2m_min":[25.6]}}',
          200));
      for (final english in [false, true]) {
        AppLanguage.useEnglish(english);
        await http.runWithClient(() async {
          await t.pumpWidget(_app(SingleChildScrollView(child: WeatherCard(key: ValueKey(english))), scale: 1.6));
          await t.pump(const Duration(milliseconds: 100));
        }, () => client);
        expect(find.text('26°C'), findsOneWidget);
        expect(find.text(say('26° đến 28° trong ngày', '26° to 28° today')), findsOneWidget);
        expect(find.textContaining(say('Sóng gió lớn', 'Rough sea')), wave > 2 ? findsOneWidget : findsNothing);
        expect(t.takeException(), isNull);
        await t.pumpWidget(const SizedBox());
      }
    });
  }
}
