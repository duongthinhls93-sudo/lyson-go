import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lyson_go/core/services/account.dart';
import 'package:lyson_go/core/services/firebase_rest.dart';
import 'package:lyson_go/core/services/language.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/core/utils/money.dart';
import 'package:lyson_go/features/account/data/account_sync.dart';
import 'package:lyson_go/features/admin/screens/admin_partners_screen.dart';
import 'package:lyson_go/features/admin/screens/map_points_screen.dart';
import 'package:lyson_go/features/map/data/map_points.dart';
import 'package:lyson_go/features/booking/data/places.dart';
import 'package:lyson_go/features/booking/data/sample_places.dart';
import 'package:lyson_go/features/booking/screens/place_detail_screen.dart';
import 'package:lyson_go/features/partner/data/partner_access.dart';
import 'package:lyson_go/features/partner/screens/partner_edit_screen.dart';
import 'package:lyson_go/features/partner/screens/partner_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'account_test.dart' show FakeFirebase;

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

    testWidgets('quy tắc cũ thì báo chưa mở', (t) => run(() async {
          server.partnerRules = false;
          await signIn('coso@vidu.vn');
          await show(t, const PartnerScreen());
          expect(find.text('Phần này chưa mở'), findsOneWidget);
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
