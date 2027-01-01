// Quay lại khi chưa lưu, và vài lỗi nhỏ tìm thấy khi rà toàn app ngày 31/12/2026.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lyson_go/core/services/language.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/features/account/screens/account_screen.dart';
import 'package:lyson_go/features/admin/screens/map_points_screen.dart';
import 'package:lyson_go/features/booking/data/ferry_service.dart';
import 'package:lyson_go/features/booking/screens/booking_screen.dart';
import 'package:lyson_go/features/ferry/widgets/trip_card.dart';
import 'package:lyson_go/features/itinerary/screens/itinerary_screen.dart';
import 'package:lyson_go/features/sights/screens/sight_detail_screen.dart';
import 'package:lyson_go/features/trip/data/trip_money.dart';
import 'package:lyson_go/features/trip/data/trip_plan.dart';
import 'package:lyson_go/features/trip/screens/trip_edit_screen.dart';
import 'package:lyson_go/features/trip/screens/trip_money_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _now = DateTime(2027, 1, 10, 9);
const _calm = FerrySchedule(
    source: '',
    scrapedAt: '',
    seaStatus: SeaStatus(level: SeaLevel.ok, message: '', detail: '', updatedAt: ''),
    days: []);

/// Mở [page] từ một trang khác, để có chỗ mà quay lại.
Future<GoRouter> _open(WidgetTester t, Widget page, {Size size = const Size(360, 2400), double scale = 1}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, __) => const Scaffold(body: Text('trang trước'))),
    GoRoute(path: '/page', builder: (_, __) => page),
  ]);
  await t.pumpWidget(MaterialApp.router(
    theme: AppTheme.light,
    routerConfig: router,
    builder: (c, child) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
  ));
  router.push('/page');
  // Trang đang tải có vòng quay chạy mãi, nên không đợi tới lúc đứng yên.
  for (var i = 0; i < 6; i++) {
    await t.pump(const Duration(milliseconds: 200));
  }
  return router;
}

Future<void> _back(WidgetTester t) async {
  await t.binding.handlePopRoute();
  await t.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    for (final (family, prefix) in [(AppTheme.fontFamily, 'BeVietnamPro'), ('LySonSerif', 'LySonSerif')]) {
      final loader = FontLoader(family);
      for (final f in Directory('assets/fonts').listSync().whereType<File>()) {
        if (f.path.split('/').last.startsWith(prefix) && f.path.endsWith('.ttf')) {
          loader.addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
        }
      }
      await loader.load();
    }
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
    AppLanguage.useEnglish(false);
    TripStore.instance.clear();
  });
  tearDown(() => AppLanguage.useEnglish(false));

  testWidgets('sửa chuyến đi rồi bấm quay lại thì hỏi; chưa đổi gì hoặc đã lưu thì không hỏi', (t) async {
    TripStore.instance.save(TripPlan(start: DateTime(2027, 1, 12), days: 2));
    Widget edit() => TripEditScreen(key: UniqueKey(), schedule: _calm, now: () => _now);

    await _open(t, edit());
    await _back(t);
    expect(find.text('trang trước'), findsOneWidget);

    await _open(t, edit());
    await t.tap(find.byTooltip('Thêm số ngày'));
    await t.pumpAndSettle();
    await _back(t);
    expect(find.text('Bạn chưa bấm Lưu'), findsOneWidget);
    await t.tap(find.text('Ở lại'));
    await t.pumpAndSettle();
    expect(find.text('3 ngày 2 đêm'), findsWidgets);
    await _back(t);
    await t.tap(find.text('Bỏ thay đổi'));
    await t.pumpAndSettle();
    expect(find.text('trang trước'), findsOneWidget);
    expect(TripStore.instance.plan!.days, 2);

    await _open(t, edit());
    await t.tap(find.byTooltip('Thêm số ngày'));
    await t.pumpAndSettle();
    await t.tap(find.byType(ElevatedButton).last);
    await t.pumpAndSettle();
    expect(find.text('Bạn chưa bấm Lưu'), findsNothing);
    expect(TripStore.instance.plan!.days, 3);
  });

  testWidgets('chuyến mới sau chuyến đã đi xong không mang theo mã vé cũ', (t) async {
    TripStore.instance.save(TripPlan(start: DateTime(2026, 12, 1), days: 2, note: 'vé ABC123'));
    await _open(t, TripEditScreen(schedule: _calm, now: () => _now));
    await t.tap(find.byType(ElevatedButton).last);
    await t.pumpAndSettle();
    final plan = TripStore.instance.plan!;
    expect(plan.start.isAfter(_now), isTrue);
    expect(plan.note, isEmpty);
  });

  testWidgets('phiếu thêm điểm trên bản đồ: gõ dở mà quay lại thì hỏi', (t) async {
    await _open(t, const MapPointForm());
    await _back(t);
    expect(find.text('trang trước'), findsOneWidget);
    await _open(t, MapPointForm(key: UniqueKey()));
    await t.enterText(find.byType(TextField).first, 'ATM');
    await t.pump();
    await _back(t);
    expect(find.text('Bạn chưa bấm Lưu'), findsOneWidget);
  });

  testWidgets('cuộn đi rồi cuộn lại, hoặc xem tab Hành trình, vẫn ở đúng ngày đang xem', (t) async {
    TripStore.instance.save(TripPlan(start: DateTime(2027, 1, 12), days: 3));
    await _open(t, Scaffold(body: ItineraryScreen(schedule: _calm, now: () => _now)), size: const Size(360, 560));
    final list = find.byType(ListView).first;
    await t.scrollUntilVisible(find.text('Ngày 2'), 200,
        scrollable: find.descendant(of: list, matching: find.byType(Scrollable)).first);
    await t.tap(find.text('Ngày 2'));
    await t.pumpAndSettle();
    final day = find.textContaining('13/1/2027');
    expect(day, findsOneWidget);
    await t.drag(list, const Offset(0, -20000));
    await t.pumpAndSettle();
    expect(day, findsNothing);
    await t.drag(list, const Offset(0, 20000));
    await t.pumpAndSettle();
    expect(day, findsOneWidget);
    await t.tap(find.text('Hành trình'));
    await t.pumpAndSettle();
    await t.tap(find.text('Chuyến đi').first);
    await t.pumpAndSettle();
    expect(day, findsOneWidget);
  });

  testWidgets('chia tiền: bấm Thêm khi chưa gõ tên thì nhắc, gõ vào thì hết nhắc', (t) async {
    TripMoney.instance.clear();
    await _open(t, const TripMoneyScreen());
    await t.tap(find.text('Thêm'));
    await t.pump();
    expect(find.text('Bạn nhập tên trước.'), findsOneWidget);
    await t.enterText(find.byType(TextField).first, 'Lan');
    await t.pump();
    expect(find.text('Bạn nhập tên trước.'), findsNothing);
    await t.tap(find.text('Thêm'));
    await t.pump();
    expect(TripMoney.instance.members, ['Lan']);
  });

  testWidgets('máy hẹp, chữ to gấp đôi: trang Chuyến đi và trang điểm đến không tràn', (t) async {
    TripStore.instance.save(TripPlan(start: DateTime(2027, 1, 12), days: 2));
    for (final english in [false, true]) {
      AppLanguage.useEnglish(english);
      for (final width in [320.0, 360.0]) {
        await _open(t, Scaffold(body: ItineraryScreen(key: UniqueKey(), schedule: _calm, now: () => _now)),
            size: Size(width, 9000), scale: 2);
        expect(t.takeException(), isNull, reason: 'Chuyến đi $width $english');
        TripStore.instance.clear();
        await _open(t, Scaffold(body: ItineraryScreen(key: UniqueKey(), schedule: _calm, now: () => _now)),
            size: Size(width, 9000), scale: 2);
        expect(t.takeException(), isNull, reason: 'Chưa có chuyến $width $english');
        TripStore.instance.save(TripPlan(start: DateTime(2027, 1, 12), days: 2));
        for (final id in ['sight_daobe', 'sight_tovo']) {
          await _open(t, SightDetailScreen(key: UniqueKey(), id: id), size: Size(width, 12000), scale: 2);
          expect(t.takeException(), isNull, reason: '$id $width $english');
        }
      }
    }
  });

  testWidgets('máy hẹp, chữ to gấp đôi: thẻ chuyến tàu và đầu trang Dịch vụ, Cá nhân không tràn', (t) async {
    const trip = FerryTrip(
        depart: '08:00', arrive: '08:45', from: 'Sa Kỳ', to: 'Lý Sơn', //
        boat: 'Tàu mẫu', duration: '45 phút', price: '180.000đ', seats: 90);
    for (final english in [false, true]) {
      AppLanguage.useEnglish(english);
      for (final width in [320.0, 360.0]) {
        for (final page in <Widget>[
          Scaffold(body: ListView(padding: const EdgeInsets.all(18), children: [TripCard(trip: trip, onAsk: () {}, onRemind: () {})])),
          const Scaffold(body: BookingScreen()),
          const Scaffold(body: AccountScreen()),
        ]) {
          await _open(t, page, size: Size(width, 9000), scale: 2);
          expect(t.takeException(), isNull, reason: '$page $width $english');
        }
      }
    }
  });
}
