import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/core/utils/open_hours.dart';
import 'package:lyson_go/features/admin/screens/map_points_screen.dart';
import 'package:lyson_go/features/map/data/geo_text.dart';
import 'package:lyson_go/features/map/data/map_data.dart';
import 'package:lyson_go/features/map/data/map_points.dart';
import 'package:lyson_go/features/map/widgets/place_marker.dart';
import 'package:shared_preferences/shared_preferences.dart';

DateTime _vn(int h, [int m = 0]) => DateTime.utc(2026, 12, 22, h, m).subtract(const Duration(hours: 7));

Map<String, dynamic> _doc(String name, {String category = 'util', double lat = 15.374, double lng = 109.112}) =>
    {'name': name, 'category': category, 'lat': lat, 'lng': lng};

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    MapPoints.instance.debugSet({});
  });

  test('điểm có sẵn: mã không trùng, nhóm có thật, nằm trên đảo', () {
    expect(builtInPoints.map((p) => p.id).toSet().length, builtInPoints.length);
    for (final p in builtInPoints) {
      expect(mapLayers, contains(p.category), reason: p.id);
      expect(MapConfig.contains(p.position), isTrue, reason: p.id);
      expect(p.needsBoat, MapConfig.onSmallIsland(p.position), reason: p.id);
      expect(MapPoint.fromJson(p.id, p.toJson())?.toJson(), p.toJson());
    }
  });

  test('đọc toạ độ từ Google Maps', () {
    const want = LatLng(15.37538, 109.11961);
    for (final s in [
      '15.37538, 109.11961',
      ' (15.37538,109.11961) ',
      'https://www.google.com/maps/place/A/@15.38,109.12,17z/data=!3m1!4b1!3d15.37538!4d109.11961',
      'https://www.google.com/maps?q=15.37538,109.11961',
      'https://www.google.com/maps/search/?api=1&query=15.37538%2C109.11961',
      'https://www.google.com/maps/@15.37538,109.11961,17z',
    ]) {
      expect(parseLatLng(s), want, reason: s);
    }
    final dms = parseLatLng('15°22\'31.4"N 109°07\'10.6"E')!;
    expect(dms.latitude, closeTo(15.37539, 1e-4));
    expect(dms.longitude, closeTo(109.11961, 1e-4));
    for (final s in ['', 'ATM Agribank', 'https://maps.app.goo.gl/AbC123', '95.1, 200.5', '15, 109']) {
      expect(parseLatLng(s), isNull, reason: s);
    }
    expect(isShortMapLink('https://maps.app.goo.gl/AbC123'), isTrue);
  });

  test('giờ mở cửa', () {
    expect(isOpenAt('07:00 – 21:00', _vn(6, 59)), isFalse);
    expect(isOpenAt('07:00 – 21:00', _vn(7)), isTrue);
    expect(isOpenAt('7h-21h30', _vn(21, 29)), isTrue);
    expect(isOpenAt('7h-21h30', _vn(21, 30)), isFalse);
    expect(isOpenAt('18:00 - 02:00', _vn(1)), isTrue);
    expect(isOpenAt('18:00 - 02:00', _vn(3)), isFalse);
    expect(isOpenAt('24/24', _vn(3)), isTrue);
    for (final s in ['', 'Nhận phòng từ 14:00', '[cần cập nhật]', '25:00 – 26:00']) {
      expect(isOpenAt(s), isNull, reason: s);
    }
  });

  test('điểm admin: thêm, sửa, ẩn; dữ liệu hỏng thì bỏ qua', () {
    final count = builtInPoints.length;
    MapPoints.instance.debugSet({
      'p1': _doc('ATM Agribank'),
      'xa': _doc('Ngoài đảo', lat: 10.7, lng: 106.7),
      'la': _doc('Nhóm lạ', category: 'xyz'),
      'thieu': {'name': 'Không có toạ độ', 'category': 'util'},
      'util_fuel': _doc('Cây xăng số 1'),
      'shop_market': {..._doc('Chợ', category: 'shop'), 'hidden': true},
    });
    expect(mapPoints.length, count); // thêm 1, ẩn 1
    expect(mapPoints.where((p) => p.name == 'ATM Agribank'), hasLength(1));
    expect(mapPoints.firstWhere((p) => p.id == 'util_fuel').name, 'Cây xăng số 1');
    expect(mapPoints.any((p) => p.id == 'shop_market'), isFalse);
  });

  test('điểm sát nhau gom thành cụm, không mất điểm nào, tên không đè nhau', () {
    for (final scale in [4000.0, 12000.0, 90000.0]) {
      Offset at(MapPoint p) => Offset(p.position.longitude * scale, -p.position.latitude * scale);
      final all = layoutPoints(mapPoints, at: at);
      final ids = [for (final g in all) for (final p in g.points) p.id];
      expect(ids.length, mapPoints.length);
      expect(ids.toSet(), mapPoints.map((p) => p.id).toSet());
      // Hai chấm bất kỳ cách nhau đủ để bấm trúng.
      for (final (i, a) in all.indexed) {
        for (final b in all.skip(i + 1)) {
          expect((groupCenter(a.points, at) - groupCenter(b.points, at)).distance, greaterThanOrEqualTo(28));
        }
      }
    }
    // Khung nhìn ban đầu trên điện thoại 390 px: các điểm chính đều có tên.
    Offset start(MapPoint p) => Offset((p.position.longitude - 109.0713) * 4405, -p.position.latitude * 4569);
    final named = layoutPoints(mapPoints, at: start, screenWidth: 390).where((e) => e.side != null);
    expect(
      named.map((e) => e.points.first.id),
      containsAll(['sight_daobe', 'sight_tovo', 'sight_chuahang', 'sight_thoiloi', 'sight_hangcau', 'sight_cang']),
    );
    Offset far(MapPoint p) => Offset(p.position.longitude * 1e6, -p.position.latitude * 1e6);
    expect(layoutPoints(mapPoints, at: far).every((e) => e.side != null && e.points.length == 1), isTrue);
    Offset same(MapPoint p) => const Offset(200, 200);
    final stacked = layoutPoints(mapPoints, at: same, selectedId: 'util_fuel');
    expect(stacked.length, 2, reason: 'điểm đang chọn đứng riêng, còn lại một cụm');
    expect(stacked.last.points.single.id, 'util_fuel');
    expect(stacked.last.side, isNotNull);
  });

  testWidgets('chạm đúng ghim nào mở đúng ghim đó, dù tên của ghim bên cạnh nằm sát', (t) async {
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final map = MapController();
    addTearDown(map.dispose);
    final opened = <String>[];
    String key(List<MapPoint> g) => g.map((p) => p.id).join('+');
    var taps = 0;
    for (final width in [320.0, 360.0, 390.0, 430.0]) {
      t.view.physicalSize = Size(width, 844);
      for (final selected in [null, 'sight_cang', 'sight_thoiloi']) {
        await t.pumpWidget(MaterialApp(
          theme: AppTheme.light,
          home: FlutterMap(
            mapController: map,
            options: MapOptions(
              initialCameraFit: CameraFit.bounds(
                  bounds: MapConfig.islandBounds, padding: const EdgeInsets.fromLTRB(12, 130, 52, 100)),
            ),
            children: [
              PlaceMarkers(
                points: mapPoints,
                selectedId: selected,
                onTap: (p) => opened.add(p.id),
                onTapGroup: (g) => opened.add(key(g)),
              ),
            ],
          ),
        ));
        await t.pump();
        final whole = map.camera;
        for (final zoom in [whole.zoom, 13.2, 14.0, 14.8, 15.5, 16.5]) {
          map.move(zoom == whole.zoom ? whole.center : const LatLng(15.3815, 109.116), zoom);
          await t.pump();
          Offset at(MapPoint p) {
            final o = map.camera.latLngToScreenPoint(p.position);
            return Offset(o.x.toDouble(), o.y.toDouble());
          }

          final placed = layoutPoints(mapPoints, at: at, selectedId: selected, screenWidth: width);
          for (final g in placed) {
            final c = groupCenter(g.points, at);
            if (!Rect.fromLTRB(4, 4, width - 4, 840).contains(c)) continue;
            // Tên của điểm đang chọn luôn hiện nên có khi nằm trên ghim khác: chạm vào đó là mở điểm đang chọn.
            if (placed.any((o) => o != g && (o.label?.contains(c) ?? false))) continue;
            opened.clear();
            await t.tapAt(c);
            await t.pump(const Duration(milliseconds: 20));
            expect(opened, [key(g.points)], reason: 'máy rộng $width, mức phóng ${zoom.toStringAsFixed(1)}, đang chọn $selected');
            taps++;
          }
        }
      }
    }
    expect(taps, greaterThan(150));
  });

  testWidgets('phiếu thêm điểm báo rõ khi thiếu vị trí và khi dán link rút gọn', (tester) async {
    tester.view.physicalSize = const Size(320, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(theme: AppTheme.light, home: const MapPointForm()));
    await tester.tap(find.text('Lưu lên bản đồ'));
    await tester.pump();
    expect(find.text('Nhập tên địa điểm.'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'ATM');
    await tester.enterText(find.byType(TextField).at(1), 'https://maps.app.goo.gl/AbC123');
    await tester.tap(find.text('Lưu lên bản đồ'));
    await tester.pump();
    expect(find.textContaining('Đường dẫn rút gọn'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(1), '15.4272, 109.0802');
    await tester.pump();
    expect(find.textContaining('Đảo Bé'), findsOneWidget);
    await tester.tap(find.text('Ăn uống'));
    await tester.pumpAndSettle();
    expect(find.text('Cơ sở đã có trong app (nếu đúng)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
