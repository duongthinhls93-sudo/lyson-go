import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:lyson_go/core/router/app_router.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/core/utils/sun_times.dart';
import 'package:lyson_go/features/booking/data/places.dart';
import 'package:lyson_go/features/booking/data/sample_places.dart';
import 'package:lyson_go/features/chat/data/chat_service.dart';
import 'package:lyson_go/features/home/widgets/shortcut_row.dart';
import 'package:lyson_go/features/itinerary/data/itinerary_data.dart';
import 'package:lyson_go/features/listen/data/audio_guides.dart';
import 'package:lyson_go/features/passport/data/keepsake.dart';
import 'package:lyson_go/features/passport/data/passport.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() => Future.wait(laterPages.map((g) => g.load())));
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
    GuideVoice.chosen.value = GuideVoice.female;
  });

  // Mở bằng đường dẫn hoặc tải lại trang thì không có trang trước để quay lại.
  group('Mở thẳng một trang vẫn có lối về', () {
    const ids = {
      '/place/:id': '/place/h1',
      '/review/:id': '/review/h1',
      '/sight/:id': '/sight/sight_tovo',
      '/listen/:id': '/listen/sight_tovo',
      '/itinerary/:id': '/itinerary/it1',
    };
    final routes = [
      for (final r in appRouter.configuration.routes.whereType<GoRoute>())
        if (r.redirect == null) r.path,
    ];

    test('thấy đủ các trang', () => expect(routes.length, greaterThan(25)));

    for (final path in routes) {
      testWidgets(path, (tester) async {
        tester.view.physicalSize = const Size(390, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        // Ảnh kỷ niệm chỉ mở khi đã có con dấu.
        for (final id in ['sight_tovo', 'sight_daobe', 'sight_hangcau']) {
          Passport.instance.stamp(id);
        }
        await http.runWithClient(() async {
          appRouter.go(ids[path] ?? path);
          await tester.pumpWidget(MaterialApp.router(theme: AppTheme.light, routerConfig: appRouter));
          await tester.pump(const Duration(seconds: 1));
          expect(appRouter.canPop(), isFalse);
          final back = find.descendant(of: find.byType(AppBar), matching: find.byWidgetPredicate((w) =>
              w is BackButton || w is IconButton && (w.icon is Icon) && w.onPressed != null && _isBack(w.icon as Icon)));
          expect(back, findsOneWidget, reason: '$path không có nút về');
          await tester.tap(back);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
          final now = appRouter.routerDelegate.currentConfiguration.uri.path;
          expect(now, isNot(ids[path] ?? path));
          // Trang viết đánh giá quay về đúng cơ sở đang xem.
          expect([
            '/home', '/account', '/admin', '/itinerary', //
            if (path == '/review/:id') '/place/h1',
            if (path.startsWith('/admin/place')) '/admin/places',
          ], contains(now));
        }, () => MockClient((_) async => http.Response('', 503)));
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(minutes: 1));
      });
    }
  });

  group('Lịch trình mẫu khớp với giờ tàu thật', () {
    // Lịch cảng tháng 12/2026: tàu ra sớm nhất 8:00 (tới 8:45), tàu về muộn nhất 15:00.
    for (final it in sampleItineraries) {
      test(it.id, () {
        final first = it.dayStops.first, last = it.dayStops.last;
        expect(first.first.isFerry && last.last.isFerry, isTrue);
        expect(minutesOf(first.first.time), greaterThanOrEqualTo(8 * 60));
        expect(minutesOf(first[1].time), greaterThanOrEqualTo(9 * 60));
        expect(minutesOf(last.last.time), lessThanOrEqualTo(15 * 60));
        final before = last[last.length - 2];
        expect(minutesOf(before.time)! + before.durationMinutes, lessThanOrEqualTo(14 * 60 + 30));
        for (final day in it.dayStops) {
          for (var i = 1; i < day.length; i++) {
            expect(minutesOf(day[i - 1].time)! + day[i - 1].durationMinutes, lessThanOrEqualTo(minutesOf(day[i].time)!),
                reason: '${day[i - 1].name} lấn sang ${day[i].name}');
          }
          // Mùa đông mặt trời lặn từ khoảng 17:15: phải có mặt trước đó.
          for (final s in day.where((s) => s.name.toLowerCase().contains('hoàng hôn'))) {
            expect(minutesOf(s.time), lessThanOrEqualTo(sunTimes(DateTime(2026, 11, 25)).sunset), reason: s.name);
          }
        }
      });
    }
  });

  test('trợ lý không giới thiệu nơi đang tạm nghỉ', () async {
    final stays = samplePlaces.where((p) => p.category == 'stay' && p.hasPhone).toList();
    final now = DateTime.now().toUtc().toIso8601String();
    Places.instance.debugSet(info: {
      stays[0].id: {'status': 'closed', 'status_at': now},
      stays[1].id: {'status': 'full', 'status_at': now},
    });
    addTearDown(Places.instance.debugSet);
    for (final q in ['tìm chỗ ở', 'homestay dưới 5 triệu']) {
      final a = (await ChatService().getResponse(q)).text;
      expect(a, isNot(contains(stays[0].name)), reason: q);
      expect(a, contains(stays[1].name), reason: q);
      expect(a, contains('Hôm nay hết phòng'), reason: q);
    }
  });

  test('khoảng ngày trên ảnh kỷ niệm viết cùng một kiểu', () {
    final days = [DateTime(2026, 12, 22), DateTime(2026, 12, 24)];
    expect(visitDates(days), '22/12 – 24/12/2026');
    GuideVoice.chosen.value = GuideVoice.english;
    expect(visitDates(days), '22 Dec – 24 Dec 2026');
  });

  testWidgets('tên mục ở Trang chủ không bị bẻ đôi trên máy hẹp', (tester) async {
    GuideVoice.chosen.value = GuideVoice.english;
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: const Scaffold(body: Center(child: SizedBox(width: 284, child: ShortcutRow()))),
    ));
    final heights = {for (final t in ['Transport', 'Guidebook', 'Stays']) tester.getSize(find.text(t)).height};
    expect(heights.length, 1);
  });
}

bool _isBack(Icon i) => i.icon == LucideIcons.arrowLeft || i.icon == LucideIcons.house || i.icon == Icons.arrow_back;
