import 'dart:io';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lyson_go/core/data/spots.dart';
import 'package:lyson_go/core/services/language.dart';
import 'package:lyson_go/core/services/search_keyword.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/features/booking/data/places.dart';
import 'package:lyson_go/features/booking/screens/booking_screen.dart';
import 'package:lyson_go/features/booking/widgets/place_card.dart';
import 'package:lyson_go/features/map/data/map_data.dart';
import 'package:lyson_go/features/map/data/map_focus.dart';
import 'package:lyson_go/features/map/screens/map_screen.dart';
import 'package:lyson_go/features/map/widgets/place_marker.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Từ Dịch vụ sang Bản đồ phải hiện đúng những nơi khách đang xem.
void main() {
  setUpAll(() async {
    final font = FontLoader(AppTheme.fontFamily);
    for (final f in Directory('assets').listSync(recursive: true).whereType<File>()) {
      if (f.path.contains('BeVietnamPro') && f.path.endsWith('.ttf')) {
        font.addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
      }
    }
    await font.load();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
    Places.instance.debugSet();
    SearchKeyword.text.value = '';
    AppLanguage.useEnglish(false);
  });
  tearDown(() {
    SearchKeyword.text.value = '';
    AppLanguage.useEnglish(false);
  });

  Future<GoRouter> open(WidgetTester t, String segment, {String keyword = '', Size size = const Size(390, 6000)}) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    SearchKeyword.text.value = keyword;
    BookingScreen.requestedSegment.value = segment;
    final router = GoRouter(initialLocation: '/booking', routes: [
      GoRoute(path: '/booking', builder: (_, __) => const Scaffold(body: BookingScreen())),
      GoRoute(path: '/map', builder: (_, __) => const MapScreen()),
      GoRoute(path: '/place/:id', builder: (_, s) => Text('trang ${s.pathParameters['id']}')),
    ]);
    addTearDown(router.dispose);
    await t.pumpWidget(MaterialApp.router(theme: AppTheme.light, routerConfig: router));
    await t.pump();
    return router;
  }

  Set<String> cards(WidgetTester t) => {for (final c in t.widgetList<PlaceCard>(find.byType(PlaceCard))) c.place.id};
  List<MapPoint> pins(WidgetTester t) => t.widget<PlaceMarkers>(find.byType(PlaceMarkers)).points;

  /// Nút lọc trên hàng nút, không tính dòng chữ giống vậy trong bảng thông tin.
  Finder chip(String text) =>
      find.byWidgetPredicate((w) => w is Text && w.data == text && w.style?.color == Colors.white);

  Future<void> toMap(WidgetTester t, Finder button) async {
    await t.tap(button);
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
  }

  testWidgets('Lưu trú → Đảo Bé: bản đồ chỉ có nơi ở Đảo Bé, nói rõ nơi chưa có vị trí', (t) async {
    await open(t, 'stay');
    await t.tap(find.text('Đảo Bé').first);
    await t.pump();
    final shown = cards(t);
    final pinned = {for (final id in shown) if (pointOf(id) case final p?) p.id};
    expect(shown.length, greaterThan(pinned.length));
    expect(find.text('${shown.length - pinned.length} nơi còn lại chưa có vị trí trên bản đồ.'), findsOneWidget);
    await toMap(t, find.text('Xem ${pinned.length} nơi trên bản đồ'));
    expect({for (final p in pins(t)) p.id}, pinned);
    expect(pins(t).every((p) => MapConfig.onSmallIsland(p.position)), isTrue);
    expect(chip('Lưu trú · Đảo Bé'), findsOneWidget);
    expect(MapFocus.picked.value, isNull);

    // Danh sách trên bản đồ có đủ các nơi vừa thấy ở Dịch vụ.
    await t.tap(find.text('${pinned.length}/${shown.length} nơi có vị trí'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    for (final id in shown) {
      expect(find.text(placeById(id)!.shownName), findsWidgets, reason: id);
    }
    await t.tapAt(const Offset(200, 20));
    await t.pump(const Duration(milliseconds: 500));

    // Bỏ lọc thì thấy lại mọi nơi.
    await t.tap(chip('Lưu trú · Đảo Bé'));
    await t.pump(const Duration(milliseconds: 300));
    expect(pins(t).length, mapPoints.length);
    expect(chip('Lưu trú · Đảo Bé'), findsNothing);
    expect(t.takeException(), isNull);
  });

  for (final segment in ['stay', 'eat', 'tour', 'bike']) {
    for (final area in ['Tất cả', 'Đảo Lớn', 'Đảo Bé']) {
      for (final keyword in ['', 'đảo']) {
        testWidgets('$segment, $area, từ khoá "$keyword": bản đồ khớp danh sách', (t) async {
          await open(t, segment, keyword: keyword);
          await t.tap(find.text(area).first);
          await t.pump();
          final want = {for (final id in cards(t)) if (pointOf(id) case final p?) p.id};
          final button = find.text('Xem ${want.length} nơi trên bản đồ');
          expect(button, want.isEmpty ? findsNothing : findsOneWidget);
          if (want.isEmpty) return;
          await toMap(t, button);
          expect({for (final p in pins(t)) p.id}, want);
        });
      }
    }
  }

  test('mỗi cơ sở thuộc ít nhất một đảo, nơi đã ghim thì theo đúng vị trí', () {
    for (final p in allPlaces) {
      final s = Spot(place: p, point: pointOf(p.id));
      expect(s.isOn(smallIsland: true) || s.isOn(smallIsland: false), isTrue, reason: p.id);
      if (s.point case final point?) {
        expect(s.isOn(smallIsland: true), MapConfig.onSmallIsland(point.position), reason: p.id);
        expect(s.isOn(smallIsland: false), isNot(s.isOn(smallIsland: true)), reason: p.id);
      }
    }
  });

  // Trình duyệt trên điện thoại đóng bàn phím ngay lúc ngón tay chạm xuống, chưa đợi nhấc lên.
  // Bài thử dùng con trỏ chuột vì Flutter xử lý giống hệt vậy.
  testWidgets('chạm vào kết quả tìm rồi mới nhấc tay vẫn mở được, kéo danh sách không bị đóng', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(theme: AppTheme.light, home: const MapScreen()));
    await t.pump();
    String? selected() => t.widget<PlaceMarkers>(find.byType(PlaceMarkers)).selectedId;
    Future<void> type(String text) async {
      await t.tap(find.byType(TextField));
      await t.enterText(find.byType(TextField), text);
      await t.pump();
    }

    await type('hang câu');
    final row = find.widgetWithText(ListTile, 'Hang Câu');
    expect(row, findsOneWidget);
    final finger = await t.startGesture(t.getCenter(row), kind: PointerDeviceKind.mouse);
    await t.pump(const Duration(milliseconds: 120));
    expect(row, findsOneWidget, reason: 'khung kết quả phải còn đó tới lúc nhấc tay');
    await finger.up();
    await t.pump(const Duration(milliseconds: 300));
    expect(selected(), mapPoints.firstWhere((p) => p.name == 'Hang Câu').id);
    expect(find.byType(ListTile), findsNothing, reason: 'mở xong thì đóng khung kết quả');

    // Vuốt trong khung kết quả: khung không được đóng.
    await type('lý sơn');
    final tiles = find.byType(ListTile);
    expect(tiles, findsWidgets);
    final drag = await t.startGesture(t.getCenter(tiles.first), kind: PointerDeviceKind.mouse);
    await t.pump(const Duration(milliseconds: 80));
    await drag.moveBy(const Offset(0, -60));
    await t.pump(const Duration(milliseconds: 80));
    await drag.up();
    await t.pump();
    expect(tiles, findsWidgets);

    // Chạm ra bản đồ thì vẫn đóng như cũ.
    final outside = await t.startGesture(const Offset(195, 640), kind: PointerDeviceKind.mouse);
    await t.pump(const Duration(milliseconds: 80));
    await outside.up();
    await t.pump(const Duration(milliseconds: 500));
    expect(tiles, findsNothing);
  });

  testWidgets('gõ câu mới hoặc xoá ô tìm thì thôi lọc; chỉ chạm ô thì vẫn giữ', (t) async {
    await open(t, 'stay', keyword: 'đảo bé');
    await toMap(t, find.textContaining('nơi trên bản đồ').first);
    expect(find.textContaining('Lưu trú · "đảo bé"'), findsOneWidget);
    final before = {for (final p in pins(t)) p.id};
    await t.showKeyboard(find.byType(TextField));
    await t.pump();
    expect({for (final p in pins(t)) p.id}, before);
    await t.enterText(find.byType(TextField), 'chùa hang');
    await t.pump();
    expect(pins(t).map((p) => p.name), contains('Chùa Hang'));
    await t.enterText(find.byType(TextField), '');
    await t.pump();
    expect(pins(t).length, mapPoints.length);
  });

  for (final english in [false, true]) {
    testWidgets('máy hẹp 320, chữ to, ${english ? 'tiếng Anh' : 'tiếng Việt'}: không tràn', (t) async {
      AppLanguage.useEnglish(english);
      t.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await open(t, 'stay', size: const Size(320, 640));
      final area = find.text('Đảo Bé').first;
      await t.ensureVisible(area);
      await t.tap(area);
      await t.pump();
      final button = find.textContaining(english ? 'on the map' : 'nơi trên bản đồ').first;
      await t.ensureVisible(button);
      await toMap(t, button);
      expect(chip(english ? 'Stays · Đảo Bé' : 'Lưu trú · Đảo Bé'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
