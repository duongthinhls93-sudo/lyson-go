import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lyson_go/core/services/favorites.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/features/account/data/device_data.dart';
import 'package:lyson_go/features/account/screens/account_screen.dart';
import 'package:lyson_go/features/around/data/around_me.dart';
import 'package:lyson_go/features/auth/widgets/login_form.dart';
import 'package:lyson_go/features/chat/data/chat_service.dart';
import 'package:lyson_go/features/journey/data/trip_notes.dart';
import 'package:lyson_go/features/journey/data/trip_stage.dart';
import 'package:lyson_go/features/legal/data/policy.dart';
import 'package:lyson_go/features/legal/screens/policy_screen.dart';
import 'package:lyson_go/features/listen/data/audio_guides.dart';
import 'package:lyson_go/features/passport/data/passport.dart';
import 'package:lyson_go/features/reviews/data/visits.dart';
import 'package:lyson_go/features/trip/data/trip_money.dart';
import 'package:lyson_go/features/trip/data/trip_plan.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Những mục khách tạo ra: nút "Xoá dữ liệu trên máy này" phải xoá sạch.
const _erased = {
  'favorites_v1', 'passport_v1', 'stories_heard_v1', 'my_trip_v1', 'trip_waiting_v1', 'trip_money_v1', //
  'trip_checks_v1', 'trip_diary_v1', 'home_stage_v1', 'visits_v1', 'around_me_v1', 'keepsake_name',
};

/// Phiên đăng nhập: đăng xuất là hết.
const _session = {
  'admin_refresh_token', 'admin_email', 'account_uid', 'account_name', 'account_verified', 'account_role', //
  'account_has_password', 'account_synced_uid', 'account_dirty', 'partner_uid', 'partner_places', 'google_login',
};

/// Lựa chọn của máy và bản chép dữ liệu công khai của app, không phải thứ khách tạo ra.
const _public = {
  'guide_voice', 'guide_voice_vi', 'push_token', 'push_owner_token', 'ferry_schedule_cache', 'admin_sea_status', //
  'app_settings_v1', 'weather_cache_v1', 'sea_forecast_v1', 'map_points_v1', 'map_points_at', 'places_added_v1', 'places_info_v1', 'places_at',
  'places_checks_v1', 'places_photos_v1', 'place_photo_ids', 'reviews_v1', 'reviews_at', 'reviews_ready', 'island_news_cache',
};

Widget _app(Widget child, {double scale = 1}) => MaterialApp.router(
      theme: AppTheme.light,
      builder: (context, c) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
        child: c!,
      ),
      routerConfig: GoRouter(routes: [
        GoRoute(path: '/', builder: (_, __) => Material(child: child)),
        GoRoute(path: '/privacy', builder: (_, __) => const PolicyScreen()),
        for (final p in ['/profile', '/account']) GoRoute(path: p, builder: (_, __) => Text('trang $p')),
      ]),
    );

void _size(WidgetTester tester, double height) {
  tester.view.physicalSize = Size(320, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Dùng thử mọi chức năng có lưu trên máy.
void _useApp() {
  final trip = TripPlan(start: DateTime(2026, 12, 22), days: 3);
  Favorites.instance.toggle('h1');
  Passport.instance
    ..stamp('sight_tovo')
    ..hear('sight_tovo');
  TripStore.instance.save(trip);
  TripMoney.instance.addMember('Lan');
  TripNotes.instance
    ..toggle(packingList(null).firstWhere((i) => i.done == null))
    ..write(trip, 'Ngày đầu trên đảo');
  TripStageStore.instance.choose(TripStage.values.last, trip, DateTime(2026, 12, 22));
  Visits.instance.add('h1', VisitHow.gps);
  AroundMe.instance.decline();
  StorageService.setString('keepsake_name', 'Lan');
  StorageService.setString('review_draft_h1', '{"stars":5}');
  StorageService.setString('trip_waiting_v1', 'h1');
  StorageService.setString('weather_cache_v1', '{}');
  StorageService.setString('push_token', 'ma-cua-may');
}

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
    await StorageService.removeAll('');
    await eraseDeviceData();
    GuideVoice.chosen.value = GuideVoice.female;
  });
  tearDown(() => GuideVoice.chosen.value = GuideVoice.female);

  test('mọi thứ app lưu trên máy đều đã được xếp loại: xoá được hay giữ lại', () {
    final found = <String>{};
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      for (final m in RegExp(r"\w*[kK]ey = '([a-z0-9_]+)'").allMatches(f.readAsStringSync())) {
        found.add(m[1]!);
      }
    }
    found.addAll({'push_token', 'push_owner_token'});
    expect(found.length, greaterThan(35));
    expect(found.difference({..._erased, ..._session, ..._public}), isEmpty,
        reason: 'Nơi lưu mới: thêm vào eraseDeviceData, trang Quyền riêng tư, và một trong ba nhóm ở đây.');
  });

  test('xoá dữ liệu trên máy: sạch mọi thứ khách tạo, giữ phần của app', () async {
    _useApp();
    for (final k in {..._erased, 'review_draft_h1'}) {
      expect(StorageService.getString(k), isNotNull, reason: 'chưa có dữ liệu thử cho $k');
    }
    expect(await eraseDeviceData(), isTrue);

    final prefs = await SharedPreferences.getInstance();
    final text = {for (final k in prefs.getKeys()) k: prefs.getString(k)!};
    for (final word in ['h1', 'tovo', 'Lan', 'Ngày đầu', '2026-12-22']) {
      expect(text.values.where((v) => v.contains(word)), isEmpty, reason: word);
    }
    expect(text.keys, containsAll(['weather_cache_v1', 'push_token']));
    expect(text.keys, isNot(contains('review_draft_h1')));

    // Trên màn hình cũng hết ngay, không cần tải lại app.
    expect(Favorites.instance.ids, isEmpty);
    expect(Passport.instance.stamps, isEmpty);
    expect(Passport.instance.heard, isEmpty);
    expect(TripStore.instance.plan, isNull);
    expect(TripStore.instance.placeIds, isEmpty);
    expect(TripMoney.instance.members, isEmpty);
    expect(TripNotes.instance.checked, isEmpty);
    expect(TripNotes.instance.diaryOf(TripPlan(start: DateTime(2026, 12, 22), days: 3)), isEmpty);
    expect(TripStageStore.instance.chosen(null, DateTime(2026, 12, 22)), isNull);
    expect(Visits.instance.of('h1'), isNull);
    expect(AroundMe.instance.isOn, isFalse);
  });

  testWidgets('bấm xoá thì hỏi lại, Giữ lại thì không mất gì, Xoá thì mất', (tester) async {
    _size(tester, 3000);
    Favorites.instance.toggle('h1');
    await tester.pumpWidget(_app(const PolicyScreen()));
    await tester.tap(find.text('Xoá dữ liệu trên máy này'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Giữ lại'));
    await tester.pumpAndSettle();
    expect(Favorites.instance.ids, {'h1'});

    await tester.tap(find.text('Xoá dữ liệu trên máy này'));
    await tester.pumpAndSettle();
    expect(find.textContaining('không lấy lại được'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Xoá'));
    await tester.pumpAndSettle();
    expect(find.text('Đã xoá dữ liệu trên máy này.'), findsOneWidget);
    expect(Favorites.instance.ids, isEmpty);
  });

  for (final (english, scale) in [(false, 1.0), (false, 2.0), (true, 1.0), (true, 2.0)]) {
    testWidgets('đọc hết hai tab trên máy rộng 320, chữ ${scale}x, tiếng Anh: $english', (tester) async {
      GuideVoice.chosen.value = english ? GuideVoice.english : GuideVoice.female;
      _size(tester, 30000);
      await tester.pumpWidget(_app(const PolicyScreen(), scale: scale));
      for (final (i, parts) in [privacyParts, termsParts].indexed) {
        await tester.tap(find.text(i == 0 ? (english ? 'Privacy' : 'Quyền riêng tư') : (english ? 'Terms' : 'Điều khoản')));
        await tester.pumpAndSettle();
        for (final p in parts) {
          expect(find.text(p.lines.first), findsNothing);
          await tester.tap(find.text(p.title));
          await tester.pumpAndSettle();
          for (final line in p.lines) {
            expect(find.text(line), findsOneWidget);
          }
          expect(tester.takeException(), isNull, reason: p.title);
        }
      }
    });
  }

  testWidgets('có lối vào từ tab Cá nhân và từ chỗ tạo tài khoản', (tester) async {
    _size(tester, 3000);
    await tester.pumpWidget(_app(const AccountScreen()));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Quyền riêng tư và điều khoản'));
    await tester.pumpAndSettle();
    expect(find.byType(PolicyScreen), findsOneWidget);
    await tester.tap(find.text('Tài khoản của tôi'));
    await tester.pumpAndSettle();
    expect(find.text('trang /profile'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());

    // Xem xong quay lại thì chữ đang gõ vẫn còn.
    await tester.pumpWidget(_app(LoginForm(key: UniqueKey(), onDone: (_) {})));
    await tester.tap(find.text('Chưa có tài khoản? Tạo tài khoản'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Lan Anh');
    await tester.tap(find.text('Đọc Quyền riêng tư và điều khoản'));
    await tester.pumpAndSettle();
    expect(find.byType(PolicyScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Lan Anh'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
  });

  test('trợ lý chỉ đúng trang', () {
    String? route(String q) => ChatService.findEntry(q)?.route;
    expect(route('app có lưu dữ liệu cá nhân của tôi không'), '/privacy');
    expect(route('quyen rieng tu'), '/privacy');
    GuideVoice.chosen.value = GuideVoice.english;
    expect(route('privacy policy'), '/privacy');
    expect(route('How to use the app'), '/help');
  });
}
