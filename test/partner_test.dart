import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lyson_go/core/services/account.dart';
import 'package:lyson_go/core/services/app_refresh.dart';
import 'package:lyson_go/core/services/firebase_rest.dart';
import 'package:lyson_go/core/services/language.dart';
import 'package:lyson_go/core/services/push/push_platform.dart';
import 'package:lyson_go/core/services/push/push_service.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/core/utils/money.dart';
import 'package:lyson_go/features/account/data/account_sync.dart';
import 'package:lyson_go/features/account/screens/account_screen.dart';
import 'package:lyson_go/features/admin/screens/admin_dashboard.dart';
import 'package:lyson_go/features/admin/screens/admin_partners_screen.dart';
import 'package:lyson_go/features/admin/screens/admin_people_screen.dart';
import 'package:lyson_go/features/admin/screens/admin_reviews_screen.dart';
import 'package:lyson_go/features/admin/screens/admin_places_screen.dart';
import 'package:lyson_go/features/admin/screens/map_points_screen.dart';
import 'package:lyson_go/features/map/data/map_points.dart';
import 'package:lyson_go/features/booking/data/places.dart';
import 'package:lyson_go/features/booking/data/sample_places.dart';
import 'package:lyson_go/features/booking/screens/place_detail_screen.dart';
import 'package:lyson_go/features/partner/data/partner_access.dart';
import 'package:lyson_go/features/partner/screens/partner_screen.dart';
import 'package:lyson_go/features/partner/widgets/place_info_fields.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'account_test.dart' show FakeFirebase;
import 'package:lyson_go/features/sights/data/nearby_sights.dart';
import 'package:lyson_go/features/sights/data/sights.dart';

final account = Account.instance, access = PartnerAccess.instance, places = Places.instance;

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
  });
  tearDown(() => account.signOut());

  Future<void> run(Future<void> Function() body) => http.runWithClient(body, () => server.client);

  Future<void> signIn(String email, {bool verified = true}) async {
    account.signOut();
    if (server.users.containsKey(email)) {
      await account.signIn(email, 'matkhau123');
    } else {
      await account.signUp(name: 'Lan', email: email, password: 'matkhau123');
      server.users[email]!['verified'] = verified;
    }
    await account.refresh();
    access.start();
    await access.refresh();
  }

  Future<void> ask({String place = 'h1', String name = 'Nhà A'}) =>
      access.send(placeId: place, name: name, category: 'stay', area: 'An Hải, Đảo Lớn', phone: '0912 345 678');

  test('gửi yêu cầu, chủ app duyệt, cơ sở tự sửa, gỡ quyền thì thôi', () => run(() async {
        await signIn('coso@vidu.vn');
        expect(access.isPartner, isFalse);
        await ask();
        await expectLater(places.saveInfo('h1', infoOf(placeById('h1')!), await account.idToken()),
            throwsA(isA<FirebaseRestException>()));

        await signIn('chu@vidu.vn');
        final request = (await PartnerAdmin.requests())!.single;
        expect((request.email, request.placeId), ('coso@vidu.vn', 'h1'));
        await PartnerAdmin.approve(request);
        expect(await PartnerAdmin.requests(), isEmpty);
        expect(await PartnerAdmin.partners(), {
          'coso@vidu.vn': ['h1']
        });

        await signIn('coso@vidu.vn');
        expect(access.placeIds, ['h1']);
        expect(access.request, isNull);
        await places.saveInfo('h1', {...infoOf(placeById('h1')!), 'price': '300.000đ / đêm'}, await account.idToken());
        await expectLater(places.saveInfo('h2', infoOf(placeById('h2')!), await account.idToken()),
            throwsA(isA<FirebaseRestException>()));

        // Máy khách khác tải về thì thấy giá mới, chỗ khác giữ nguyên.
        places.debugSet();
        await places.refresh(force: true);
        expect(placeById('h1')!.priceRange, '300.000đ / đêm');
        expect(placeById('h2')!.priceRange, samplePlaces.firstWhere((p) => p.id == 'h2').priceRange);
        server.online = false;
        await places.refresh(force: true);
        expect(placeById('h1')!.priceRange, '300.000đ / đêm');
        server.online = true;

        await signIn('chu@vidu.vn');
        await PartnerAdmin.remove('coso@vidu.vn');
        await signIn('coso@vidu.vn');
        expect(access.isPartner, isFalse);
      }));

  test('cơ sở mới: duyệt lại không tạo hai chỗ, giữ chỗ đang quản lý', () => run(() async {
        await signIn('coso@vidu.vn');
        server.docs['partners/coso@vidu.vn'] = {
          'fields': {
            'places': {'stringValue': 'h1'}
          }
        };
        await ask(place: '', name: 'Nhà mới');
        await signIn('chu@vidu.vn');
        final request = (await PartnerAdmin.requests())!.single;
        final before = allPlaces.map((p) => p.id).toSet();
        await PartnerAdmin.approve(request);
        await PartnerAdmin.approve(request);
        final p = allPlaces.where((p) => !before.contains(p.id)).single;
        expect((p.name, p.phone, p.hasPrice, p.priceUnit), ('Nhà mới', '0912 345 678', false, 'đêm'));
        expect((await PartnerAdmin.partners())!['coso@vidu.vn'], ['h1', p.id]);
        expect(RegExp(r'^[A-Za-z0-9_]+$').hasMatch(p.id), isTrue);
      }));

  test('đổi tài khoản trên cùng máy không giữ quyền của người trước', () => run(() async {
        await signIn('coso@vidu.vn');
        server.docs['partners/coso@vidu.vn'] = {
          'fields': {
            'places': {'stringValue': 'h1'}
          }
        };
        await access.refresh();
        expect(access.isPartner, isTrue);
        account.signOut();
        expect(access.isPartner, isFalse);
        await signIn('khach@vidu.vn');
        expect(access.isPartner, isFalse);
      }));

  test('xoá tài khoản thì xoá luôn yêu cầu và quyền, kể cả khi Firebase còn quy tắc cũ', () => run(() async {
        await signIn('coso@vidu.vn');
        await ask();
        await AccountSync.instance.deleteAccount('matkhau123');
        expect(server.docs.keys.where((k) => k.startsWith('partner')), isEmpty);
        server.partnerRules = false;
        await signIn('khach@vidu.vn');
        expect(account.partnersReady, isFalse);
        await AccountSync.instance.deleteAccount('matkhau123');
        expect(server.users, isEmpty);
      }));

  test('còn chỗ, hết chỗ chỉ đúng trong ngày báo, tạm nghỉ thì giữ', () {
    final sent = DateTime.utc(2026, 12, 23, 16, 30); // 23:30 ở Việt Nam
    Place at(String status) =>
        samplePlaces.first.withInfo({'status': status, 'status_at': sent.toIso8601String()});
    expect(at('open').availabilityOn(sent.add(const Duration(minutes: 20))), Availability.open);
    expect(at('full').availabilityOn(sent.add(const Duration(minutes: 40))), isNull);
    expect(at('closed').availabilityOn(sent.add(const Duration(days: 9))), Availability.closed);
    expect(at('').availabilityOn(sent), isNull);
    expect(samplePlaces.first.availabilityOn(sent), isNull);
  });

  test('ô cơ sở để trống thì không lấy lại thông tin cũ', () {
    final p = samplePlaces.firstWhere((p) => p.hasPhone && p.hasPrice).withInfo(placeInfo());
    expect((p.hasPhone, p.hasPrice, p.hasHours, p.description), (false, false, false, ''));
  });

  test('ghi giá và số điện thoại đúng kiểu', () {
    expect(priceText(400000, 600000, 'đêm'), '400.000 – 600.000đ / đêm');
    expect(priceText(600000, 400000, 'đêm'), '400.000 – 600.000đ / đêm');
    expect(priceText(null, 250000, 'ngày'), '250.000đ / ngày');
    expect(priceText(null, null, 'ngày'), '');
    expect(priceRangeOf(priceText(1500000, null, 'người')), (low: 1500000, high: 1500000));
    expect(formatPhone('+84 912.345.678'), '0912 345 678');
    expect(formatPhone('02553867211'), '0255 3867 211');
    expect(formatPhone('12345'), isNull);
    // Di động dư một chữ số từng lọt vào app, khách bấm gọi không được.
    expect(formatPhone('0398 8874 846'), isNull);
    expect(phoneProblem('0398 8874 846'), contains('số này có 11'));
    expect(phoneProblem('0912 345 678'), isNull);
    expect(formatPhone('0255 386 721'), isNull);
    for (final p in samplePlaces.where((p) => p.hasPhone)) {
      expect(formatPhone(p.phone), p.phone);
    }
  });

  test('mọi cơ sở có sẵn đều lưu lại được theo giới hạn của quy tắc', () {
    for (final p in samplePlaces) {
      final i = infoOf(p);
      expect('${i['phone']}', matches(r'^[0-9 ]{0,20}$'), reason: p.name);
      expect('${i['price']}'.length, lessThanOrEqualTo(60), reason: p.name);
      expect('${i['hours']}'.length, lessThanOrEqualTo(40), reason: p.name);
      expect('${i['description']}'.length, lessThanOrEqualTo(600), reason: p.name);
      expect(p.name.length, lessThanOrEqualTo(60), reason: p.name);
    }
  });

  test('chữ cơ sở tự gõ được báo là tiếng Việt khi khách xem tiếng Anh', () {
    final p = samplePlaces.first.withInfo({'description': 'Phòng nhìn ra biển', 'hours': 'Nhận phòng từ 12:00'});
    AppLanguage.useEnglish(true);
    addTearDown(() => AppLanguage.useEnglish(false));
    expect(p.shownDescription, 'In Vietnamese: Phòng nhìn ra biển');
    expect(p.shownHours, 'Check-in from 12:00');
  });

  group('báo vào điện thoại chủ app', () {
    final push = PushService.instance;
    const ferry = PushKind.ferry, requests = PushKind.requests;
    List<String> phones() => [
          for (final k in server.docs.keys)
            if (k.startsWith('push_tokens/') || k.startsWith('owner_devices/')) k,
        ];

    setUp(() async {
      debugPushToken = 'may1';
      for (final k in PushKind.values) {
        await StorageService.remove(k.key);
      }
    });
    tearDown(() {
      debugPushToken = null;
      debugPushStuck = false;
    });

    test('chỉ chủ app bật được, đăng xuất thì máy không nhận nữa', () => run(() async {
          await push.init();
          await signIn('khach@vidu.vn');
          expect(await push.enable(requests), contains('chưa mở quyền'));
          expect(push.state(requests), PushState.off);
          await signIn('chu@vidu.vn');
          expect(await push.enable(requests), isNull);
          expect((push.state(requests), push.state(ferry)), (PushState.on, PushState.off));
          expect(phones(), ['owner_devices/may1']);
          account.signOut();
          await pumpEventQueue();
          expect(phones(), isEmpty);
          expect(debugPushToken, isNull);
        }));

    test('đăng xuất lúc mất mạng thì lần mở app sau gỡ tiếp', () => run(() async {
          await signIn('chu@vidu.vn');
          await push.init();
          await push.enable(ferry);
          await push.enable(requests);
          server.online = false;
          account.signOut();
          await pumpEventQueue();
          expect(phones(), hasLength(2));
          server.online = true;
          await push.init();
          await pumpEventQueue();
          expect(phones(), ['push_tokens/may1']);
          expect(push.state(ferry), PushState.on);
        }));

    test('mất mạng, không bỏ được mã của máy: giữ lại để gỡ sau, không ghi là đã tắt', () => run(() async {
          await signIn('chu@vidu.vn');
          await push.init();
          await push.enable(requests);
          server.online = false;
          debugPushStuck = true;
          account.signOut();
          await pumpEventQueue();
          expect(push.state(requests), PushState.on);
          server.online = true;
          debugPushStuck = false;
          await push.init();
          await pumpEventQueue();
          expect(phones(), isEmpty);
          expect(debugPushToken, isNull);
        }));

    test('hai loại tin bật, tắt riêng, dù máy chỉ có một mã', () => run(() async {
          await signIn('chu@vidu.vn');
          await push.enable(ferry);
          await push.enable(requests);
          server.online = false;
          expect(await push.disable(ferry), contains('Chưa tắt được'));
          expect(push.state(ferry), PushState.on);
          server.online = true;
          expect(await push.disable(ferry), isNull);
          // Bỏ mã của máy lúc này thì tin có yêu cầu mới cũng mất theo.
          expect(debugPushToken, 'may1');
          expect((push.state(ferry), push.state(requests)), (PushState.off, PushState.on));
          expect(await push.disable(requests), isNull);
          expect(phones(), isEmpty);
          expect(debugPushToken, isNull);
        }));

    test('mã của máy đổi thì đăng ký lại cả hai loại', () => run(() async {
          await signIn('chu@vidu.vn');
          await push.enable(ferry);
          await push.enable(requests);
          debugPushToken = 'may2';
          await push.init();
          expect(phones()..sort(), ['owner_devices/may2', 'push_tokens/may2']);
        }));

    test('đếm số đang chờ cho chủ app, tài khoản khác thì không', () => run(() async {
          await signIn('coso@vidu.vn');
          await ask();
          expect(PartnerAdmin.waiting.value, 0);
          await signIn('chu@vidu.vn');
          await pumpEventQueue();
          expect(PartnerAdmin.waiting.value, 1);
          server.online = false;
          await PartnerAdmin.count();
          expect(PartnerAdmin.waiting.value, 1);
          server.online = true;
          account.signOut();
          expect(PartnerAdmin.waiting.value, 0);
        }));
  });

  group('màn hình', () {
    Future<void> show(WidgetTester t, Widget page, {double width = 320, double scale = 1.5}) async {
      t.view.physicalSize = Size(width, 5200);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(MaterialApp(
        theme: AppTheme.light,
        builder: (c, child) =>
            MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
        home: page,
      ));
      for (var i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    testWidgets('chưa đăng nhập, chưa xác minh, gửi yêu cầu, chờ duyệt', (t) => run(() async {
          await show(t, const PartnerScreen());
          expect(find.text('Tự cập nhật cơ sở của bạn'), findsOneWidget);
          await signIn('coso@vidu.vn', verified: false);
          await t.pump();
          expect(find.text('Xác minh email trước'), findsOneWidget);
          server.users['coso@vidu.vn']!['verified'] = true;
          await t.tap(find.text('Tôi đã xác minh'));
          await t.pumpAndSettle();
          await t.tap(find.text('Gửi yêu cầu'));
          await t.pump();
          expect(find.text('Chọn cơ sở của bạn.'), findsOneWidget);
          await t.tap(find.text('Chưa có ở đây'));
          await t.pump();
          await t.enterText(find.byType(TextField).first, 'Nhà mới');
          await t.enterText(find.byType(TextField).last, '0912345678');
          await t.tap(find.text('Gửi yêu cầu'));
          await t.pumpAndSettle();
          expect(find.text('Đang chờ duyệt'), findsOneWidget);
          expect(t.takeException(), isNull);
        }));

    testWidgets('báo còn phòng, sửa giá, khách thấy ngay', (t) => run(() async {
          await signIn('coso@vidu.vn');
          server.docs['partners/coso@vidu.vn'] = {
            'fields': {
              'places': {'stringValue': 'h1'}
            }
          };
          await access.refresh();
          await show(t, const PartnerScreen());
          await t.tap(find.text('Hôm nay còn phòng'));
          await t.pumpAndSettle();
          expect(placeById('h1')!.availability, Availability.open);
          await t.tap(find.text('Sửa thông tin'));
          await t.pumpAndSettle();
          await t.enterText(find.byType(TextField).at(0), '350000');
          await t.enterText(find.byType(TextField).at(1), '');
          await t.tap(find.text('Lưu'));
          await t.pumpAndSettle();
          expect(find.text('Đã lưu. Khách mở app sẽ thấy.'), findsOneWidget);
          final p = placeById('h1')!;
          expect((p.priceRange, p.availability), ('350.000đ / đêm', Availability.open));
          await show(t, const PlaceDetailScreen(placeId: 'h1'));
          expect(find.text('Hôm nay còn phòng'), findsOneWidget);
          expect(find.textContaining('350.000đ / đêm'), findsOneWidget);
          expect(t.takeException(), isNull);
        }));

    testWidgets('sửa giá dở mà quay lại thì hỏi; rời trang lúc đang lưu không đóng nhầm trang trước', (t) => run(() async {
          await signIn('coso@vidu.vn');
          server.docs['partners/coso@vidu.vn'] = {
            'fields': {
              'places': {'stringValue': 'h1'}
            }
          };
          await access.refresh();
          await show(t, const PartnerScreen());
          await t.tap(find.text('Sửa thông tin'));
          await t.pumpAndSettle();
          await t.enterText(find.byType(TextField).at(0), '350000');
          await t.pump();
          await t.binding.handlePopRoute();
          await t.pumpAndSettle();
          expect(find.text('Bạn chưa bấm Lưu'), findsOneWidget);
          await t.tap(find.text('Ở lại'));
          await t.pumpAndSettle();
          // Rời trang khi lệnh lưu chưa xong; lưu xong đúng lúc trang còn đang trượt ra.
          final slow = Completer<void>();
          server.wait = slow.future;
          await t.tap(find.text('Lưu'));
          await t.pump();
          t.state<NavigatorState>(find.byType(Navigator)).pop();
          await t.pump(const Duration(milliseconds: 50));
          server.wait = null;
          slow.complete();
          await t.pumpAndSettle();
          expect(find.byType(PartnerScreen), findsOneWidget);
          expect(placeById('h1')!.priceRange, '350.000đ / đêm');
          expect(t.takeException(), isNull);
        }));

    testWidgets('quy tắc cũ thì báo chưa mở', (t) => run(() async {
          server.partnerRules = false;
          await signIn('coso@vidu.vn');
          await show(t, const PartnerScreen());
          expect(find.text('Phần này chưa mở'), findsOneWidget);
        }));

    testWidgets('trang quản trị: chưa đăng nhập hoặc khách thường thì chỉ thấy lời mời, có lối đi tiếp', (t) => run(() async {
          for (final page in const [MapPointsScreen(), AdminPlacesScreen(), AdminReviewsScreen(), AdminPartnersScreen(), AdminPeopleScreen()]) {
            await show(t, page);
            expect(find.widgetWithText(ElevatedButton, 'Đăng nhập quản trị'), findsOneWidget, reason: '$page');
            expect(t.takeException(), isNull);
          }
          await signIn('khach@vidu.vn');
          for (final page in const [MapPointsScreen(), AdminPlacesScreen(), AdminReviewsScreen(), AdminPartnersScreen(), AdminPeopleScreen()]) {
            await show(t, page);
            expect(find.widgetWithText(ElevatedButton, 'Mở Bảng quản trị'), findsOneWidget, reason: '$page');
            expect(find.byType(FloatingActionButton), findsNothing);
          }
        }));

    testWidgets('chủ app ghim vị trí cho cơ sở chưa có', (t) => run(() async {
          await signIn('chu@vidu.vn');
          await show(t, const MapPointsScreen());
          final missing = find.textContaining('Cơ sở chưa có vị trí (');
          expect(missing, findsOneWidget);
          await t.tap(find.text(placeById('h1')!.name));
          await t.pumpAndSettle();
          expect(find.widgetWithText(TextField, placeById('h1')!.name), findsOneWidget);
          await t.enterText(find.byType(TextField).at(1), '15.3755, 109.1130');
          await t.pump();
          await t.ensureVisible(find.text('Lưu lên bản đồ'));
          await t.pump();
          await t.tap(find.text('Lưu lên bản đồ'));
          await t.pumpAndSettle();
          expect(pointOf('h1')?.position.latitude, 15.3755);
          expect(placeOf(pointOf('h1')!)?.id, 'h1');
          expect(t.takeException(), isNull);
          MapPoints.instance.debugSet({});
        }));

    testWidgets('chủ app ghim vị trí cho điểm đến chưa có: ghim mang mã của điểm', (t) => run(() async {
          await signIn('chu@vidu.vn');
          await show(t, const MapPointsScreen());
          final well = sightById('sight_xola')!;
          await t.scrollUntilVisible(find.text(well.name), 300, scrollable: find.byType(Scrollable).first);
          await t.ensureVisible(find.text(well.name));
          await t.pumpAndSettle();
          await t.tap(find.text(well.name));
          await t.pumpAndSettle();
          expect(find.widgetWithText(TextField, well.name), findsOneWidget);
          await t.enterText(find.byType(TextField).at(1), '15.3712, 109.1130');
          await t.pump();
          await t.ensureVisible(find.text('Lưu lên bản đồ'));
          await t.pump();
          await t.tap(find.text('Lưu lên bản đồ'));
          await t.pumpAndSettle();
          expect(sightPoint(well)?.position.latitude, 15.3712);
          expect(sightPoint(well)?.category, 'sight');
          expect(t.takeException(), isNull);
          MapPoints.instance.debugSet({});
        }));

    testWidgets('chủ app duyệt trên màn hình nhỏ, chữ to', (t) => run(() async {
          await signIn('coso@vidu.vn');
          await ask();
          await signIn('chu@vidu.vn');
          await show(t, const AdminPartnersScreen());
          expect(find.text(placeById('h1')!.name), findsOneWidget);
          await t.tap(find.text('Duyệt'));
          await t.pumpAndSettle();
          await t.tap(find.text('Duyệt').last);
          await t.pumpAndSettle();
          expect(find.text('Không có yêu cầu nào.'), findsOneWidget);
          expect(find.text('coso@vidu.vn'), findsOneWidget);
          expect(t.takeException(), isNull);
        }));

    testWidgets('chủ app được nhắc ở tab Cá nhân, bật báo trên máy, thấy yêu cầu vừa tới', (t) => run(() async {
          debugPushToken = 'may1';
          addTearDown(() => debugPushToken = null);
          await signIn('coso@vidu.vn');
          await ask();
          await signIn('chu@vidu.vn');
          await show(t, const Scaffold(body: AccountScreen()));
          expect(find.text('1 cơ sở đang chờ duyệt'), findsOneWidget);
          await show(t, const AdminDashboard());
          expect(find.text('Duyệt cơ sở, 1 đang chờ'), findsOneWidget);
          expect(find.text('Cần cập nhật quy tắc bảo mật'), findsNothing);

          await show(t, const AdminPartnersScreen());
          await t.tap(find.byType(Switch));
          await t.pumpAndSettle();
          expect(server.docs, contains('owner_devices/may1'));
          expect(find.textContaining('Đang bật trên máy này'), findsOneWidget);

          // Bấm thông báo lúc trang đang mở: danh sách tự có yêu cầu mới. Mất mạng thì giữ danh sách cũ.
          server.docs['partner_requests/x'] = {
            'fields': {
              for (final e in {'name': 'Nhà mới tới', 'category': 'stay', 'phone': '0912 345 678', 'area': 'An Hải'}.entries)
                e.key: {'stringValue': e.value}
            }
          };
          AppRefresh.instance.tick.value++;
          await t.pumpAndSettle();
          expect(find.text('Nhà mới tới'), findsOneWidget);
          server.online = false;
          AppRefresh.instance.tick.value++;
          await t.pumpAndSettle();
          expect(find.text('Nhà mới tới'), findsOneWidget);
          server.online = true;
          expect(t.takeException(), isNull);
        }));

    testWidgets('Firebase chưa có phần báo tin: chưa hiện nút bật, chỉ cách cập nhật quy tắc', (t) => run(() async {
          server.alertRules = false;
          await signIn('chu@vidu.vn');
          await show(t, const AdminPartnersScreen());
          expect(find.byType(Switch), findsNothing);
          await show(t, const AdminDashboard());
          expect(find.textContaining('App vừa có thêm tin báo khi có cơ sở gửi yêu cầu.'), findsOneWidget);
          expect(t.takeException(), isNull);
        }));

    testWidgets('cơ sở mới chưa có gì vẫn hiện gọn cho khách', (t) => run(() async {
          places.debugSet(added: {
            'c1': {'name': 'Nhà mới', 'category': 'stay', 'area': 'An Hải, Đảo Lớn'}
          });
          await show(t, const PlaceDetailScreen(placeId: 'c1'));
          expect(find.text('Giới thiệu'), findsNothing);
          expect(find.textContaining('cần cập nhật'), findsNothing);
          expect(t.takeException(), isNull);
        }));
  });
}
