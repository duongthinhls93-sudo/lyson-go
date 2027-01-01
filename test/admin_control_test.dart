import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:lyson_go/core/data/contacts.dart';
import 'package:lyson_go/core/services/account.dart';
import 'package:lyson_go/core/services/app_settings.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/features/account/screens/alerts_screen.dart';
import 'package:lyson_go/features/account/screens/settings_screen.dart';
import 'package:lyson_go/features/admin/data/outbox.dart';
import 'package:lyson_go/features/admin/screens/admin_dashboard.dart';
import 'package:lyson_go/features/admin/screens/admin_features_screen.dart';
import 'package:lyson_go/features/admin/screens/admin_info_screen.dart';
import 'package:lyson_go/features/admin/screens/admin_plans_screen.dart';
import 'package:lyson_go/features/admin/screens/admin_push_screen.dart';
import 'package:lyson_go/features/booking/data/ferry_service.dart';
import 'package:lyson_go/features/chat/data/chat_places.dart';
import 'package:lyson_go/features/home/data/weather_service.dart';
import 'package:lyson_go/features/home/widgets/home_actions.dart';
import 'package:lyson_go/features/home/widgets/weather_card.dart';
import 'package:lyson_go/features/legal/data/policy.dart';
import 'package:lyson_go/features/partner/screens/partner_screen.dart';
import 'package:lyson_go/features/trip/data/trip_stay.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'account_test.dart' show FakeFirebase;

final account = Account.instance, settings = AppSettings.instance;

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
    // Đọc sẵn lịch tàu kèm trong app, để các bài dùng giao diện không phải chờ đọc tệp.
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
    await http.runWithClient(FerryService.load, () => FakeFirebase().client);
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
    server = FakeFirebase();
    account.signOut();
    settings.debugSet({});
  });
  tearDown(() {
    account.signOut();
    settings.debugSet({});
  });

  Future<void> run(Future<void> Function() body) => http.runWithClient(body, () => server.client);
  Future<void> signIn(String email) => account.signUp(name: 'Lan', email: email, password: 'matkhau123');
  String? saved(String field) => server.docs['settings/app']?['fields'][field]?['stringValue'] as String?;

  Future<void> show(WidgetTester t, Widget screen, {double text = 1, double height = 3200}) async {
    t.view.physicalSize = Size(320, height);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final router = GoRouter(routes: [
      GoRoute(path: '/', builder: (_, __) => screen),
      for (final p in ['push', 'info', 'features', 'plans'])
        GoRoute(path: '/admin/$p', builder: (_, __) => Text('trang $p')),
    ]);
    addTearDown(router.dispose);
    await t.pumpWidget(MaterialApp.router(
      key: UniqueKey(),
      theme: AppTheme.light,
      routerConfig: router,
      builder: (c, child) =>
          MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(text)), child: child!),
    ));
    await t.pump(const Duration(milliseconds: 300));
    await t.pump(const Duration(milliseconds: 300));
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.tap(f);
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 150));
    }
  }

  test(
      'lưu một mục không làm mất mục khác, máy khách thấy theo, mất mạng vẫn nhớ',
      () => run(() async {
            await signIn('chu@vidu.vn');
            expect(account.settingsReady, isTrue);
            final token = await account.idToken();
            await settings.save({'owner_name': 'Lan'}, token);
            await settings.setFeature(AppFeature.forecast, true, token);
            await settings.setFeature(AppFeature.around, false, token);
            await settings.setPlan('share_page', 'yes', token);
            expect(saved('owner_name'), 'Lan');
            expect(saved('switches'), 'forecast:on,around:off');
            // Máy khác, chưa có gì.
            settings.debugSet({});
            expect([featureOn(AppFeature.forecast), featureOn(AppFeature.around), featureOn(AppFeature.ferryPush)],
                [false, true, true]);
            await settings.refresh();
            expect([featureOn(AppFeature.forecast), featureOn(AppFeature.around), featureOn(AppFeature.ferryPush)],
                [true, false, true]);
            expect(settings.planOf('share_page'), 'yes');
            server.online = false;
            await settings.refresh();
            expect(AppOwner.name, 'Lan');
          }));

  test(
      'khách không sửa được cài đặt',
      () => run(() async {
            await signIn('khach@vidu.vn');
            await expectLater(settings.save({'owner_name': 'X'}, await account.idToken()), throwsA(anything));
            expect(server.docs.containsKey('settings/app'), isFalse);
          }));

  test('đọc giờ và giá ca nô chủ app gõ', () {
    expect(timesText('7h30, 9 giờ; 13g15 và 15:00'), '07:30, 09:00, 13:15, 15:00');
    expect(timesText('sáng'), '');
    expect([fareOf('50000'), fareOf('50.000đ'), fareOf('50k'), fareOf(' '), fareOf('rẻ'), fareOf('50')],
        ['50.000đ', '50.000đ', '50.000đ', '', null, null]);
  });

  test('có giờ và giá ca nô thì lịch chuyến đi, chi phí, trợ lý dùng theo', () {
    expect([firstBoat, lastBoat, boatStart(8 * 60, boatsOut), boatCost(2)], [7 * 60, 15 * 60, 8 * 60, null]);
    settings.debugSet({'boat_out': '07:30, 09:00', 'boat_back': '10:00, 15:00', 'boat_fare': '50.000đ'});
    expect([firstBoat, lastBoat], [9 * 60 + 45, 8 * 60 + 45]);
    expect(boatStart(8 * 60, boatsOut), 8 * 60 + 45);
    // Kịp tàu về: chuyến sau thì trễ, lấy chuyến muộn nhất còn kịp.
    expect(boatStart(11 * 60, boatsBack, latest: 13 * 60), 9 * 60 + 45);
    expect(boatCost(3), (low: 150000, high: 150000));
    expect(boatFareText(people: 2), contains('200.000đ'));
    settings.debugSet({
      ...{'boat_out': '07:30', 'boat_back': '15:00', 'boat_fare': '50.000đ'},
      'boat_return': '90.000đ'
    });
    expect(boatCost(3), (low: 140000, high: 140000));
    expect(boatFareText(people: 2), contains('180.000đ'));
    expect(boatWayText, contains('Từ Đảo Lớn: 07:30. Từ Đảo Bé: 15:00.'));
  });

  test('liên hệ hiện ở trang Quyền riêng tư', () {
    String all() => [for (final p in privacyParts) ...p.lines].join('\n');
    expect(all(), contains('đang được bổ sung'));
    settings.debugSet({'owner_name': 'Lan', 'owner_contact': 'Zalo 0900 000 000'});
    expect(all(), allOf(contains('do Lan làm'), contains('Zalo 0900 000 000'), isNot(contains('đang được bổ sung'))));
  });

  test('mức sóng báo biển động theo chủ app; có dự báo thì nhớ lại được', () {
    final w = WeatherNow(
        temp: 25,
        tempMin: 22,
        tempMax: 27,
        windSpeed: 3,
        windDirection: 0,
        weatherCode: 0,
        isDay: true,
        waveHeight: 1.6,
        waveMax: 1.8,
        fetchedAt: DateTime(2027),
        waves: const [(date: '2027-01-02', max: 2.4)]);
    expect(w.isRoughSea, isFalse);
    settings.debugSet({'rough_wave': '1.5'});
    expect(w.isRoughSea, isTrue);
    expect(WeatherNow.fromJson(w.toJson()).waves, w.waves);
  });

  test('giờ máy chủ gửi tin kế tiếp', () {
    String at(int h, int m, {bool all = false}) =>
        nextSend(DateTime.utc(2027, 1, 2, h, m).subtract(const Duration(hours: 7)), all: all);
    expect([at(9, 0), at(9, 15), at(9, 44), at(9, 45), at(23, 50), at(2, 0), at(5, 0)],
        ['09:15', '09:45', '09:45', '10:15', '03:45 sáng', '03:45 sáng', '05:10']);
    expect([at(21, 30, all: true), at(21, 50, all: true), at(5, 0, all: true)], ['21:45', '07:00 sáng', '07:00 sáng']);
  });

  testWidgets(
      'bảng quản trị có đủ mục điều khiển cho chủ app, người phụ thì không',
      (t) => run(() async {
            await t.runAsync(() => signIn('chu@vidu.vn'));
            await show(t, const AdminDashboard(), text: 1.3, height: 4500);
            for (final s in ['Gửi thông báo', 'Bật tắt tính năng', 'Liên hệ, phí, ca nô', 'Hướng phát triển']) {
              expect(find.text(s), findsOneWidget);
            }
            expect(t.takeException(), isNull);
            await tap(t, find.text('Gửi thông báo'));
            expect(find.text('trang push'), findsOneWidget);

            account.signOut();
            server.helpers.add('phu@vidu.vn');
            await t.runAsync(() async {
              await signIn('phu@vidu.vn');
              server.users['phu@vidu.vn']!['verified'] = true;
              await account.refresh();
            });
            await show(t, const AdminDashboard(), height: 4500);
            expect(find.text('Người phụ quản trị'), findsOneWidget);
            expect(find.text('Điều khiển app'), findsNothing);
            for (final s in const [AdminPushScreen(), AdminInfoScreen(), AdminFeaturesScreen(), AdminPlansScreen()]) {
              await show(t, s);
              expect(find.text('Chỉ chủ app xem được trang này'), findsOneWidget);
            }
          }));

  testWidgets(
      'quy tắc cũ: bảng quản trị chỉ cách cập nhật',
      (t) => run(() async {
            server.settingRules = false;
            await t.runAsync(() => signIn('chu@vidu.vn'));
            await show(t, const AdminDashboard(), height: 4500);
            expect(find.textContaining('gửi thông báo, ghi liên hệ'), findsOneWidget);
            expect(find.text('Điều khiển app'), findsNothing);
          }));

  testWidgets(
      'gỡ bản tin tự đăng thì app theo lại tin của cảng',
      (t) => run(() async {
            await t.runAsync(() => signIn('chu@vidu.vn'));
            FerryService.setAdminSea(SeaStatus(
                level: SeaLevel.warning,
                message: 'Bản tin thử',
                detail: '',
                updatedAt: DateTime.now().toUtc().toIso8601String()));
            addTearDown(() => FerryService.setAdminSea(FerryService.followPort));
            expect(FerryService.hasBulletin, isTrue);
            await show(t, const AdminDashboard(), height: 4500);
            for (var i = 0; i < 20 && find.text('Gỡ bản tin, theo tin của cảng').evaluate().isEmpty; i++) {
              await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
              await t.pump();
            }
            await tap(t, find.text('Gỡ bản tin, theo tin của cảng'));
            expect(FerryService.hasBulletin, isFalse);
            expect(server.docs['status/sea'], isNotNull);
          }));

  testWidgets(
      'soạn tin: gửi mọi khách phải hỏi lại, rồi thấy tin đang chờ và huỷ được',
      (t) => run(() async {
            await t.runAsync(() => signIn('chu@vidu.vn'));
            await show(t, const AdminPushScreen(), text: 1.3);
            await tap(t, find.text('Gửi thử về máy tôi'));
            expect(find.text('Nhập nội dung tin.'), findsOneWidget);
            await t.enterText(find.byType(TextField).last, 'Mai tàu chạy lại');
            await tap(t, find.text('Mọi khách đã bật thông báo'));
            await tap(t, find.text('Gửi cho mọi khách'));
            expect(find.text('Gửi cho mọi khách?'), findsOneWidget);
            await tap(t, find.text('Thôi'));
            bool any() => server.docs.keys.any((k) => k.startsWith('outbox/'));
            expect(any(), isFalse);
            await tap(t, find.text('Gửi cho mọi khách'));
            await tap(t, find.text('Gửi'));
            expect(any(), isTrue);
            expect(find.textContaining('Đang chờ, dự kiến gửi'), findsOneWidget);
            expect(t.takeException(), isNull);
            await tap(t, find.byTooltip('Huỷ, không gửi nữa'));
            expect(any(), isFalse);
            expect(find.text('Chưa có tin nào.'), findsOneWidget);
          }));

  testWidgets(
      'liên hệ, ca nô: sai thì chỉ chỗ, đúng thì lưu',
      (t) => run(() async {
            await t.runAsync(() => signIn('chu@vidu.vn'));
            await show(t, const AdminInfoScreen(), text: 1.3);
            Finder field(String label) => find.widgetWithText(TextField, label);
            await t.enterText(field('Giờ rời Đảo Lớn'), '7h30, 9h');
            await t.enterText(field('Giá một lượt, một người'), 'rẻ');
            await tap(t, find.text('Lưu'));
            expect(find.text('Cần giờ của cả hai chiều'), findsOneWidget);
            expect(find.text('Ghi giá như 50.000'), findsOneWidget);
            expect(server.docs.containsKey('settings/app'), isFalse);
            await t.enterText(field('Giờ rời Đảo Bé'), '15h');
            await t.enterText(field('Giá một lượt, một người'), '50000');
            await tap(t, find.text('Lưu'));
            expect([saved('boat_out'), saved('boat_back'), saved('boat_fare')], ['07:30, 09:00', '15:00', '50.000đ']);
            expect(find.textContaining('Đã lưu'), findsOneWidget);
            expect(t.takeException(), isNull);
          }));

  testWidgets(
      'bật tắt tính năng, chọn mức sóng, chọn hướng phát triển',
      (t) => run(() async {
            await t.runAsync(() => signIn('chu@vidu.vn'));
            await show(t, const AdminFeaturesScreen(), text: 1.3);
            await tap(t, find.byType(Switch).first);
            expect(find.text('Tắt tin tàu tự động?'), findsOneWidget);
            await tap(t, find.text('Thôi'));
            expect(saved('switches'), isNull);
            await tap(t, find.byType(Switch).at(1));
            expect(saved('switches'), 'forecast:on');
            await tap(t, find.text('2,5 m'));
            expect(settings.roughWave, 2.5);
            expect(featureOn(AppFeature.forecast), isTrue);
            expect(t.takeException(), isNull);
            await show(t, const AdminPlansScreen(), text: 1.3);
            await tap(t, find.text('Làm').first);
            expect(settings.planOf(appPlans.first.id), 'yes');
            expect(t.takeException(), isNull);
          }));

  testWidgets(
      'tắt tính năng thì lối vào ẩn khỏi app khách',
      (t) => run(() async {
            await show(t, const Scaffold(body: HomeActions()));
            expect(find.text('Hỏi trợ lý'), findsOneWidget);
            settings.debugSet({
              'switches': 'assistant:off,around:off,ferry_push:off,signup:off',
              'partner_fee': 'Hiện không thu phí.'
            });
            await show(t, const Scaffold(body: HomeActions()));
            expect(find.text('Hỏi trợ lý'), findsNothing);
            await show(t, const SettingsScreen());
            expect(find.text('Hỏi trợ lý'), findsNothing);
            await show(t, const AlertsScreen());
            expect(find.textContaining('đang tạm tắt'), findsOneWidget);
            expect(find.textContaining('điểm tham quan'), findsNothing);
            await show(t, const PartnerScreen());
            expect(find.text('Hiện không thu phí.'), findsOneWidget);
            expect(t.takeException(), isNull);
          }));

  testWidgets(
      'thẻ thời tiết: bật thì có sóng bốn ngày tới, tắt thì không',
      (t) => run(() async {
            final today = DateTime.now().toUtc().add(const Duration(hours: 7));
            String day(int n) => today.add(Duration(days: n)).toIso8601String().substring(0, 10);
            StorageService.setString(
                'weather_cache_v1',
                jsonEncode(WeatherNow(
                    temp: 25,
                    tempMin: 22,
                    tempMax: 27,
                    windSpeed: 3,
                    windDirection: 0,
                    weatherCode: 0,
                    isDay: true,
                    waveHeight: 1.4,
                    waveMax: 1.5,
                    fetchedAt: DateTime.now(),
                    waves: [
                      for (final (i, m) in const [1.5, 2.44, 3.12, 2.52, 1.84].indexed) (date: day(i), max: m)
                    ]).toJson()));
            await show(t, const Scaffold(body: SingleChildScrollView(child: WeatherCard())), text: 1.3);
            expect(find.textContaining('m, biển động'), findsNothing);
            settings.debugSet({'switches': 'forecast:on'});
            await show(t, const Scaffold(body: SingleChildScrollView(child: WeatherCard())), text: 1.3);
            expect(find.text('2,4 m, biển động'), findsOneWidget);
            expect(find.text('1,8 m'), findsOneWidget);
            expect(find.text('1,5 m'), findsNothing); // hôm nay đã có ở ô Sóng
            expect(t.takeException(), isNull);
          }));
}
