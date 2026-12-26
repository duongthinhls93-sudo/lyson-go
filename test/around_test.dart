import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart' show Position;
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:lyson_go/core/services/here.dart';
import 'package:lyson_go/core/services/language.dart';
import 'package:lyson_go/core/services/push/push_platform.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/features/around/data/around_me.dart';
import 'package:lyson_go/features/around/widgets/around_card.dart';
import 'package:lyson_go/features/around/widgets/around_host.dart';
import 'package:lyson_go/features/map/data/map_data.dart';
import 'package:lyson_go/features/sights/data/nearby_sights.dart';
import 'package:lyson_go/features/sights/data/sights.dart';
import 'package:shared_preferences/shared_preferences.dart';

LatLng _pin(String id) => mapPoints.firstWhere((p) => p.id == id).position;

/// Cách [from] về phía bắc [meters] mét.
LatLng _north(LatLng from, double meters) => LatLng(from.latitude + meters / 111000, from.longitude);

Position _gps(LatLng at, [double error = 12]) => Position(
      latitude: at.latitude,
      longitude: at.longitude,
      timestamp: DateTime(2026, 12, 26),
      accuracy: error,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );

const _mainland = LatLng(15.21, 108.92);

void main() {
  final around = AroundMe.instance;
  var clock = DateTime(2026, 12, 26, 8);

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
    await StorageService.remove('around_me_v1');
    around.debugReset();
    clock = DateTime(2026, 12, 26, 8);
    around.now = () => clock;
    Here.instance.debugSet(null);
    debugNotices.clear();
    debugNoticeStatus = 'granted';
    AppLanguage.useEnglish(false);
  });
  tearDown(around.debugReset);

  test('đứng ở đâu thì nhận ra đúng nơi đó, xa quá thì không', () {
    for (final s in sights) {
      final p = sightPoint(s);
      if (p == null) continue;
      expect(sightAround(p.position)?.$1.id, s.id, reason: s.name);
    }
    final gate = _pin('sight_tovo');
    expect(sightAround(_north(gate, 200))?.$1.id, 'sight_tovo');
    expect(sightAround(_north(gate, 400)), isNull);
    expect(sightAround(_mainland), isNull);
  });

  test('bật rồi tới gần: báo một lần, có thẻ trong app và thông báo trên máy', () async {
    around.locate = () async => _gps(_mainland);
    expect(await around.enable(), isNull);
    expect(around.state, AroundState.away);
    expect(debugNotices, isEmpty);

    around.found(_north(_pin('sight_tovo'), 120), 10);
    expect(around.state, AroundState.near);
    expect(around.arrival.value!.$1.id, 'sight_tovo');
    expect(debugNotices.single.$1, 'Bạn đang ở gần Cổng Tò Vò');
    expect(debugNotices.single.$2, contains('120 m'));
    expect(debugNotices.single.$3, '#/sight/sight_tovo');

    // Vẫn đứng đó, đi ra rồi quay lại: không báo nữa.
    clock = clock.add(const Duration(minutes: 5));
    around.found(_pin('sight_tovo'), 10);
    around.found(_north(_pin('sight_tovo'), 900), 10);
    expect(around.arrival.value, isNull, reason: 'đã đi xa thì cất thẻ');
    around.found(_pin('sight_tovo'), 10);
    expect(debugNotices, hasLength(1));

    // Quá 7 ngày thì báo lại.
    clock = clock.add(const Duration(days: 8));
    around.found(_pin('sight_tovo'), 10);
    expect(debugNotices, hasLength(2));
  });

  test('đi ngang nhiều nơi liền nhau: cách 2 phút mới báo tiếp', () async {
    around.locate = () async => _gps(_pin('sight_tovo'));
    await around.enable();
    clock = clock.add(const Duration(seconds: 40));
    around.found(_pin('sight_chuahang'), 10);
    expect(debugNotices.map((n) => n.$3), ['#/sight/sight_tovo']);
    clock = clock.add(const Duration(minutes: 2));
    around.found(_pin('sight_chuahang'), 10);
    expect(debugNotices.map((n) => n.$3), ['#/sight/sight_tovo', '#/sight/sight_chuahang']);
  });

  test('sai số quá lớn, hoặc đang xem đúng trang đó, thì không báo', () async {
    around.locate = () async => _gps(_mainland);
    await around.enable();
    around.found(_pin('sight_tovo'), 900);
    expect(around.near, isNull);
    around.openPage = () => '/listen/sight_tovo';
    around.found(_pin('sight_tovo'), 10);
    expect(around.near!.$1.id, 'sight_tovo');
    expect(around.arrival.value, isNull);
    expect(debugNotices, isEmpty);
  });

  test('không cho dùng vị trí thì không bật; chưa bắt được vệ tinh thì vẫn bật và tìm tiếp', () async {
    around.locate = () async => null;
    expect(await around.enable(), contains('định vị'));
    expect(around.isOn, isFalse);
    around.locate = () async => throw TimeoutException('gps');
    expect(await around.enable(), isNull);
    expect(around.state, AroundState.searching);
  });

  test('nhớ là đã bật và nơi đã báo sau khi mở lại app; tắt rồi bật lại thì báo từ đầu', () async {
    around.locate = () async => _gps(_pin('sight_tovo'));
    await around.enable();
    expect(debugNotices, hasLength(1));
    around.debugReset();
    around.now = () => clock;
    expect(around.isOn, isTrue);
    around.found(_pin('sight_tovo'), 10);
    expect(debugNotices, hasLength(1));
    around.disable();
    expect(around.isOn, isFalse);
    around.locate = () async => _gps(_pin('sight_tovo'));
    await around.enable();
    expect(debugNotices, hasLength(2));
  });

  test('không lưu vị trí của khách, chỉ lưu tên nơi đã báo', () async {
    around.locate = () async => _gps(_pin('sight_tovo'));
    await around.enable();
    final saved = StorageService.getString('around_me_v1')!;
    expect(saved, contains('sight_tovo'));
    expect(saved, isNot(contains('15.')));
    expect(saved, isNot(contains('109.')));
  });

  test('nơi có cảnh báo thì thông báo nhắc đọc trước; tiếng Anh thì báo bằng tiếng Anh', () {
    final warned = sights.firstWhere((s) => s.notice != null);
    expect(arrivalText(warned, 40), contains('lưu ý an toàn'));
    AppLanguage.useEnglish(true);
    for (final s in sights) {
      expect(arrivalTitle(s), startsWith('You are '));
      expect(arrivalText(s, 40), isNot(matches(RegExp('Chạm|Cách|lưu ý'))));
    }
  });

  Future<List<String>> pump(WidgetTester tester, {double width = 390, double scale = 1}) async {
    tester.view
      ..physicalSize = Size(width, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final opened = <String>[];
    Widget page(String name) => Scaffold(body: Text(name));
    final router = GoRouter(initialLocation: '/account', routes: [
      GoRoute(
        path: '/account',
        builder: (_, __) => Scaffold(body: ListView(padding: const EdgeInsets.all(18), children: const [AroundCard()])),
      ),
      for (final kind in ['sight', 'listen'])
        GoRoute(
          path: '/$kind/:id',
          builder: (_, s) {
            opened.add('$kind ${s.pathParameters['id']} ${s.extra}');
            return page(kind);
          },
        ),
    ]);
    await tester.pumpWidget(MediaQuery(
      data: MediaQueryData(size: Size(width, 844), textScaler: TextScaler.linear(scale)),
      child: MaterialApp.router(
        theme: AppTheme.light,
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
          child: AroundHost(router: router, child: child!),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    return opened;
  }

  testWidgets('công tắc bật được, thẻ hiện ra, bấm Nghe thì mở bài nghe', (tester) async {
    around.locate = () async => _gps(_north(_pin('sight_tovo'), 90));
    final opened = await pump(tester);
    expect(find.textContaining('Tới gần một điểm tham quan'), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('Bạn đang ở gần · khoảng 90 m'), findsOneWidget);
    expect(find.text('Xem Cổng Tò Vò'), findsOneWidget, reason: 'thẻ ở tab Cá nhân cũng cho biết đang ở đâu');
    await tester.tap(find.text('Nghe'));
    await tester.pumpAndSettle();
    expect(opened.last, 'listen sight_tovo app');
    expect(find.text('Xem nơi này'), findsNothing);
    around.disable();
  });

  testWidgets('thẻ tự ẩn sau 25 giây; bấm Xem nơi này thì mở trang điểm đến', (tester) async {
    around.locate = () async => _gps(_pin('sight_tovo'));
    final opened = await pump(tester);
    await around.enable();
    await tester.pumpAndSettle();
    expect(find.text('Xem nơi này'), findsOneWidget);
    await tester.pump(const Duration(seconds: 26));
    await tester.pumpAndSettle();
    expect(find.text('Xem nơi này'), findsNothing);
    clock = clock.add(const Duration(minutes: 3));
    around.found(_pin('sight_chuahang'), 10);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xem nơi này'));
    await tester.pumpAndSettle();
    expect(opened.last, 'sight sight_chuahang null');
    around.disable();
  });

  testWidgets('khách từ chối vị trí giữa chừng: không hỏi lại quyền, chỉ xem khách có bật lại không', (tester) async {
    var asked = 0, looked = 0;
    around.locate = () async => _gps(_mainland);
    await around.enable();
    around.locate = () async {
      asked++;
      return null;
    };
    around.locateQuietly = () async {
      looked++;
      return looked < 3 ? null : _gps(_pin('sight_tovo'));
    };
    await tester.pump(AroundMe.everyAway);
    await tester.pump();
    expect(around.state, AroundState.blocked);
    await tester.pump(AroundMe.everyAway);
    await tester.pump(AroundMe.everyAway);
    expect((asked, looked), (1, 2));
    await tester.pump(AroundMe.everyAway);
    await tester.pump();
    expect(around.state, AroundState.near, reason: 'khách cho phép lại trong cài đặt thì chạy tiếp');
    expect(asked, 1);
    around.disable();
  });

  testWidgets('bấm vào thông báo mở trang của nơi đó thì thẻ tự cất', (tester) async {
    around.locate = () async => _gps(_pin('sight_tovo'));
    await pump(tester);
    await around.enable();
    await tester.pumpAndSettle();
    final router = tester.widget<AroundHost>(find.byType(AroundHost)).router;
    router.go('/sight/sight_chuahang');
    await tester.pumpAndSettle();
    expect(find.text('Xem nơi này'), findsOneWidget, reason: 'trang của nơi khác thì thẻ vẫn còn');
    router.go('/sight/sight_tovo');
    await tester.pumpAndSettle();
    expect(find.text('Xem nơi này'), findsNothing);
    around.disable();
  });

  testWidgets('đang ở đảo mà chưa bật: mời một lần, từ chối thì thôi', (tester) async {
    Here.instance.debugSet(_pin('sight_cang'));
    around.locate = () async => _gps(_pin('sight_cang'));
    await pump(tester);
    expect(find.text('Bạn đang ở Lý Sơn'), findsOneWidget);
    await tester.tap(find.text('Không cần'));
    await tester.pumpAndSettle();
    expect(find.text('Bạn đang ở Lý Sơn'), findsNothing);
    around.debugReset();
    expect(around.shouldInvite, isFalse);
  });

  testWidgets('đồng ý lời mời thì bật; mỗi 30 giây xem lại vị trí, ẩn app thì ngừng', (tester) async {
    Here.instance.debugSet(_pin('sight_cang'));
    var asked = 0;
    around.locate = () async {
      asked++;
      return _gps(_pin('sight_cang'));
    };
    await pump(tester);
    await tester.tap(find.text('Bật'));
    await tester.pumpAndSettle();
    expect(around.isOn, isTrue);
    expect(find.text('Bạn đang ở Lý Sơn'), findsNothing);
    final before = asked;
    await tester.pump(const Duration(seconds: 31));
    expect(asked, before + 1);
    for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pump(const Duration(minutes: 5));
    expect(asked, before + 1);
    for (final s in [AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pump();
    expect(asked, before + 2, reason: 'mở lại app thì xem ngay');
    around.disable();
  });

  testWidgets('thông báo bị chặn thì nói rõ, vẫn có thẻ trong app', (tester) async {
    debugNoticeStatus = 'denied';
    around.locate = () async => _gps(_pin('sight_tovo'));
    await pump(tester);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.textContaining('Thông báo đang bị chặn'), findsOneWidget);
    expect(find.text('Xem nơi này'), findsOneWidget);
    expect(debugNotices, isEmpty);
    around.disable();
    await tester.pumpAndSettle();
  });

  for (final english in [false, true]) {
    for (final (width, scale) in [(320.0, 1.0), (390.0, 1.6), (360.0, 2.0)]) {
      testWidgets('không tràn chữ: máy rộng $width, chữ $scale lần, tiếng Anh $english', (tester) async {
        AppLanguage.useEnglish(english);
        final longest = [...sights.where((s) => sightPoint(s) != null)]
          ..sort((a, b) => b.shownName.length - a.shownName.length);
        around.locate = () async => _gps(sightPoint(longest.first)!.position);
        await pump(tester, width: width, scale: scale);
        await around.enable();
        await tester.pumpAndSettle();
        expect(find.text(english ? 'See this place' : 'Xem nơi này'), findsOneWidget);
        expect(tester.takeException(), isNull);
        around.disable();
        await tester.pumpAndSettle();
      });
    }
  }
}
