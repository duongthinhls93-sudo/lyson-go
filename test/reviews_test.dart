import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart' show Position;
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:lyson_go/core/services/account.dart';
import 'package:lyson_go/core/services/firebase_rest.dart';
import 'package:lyson_go/core/services/language.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/features/account/data/account_sync.dart';
import 'package:lyson_go/features/admin/screens/admin_dashboard.dart';
import 'package:lyson_go/features/admin/screens/admin_reviews_screen.dart';
import 'package:lyson_go/features/auth/widgets/login_form.dart';
import 'package:lyson_go/features/booking/data/places.dart';
import 'package:lyson_go/features/booking/data/sample_places.dart';
import 'package:lyson_go/features/booking/screens/place_detail_screen.dart';
import 'package:lyson_go/features/booking/widgets/place_card.dart';
import 'package:lyson_go/features/partner/data/partner_access.dart';
import 'package:lyson_go/features/partner/screens/partner_screen.dart';
import 'package:lyson_go/features/reviews/data/code_sign.dart';
import 'package:lyson_go/features/reviews/data/reviews.dart';
import 'package:lyson_go/features/reviews/data/visits.dart';
import 'package:lyson_go/features/reviews/screens/place_code_screen.dart';
import 'package:lyson_go/features/reviews/screens/review_screen.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'account_test.dart' show FakeFirebase;

final account = Account.instance, reviews = Reviews.instance, visits = Visits.instance, access = PartnerAccess.instance;

/// Cơ sở có vị trí trên bản đồ, và cơ sở chưa có.
final here = allPlaces.firstWhere((p) => p.category == 'stay' && pointOf(p.id) != null);
final nowhere = allPlaces.firstWhere((p) => pointOf(p.id) == null);

Position at(Place p, {double north = 0, double accuracy = 10}) {
  final point = pointOf(p.id)!.position;
  return Position(
    // Một độ vĩ khoảng 111 km.
    latitude: point.latitude + north / 111000, longitude: point.longitude, timestamp: DateTime(2026), accuracy: accuracy, //
    altitude: 0, altitudeAccuracy: 0, heading: 0, headingAccuracy: 0, speed: 0, speedAccuracy: 0,
  );
}

Map<String, dynamic> review(String place, {int stars = 4, String text = 'Phòng sạch, chủ nhà vui tính.', String name = 'Lan', String how = 'gps', int day = 20}) => {
      'place': place, 'stars': stars, 'text': text, 'name': name, 'how': how, //
      'created_at': '2026-12-${day}T03:00:00Z', 'updated_at': '2026-12-${day}T03:00:00Z',
    };

Matcher fails(String code) => throwsA(isA<FirebaseRestException>().having((e) => e.code, 'code', code));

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
    for (final p in allPlaces) {
      StorageService.remove('review_draft_${p.id}');
    }
    StorageService.remove('reviews_at');
    server = FakeFirebase();
    account.signOut();
    visits.debugClear();
    reviews.debugSet({}, ready: false);
    Places.instance.debugSet();
  });
  tearDown(() {
    account.signOut();
    AppLanguage.useEnglish(false);
  });

  Future<void> run(Future<void> Function() body) => http.runWithClient(body, () => server.client);

  Future<void> signIn(String email, {String name = 'Lan'}) async {
    account.signOut();
    if (server.users.containsKey(email)) {
      await account.signIn(email, 'matkhau123');
    } else {
      await account.signUp(name: name, email: email, password: 'matkhau123');
      server.users[email]!['verified'] = true;
    }
    await account.refresh();
    access.start();
    await access.refresh();
  }

  /// Đánh giá đã có trên máy chủ và đã tải về máy.
  Future<void> seed(Map<String, Map<String, dynamic>> docs) async {
    server.docs.removeWhere((k, _) => k.startsWith('reviews/'));
    for (final e in docs.entries) {
      server.docs['reviews/${e.key}'] = {'fields': FirestoreRest.encodeFields(e.value)};
    }
    await reviews.refresh(force: true);
  }

  Future<void> asOwnerOf(String place, String email) async {
    server.docs['partners/$email'] = {
      'fields': FirestoreRest.encodeFields({'places': place, 'added_at': 'x'})
    };
    await signIn(email);
  }

  test('mã QR của cơ sở: đọc đúng, từ chối mã lạ', () {
    expect(reviewFromQr(reviewUrl('h1', 'ABCD234567')), ('h1', 'ABCD234567'));
    expect(reviewFromQr(' ${reviewUrl('c1a_2', 'ABCD234567')}\n'), ('c1a_2', 'ABCD234567'));
    for (final raw in [
      null,
      '',
      'https://vidu.vn/#/review/h1?ma=ABCD234567',
      '${reviewBase}h1',
      '${reviewBase}h1?ma=abc',
      '${reviewBase}h1/../x?ma=ABCD234567',
      '${reviewBase}h1?ma=ABCD234567&x=1',
    ]) {
      expect(reviewFromQr(raw), isNull, reason: '$raw');
    }
  });

  test('gần cơ sở thì tính là đã đến, xa thì không', () {
    expect(isAtPlace(0, 5), isTrue);
    expect(isAtPlace(150, 0), isTrue);
    expect(isAtPlace(200, 60), isTrue);
    expect(isAtPlace(200, 10), isFalse);
    // Máy báo sai số rất lớn cũng không được nhận là đang ở đó.
    expect(isAtPlace(400, 5000), isFalse);
  });

  test('chưa đến thì không viết được, đến rồi viết, sửa, xoá', () => run(() async {
        await signIn('khach@vidu.vn');
        await expectLater(reviews.save('h1', stars: 5, text: 'Hay', name: 'Lan'), fails('NO_VISIT'));

        visits.add('h1', VisitHow.gps);
        await reviews.save('h1', stars: 4, text: '  Phòng sạch ', name: 'Lan');
        final first = reviews.mineAt('h1')!;
        expect((first.stars, first.text, first.name, first.how), (4, 'Phòng sạch', 'Lan', VisitHow.gps));

        await reviews.save('h1', stars: 2, text: 'Hết nước nóng', name: 'Lan');
        expect(reviews.of('h1').single.stars, 2);
        expect(reviews.mineAt('h1')!.createdAt, first.createdAt);

        // Máy khác tải về thì thấy; đăng nhập trên máy mới thì không phải xác nhận lại.
        visits.debugClear();
        reviews.debugSet({});
        await reviews.refresh(force: true);
        expect(reviews.averageOf('h1'), 2);
        expect((await visits.confirm('h1')).how, VisitHow.gps);

        await reviews.deleteMine('h1');
        expect(reviews.of('h1'), isEmpty);
        expect(server.docs.keys.where((k) => k.startsWith('reviews/')), isEmpty);
      }));

  test('mã đúng mới được nhận; đổi mã thì mã cũ hết dùng', () => run(() async {
        await asOwnerOf('h1', 'coso@vidu.vn');
        final code = await PlaceCodes.load('h1');
        expect(code, matches(r'^[A-HJKMNP-Z2-9]{10}$'));
        expect(await PlaceCodes.load('h1'), code);
        await expectLater(PlaceCodes.load('h2'), throwsA(isA<FirebaseRestException>()));

        await signIn('khach@vidu.vn');
        visits.add('h1', VisitHow.code, code: 'SAISAISAI2');
        await expectLater(visits.confirm('h1'), fails('WRONG_CODE'));
        expect(visits.of('h1'), isNull);
        visits.add('h1', VisitHow.code, code: code);
        await reviews.save('h1', stars: 5, text: '', name: 'Lan');
        expect(reviews.mineAt('h1')!.how, VisitHow.code);

        await signIn('coso@vidu.vn');
        expect(await PlaceCodes.change('h1'), isNot(code));
        await signIn('khach2@vidu.vn');
        visits.debugClear();
        visits.add('h1', VisitHow.code, code: code);
        await expectLater(visits.confirm('h1'), fails('WRONG_CODE'));
      }));

  test('quét mã sau khi đã xác nhận bằng vị trí thì đổi thành khách của cơ sở', () => run(() async {
        await asOwnerOf('h1', 'coso@vidu.vn');
        final code = await PlaceCodes.load('h1');
        await signIn('khach@vidu.vn');
        visits.add('h1', VisitHow.gps);
        await reviews.save('h1', stars: 4, text: '', name: 'Lan');
        visits.add('h1', VisitHow.code, code: code);
        await reviews.save('h1', stars: 4, text: '', name: 'Lan');
        expect(reviews.mineAt('h1')!.how, VisitHow.code);
        // Vị trí không đè lên mã.
        visits.add('h1', VisitHow.gps);
        expect(visits.of('h1')!.how, VisitHow.code);
      }));

  test('cơ sở không tự khen mình; quản trị gỡ thì người viết không đăng lại được', () => run(() async {
        await asOwnerOf('h1', 'coso@vidu.vn');
        visits.add('h1', VisitHow.gps);
        await expectLater(reviews.save('h1', stars: 5, text: '', name: 'Chủ nhà'), fails('REVIEW_REFUSED'));

        await signIn('khach@vidu.vn');
        await reviews.save('h1', stars: 1, text: 'Vào nhóm của tôi mua rẻ hơn', name: 'Bán hàng');
        final bad = reviews.mineAt('h1')!;
        await signIn('coso@vidu.vn');
        await reviews.report(bad, ReportReason.ad);

        await signIn('chu@vidu.vn');
        expect(await ReviewAdmin.reports(), {bad.id: ReportReason.ad});
        expect(ReviewAdmin.reported.value, 1);
        await ReviewAdmin.remove(bad);
        expect(await ReviewAdmin.reports(), isEmpty);
        expect(reviews.of('h1'), isEmpty);

        await signIn('khach@vidu.vn');
        await expectLater(reviews.save('h1', stars: 1, text: '', name: 'Bán hàng'), fails('REVIEW_REMOVED'));
      }));

  test('đăng xuất thì lần đến theo tài khoản; xoá tài khoản thì mất cả đánh giá', () => run(() async {
        await signIn('khach@vidu.vn');
        visits.add('h1', VisitHow.gps);
        await reviews.save('h1', stars: 4, text: '', name: 'Lan');
        visits.add('h2', VisitHow.gps);
        await AccountSync.instance.signOut();
        expect((visits.of('h1'), visits.of('h2')?.how), (null, VisitHow.gps));

        await signIn('khach@vidu.vn');
        await visits.confirm('h1');
        await visits.confirm('h2');
        await AccountSync.instance.deleteAccount('matkhau123');
        expect(server.docs.keys.where((k) => k.contains('uid0')), isEmpty);
        expect(server.users, isEmpty);
      }));

  test('đăng bài trong lúc đang tải danh sách thì bài không bị mất', () => run(() async {
        await signIn('khach@vidu.vn');
        visits.add('h1', VisitHow.gps);
        final slow = reviews.refresh(force: true);
        await reviews.save('h1', stars: 4, text: '', name: 'Lan');
        await slow;
        expect(reviews.mineAt('h1'), isNotNull);
      }));

  test('mất mạng vẫn đọc được bản đã lưu, dữ liệu hỏng thì bỏ qua', () => run(() async {
        server.docs['reviews/h1_a'] = {'fields': FirestoreRest.encodeFields(review('h1', stars: 5))};
        server.docs['reviews/h1_b'] = {'fields': FirestoreRest.encodeFields(review('h1', stars: 4, day: 22))};
        server.docs['reviews/h1_c'] = {'fields': FirestoreRest.encodeFields(review('h1', stars: 9))};
        server.docs['reviews/h2_d'] = {'fields': FirestoreRest.encodeFields(review('h1'))};
        server.docs['reviews/h1_e'] = {'fields': FirestoreRest.encodeFields({'place': 'h1'})};
        await reviews.refresh(force: true);
        expect(reviews.ready, isTrue);
        expect([for (final r in reviews.of('h1')) r.stars], [4, 5]);
        expect(ratingText(reviews.averageOf('h1')!), '4,5');
        server.online = false;
        await reviews.refresh(force: true);
        expect((reviews.ready, reviews.of('h1').length), (true, 2));
        // Firebase trở về quy tắc cũ thì khách không thấy nút viết nữa.
        server
          ..online = true
          ..reviewRules = false;
        await reviews.refresh(force: true);
        expect(reviews.ready, isFalse);
      }));

  // ---- Màn hình ----

  Future<GoRouter> open(WidgetTester tester, String start,
      {Size size = const Size(390, 2400), double scale = 1, Position? position}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(initialLocation: start, routes: [
      GoRoute(path: '/place/:id', builder: (_, s) => PlaceDetailScreen(placeId: s.pathParameters['id']!)),
      GoRoute(
        path: '/review/:id',
        builder: (_, s) => ReviewScreen(
          placeId: s.pathParameters['id']!,
          code: s.uri.queryParameters['ma'] ?? '',
          locate: () async => position,
        ),
      ),
      GoRoute(path: '/scan', builder: (_, __) => const Scaffold(body: Text('TRANG QUÉT'))),
      GoRoute(path: '/login', builder: (_, __) => const Scaffold(body: Text('TRANG ĐĂNG NHẬP'))),
      GoRoute(path: '/admin', builder: (_, __) => const AdminDashboard()),
      GoRoute(path: '/admin/reviews', builder: (_, __) => const AdminReviewsScreen()),
      GoRoute(path: '/partner', builder: (_, __) => const PartnerScreen()),
      GoRoute(
          path: '/card/:id',
          builder: (_, s) => Scaffold(body: ListView(children: [PlaceCard(placeById(s.pathParameters['id']!)!)]))),
      GoRoute(path: '/code/:id', builder: (_, s) => PlaceCodeScreen(place: placeById(s.pathParameters['id']!)!)),
    ]);
    await tester.pumpWidget(MaterialApp.router(
      theme: AppTheme.light,
      routerConfig: router,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
    ));
    if (start == '/admin') {
      // Trang này có vòng chờ lịch tàu quay mãi khi thử, nên không đợi đứng yên được.
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    } else {
      await tester.pumpAndSettle();
    }
    return router;
  }

  testWidgets('trang cơ sở: chưa có quy tắc thì không mời viết, có rồi thì mời', (tester) => run(() async {
        server.reviewRules = false;
        await open(tester, '/place/${here.id}');
        expect(find.text('Đánh giá của khách'), findsOneWidget);
        expect(find.text('Chưa có đánh giá'), findsOneWidget);
        expect(find.text('Viết đánh giá'), findsNothing);

        server.reviewRules = true;
        reviews.debugSet({});
        await tester.pumpAndSettle();
        expect(find.text('Chưa có đánh giá. Chỉ khách đã đến mới viết được.'), findsOneWidget);
        await tester.tap(find.text('Viết đánh giá'));
        await tester.pumpAndSettle();
        expect(find.text('Bạn đã đến ${here.name}?'), findsOneWidget);
        // Chưa xác nhận thì không có chỗ chọn sao hay gõ chữ.
        expect(find.byType(StarPicker), findsNothing);
        expect(find.byType(TextField), findsNothing);
      }));

  testWidgets('đang ở xa thì báo còn bao xa; ở gần thì qua bước đăng nhập', (tester) => run(() async {
        reviews.debugSet({});
        await open(tester, '/review/${here.id}', position: at(here, north: 2500));
        await tester.tap(find.text('Xác nhận bằng vị trí'));
        await tester.pumpAndSettle();
        expect(find.textContaining('khoảng 2,5 km'), findsOneWidget);
        expect(visits.of(here.id), isNull);

        await open(tester, '/card/${here.id}');
        await open(tester, '/review/${here.id}', position: at(here, north: 40));
        await tester.tap(find.text('Xác nhận bằng vị trí'));
        await tester.pumpAndSettle();
        expect(find.text('Đã xác nhận: đã đến tận nơi'), findsOneWidget);
        expect(find.byType(LoginForm), findsOneWidget);
      }));

  testWidgets('không lấy được vị trí thì chỉ cách khác', (tester) => run(() async {
        reviews.debugSet({});
        await open(tester, '/review/${here.id}');
        await tester.tap(find.text('Xác nhận bằng vị trí'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Chưa lấy được vị trí'), findsOneWidget);
        await tester.tap(find.text('Quét mã'));
        await tester.pumpAndSettle();
        expect(find.text('TRANG QUÉT'), findsOneWidget);
      }));

  testWidgets('cơ sở chưa có vị trí thì chỉ có cách quét mã', (tester) => run(() async {
        reviews.debugSet({});
        await open(tester, '/review/${nowhere.id}');
        expect(find.text('Xác nhận bằng vị trí'), findsNothing);
        expect(find.text('Quét mã'), findsOneWidget);
        expect(find.textContaining('chưa có vị trí trên bản đồ'), findsOneWidget);
      }));

  testWidgets('viết, đăng, rồi thấy trên trang cơ sở và trên thẻ', (tester) => run(() async {
        await signIn('khach@vidu.vn', name: 'Thu Hà');
        await seed({'${here.id}_x': review(here.id, stars: 5, name: 'Nam', how: 'code')});
        final router = await open(tester, '/place/${here.id}', position: at(here));
        expect(find.text('Khách của cơ sở'), findsOneWidget);
        router.push('/review/${here.id}');
        await tester.pumpAndSettle();
        await tester.tap(find.text('Xác nhận bằng vị trí'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Đăng đánh giá'));
        await tester.pumpAndSettle();
        expect(find.text('Chọn số sao trước.'), findsOneWidget);
        await tester.tap(find.bySemanticsLabel('4 sao, tốt'));
        await tester.pumpAndSettle();
        expect(find.text('Tốt'), findsOneWidget);
        await tester.enterText(find.byType(TextField).first, 'Xem thêm ở www.vidu.vn');
        await tester.tap(find.text('Đăng đánh giá'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Bỏ đường dẫn'), findsOneWidget);
        await tester.enterText(find.byType(TextField).first, 'Gần biển, yên tĩnh.');
        expect(tester.widget<TextField>(find.byType(TextField).last).controller!.text, 'Thu Hà');

        server.online = false;
        await tester.tap(find.text('Đăng đánh giá'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Không kết nối được'), findsOneWidget);
        server.online = true;
        await tester.tap(find.text('Đăng đánh giá'));
        await tester.pumpAndSettle();
        expect(find.text('Đã đăng đánh giá. Cảm ơn bạn.'), findsOneWidget);
        expect(find.text('Gần biển, yên tĩnh.'), findsOneWidget);
        expect(find.text('Thu Hà (bạn)'), findsOneWidget);
        expect(find.text('4,5'), findsOneWidget);
        expect(find.text('2 đánh giá, đều của khách đã đến'), findsOneWidget);
        expect(find.text('Sửa đánh giá của bạn'), findsOneWidget);
        // Bài của mình thì không có nút báo sai.
        expect(find.byTooltip('Báo đánh giá sai'), findsOneWidget);

        await open(tester, '/card/${here.id}');
        expect(find.text('4,5 · 2 đánh giá', findRichText: true), findsOneWidget);
      }));

  testWidgets('sửa và xoá bài của mình', (tester) => run(() async {
        await signIn('khach@vidu.vn');
        visits.add(here.id, VisitHow.gps);
        await reviews.save(here.id, stars: 2, text: 'Hơi ồn', name: 'Lan Anh');
        final router = await open(tester, '/place/${here.id}');
        await tester.tap(find.text('Sửa đánh giá của bạn'));
        await tester.pumpAndSettle();
        final fields = tester.widgetList<TextField>(find.byType(TextField)).toList();
        expect((fields.first.controller!.text, fields.last.controller!.text), ('Hơi ồn', 'Lan Anh'));
        expect(find.text('Chưa ổn'), findsOneWidget);
        await tester.tap(find.text('Xoá đánh giá'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Xoá'));
        await tester.pumpAndSettle();
        expect(router.state.uri.path, '/place/${here.id}');
        expect(find.text('Chưa có đánh giá. Chỉ khách đã đến mới viết được.'), findsOneWidget);
      }));

  testWidgets('viết dở rồi rời trang thì chữ vẫn còn', (tester) => run(() async {
        await signIn('khach@vidu.vn');
        reviews.debugSet({});
        visits.add(here.id, VisitHow.gps);
        await open(tester, '/review/${here.id}');
        await tester.tap(find.bySemanticsLabel('5 sao, rất tốt'));
        await tester.enterText(find.byType(TextField).first, 'Đang viết dở');
        await open(tester, '/card/${here.id}');
        await open(tester, '/review/${here.id}');
        expect(tester.widget<TextField>(find.byType(TextField).first).controller!.text, 'Đang viết dở');
        expect(find.text('Rất tốt'), findsOneWidget);
      }));

  testWidgets('mở từ mã QR: đúng mã thì vào thẳng trang viết, mã cũ thì báo', (tester) => run(() async {
        await asOwnerOf(here.id, 'coso@vidu.vn');
        final code = await PlaceCodes.load(here.id);
        await signIn('khach@vidu.vn');
        reviews.debugSet({});
        await open(tester, '/review/${here.id}?ma=CUCUCUCU22');
        expect(find.textContaining('Mã này không còn đúng'), findsOneWidget);
        expect(find.byType(StarPicker), findsNothing);
        await open(tester, '/card/${here.id}');
        await open(tester, '/review/${here.id}?ma=$code');
        expect(find.text('Đã xác nhận: khách của cơ sở'), findsOneWidget);
        expect(find.byType(StarPicker), findsOneWidget);
      }));

  testWidgets('người quản lý cơ sở không thấy nút viết, có nút lấy mã', (tester) => run(() async {
        await asOwnerOf(here.id, 'coso@vidu.vn');
        await seed({'${here.id}_x': review(here.id)});
        await open(tester, '/place/${here.id}');
        expect(find.text('Viết đánh giá'), findsNothing);
        await open(tester, '/review/${here.id}');
        expect(find.textContaining('Bạn đang quản lý cơ sở này'), findsOneWidget);

        await open(tester, '/partner');
        await tester.tap(find.text('Mã để khách đánh giá'));
        await tester.pumpAndSettle();
        expect(find.byType(QrImageView), findsOneWidget);
        final first = await PlaceCodes.load(here.id);
        await tester.tap(find.text('Đổi mã mới'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Đổi mã'));
        await tester.pumpAndSettle();
        expect(await PlaceCodes.load(here.id), isNot(first));
      }));

  testWidgets('khách báo bài sai, quản trị thấy và gỡ', (tester) => run(() async {
        await seed({
          '${here.id}_x': review(here.id, stars: 1, text: 'Quán này lừa đảo', day: 10),
          '${nowhere.id}_y': review(nowhere.id, text: 'Rất ổn'),
        });
        await open(tester, '/place/${here.id}');
        await tester.tap(find.byTooltip('Báo đánh giá sai'));
        await tester.pumpAndSettle();
        expect(find.text('Đăng nhập rồi mới báo được.'), findsOneWidget);
        await signIn('khach@vidu.vn');
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Báo đánh giá sai'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Không đúng sự thật'));
        await tester.pumpAndSettle();
        expect(find.text('Đã báo cho quản trị. Cảm ơn bạn.'), findsOneWidget);

        await signIn('chu@vidu.vn');
        await open(tester, '/admin');
        await tester.tap(find.text('Xem đánh giá, 1 bài bị báo sai'));
        await tester.pumpAndSettle();
        expect(find.text('2 đánh giá, 1 bài bị báo sai xếp ở trên.'), findsOneWidget);
        // Bài bị báo cũ hơn nhưng phải đứng trước.
        expect(tester.getTopLeft(find.text('Quán này lừa đảo')).dy, lessThan(tester.getTopLeft(find.text('Rất ổn')).dy));
        await tester.tap(find.text('Gỡ đánh giá').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Gỡ'));
        await tester.pumpAndSettle();
        expect(find.text('Quán này lừa đảo'), findsNothing);
        expect(find.text('1 đánh giá. Không có bài nào bị báo sai.'), findsOneWidget);
      }));

  testWidgets('nhiều đánh giá thì chỉ hiện ba, bấm mới xem hết', (tester) => run(() async {
        await seed({for (var i = 0; i < 6; i++) '${here.id}_u$i': review(here.id, name: 'Bạn số $i', day: 10 + i)});
        await open(tester, '/place/${here.id}');
        expect(find.textContaining('Bạn số '), findsNWidgets(3));
        expect(find.text('Bạn số 5'), findsOneWidget);
        await tester.tap(find.text('Xem cả 6 đánh giá'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Bạn số '), findsNWidgets(6));
      }));

  testWidgets('chủ app chưa dán quy tắc mới thì được nhắc', (tester) => run(() async {
        server.reviewRules = false;
        await signIn('chu@vidu.vn');
        await open(tester, '/admin');
        expect(find.textContaining('App vừa có thêm đánh giá của khách đã đến'), findsOneWidget);
        expect(find.text('Xem đánh giá'), findsNothing);
      }));

  testWidgets('máy hẹp, chữ to, cả hai thứ tiếng: không tràn chữ', (tester) => run(() async {
        await asOwnerOf(here.id, 'coso@vidu.vn');
        await PlaceCodes.load(here.id);
        final long = 'Nguyễn Thị Thu Hà ${'dài ' * 4}';
        final docs = {
          '${here.id}_x': review(here.id, name: long, text: 'Chỗ này yên tĩnh. ' * 12, how: 'code'),
          for (var i = 0; i < 5; i++) '${here.id}_u$i': review(here.id, stars: i + 1),
        };
        for (final en in [false, true]) {
          AppLanguage.useEnglish(en);
          for (final who in ['', 'khach@vidu.vn', 'coso@vidu.vn', 'chu@vidu.vn']) {
            who.isEmpty ? account.signOut() : await signIn(who);
            await seed(docs);
            for (final path in ['/place/${here.id}', '/card/${here.id}', '/review/${here.id}', '/review/${nowhere.id}', '/code/${here.id}', '/admin/reviews']) {
              visits.debugClear();
              await open(tester, path, size: const Size(320, 2600), scale: 1.4);
              expect(tester.takeException(), isNull, reason: '$who $path $en');
            }
            visits.add(here.id, VisitHow.gps);
            await open(tester, '/card/${here.id}', size: const Size(320, 2600), scale: 1.4);
            await open(tester, '/review/${here.id}', size: const Size(320, 2600), scale: 1.4);
            expect(tester.takeException(), isNull, reason: '$who viết $en');
          }
        }
      }));

  testWidgets('bản tiếng Anh', (tester) => run(() async {
        AppLanguage.useEnglish(true);
        await signIn('khach@vidu.vn');
        await seed({'${here.id}_x': review(here.id, stars: 5, how: 'code')});
        await open(tester, '/place/${here.id}');
        expect(find.text('Guest reviews'), findsOneWidget);
        expect(find.text('5.0'), findsOneWidget);
        expect(find.text('1 review, all by guests who have been here'), findsOneWidget);
        expect(find.text('Guest of this place'), findsOneWidget);
        await tester.tap(find.text('Write a review'));
        await tester.pumpAndSettle();
        expect(find.text('Confirm by location'), findsOneWidget);
        expect(find.text('Scan the code'), findsOneWidget);

        // Trang viết và các lời báo của nó.
        List<String> leftover() => [
              for (final w in tester.widgetList<Text>(find.byType(Text)))
                if ((w.data ?? '').replaceAll('Lý Sơn', '').contains(RegExp('[ăđơưạảấầẩậắằặẹẻẽếềểệỉịọỏốồổộớờởợụủứừửựỳỹ]')))
                  w.data!,
            ];
        visits.add(here.id, VisitHow.gps);
        await tester.pumpAndSettle();
        expect(find.byType(StarPicker), findsOneWidget);
        expect(leftover(), isEmpty);
        await tester.tap(find.text('Post review'));
        await tester.pumpAndSettle();
        expect(leftover(), isEmpty);
        await tester.tap(find.bySemanticsLabel('3 stars, okay'));
        await tester.pumpAndSettle();
        expect(find.text('Okay'), findsOneWidget);
        await tester.tap(find.text('Post review'));
        await tester.pumpAndSettle();
        expect(find.text('Lan (you)'), findsOneWidget);
      }));

  test('không dùng lệnh vẽ làm mất ảnh trên bản web', () {
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      expect(f.readAsStringSync(), isNot(contains('.drawImageRect(')), reason: f.path);
    }
  });

  test('bảng mã để in đúng khổ', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final png = await drawCodeSign('Khách sạn có cái tên rất dài để thử hai dòng', reviewUrl('h1', 'ABCD234567'));
    final data = ByteData.sublistView(png);
    expect((data.getUint32(16), data.getUint32(20)), (1080, 1350));
  });
}
