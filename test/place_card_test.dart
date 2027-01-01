import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:lyson_go/core/services/account.dart';
import 'package:lyson_go/core/services/favorites.dart';
import 'package:lyson_go/core/services/here.dart';
import 'package:lyson_go/core/services/language.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/core/utils/contact.dart';
import 'package:lyson_go/features/admin/screens/admin_places_screen.dart';
import 'package:lyson_go/features/booking/data/place_photos.dart';
import 'package:lyson_go/features/booking/data/places.dart';
import 'package:lyson_go/features/booking/data/sample_places.dart';
import 'package:lyson_go/features/booking/screens/booking_screen.dart';
import 'package:lyson_go/features/booking/screens/place_detail_screen.dart';
import 'package:lyson_go/features/booking/widgets/place_card.dart';
import 'package:lyson_go/features/booking/widgets/place_facts.dart';
import 'package:lyson_go/features/map/data/map_focus.dart';
import 'package:lyson_go/features/partner/widgets/place_photo_editor.dart';
import 'package:lyson_go/features/sights/screens/sight_list_screen.dart';
import 'package:lyson_go/features/trip/data/planner.dart';
import 'package:lyson_go/features/trip/data/trip_plan.dart';
import 'package:lyson_go/features/trip/data/trip_share.dart';
import 'package:lyson_go/features/trip/screens/trip_screen.dart';
import 'package:lyson_go/features/admin/screens/admin_place_screen.dart';
import 'package:lyson_go/features/admin/screens/map_points_screen.dart';
import 'package:lyson_go/features/sights/data/nearby_sights.dart';
import 'package:lyson_go/features/sights/data/sight_photos.dart';
import 'package:lyson_go/features/sights/data/sights.dart';
import 'package:lyson_go/features/sights/screens/sight_detail_screen.dart';
import 'package:lyson_go/features/sights/widgets/featured_sights.dart';
import 'package:lyson_go/features/sights/widgets/sight_card.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'account_test.dart' show FakeFirebase;

final places = Places.instance, account = Account.instance, trips = TripStore.instance;

/// Ảnh PNG một điểm, đủ để thử việc tải và giữ ảnh.
final pixel = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==');

TripPlan trip({Set<String> chosen = const {}, int days = 2}) {
  final t = DateTime.now().add(const Duration(days: 3));
  return TripPlan(start: DateTime(t.year, t.month, t.day), days: days, places: chosen);
}

void main() {
  late FakeFirebase server;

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
    server = FakeFirebase();
    account.signOut();
    trips.clear();
    Favorites.instance.replace({});
    Here.instance.debugSet(null);
    PlacePhotos.instance.debugClear();
    for (final p in allPlaces) {
      StorageService.remove('place_photo_${p.id}');
    }
    StorageService.remove('place_photo_ids');
    places.debugSet();
    AppLanguage.useEnglish(false);
  });
  tearDown(() {
    AppLanguage.useEnglish(false);
    account.signOut();
  });

  Future<void> run(Future<void> Function() body) => http.runWithClient(body, () => server.client);

  Future<void> show(WidgetTester t, Widget screen, {Size size = const Size(320, 2400), double text = 1}) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final router = GoRouter(routes: [
      GoRoute(path: '/', builder: (_, __) => Scaffold(body: screen)),
      GoRoute(path: '/place/:id', builder: (_, s) => Text('trang ${s.pathParameters['id']}')),
      GoRoute(path: '/map', builder: (_, __) => const Text('trang bản đồ')),
      GoRoute(path: '/trip', builder: (_, __) => const Text('trang chuyến đi')),
      GoRoute(path: '/trip/edit', builder: (_, __) => const Text('trang lập chuyến')),
    ]);
    await t.pumpWidget(MaterialApp.router(
      theme: AppTheme.light,
      routerConfig: router,
      builder: (context, child) =>
          MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(text)), child: child!),
    ));
    await t.pump();
  }

  Widget card(String id) => SingleChildScrollView(child: PlaceCard(placeById(id)!));
  Place withPoint() => allPlaces.firstWhere((p) => pointOf(p.id) != null);
  void givePhone(String id) => places.debugSet(info: {
        id: {'phone': '0912 345 678'}
      });
  Place withoutPoint() => allPlaces.firstWhere((p) => pointOf(p.id) == null && p.category != 'tour');

  test('chỉ báo đã xác minh khi quản trị đánh dấu; cơ sở tự nhận thì bị chặn', () => run(() async {
        await account.signUp(name: 'Lan', email: 'coso@vidu.vn', password: 'matkhau123');
        server.users['coso@vidu.vn']!['verified'] = true;
        server.docs['partners/coso@vidu.vn'] = {
          'fields': {
            'places': {'stringValue': 'h1'}
          }
        };
        await account.refresh();
        await expectLater(places.setVerified('h1', true, await account.idToken()), throwsA(anything));
        expect(placeById('h1')!.verifiedAt, isNull);
        await PlacePhotos.instance.save('h1', pixel, await account.idToken());
        expect(PlacePhotos.instance.of('h1'), pixel);
        await expectLater(PlacePhotos.instance.save('h2', pixel, await account.idToken()), throwsA(anything));

        account.signOut();
        await account.signUp(name: 'Chủ', email: 'chu@vidu.vn', password: 'matkhau123');
        await places.setVerified('h1', true, await account.idToken());
        expect(placeById('h1')!.verifiedAt, isNotNull);

        // Máy khách khác.
        places.debugSet();
        PlacePhotos.instance.debugClear();
        StorageService.remove('place_photo_h1');
        await places.refresh(force: true);
        expect(placeById('h1')!.verifiedAt, isNotNull);
        expect(placeById('h2')!.verifiedAt, isNull);
        expect(PlacePhotos.instance.of('h1'), isNull);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(PlacePhotos.instance.of('h1'), pixel);

        // Mở lại app lúc mất mạng thì ảnh lấy từ máy.
        PlacePhotos.instance.debugClear();
        server.online = false;
        expect(PlacePhotos.instance.of('h1'), pixel);
        server.online = true;

        await PlacePhotos.instance.delete('h1', await account.idToken());
        await places.setVerified('h1', false, await account.idToken());
        expect((placeById('h1')!.photoAt, placeById('h1')!.verifiedAt), (null, null));
      }));

  test('Firebase còn quy tắc cũ thì thẻ vẫn chạy', () => run(() async {
        server.partnerRules = false;
        await places.refresh(force: true);
        expect(allPlaces, isNotEmpty);
        expect(allPlaces.every((p) => p.verifiedAt == null && p.photoAt == null), isTrue);
      }));

  test('số bàn không có Zalo', () {
    expect(hasZalo('0912 345 678'), isTrue);
    expect(hasZalo('0255 3867 231'), isFalse);
    expect(hasZalo(''), isFalse);
  });

  testWidgets('thẻ đủ thông tin, chưa có thì nói rõ', (t) async {
    final p = withPoint();
    givePhone(p.id);
    final semantics = t.ensureSemantics();
    await show(t, card(p.id));
    expect(find.byType(KindTile), findsOneWidget);
    expect(find.text('Chưa xác minh'), findsOneWidget);
    expect(find.text('Gọi điện'), findsOneWidget);
    expect(find.text('Chỉ đường'), findsOneWidget);
    // Chữ trên nút viết ngắn cho vừa một hàng, trình đọc màn hình vẫn đọc tên đầy đủ.
    expect(find.text('Thêm'), findsOneWidget);
    expect(find.bySemanticsLabel('Thêm vào chuyến'), findsOneWidget);
    expect(find.text('Liên hệ để kiểm tra tình trạng phòng'), findsOneWidget);
    expect(find.textContaining('cách\u00A0bạn'), findsNothing);
    // Bốn nút cùng một hàng; máy hẹp thì hai hàng, để chữ không bị thu quá nhỏ. Luôn đủ lớn để bấm.
    (int, int, bool) layout() {
      final buttons = [for (final b in find.byType(PlaceAction).evaluate()) t.getRect(find.byWidget(b.widget))];
      return (buttons.length, {for (final r in buttons) r.top}.length, buttons.every((r) => r.height >= 48 && r.width >= 48));
    }

    expect(layout(), (4, 2, true));
    await show(t, card(p.id), size: const Size(430, 2400));
    expect(layout(), (4, 1, true));
    expect(t.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('cơ sở chỉ có vị trí: chỉ đường là nút chính', (t) async {
    final p = allPlaces.firstWhere((p) => pointOf(p.id) != null && !p.hasPhone);
    await show(t, card(p.id));
    final main = [for (final b in t.widgetList<PlaceAction>(find.byType(PlaceAction))) if (b.main) b.label];
    expect(main, ['Chỉ đường']);
  });

  testWidgets('chưa có vị trí thì không hiện nút chỉ đường', (t) async {
    await show(t, card(withoutPoint().id));
    expect(find.text('Chỉ đường'), findsNothing);
    expect(find.textContaining('vị trí trên bản đồ'), findsOneWidget);
  });

  testWidgets('đã xác minh, có tin cập nhật, có ảnh', (t) async {
    final now = DateTime.now().toUtc().toIso8601String();
    StorageService.setString('place_photo_h1', '$now|${base64Encode(pixel)}');
    places.debugSet(
      info: {
        'h1': {'phone': '0912 345 678', 'price': '300.000đ / đêm', 'status': 'open', 'status_at': now, 'updated_at': now}
      },
      checks: {
        'h1': {'verified_at': '2026-12-20T03:00:00Z'}
      },
      photos: {
        'h1': {'updated_at': now}
      },
    );
    await show(t, card('h1'));
    expect(find.text('Đã xác minh 20/12/2026'), findsOneWidget);
    expect(find.text('Hôm nay còn phòng'), findsOneWidget);
    expect(find.textContaining('hôm nay'), findsWidgets);
    expect(find.textContaining('Giá tham khảo'), findsOneWidget);
    expect(find.text('Nhắn Zalo'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.byType(KindTile), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('khoảng cách chỉ hiện khi biết khách ở đâu trên cùng đảo', (t) async {
    final p = withPoint(), at = pointOf(p.id)!.position;
    await show(t, card(p.id));
    Here.instance.debugSet(LatLng(at.latitude + .005, at.longitude));
    await t.pump();
    expect(find.textContaining('cách\u00A0bạn\u00A055'), findsOneWidget);
    Here.instance.debugSet(const LatLng(16.05, 108.2)); // Đà Nẵng
    await t.pump();
    expect(find.textContaining('cách\u00A0bạn'), findsNothing);
  });

  test('hỏi vị trí: từ chối thì báo sai, không giữ gì', () async {
    expect(await Here.instance.ask(locate: () async => null), isFalse);
    expect(await Here.instance.ask(locate: () async => throw Exception()), isFalse);
    expect(Here.instance.position, isNull);
    expect(await Here.instance.ask(locate: () async => const LatLng(15.38, 109.1)), isTrue);
    expect(Here.instance.onIsland, isNotNull);
  });

  testWidgets('tim, chỉ đường, bấm thẻ mở trang chi tiết', (t) async {
    final p = withPoint();
    await show(t, card(p.id));
    await t.tap(find.bySemanticsLabel('Lưu ${p.name}'));
    await t.pump();
    expect(Favorites.instance.contains(p.id), isTrue);
    await t.tap(find.text('Chỉ đường'));
    await t.pumpAndSettle();
    expect(find.text('trang bản đồ'), findsOneWidget);
    expect((MapFocus.pointId.value, MapFocus.directions), (pointOf(p.id)!.id, true));
    MapFocus.pointId.value = null;
    MapFocus.directions = false;
  });

  testWidgets('trang đã lưu có cả cơ sở', (t) async {
    await show(t, const SightListScreen(savedOnly: true));
    expect(find.textContaining('chưa lưu địa điểm nào'), findsOneWidget);
    Favorites.instance.toggle('h1');
    await t.pump();
    expect(find.byType(PlaceCard), findsOneWidget);
    expect(find.textContaining('chưa lưu địa điểm nào'), findsNothing);
  });

  testWidgets('thêm vào hành trình khi chưa lập chuyến thì giữ lại, lập xong thì vào chuyến', (t) async {
    await show(t, card('h1'));
    await t.tap(find.text('Thêm'));
    await t.pump();
    expect(find.text('Đã thêm'), findsOneWidget);
    expect(find.bySemanticsLabel('Đã thêm vào chuyến. Chạm để bỏ khỏi chuyến'), findsOneWidget);
    expect(trips.plan, isNull);
    expect(trips.placeIds, {'h1'});
    trips.save(trip());
    expect(trips.plan!.places, {'h1'});
    trips.togglePlace('e1');
    expect(trips.plan!.places, {'h1', 'e1'});
    trips.togglePlace('h1');
    expect(TripPlan.fromJson(jsonDecode(jsonEncode(trips.plan!.toJson())) as Map<String, dynamic>).places, {'e1'});
    // Xoá chuyến thì không còn nơi cũ chờ sẵn.
    trips.clear();
    expect(trips.placeIds, isEmpty);
  });

  test('xoá chuyến cũ không làm mất nơi vừa thêm, đăng xuất thì gỡ hết', () {
    trips.save(TripPlan(start: DateTime(2026, 1, 5), days: 2));
    trips.togglePlace('h1');
    trips.clear();
    expect(trips.placeIds, {'h1'});
    trips.clear(everything: true);
    expect(trips.placeIds, isEmpty);
  });

  test('ghi đúng nơi thuê xe theo cách đi lại', () {
    String note(Vehicle v) => buildSchedule(TripPlan(start: trip().start, days: 1, vehicle: v, places: const {'v1', 'v3'}))
        .first
        .firstWhere((i) => i.kind == PlanKind.port)
        .note;
    final bike = placeById('v1')!.name, cart = placeById('v3')!.name;
    expect(note(Vehicle.motorbike), allOf(contains(bike), isNot(contains(cart))));
    expect(note(Vehicle.electric), allOf(contains(cart), isNot(contains(bike))));
  });

  test('tour khách chọn thêm có trong dự tính, tour Đảo Bé không tính hai lần', () {
    final lines = estimateCost(trip(chosen: {'t1', 't2'}));
    expect(lines.where((l) => l.label == placeById('t1')!.name), isEmpty);
    expect(lines.firstWhere((l) => l.label == placeById('t2')!.name).amount, isNotNull);
  });

  test('chuyến cũ đã qua không nhận thêm nơi mới', () {
    trips.save(TripPlan(start: DateTime(2026, 1, 5), days: 2));
    trips.togglePlace('h1');
    expect(trips.plan!.places, isEmpty);
    expect(trips.placeIds, {'h1'});
    trips.save(trip());
    expect(trips.plan!.places, {'h1'});
  });

  test('tiền phòng tính theo nơi đã chọn, chưa có giá thì không đoán', () {
    places.debugSet(info: {
      'h1': {'price': '300.000đ / đêm'},
      'h2': {'price': ''},
    });
    CostLine stay(Set<String> ids) => estimateCost(trip(chosen: ids)).firstWhere((l) => l.label == 'Chỗ ở');
    expect(stay({'h1'}).amount, (low: 300000, high: 300000));
    expect(stay({'h2'}).amount, isNull);
  });

  test('mã gửi nhóm mang theo nơi đã chọn, mã cũ vẫn đọc được', () {
    final sent = tripFromCode(tripCodeFromQr(tripShareUrl(trip(chosen: {'h1', 'e2'})))!)!;
    expect(sent.places, {'h1', 'e2'});
    expect(tripFromCode(tripCodeFromQr(tripShareUrl(trip()))!)!.places, isEmpty);
    final many = {for (var i = 0; i < 200; i++) 'co_so_so_$i'};
    expect(tripFromCode(tripCodeFromQr(tripShareUrl(trip(chosen: many)))!)!.places, hasLength(maxSharedPlaces));
  });

  testWidgets('trang chuyến đi liệt kê nơi đã chọn và bỏ được', (t) async {
    trips.save(trip(chosen: {'h1', 'khong_con'}));
    await show(t, const TripScreen(), size: const Size(320, 4000));
    expect(find.text(placeById('h1')!.name), findsWidgets);
    await t.tap(find.byTooltip('Bỏ ${placeById('h1')!.name}'));
    await t.pump();
    expect(trips.plan!.places, {'khong_con'});
    expect(t.takeException(), isNull);
  });

  for (final lang in ['vi', 'en']) {
    for (final text in [1.0, 1.6]) {
      testWidgets('máy hẹp 320, chữ x$text, $lang: không tràn', (t) async {
        final now = DateTime.now().toUtc().toIso8601String();
        places.debugSet(info: {
          'h1': {'phone': '0912 345 678', 'status': 'full', 'status_at': now, 'updated_at': now, 'hours': '06:00 – 22:00'}
        }, checks: {
          'h1': {'verified_at': now}
        });
        AppLanguage.useEnglish(lang == 'en');
        final at = pointOf(withPoint().id)!.position;
        Here.instance.debugSet(LatLng(at.latitude + .01, at.longitude));
        for (final c in ['stay', 'eat', 'tour', 'bike']) {
          await show(t, ListView(children: [for (final p in allPlaces.where((p) => p.category == c)) PlaceCard(p)]),
              size: const Size(320, 6000), text: text);
          expect(t.takeException(), isNull, reason: c);
        }
        for (final id in ['h1', withPoint().id, withoutPoint().id]) {
          await show(t, PlaceDetailScreen(placeId: id), size: const Size(320, 3000), text: text);
          expect(t.takeException(), isNull, reason: id);
        }
      });
    }
  }

  testWidgets('sắp gần nhất: nơi gần lên đầu', (t) async {
    final p = withPoint();
    BookingScreen.requestedSegment.value = p.category;
    Here.instance.debugSet(pointOf(p.id)!.position);
    await show(t, const BookingScreen(), size: const Size(390, 6000));
    await t.tap(find.byTooltip('Sắp xếp'));
    await t.pumpAndSettle();
    await t.tap(find.text('Gần nhất'));
    await t.pumpAndSettle();
    expect(t.widget<PlaceCard>(find.byType(PlaceCard).first).place.id, p.id);
    expect(find.textContaining('đường thẳng'), findsOneWidget);
  });

  testWidgets('quản trị đánh dấu xác minh phải xác nhận đã kiểm tra', (t) => run(() async {
        await account.signUp(name: 'Chủ', email: 'chu@vidu.vn', password: 'matkhau123');
        await account.refresh();
        final first = allPlaces.firstWhere((p) => p.category == 'stay');
        await show(t, AdminPlaceScreen(id: first.id), size: const Size(320, 6000));
        await t.pump(const Duration(milliseconds: 100));
        expect(find.byType(PlacePhotoEditor), findsOneWidget);
        await t.tap(find.text('Đánh dấu đã xác minh'));
        await t.pumpAndSettle();
        expect(placeById(first.id)!.verifiedAt, isNull);
        await t.tap(find.text('Đã kiểm tra'));
        await t.pumpAndSettle();
        expect(placeById(first.id)!.verifiedAt, isNotNull);
        expect(find.textContaining('Đã xác minh ngày'), findsOneWidget);
        expect(t.takeException(), isNull);
      }));

  group('ảnh điểm đến do chủ app chụp', () {
    final bare = sightById('sight_hangcau')!, withPhoto = sightById('sight_tovo')!;
    Finder own(String id) => find.byWidgetPredicate((w) => w is StoredPhoto && w.id == id);
    Future<void> asOwner() async {
      await account.signUp(name: 'Chủ', email: 'chu@vidu.vn', password: 'matkhau123');
      await account.refresh();
    }

    testWidgets('chưa có ảnh: khách không thấy khung quản trị, chủ app thấy và ghim được vị trí', (t) => run(() async {
          final noPin = sights.firstWhere(needsPosition);
          await show(t, SightDetailScreen(id: noPin.id), size: const Size(320, 4000));
          expect(find.text('Chưa có ảnh'), findsOneWidget);
          expect(find.byType(PlacePhotoEditor), findsNothing);
          expect(find.text('Ghim vị trí'), findsNothing);
          await t.pumpWidget(const SizedBox());
          await asOwner();
          for (final text in [1.0, 1.5]) {
            await show(t, SightDetailScreen(id: noPin.id), size: const Size(320, 6000), text: text);
            expect(find.byType(PlacePhotoEditor), findsOneWidget);
            expect(t.takeException(), isNull);
          }
          await t.tap(find.text('Ghim vị trí'));
          await t.pumpAndSettle();
          expect(find.byType(MapPointForm), findsOneWidget);
          expect(find.widgetWithText(TextField, noPin.name), findsOneWidget);
        }));

    testWidgets('đưa ảnh lên thì hiện ở mọi nơi; xoá thì trở lại như cũ', (t) => run(() async {
          await asOwner();
          expect(showsPhoto(bare), isFalse);
          await show(t, const SightListScreen(), size: const Size(390, 9000));
          expect(find.byType(SightCard), findsNWidgets(sights.where((s) => s.hasPhoto).length));

          await PlacePhotos.instance.save(bare.id, pixel, await account.idToken());
          await PlacePhotos.instance.save(withPhoto.id, pixel, await account.idToken());
          await t.pump();
          expect(find.byType(SightCard), findsNWidgets(sights.where((s) => s.hasPhoto).length + 1));
          expect(own(bare.id), findsOneWidget);
          expect(own(withPhoto.id), findsOneWidget);
          expect(allPlaces.any((p) => p.id == bare.id), isFalse, reason: 'điểm đến không lẫn vào danh sách cơ sở');

          await show(t, const FeaturedSights(), size: const Size(390, 900));
          expect(own(bare.id), findsOneWidget);

          // Điểm đã có ảnh trong app: ảnh mới đứng trước, ảnh cũ vẫn còn. Cạnh ảnh không có chữ.
          account.signOut();
          await show(t, SightDetailScreen(id: withPhoto.id), size: const Size(320, 4000));
          expect(own(withPhoto.id), findsOneWidget);
          expect(find.textContaining('Ảnh: '), findsNothing);
          expect(find.textContaining(withPhoto.photos.first.author), findsNothing);
          expect(find.text('Nguồn ảnh và thông tin'), findsOneWidget);
          AppLanguage.useEnglish(true);
          await t.pump();
          expect(find.textContaining('Photo: '), findsNothing);
          expect(find.text('Photo and information sources'), findsOneWidget);
          AppLanguage.useEnglish(false);
          await t.pump();
          expect(t.takeException(), isNull);
          await t.pumpWidget(const SizedBox());

          account.signOut();
          await account.signIn('chu@vidu.vn', 'matkhau123');
          await show(t, SightDetailScreen(id: bare.id), size: const Size(320, 4000));
          expect(own(bare.id), findsWidgets);
          await PlacePhotos.instance.delete(bare.id, await account.idToken());
          await t.pumpAndSettle();
          expect(showsPhoto(bare), isFalse);
          expect(find.text('Chưa có ảnh'), findsOneWidget);
          expect(t.takeException(), isNull);
        }));

    testWidgets('trang ảnh điểm đến: điểm chưa có ảnh xếp trước', (t) => run(() async {
          await asOwner();
          await show(t, const AdminPlacesScreen(), size: const Size(320, 9000), text: 1.3);
          await t.pump(const Duration(milliseconds: 100));
          await t.tap(find.text('Ảnh điểm đến'));
          await t.pumpAndSettle();
          final none = sights.where((s) => !s.hasPhoto).length;
          expect(find.textContaining('Còn $none điểm chưa có ảnh'), findsOneWidget);
          expect(t.widget<PlacePhotoEditor>(find.byType(PlacePhotoEditor).first).id, sights.firstWhere((s) => !s.hasPhoto).id);
          expect(find.text('Đánh dấu đã xác minh'), findsNothing);
          expect(find.textContaining('Chụp nằm ngang'), findsOneWidget);
          expect(t.takeException(), isNull);
        }));
  });
}
