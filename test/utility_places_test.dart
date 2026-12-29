import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lyson_go/core/data/spots.dart';
import 'package:lyson_go/core/services/account.dart';
import 'package:lyson_go/core/services/firebase_rest.dart';
import 'package:lyson_go/core/services/language.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/features/admin/screens/admin_dashboard.dart';
import 'package:lyson_go/features/admin/screens/admin_places_screen.dart';
import 'package:lyson_go/features/admin/screens/map_points_screen.dart';
import 'package:lyson_go/features/booking/data/places.dart';
import 'package:lyson_go/features/booking/data/sample_places.dart';
import 'package:lyson_go/features/booking/screens/place_detail_screen.dart';
import 'package:lyson_go/features/booking/widgets/availability_badge.dart';
import 'package:lyson_go/features/booking/widgets/place_facts.dart';
import 'package:lyson_go/features/chat/data/chat_places.dart';
import 'package:lyson_go/features/chat/data/chat_service.dart';
import 'package:lyson_go/features/chat/data/chat_text.dart' show Question;
import 'package:lyson_go/features/map/data/map_points.dart';
import 'package:lyson_go/features/partner/data/partner_access.dart';
import 'package:lyson_go/features/partner/screens/partner_edit_screen.dart';
import 'package:lyson_go/features/partner/screens/partner_screen.dart';
import 'package:lyson_go/features/reviews/widgets/place_reviews.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'account_test.dart' show FakeFirebase;

/// Tiệm thuốc tây và cây xăng: đăng ký, duyệt, hiện cho khách.
void main() {
  late FakeFirebase server;
  final account = Account.instance, access = PartnerAccess.instance, places = Places.instance;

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
    AppLanguage.useEnglish(false);
  });

  Future<void> run(Future<void> Function() body) => http.runWithClient(body, () => server.client);

  Future<void> signIn(String email) async {
    account.signOut();
    if (server.users.containsKey(email)) {
      await account.signIn(email, 'matkhau123');
    } else {
      await account.signUp(name: 'Lan', email: email, password: 'matkhau123');
      server.users[email]!['verified'] = true;
    }
    await account.refresh();
    access.start();
    await access.refresh();
  }

  Future<void> ask(String category, {String place = '', String name = 'Tiệm thuốc Thử'}) =>
      access.send(placeId: place, name: name, category: category, area: 'An Vĩnh, Đảo Lớn', phone: '0912 345 678');

  Map<String, dynamic> pin(String name, String category, {String phone = '', String hours = ''}) => {
        'name': name, 'category': category, 'lat': 15.3745, 'lng': 109.1125, //
        'description': '', 'phone': phone, 'hours': hours, 'place_id': '', 'needs_boat': false,
      };

  test('tiệm thuốc gửi yêu cầu, chủ app duyệt, khách tìm thấy', () => run(() async {
        expect(searchSpots('nhà thuốc').map((s) => s.id), contains('health_center'),
            reason: 'chưa có tiệm thuốc nào thì chỉ tới Trung tâm Y tế');
        await signIn('coso@vidu.vn');
        await ask('pharmacy');
        await signIn('chu@vidu.vn');
        await PartnerAdmin.approve((await PartnerAdmin.requests())!.single);
        final p = allPlaces.singleWhere((p) => p.category == 'pharmacy');
        expect((p.name, p.phone, p.isUtility), ('Tiệm thuốc Thử', '0912 345 678', true));
        for (final q in ['nhà thuốc', 'tiem thuoc tay', 'thuốc tây', 'mua thuốc']) {
          expect(searchSpots(q).map((s) => s.id), [p.id], reason: q);
        }
        // Chưa ghim vị trí thì mở trang của tiệm.
        expect(searchSpots('nhà thuốc').single.route, '/place/${p.id}');
      }));

  test('cây xăng có sẵn trên bản đồ nhận được luôn, sửa xong khách thấy', () => run(() async {
        expect(placeById('util_fuel')!.category, 'fuel');
        expect(placeById('util_fuel')!.hasPhone, isFalse);
        await signIn('coso@vidu.vn');
        await ask('fuel', place: 'util_fuel', name: 'Cây xăng');
        await signIn('chu@vidu.vn');
        await PartnerAdmin.approve((await PartnerAdmin.requests())!.single);
        await signIn('coso@vidu.vn');
        expect(access.placeIds, ['util_fuel']);
        await places.saveInfo('util_fuel',
            {...infoOf(placeById('util_fuel')!), 'phone': '0912 345 678', 'hours': '05:00 – 21:00'}, await account.idToken());
        expect(allPlaces.where((p) => p.category == 'fuel').single.phone, '0912 345 678');
      }));

  test('Firebase còn quy tắc cũ thì không gửi được loại mới, loại cũ vẫn gửi được', () => run(() async {
        server.kindRules = false;
        await signIn('coso@vidu.vn');
        expect(account.kindsReady, isFalse);
        await expectLater(ask('fuel'), throwsA(isA<FirebaseRestException>()));
        await ask('stay');
      }));

  test('gõ "cây xăng", "hết xăng", "gas station" đều ra cây xăng và mở thẳng bản đồ', () {
    for (final q in ['cây xăng', 'cay xang', 'hết xăng', 'đổ xăng', 'xăng']) {
      final found = searchSpots(q);
      expect((found.first.id, found.first.route), ('util_fuel', null), reason: q);
    }
    AppLanguage.useEnglish(true);
    for (final q in ['gas station', 'petrol', 'fuel']) {
      expect(searchSpots(q).first.id, 'util_fuel', reason: q);
    }
    expect(placeById('util_fuel')!.shownDescription, startsWith('By the junction'));
  });

  test('chữ báo cho khách hợp với từng loại', () {
    expect(availabilitiesOf('fuel').map((a) => availabilityText(a, 'fuel')), ['Hôm nay mở cửa', 'Hôm nay hết xăng', 'Đang tạm nghỉ']);
    expect(availabilitiesOf('pharmacy').map((a) => availabilityText(a, 'pharmacy')), ['Hôm nay mở cửa', 'Đang tạm nghỉ']);
    expect(availabilitiesOf('stay'), Availability.values);
  });

  test('trợ lý: chưa có gì mới thì trả lời như cũ, có thêm thì kể ra', () {
    ChatReplyOf ask(String q) => (
          text: ChatService.findEntry(q)!.reply!(Question(q)).text,
          route: ChatService.findEntry(q)!.reply!(Question(q)).route
        );
    expect(ask('đổ xăng ở đâu').text, contains('Hòn Vung'));
    expect(ask('mua thuốc ở đâu').text, contains('Trung tâm Y tế'));
    MapPoints.instance.debugSet({
      'p1': pin('Tiệm thuốc Thử', 'pharmacy', phone: '0912 345 678', hours: '07:00 – 21:00'),
      'p2': pin('Cây xăng Thử', 'fuel', phone: '0987 654 321'),
    });
    final drug = ask('mua thuốc ở đâu'), gas = ask('đổ xăng ở đâu');
    expect(drug.text, allOf(contains('Tiệm thuốc Thử'), contains('0912 345 678'), contains('07:00 – 21:00'), contains('Trung tâm Y tế')));
    expect(drug.route, '/map?point=p1');
    expect(gas.text, allOf(contains('Cây xăng Thử'), contains('0987 654 321')));
    expect(gas.route, '/map?layer=fuel');
    // Nơi đang tạm nghỉ thì không giới thiệu.
    places.debugSet(info: {'p1': {'status': 'closed'}});
    expect(utilityPlaces('pharmacy'), isEmpty);
    expect(ask('mua thuốc ở đâu').text, contains('Mình chưa có địa chỉ'));
  });

  group('màn hình', () {
    Future<void> show(WidgetTester t, Widget page) async {
      t.view.physicalSize = const Size(320, 5200);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(MaterialApp(
        theme: AppTheme.light,
        builder: (c, child) =>
            MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: const TextScaler.linear(1.5)), child: child!),
        home: page,
      ));
      await t.pumpAndSettle();
    }

    testWidgets('khách xem tiệm thuốc: có gọi, chỉ đường; không có giá, hành trình, đánh giá', (t) => run(() async {
          MapPoints.instance.debugSet({'p1': pin('Tiệm thuốc Thử', 'pharmacy', phone: '0912 345 678', hours: '24/24')});
          await show(t, const PlaceDetailScreen(placeId: 'p1'));
          expect(find.text('Tiệm thuốc tây'), findsOneWidget);
          expect(find.text('Gọi điện'), findsOneWidget);
          expect(find.text('Chỉ đường'), findsOneWidget);
          expect(find.textContaining('giá'), findsNothing);
          expect(find.byType(AddToTripButton), findsNothing);
          expect(find.byType(PlaceReviews), findsNothing);
          expect(t.takeException(), isNull);
        }));

    testWidgets('mẫu đăng ký có hai loại mới, chọn cây xăng thì có sẵn cây xăng', (t) => run(() async {
          await signIn('coso@vidu.vn');
          await show(t, const PartnerScreen());
          expect(find.text('Tiệm thuốc tây'), findsOneWidget);
          await t.tap(find.text('Cây xăng'));
          await t.pumpAndSettle();
          expect(find.text('Cây xăng'), findsNWidgets(2));
          expect(find.text('Cây xăng: Cạnh ngã ba phía đông bắc núi Hòn Vung.'), findsOneWidget);
          expect(t.takeException(), isNull);
        }));

    testWidgets('quy tắc cũ: ẩn hai loại mới, chủ app được nhắc cập nhật', (t) => run(() async {
          server.kindRules = false;
          await signIn('coso@vidu.vn');
          await show(t, const PartnerScreen());
          expect(find.text('Lưu trú'), findsOneWidget);
          expect(find.text('Tiệm thuốc tây'), findsNothing);
          await signIn('chu@vidu.vn');
          await show(t, const MapPointForm());
          expect(find.text('Tiện ích'), findsOneWidget);
          expect(find.text('Cây xăng'), findsNothing);
          await show(t, const AdminDashboard());
          expect(find.textContaining('App vừa có thêm đăng ký cho tiệm thuốc tây và cây xăng.'), findsOneWidget);
          expect(t.takeException(), isNull);
        }));

    testWidgets('cây xăng tự cập nhật: báo hết xăng, không có ô giá và mã đánh giá', (t) => run(() async {
          await signIn('coso@vidu.vn');
          server.docs['partners/coso@vidu.vn'] = {
            'fields': {
              'places': {'stringValue': 'util_fuel'}
            }
          };
          await access.refresh();
          await show(t, const PartnerScreen());
          expect(find.text('Mã để khách đánh giá'), findsNothing);
          expect(find.text('Chưa có giá'), findsNothing);
          await t.tap(find.text('Hôm nay hết xăng'));
          await t.pumpAndSettle();
          expect(placeById('util_fuel')!.availability, Availability.full);
          await show(t, PartnerEditScreen(place: placeById('util_fuel')!));
          expect(find.textContaining('Giá mỗi'), findsNothing);
          expect(find.textContaining('Không cần ghi giá'), findsOneWidget);
          await t.tap(find.text('Lưu'));
          await t.pumpAndSettle();
          expect(server.docs['place_info/util_fuel']!['fields']['price']['stringValue'], '');
          expect(t.takeException(), isNull);
        }));

    testWidgets('trang xác minh: hỏi giờ mở cửa thay vì giá', (t) => run(() async {
          await signIn('chu@vidu.vn');
          await show(t, const AdminPlacesScreen());
          await t.tap(find.text('Cây xăng'));
          await t.pumpAndSettle();
          expect(find.textContaining('số điện thoại, giờ mở cửa'), findsOneWidget);
          expect(find.text('Chưa có giờ mở cửa'), findsOneWidget);
          expect(find.text('Mã để khách đánh giá'), findsNothing);
          expect(t.takeException(), isNull);
        }));
  });
}

typedef ChatReplyOf = ({String text, String? route});
