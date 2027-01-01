import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lyson_go/core/data/contacts.dart';
import 'package:lyson_go/core/data/spots.dart';
import 'package:lyson_go/core/router/app_router.dart';
import 'package:lyson_go/core/services/search_keyword.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/features/admin/screens/map_points_screen.dart';
import 'package:lyson_go/features/booking/data/places.dart';
import 'package:lyson_go/features/booking/data/sample_places.dart';
import 'package:lyson_go/features/listen/data/audio_guides.dart';
import 'package:lyson_go/features/map/data/map_data.dart';
import 'package:lyson_go/features/map/data/map_points.dart';
import 'package:lyson_go/features/map/widgets/place_marker.dart';
import 'package:lyson_go/features/map/widgets/place_sheet.dart';
import 'package:lyson_go/features/sights/data/sights.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _pin(String name, String category, {String place = '', String phone = '', String hours = ''}) => {
      'name': name, 'category': category, 'lat': 15.375, 'lng': 109.113,
      'place_id': place, 'phone': phone, 'hours': hours, //
    };

void main() {
  setUpAll(() => Future.wait(laterPages.map((g) => g.load())));
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
    GuideVoice.chosen.value = GuideVoice.female;
    MapPoints.instance.debugSet({});
    Places.instance.debugSet();
    SearchKeyword.text.value = '';
    SearchKeyword.last = '';
  });

  test('mỗi điểm, cơ sở, điểm tham quan có mặt đúng một lần', () {
    final all = allSpots;
    expect(all.map((s) => s.id).toSet().length, all.length);
    expect(all.map((s) => s.point?.id).nonNulls.toSet(), mapPoints.map((p) => p.id).toSet());
    expect(all.map((s) => s.point?.id).nonNulls.length, mapPoints.length);
    expect(all.map((s) => s.place?.id).nonNulls.toSet(), allPlaces.map((p) => p.id).toSet());
    expect(all.map((s) => s.sight?.id).nonNulls.toSet(), sights.map((s) => s.id).toSet());
  });

  test('khách sạn trên bản đồ có trong Dịch vụ, không bị lặp', () {
    expect(placeById('stay_muongthanh')?.name, 'Khách sạn Mường Thanh');
    expect(placeById('stay_central'), isNull, reason: 'cùng là khách sạn Central (h3)');
    expect(pointOf('h3')?.id, 'stay_central');
    for (final p in mapPoints.where((p) => mapLayers.containsKey(p.category) && p.category == 'stay')) {
      expect(placeOf(p), isNotNull, reason: p.id);
    }
  });

  test('điểm admin thêm hiện ngay ở Dịch vụ và Tìm kiếm, bỏ thì mất', () {
    MapPoints.instance.debugSet({
      'p1': _pin('Quán Thử', 'eat', phone: '0912 345 678', hours: '07:00 – 21:00'),
      'p2': _pin('Khách sạn Thử', 'stay', place: 'h4', phone: '0987 654 321'),
    });
    expect((placeById('p1')!.phone, placeById('p1')!.category), ('0912 345 678', 'eat'));
    expect(searchSpots('quan thu').first.point?.id, 'p1');
    // Đã gắn với cơ sở có sẵn: bổ sung số điện thoại còn thiếu, không thêm cơ sở mới.
    expect(placeById('p2'), isNull);
    expect(placeById('h4')!.phone, '0987 654 321');
    // Cơ sở tự cập nhật thì theo cơ sở.
    Places.instance.debugSet(info: {'h4': {'phone': '0900 000 000'}, 'p1': {'price': '50.000đ / món'}});
    expect(placeById('h4')!.phone, '0900 000 000');
    expect(placeById('p1')!.priceRange, '50.000đ / món');
    MapPoints.instance.debugSet({});
    expect(placeById('p1'), isNull);
    expect(placeById('h4')!.phone, isNot('0987 654 321'));
  });

  test('tìm thấy cả nơi chỉ có trên bản đồ; tên xếp trước mô tả', () {
    expect(searchSpots('cay xang').first.id, 'util_fuel');
    expect(searchSpots('chùa hang').first.sight?.name, 'Chùa Hang');
    for (final q in ['bệnh viện', 'benh vien']) {
      expect(searchSpots(q).first.id, 'health_center');
    }
    // Danh sách số khẩn cấp và bản đồ gọi nơi này cùng một tên.
    final center = builtInPoints.firstWhere((p) => p.id == 'health_center');
    expect(islandEmergency.where((c) => c.name == center.name).map((c) => c.phone), contains(center.phone));
    expect(searchSpots('  '), isEmpty);
    expect({for (final s in searchSpots('hotel')) s.id}, {for (final s in searchSpots('khách sạn')) s.id});
    expect(searchSpots('lưu trú').where((s) => s.category == 'stay').length,
        allPlaces.where((p) => p.category == 'stay').length);
  });

  test('tìm kiếm hiểu ý, không cần đúng thứ tự từ', () {
    List<String> ids(String q) => [for (final s in searchSpots(q)) s.id];
    // Đảo từ, có dấu hay không dấu đều ra như nhau.
    for (final group in [
      ['tour đảo bé', 'Đảo Bé tour', 'dao be tour', 'TOUR DAO BE'],
      ['Khách sạn gần cảng', 'gần cảng khách sạn', 'khach san gan cang'],
      ['Homestay Đảo Bé giá rẻ', 'giá rẻ homestay đảo bé', 'homestay dao be gia re'],
      ['Quán ăn hải sản', 'hải sản quán ăn', 'quan an hai san'],
      ['Chỗ ngắm hoàng hôn', 'hoàng hôn', 'cho ngam hoang hon', 'nơi xem mặt trời lặn'],
      ['Thuê xe dưới 150 nghìn', 'thuê xe dưới 150k', 'thue xe duoi 150.000d', 'dưới 150 nghìn thuê xe'],
      ['Địa điểm phù hợp với trẻ em', 'cho trẻ nhỏ', 'dia diem phu hop voi tre em'],
      ['lặn san hô', 'san hô lặn'],
    ]) {
      expect(ids(group.first), isNotEmpty, reason: group.first);
      for (final q in group) {
        expect(ids(q), unorderedEquals(ids(group.first)), reason: q);
      }
    }
    expect(ids('Đảo Bé tour').first, 't1');
    expect(ids('Khách sạn gần cảng'), ['stay_muongthanh']);
    expect(ids('Homestay Đảo Bé giá rẻ'), ['h5']);
    expect(ids('Quán ăn hải sản'), unorderedEquals(['e1', 'e2']));
    expect(ids('Chỗ ngắm hoàng hôn'), containsAll(['sight_tovo', 't4']));
    expect(ids('Địa điểm phù hợp với trẻ em'), containsAll(['h3', 'v3', 'sight_toi']));
    expect(ids('hồ bơi đảo bé khách sạn'), isEmpty);
  });

  test('tìm theo giá: không nhận bừa nơi chưa có giá', () {
    final cheap = findSpots('phòng dưới 300 nghìn')!;
    expect(cheap.found.map((s) => s.id), ['h1']);
    expect(cheap.found.every((s) => s.place!.minPrice! <= 300000), isTrue);
    expect(cheap.noPrice, allPlaces.where((p) => p.category == 'stay' && !p.hasPrice).length);
    expect(cheap.similar.map((s) => s.id), isNot(contains('h2')), reason: 'BeEcolodge chắc chắn quá giá');
    // Rẻ xếp trước, chưa có giá xếp sau cùng.
    final prices = [for (final s in searchSpots('nhà nghỉ giá rẻ')) s.place!.minPrice];
    expect(prices.first, 250000);
    expect(prices.skipWhile((p) => p != null).every((p) => p == null), isTrue);
    final bikes = findSpots('Thuê xe dưới 150 nghìn')!;
    expect(bikes.query.maxPrice, 150000);
    expect(bikes.found.map((s) => s.id), unorderedEquals(['v1', 'v2', 'v3']));
    for (final (text, low, high) in [
      ('phòng từ 200k đến 1,5 triệu', 200000, 1500000),
      ('phòng 200-500k', 200000, 500000),
      ('phòng dưới 300', null, 300000),
      ('phòng cho 2 người 3 ngày', null, null),
    ]) {
      final q = findSpots(text)!.query;
      expect((q.minPrice, q.maxPrice), (low, high), reason: text);
    }
  });

  test('gần cảng: đo khoảng cách thật, đảo bên kia không tính là gần', () {
    final near = findSpots('gần cảng')!;
    final meters = [for (final s in near.found) near.metersOf(s)];
    expect(meters.nonNulls.every((m) => m <= nearMeters), isTrue);
    expect(meters.takeWhile((m) => m != null).length, meters.nonNulls.length, reason: 'nơi chưa ghim đứng sau');
    expect(near.found.where((s) => s.onSmallIsland), isEmpty);
    expect(near.factOf(near.found.first), startsWith('Cách Cảng Bến Đình'));
    // Không có nơi khớp đủ thì gợi ý nơi cùng loại, tách riêng.
    final none = findSpots('khách sạn đảo bé có hồ bơi')!;
    expect(none.found, isEmpty);
    expect(none.similar.every((s) => s.category == 'stay' && s.onSmallIsland), isTrue);
    expect(none.similar, isNotEmpty);
  });

  testWidgets('bấm cụm trên bản đồ: phóng to, các điểm tách ra', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await http.runWithClient(() async {
      appRouter.go('/map');
      await tester.pumpWidget(MaterialApp.router(theme: AppTheme.light, routerConfig: appRouter));
      Future<void> settle() async {
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
      }

      await settle();
      await tester.enterText(find.byType(TextField), 'khách sạn');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await settle();
      final group = find.bySemanticsLabel(RegExp(r'^Cụm \d+ địa điểm'));
      final handle = tester.ensureSemantics();
      await settle();
      expect(group, findsOneWidget);
      await tester.tap(group);
      await settle();
      expect(group, findsNothing);
      expect(find.byType(PlaceSheet), findsNothing);
      for (final name in ['Khách sạn Central Lý Sơn', 'Đại Dương Hotel', 'Khách sạn Lý Sơn', 'Khách sạn Hiệp Sĩ']) {
        expect(find.bySemanticsLabel(name), findsWidgets, reason: name);
      }
      expect(tester.takeException(), isNull);

      // Hai điểm trùng chỗ: phóng to không tách được thì mở danh sách để chọn.
      SearchKeyword.text.value = '';
      MapPoints.instance.debugSet({'p1': _pin('Chỗ Một', 'bike'), 'p2': _pin('Chỗ Hai', 'bike')});
      await tester.enterText(find.byType(TextField), 'chỗ');
      await tester.enterText(find.byType(TextField), '');
      await settle();
      tester.widget<PlaceMarkers>(find.byType(PlaceMarkers)).onTapGroup(
          mapPoints.where((p) => p.id == 'p1' || p.id == 'p2').toList());
      await settle();
      expect(find.text('2 địa điểm ở đây'), findsOneWidget);
      await tester.tap(find.widgetWithText(ListTile, 'Chỗ Hai'));
      await settle();
      expect(find.byType(PlaceSheet), findsOneWidget);
      handle.dispose();
    }, () => MockClient((_) async => http.Response('', 503)));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
  });

  testWidgets('bảng trên bản đồ: gọi, chi tiết, chỉ đường ngay tại chỗ', (tester) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    MapPoints.instance.debugSet({'p1': _pin('Homestay Cô Thuần', 'stay', place: 'h1')});
    var directions = 0;
    for (final scale in [1.0, 1.5]) {
      for (final p in mapPoints) {
        await tester.pumpWidget(MaterialApp(
          theme: AppTheme.light,
          builder: (c, w) =>
              MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
          home: Material(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: PlaceSheet(point: p, onClose: () {}, onDirections: () => directions++, onShowPort: () {}),
            ),
          ),
        ));
        expect(tester.takeException(), isNull, reason: '${p.name} $scale');
        final place = placeOf(p);
        expect(find.text('Chi tiết'), place != null || sightById(p.id) != null ? findsOneWidget : findsNothing, reason: p.id);
        expect(find.text('Gọi'), (place?.hasPhone ?? p.phone.isNotEmpty) ? findsOneWidget : findsNothing, reason: p.id);
        if (!p.needsBoat) {
          final before = directions;
          await tester.tap(find.text('Chỉ đường'));
          expect(directions, before + 1, reason: p.id);
        }
      }
    }
    // Điểm đã gắn cơ sở lấy số điện thoại và giá của cơ sở.
    expect(find.text('0379 647 871'), findsOneWidget);
    expect(find.text('250.000đ / đêm'), findsOneWidget);
  });

  testWidgets('từ khoá đi theo giữa ba màn hình, mở địa điểm thì xoá', (tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Finder box(String text) => find.widgetWithText(TextField, text);
    String at() => appRouter.routerDelegate.currentConfiguration.uri.path;
    Future<void> settle() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(milliseconds: 600));
    }

    await http.runWithClient(() async {
      appRouter.go('/map');
      await tester.pumpWidget(MaterialApp.router(theme: AppTheme.light, routerConfig: appRouter));
      await settle();
      await tester.enterText(find.byType(TextField), 'khách sạn');
      await settle();
      final pins = searchSpots('khách sạn').where((s) => s.point != null).length;
      expect(pins, greaterThan(2));
      expect(tester.widget<PlaceMarkers>(find.byType(PlaceMarkers)).points.length, pins);

      // Bản đồ → Dịch vụ.
      await tester.tap(find.text('Dịch vụ'));
      await settle();
      await tester.tap(find.text('Chỗ ở').last);
      await settle();
      expect(box('khách sạn'), findsOneWidget);
      expect(find.text('Homestay Cô Thuần'), findsNothing);
      expect(find.text('Khách sạn Central Lý Sơn'), findsOneWidget);
      expect(find.text('Xem $pins nơi trên bản đồ'), findsOneWidget);

      // Dịch vụ → Tìm kiếm → Bản đồ.
      appRouter.push('/search');
      await settle();
      expect(box('khách sạn'), findsOneWidget);
      await tester.tap(find.text('Xem $pins nơi trên bản đồ').last);
      await settle();
      expect(at(), '/map');
      expect(box('khách sạn'), findsOneWidget);
      expect(find.text('$pins địa điểm'), findsOneWidget);

      // Mở một địa điểm: kết quả cũ mất ở mọi nơi, vẫn tìm lại được.
      appRouter.push('/place/h3');
      await settle();
      expect(SearchKeyword.isEmpty, isTrue);
      appRouter.pop();
      await settle();
      expect(tester.widget<PlaceMarkers>(find.byType(PlaceMarkers)).points.length, mapPoints.length);
      appRouter.push('/search');
      await settle();
      expect(box('khách sạn'), findsNothing);
      await tester.tap(find.text('Tìm lại "khách sạn"'));
      await settle();
      expect(box('khách sạn'), findsOneWidget);

      // Nơi chỉ có trên bản đồ: mở thẳng bản đồ.
      await tester.enterText(find.byType(TextField).last, 'cây xăng');
      await settle();
      await tester.tap(find.widgetWithText(ListTile, 'Trạm xăng'));
      await settle();
      expect(at(), '/map');
      expect(find.byType(PlaceSheet), findsOneWidget);
      expect(SearchKeyword.isEmpty, isTrue);
      expect(tester.takeException(), isNull);
    }, () => MockClient((_) async => http.Response('', 503)));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
  });

  testWidgets('ghim vị trí cho cơ sở có sẵn: phiếu điền sẵn', (tester) async {
    final place = samplePlaces.firstWhere((p) => p.id == 'e1');
    await tester.pumpWidget(MaterialApp(theme: AppTheme.light, home: MapPointForm(place: place)));
    expect(find.widgetWithText(TextField, place.name), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
