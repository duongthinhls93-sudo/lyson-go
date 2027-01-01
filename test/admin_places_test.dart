import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:lyson_go/core/data/spots.dart';
import 'package:lyson_go/core/services/account.dart';
import 'package:lyson_go/core/services/firebase_rest.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/features/admin/data/place_gaps.dart';
import 'package:lyson_go/features/admin/screens/admin_dashboard.dart';
import 'package:lyson_go/features/admin/screens/admin_place_screen.dart';
import 'package:lyson_go/features/admin/screens/admin_places_screen.dart';
import 'package:lyson_go/features/admin/screens/map_points_screen.dart';
import 'package:lyson_go/features/booking/data/places.dart';
import 'package:lyson_go/features/booking/data/sample_places.dart';
import 'package:lyson_go/features/map/data/map_data.dart';
import 'package:lyson_go/features/map/data/map_points.dart';
import 'package:lyson_go/features/partner/data/partner_access.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'account_test.dart' show FakeFirebase;

final account = Account.instance, places = Places.instance;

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
    places.debugSet();
    MapPoints.instance.debugSet({});
  });
  tearDown(() {
    account.signOut();
    places.debugSet();
    MapPoints.instance.debugSet({});
  });

  Future<void> run(Future<void> Function() body) => http.runWithClient(body, () => server.client);

  Future<void> signIn(String email) async {
    await account.signUp(name: 'Lan', email: email, password: 'matkhau123');
    server.users[email]!['verified'] = true;
    await account.refresh();
  }

  /// Máy khách khác: chưa có gì trên máy, tải mọi thứ từ Firebase.
  Future<void> asGuest() async {
    places.debugSet();
    MapPoints.instance.debugSet({});
    await Future.wait([places.refresh(force: true), MapPoints.instance.refresh(force: true)]);
  }

  Future<void> show(WidgetTester t, Widget screen, {double width = 320, double height = 5000, double text = 1, bool settle = true}) async {
    t.view.physicalSize = Size(width, height);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final router = GoRouter(routes: [
      GoRoute(path: '/', builder: (_, __) => screen),
      GoRoute(path: '/place/:id', builder: (_, s) => Text('trang ${s.pathParameters['id']}')),
      GoRoute(path: '/admin', builder: (_, __) => const AdminDashboard()),
      GoRoute(
          path: '/admin/places',
          builder: (_, s) => AdminPlacesScreen(category: s.uri.queryParameters['loai'])),
      GoRoute(path: '/admin/place', builder: (_, s) => AdminPlaceScreen.of(s), onExit: (_, __) => AdminPlaceScreen.mayLeave()),
      GoRoute(path: '/admin/place/pin', builder: (_, s) => AdminPlaceScreen.pinOf(s)),
    ]);
    await t.pumpWidget(MaterialApp.router(
      key: UniqueKey(),
      theme: AppTheme.light,
      routerConfig: router,
      builder: (context, child) =>
          MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(text)), child: child!),
    ));
    // Bảng quản trị có vòng quay chờ lịch tàu, không bao giờ đứng yên.
    settle ? await t.pumpAndSettle() : await t.pump(const Duration(milliseconds: 300));
  }

  Finder field(String text) => find.widgetWithText(TextField, text);

  test('sửa cơ sở có sẵn: khách thấy bản mới, không ra hai nơi, chỗ không sửa giữ nguyên', () => run(() async {
        await signIn('chu@vidu.vn');
        final before = placeById('h1')!, n = allPlaces.length;
        await places.saveProfile('h1', await account.idToken(),
            name: 'Homestay Cô Thuần 2', category: 'stay', area: 'An Hải, Đảo Lớn', address: 'Gần chợ', tags: 'Đón cảng');
        await asGuest();
        final p = placeById('h1')!;
        expect((p.name, p.area, p.address, p.tags), ('Homestay Cô Thuần 2', 'An Hải, Đảo Lớn', 'Gần chợ', 'Đón cảng'));
        expect((p.phone, p.priceRange, p.hours, p.description),
            (before.phone, before.priceRange, before.hours, before.description));
        expect(allPlaces.length, n);
        // Bỏ trống địa chỉ thì hiện khu vực, bỏ trống điểm nổi bật thì không hiện.
        await places.saveProfile('h1', await account.idToken(), name: p.name, category: 'stay', area: p.area, address: '', tags: '');
        expect((placeById('h1')!.address, placeById('h1')!.tags), ('An Hải, Đảo Lớn', ''));
      }));

  test('đổi tên cơ sở có ghim: cái ghim trên bản đồ đổi theo', () => run(() async {
        await signIn('chu@vidu.vn');
        final at = pointOf('h3')!.position;
        await places.saveProfile('h3', await account.idToken(), name: 'Central Mới', category: 'stay', area: 'An Vĩnh, Đảo Lớn');
        await asGuest();
        expect((pointOf('h3')!.name, pointOf('h3')!.position), ('Central Mới', at));
        expect(allSpots.where((s) => s.shownName.contains('Central')).length, 1);
      }));

  test('nơi chỉ có trên bản đồ: sửa ở chính cái ghim, người phụ cũng sửa được', () => run(() async {
        server.helpers.add('phu@vidu.vn');
        await signIn('phu@vidu.vn');
        final n = allPlaces.length;
        await places.saveProfile('util_fuel', await account.idToken(),
            name: 'Cây xăng Số 1', category: 'fuel', area: 'An Vĩnh, Đảo Lớn', address: 'Đường ra cảng', tags: 'Bơm lốp');
        expect(server.docs.keys, ['map_points/util_fuel']);
        await asGuest();
        final p = placeById('util_fuel')!;
        expect((p.name, p.area, p.address, p.tags), ('Cây xăng Số 1', 'An Vĩnh, Đảo Lớn', 'Đường ra cảng', 'Bơm lốp'));
        expect(allPlaces.length, n);
        await expectLater(
            places.saveProfile('h1', await account.idToken(), name: 'X', category: 'stay', area: 'Y'),
            throwsA(isA<FirebaseRestException>()));
      }));

  test('tiệm ghi hai lần, một mục nằm nhầm loại: bỏ mục nhầm, mục đúng và ghim còn nguyên', () => run(() async {
        await signIn('chu@vidu.vn');
        final token = await account.idToken();
        await places.saveProfile('c1', token, name: 'Tiệm thuốc A', category: 'stay', area: 'An Vĩnh, Đảo Lớn');
        await places.saveInfo('c1', placeInfo(phone: '0912 345 678'), token);
        await places.saveProfile('c2', token, name: 'Thuốc tây A', category: 'pharmacy', area: 'An Vĩnh, Đảo Lớn');
        await MapPoints.instance.save(
            MapPoint(id: 'p1', name: 'Thuốc tây A', category: 'pharmacy', position: pointOf('h3')!.position, description: '', placeId: 'c2'),
            token);
        server.docs['partners/coso@vidu.vn'] = {
          'fields': {'places': {'stringValue': 'c1,c2'}}
        };
        server.docs['partners/khac@vidu.vn'] = {
          'fields': {'places': {'stringValue': 'c1'}}
        };
        await PartnerAdmin.forget('c1');
        await places.remove('c1', token);
        expect(server.docs.keys.where((k) => k.endsWith('/c1')), isEmpty);
        expect(await PartnerAdmin.partners(), {'coso@vidu.vn': ['c2']});
        await asGuest();
        expect(placeById('c1'), isNull);
        expect((placeById('c2')!.category, pointOf('c2')!.id), ('pharmacy', 'p1'));
        // Xoá hẳn một nơi thì ghim của nơi đó cũng đi theo.
        await places.remove('c2', token);
        await asGuest();
        expect((placeById('c2'), pointOf('c2')), (null, null));
      }));

  test('bỏ rồi đưa lại: nơi có sẵn, nơi có ghim do quản trị thêm, nơi chỉ có trên bản đồ', () => run(() async {
        await signIn('chu@vidu.vn');
        final token = await account.idToken(), n = allPlaces.length;
        await places.saveProfile('h1', token, name: 'Tên đã sửa', category: 'stay', area: 'An Hải, Đảo Lớn', address: 'Đ', tags: 'T');
        await MapPoints.instance.save(
            MapPoint(id: 'p1', name: 'H1', category: 'stay', position: pointOf('h3')!.position, description: '', placeId: 'h1'), token);
        for (final id in ['h1', 'h3', 'util_fuel']) {
          final pin = pointOf(id)!;
          await places.remove(id, token);
          await asGuest();
          expect(placeById(id), isNull, reason: id);
          expect(mapPoints.any((p) => p.id == pin.id), isFalse, reason: 'ghim của $id');
          expect(places.removed.map((p) => p.id), [id]);
          await places.restore(id, token);
          await asGuest();
          expect(placeById(id), isNotNull, reason: id);
          expect((pointOf(id)!.id, pointOf(id)!.position), (pin.id, pin.position));
          expect(places.removed, isEmpty);
        }
        expect((placeById('h1')!.name, placeById('h1')!.address, allPlaces.length), ('Tên đã sửa', 'Đ', n));
      }));

  test('báo đúng chỗ thiếu', () {
    places.debugSet(info: {
      'h1': placeInfo(phone: '0398 8874 846', price: '100.000đ / đêm'),
      'h2': placeInfo(phone: '0912 345 678', price: '100.000đ / đêm'),
      'util_fuel': placeInfo(phone: '0912 345 678', hours: '06:00 – 21:00'),
    });
    final [h1, h2, fuel, h3] = [for (final id in ['h1', 'h2', 'util_fuel', 'h3']) placeById(id)!];
    expect([for (final p in [h1, h2, fuel, h3]) needsWork(p)], [true, false, false, true]);
    expect((wrongPhone(h1), wrongPhone(h2)), (true, false));
    expect(gapsOf(h2), ['giờ mở cửa', 'ảnh', 'vị trí']);
    expect(gapsOf(fuel), ['ảnh']);
    expect(gapsOf(h3), ['số điện thoại', 'giá', 'ảnh']);
    expect(gapsOf(placeById('t2')!), isNot(contains('vị trí')), reason: 'bản đồ không có lớp tour');
  });

  group('màn hình', () {
    testWidgets('bảng quản trị có mọi loại cơ sở, bấm vào ra đúng danh sách', (t) => run(() async {
          await signIn('chu@vidu.vn');
          await show(t, const AdminDashboard(), height: 3000, text: 1.3);
          expect(find.text('Cơ sở dịch vụ (${allPlaces.length})'), findsOneWidget);
          for (final label in ['Chỗ ở', 'Ăn uống', 'Tour', 'Di chuyển', 'Nhà thuốc', 'Trạm xăng']) {
            expect(find.text(label), findsOneWidget);
          }
          expect(find.text('Cần cập nhật quy tắc bảo mật'), findsNothing);
          await t.tap(find.text('Ăn uống'));
          await t.pumpAndSettle();
          final eat = allPlaces.where((p) => p.category == 'eat');
          for (final p in allPlaces) {
            expect(find.text(p.name), eat.contains(p) ? findsOneWidget : findsNothing, reason: p.name);
          }
          expect(t.takeException(), isNull);
        }));

    testWidgets('danh sách đủ mọi cơ sở, tìm theo tên không dấu và số điện thoại', (t) => run(() async {
          await signIn('chu@vidu.vn');
          for (final (width, text) in [(320.0, 1.0), (320.0, 1.6), (900.0, 1.0)]) {
            await show(t, const AdminPlacesScreen(), width: width, height: 9000, text: text);
            for (final p in allPlaces) {
              expect(find.text(p.name), findsOneWidget, reason: p.name);
            }
            expect(t.takeException(), isNull);
          }
          await t.enterText(find.byType(TextField), 'co thuan');
          await t.pumpAndSettle();
          expect(find.byIcon(LucideIcons.pencil), findsOneWidget);
          await t.enterText(find.byType(TextField), '0914244');
          await t.pumpAndSettle();
          expect(find.text('Cho thuê xe Võ Gia'), findsOneWidget);
          expect(find.byIcon(LucideIcons.pencil), findsOneWidget);
          await t.enterText(find.byType(TextField), 'khong co dau');
          await t.pumpAndSettle();
          expect(find.textContaining('Không có cơ sở nào khớp'), findsOneWidget);
        }));

    testWidgets('chạm vào cơ sở, sửa tên, giá, số điện thoại rồi lưu một lần', (t) => run(() async {
          await signIn('chu@vidu.vn');
          await show(t, const AdminPlacesScreen(category: 'stay'), text: 1.3);
          await t.tap(find.text('Homestay Cô Thuần'));
          await t.pumpAndSettle();
          expect(find.text('Sửa cơ sở'), findsOneWidget);
          await t.enterText(field('Homestay Cô Thuần'), 'Homestay Cô Thuần Mới');
          await t.enterText(field('0379 647 871'), '0398 8874 846');
          await t.enterText(field('250.000'), '300000');
          await t.tap(find.text('Đang tạm nghỉ'));
          await t.pumpAndSettle();
          await t.tap(find.text('Lưu thay đổi'));
          await t.pumpAndSettle();
          expect(find.textContaining('số này có 11'), findsOneWidget);
          expect(server.docs, isEmpty);

          await t.enterText(field('0398 8874 846'), '0398 874 846');
          await t.pumpAndSettle();
          expect(find.textContaining('số này có 11'), findsNothing);
          await t.tap(find.text('Lưu thay đổi'));
          await t.pumpAndSettle();
          expect(find.textContaining('Đã lưu'), findsOneWidget);
          final p = placeById('h1')!;
          expect((p.name, p.phone, p.priceRange, p.hours, p.availability),
              ('Homestay Cô Thuần Mới', '0398 874 846', '300.000đ / đêm', 'Nhận phòng từ 13:00', Availability.closed));
          expect(t.takeException(), isNull);

          // Lưu lần nữa khi không đổi gì thì không ghi gì thêm.
          final writes = server.writes;
          await t.tap(find.text('Lưu thay đổi'));
          await t.pumpAndSettle();
          expect(server.writes, writes);
          // Đã lưu hết nên quay lại không bị hỏi.
          await t.pageBack();
          await t.pumpAndSettle();
          expect(find.text('Homestay Cô Thuần Mới'), findsOneWidget);
          expect(find.byType(AdminPlaceScreen), findsNothing);
        }));

    testWidgets('chưa lưu mà bấm quay lại thì hỏi', (t) => run(() async {
          await signIn('chu@vidu.vn');
          await show(t, const AdminPlacesScreen(category: 'stay'));
          await t.tap(find.text('Homestay Cô Thuần'));
          await t.pumpAndSettle();
          await t.enterText(field('Homestay Cô Thuần'), 'Tên khác');
          await t.pumpAndSettle();
          await t.pageBack();
          await t.pumpAndSettle();
          expect(find.text('Bạn chưa bấm Lưu'), findsOneWidget);
          await t.tap(find.text('Ở lại'));
          await t.pumpAndSettle();
          expect(field('Tên khác'), findsOneWidget);
          // Nút Back của điện thoại đi đường khác: trình duyệt bảo app mở lại trang trước.
          GoRouter.of(t.element(field('Tên khác'))).go('/');
          await t.pumpAndSettle();
          await t.tap(find.text('Ở lại'));
          await t.pumpAndSettle();
          expect(field('Tên khác'), findsOneWidget);
          await t.pageBack();
          await t.pumpAndSettle();
          await t.tap(find.text('Bỏ thay đổi'));
          await t.pumpAndSettle();
          expect(find.byType(AdminPlaceScreen), findsNothing);
          expect(placeById('h1')!.name, 'Homestay Cô Thuần');
        }));

    testWidgets('thêm cơ sở mới, rồi xoá', (t) => run(() async {
          await signIn('chu@vidu.vn');
          final n = allPlaces.length;
          await show(t, const AdminPlacesScreen(category: 'eat'));
          await t.tap(find.text('Thêm cơ sở'));
          await t.pumpAndSettle();
          await t.tap(find.widgetWithText(ElevatedButton, 'Thêm cơ sở'));
          await t.pumpAndSettle();
          expect(find.text('Nhập tên cơ sở.'), findsOneWidget);
          await t.enterText(find.byType(TextField).first, 'Quán Mới');
          await t.pumpAndSettle();
          await t.tap(find.widgetWithText(ElevatedButton, 'Thêm cơ sở'));
          await t.pumpAndSettle();
          final p = allPlaces.singleWhere((p) => p.name == 'Quán Mới');
          expect((p.category, p.area, allPlaces.length), ('eat', placeAreas.first, n + 1));
          expect(RegExp(r'^[A-Za-z0-9_]{1,40}$').hasMatch(p.id), isTrue);
          expect(find.text('Ghim vị trí'), findsOneWidget);
          await t.tap(find.text('Ghim vị trí'));
          await t.pumpAndSettle();
          // Phiếu ghim mở từ đây chỉ hỏi vị trí.
          expect(find.descendant(of: find.byType(MapPointForm), matching: find.byType(TextField)), findsOneWidget);
          await t.enterText(find.descendant(of: find.byType(MapPointForm), matching: find.byType(TextField)), '15.3754, 109.1196');
          await t.pump();
          await t.tap(find.text('Lưu lên bản đồ'));
          await t.pumpAndSettle();
          expect(pointOf(p.id)!.name, 'Quán Mới');
          expect(find.textContaining('Đã ghim trên Đảo Lớn'), findsOneWidget);
          await t.tap(find.text('Bỏ khỏi app'));
          await t.pumpAndSettle();
          await t.tap(find.text('Xoá hẳn'));
          await t.pumpAndSettle();
          expect((placeById(p.id), pointOf(p.id), allPlaces.length), (null, null, n));
          expect(find.byType(AdminPlaceScreen), findsNothing);
          expect(t.takeException(), isNull);
        }));

    testWidgets('bỏ cơ sở có sẵn lúc mất mạng: báo lỗi, cơ sở còn nguyên; có mạng thì bỏ và đưa lại được', (t) => run(() async {
          await signIn('chu@vidu.vn');
          await show(t, const AdminPlacesScreen(category: 'stay'));
          await t.tap(find.text('BeEcolodge'));
          await t.pumpAndSettle();
          server.online = false;
          await t.tap(find.text('Bỏ khỏi app'));
          await t.pumpAndSettle();
          await t.tap(find.text('Bỏ khỏi app').last);
          await t.pumpAndSettle();
          expect(find.byType(AdminPlaceScreen), findsOneWidget);
          expect(placeById('h2'), isNotNull);
          server.online = true;
          await t.tap(find.text('Bỏ khỏi app'));
          await t.pumpAndSettle();
          await t.tap(find.text('Bỏ khỏi app').last);
          await t.pumpAndSettle();
          expect(placeById('h2'), isNull);
          expect(find.text('Đã bỏ khỏi app (1)'), findsOneWidget);
          await t.tap(find.text('Đưa lại'));
          await t.pumpAndSettle();
          expect(placeById('h2'), isNotNull);
          expect(find.textContaining('Đã bỏ khỏi app'), findsNothing);
        }));

    testWidgets('người phụ sửa được giá, số điện thoại; không thấy ô tên, nút thêm, nút bỏ', (t) => run(() async {
          server.helpers.add('phu@vidu.vn');
          await signIn('phu@vidu.vn');
          await show(t, const AdminPlacesScreen(category: 'stay'));
          expect(find.text('Thêm cơ sở'), findsNothing);
          await t.tap(find.text('Homestay Cô Thuần'));
          await t.pumpAndSettle();
          expect(field('Homestay Cô Thuần'), findsNothing);
          expect(find.text('Bỏ khỏi app'), findsNothing);
          await t.enterText(field('0379 647 871'), '0912345678');
          await t.tap(find.text('Lưu thay đổi'));
          await t.pumpAndSettle();
          expect(placeById('h1')!.phone, '0912 345 678');
        }));

    testWidgets('Firebase còn quy tắc cũ: vẫn sửa tên, giá được; nhắc cập nhật để có địa chỉ và nút bỏ', (t) => run(() async {
          server.editRules = false;
          await signIn('chu@vidu.vn');
          await show(t, const AdminDashboard(), height: 3000, settle: false);
          expect(find.textContaining('sửa địa chỉ, điểm nổi bật và bỏ cơ sở có sẵn'), findsOneWidget);
          await show(t, const AdminPlaceScreen(id: 'h1'));
          expect(find.text('Địa chỉ'), findsNothing);
          expect(find.text('Bỏ khỏi app'), findsNothing);
          await t.enterText(field('Homestay Cô Thuần'), 'Tên mới');
          await t.tap(find.text('Lưu thay đổi'));
          await t.pumpAndSettle();
          expect((placeById('h1')!.name, placeById('h1')!.tags), ('Tên mới', samplePlaces.first.tags));
        }));

    testWidgets('khách thường không vào được', (t) => run(() async {
          await signIn('khach@vidu.vn');
          for (final page in const [AdminPlacesScreen(), AdminPlaceScreen(id: 'h1'), AdminPlaceScreen()]) {
            await show(t, page);
            expect(find.byType(TextField), findsNothing);
            expect(find.textContaining('xem được trang này'), findsOneWidget);
          }
        }));

    testWidgets('trang sửa không tràn ở máy hẹp, chữ to, mọi loại', (t) => run(() async {
          await signIn('chu@vidu.vn');
          for (final id in ['h1', 'e5', 't1', 'v3', 'util_fuel']) {
            await show(t, AdminPlaceScreen(id: id), text: 1.6, height: 7000);
            expect(t.takeException(), isNull, reason: id);
            expect(find.text('Lưu thay đổi'), findsOneWidget);
          }
        }));
  });
}
