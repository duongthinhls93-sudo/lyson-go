import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lyson_go/core/data/search_query.dart';
import 'package:lyson_go/core/data/service_kinds.dart';
import 'package:lyson_go/core/data/spots.dart';
import 'package:lyson_go/core/router/app_router.dart';
import 'package:lyson_go/core/services/favorites.dart';
import 'package:lyson_go/core/services/language.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/core/widgets/island_chat.dart';
import 'package:lyson_go/core/widgets/language_switch.dart';
import 'package:lyson_go/features/booking/data/ferry_service.dart';
import 'package:lyson_go/features/chat/data/chat_knowledge.dart';
import 'package:lyson_go/features/chat/data/chat_session.dart';
import 'package:lyson_go/features/chat/screens/chat_screen.dart';
import 'package:lyson_go/features/home/widgets/ferry_home_card.dart';
import 'package:lyson_go/features/home/widgets/home_actions.dart';
import 'package:lyson_go/features/home/widgets/home_hero.dart';
import 'package:lyson_go/features/map/data/map_data.dart';
import 'package:lyson_go/features/map/data/map_points.dart';
import 'package:lyson_go/features/trip/data/trip_plan.dart';
import 'package:lyson_go/main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'chat_bank_test.dart' show newChat;

/// Trang chủ mới: khách mở app là thấy ô tìm, Lập lịch trình và Hỏi trợ lý; tin ngừng tàu đứng trước.
void main() {
  setUpAll(() => Future.wait(laterPages.map((g) => g.load())));
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({'onboarded': 'true'});
    await StorageService.init();
    final loader = FontLoader(AppTheme.fontFamily);
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      loader.addFont(Future.value(ByteData.sublistView(File('assets/fonts/BeVietnamPro-$w.ttf').readAsBytesSync())));
    }
    await loader.load();
  });
  setUp(() {
    AppLanguage.useEnglish(false);
    TripStore.instance.clear(everything: true);
  });
  tearDown(() {
    AppLanguage.useEnglish(false);
    TripStore.instance.clear(everything: true);
  });

  void size(WidgetTester t, Size s) {
    t.view.physicalSize = s;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  Widget app(Widget child, {double scale = 1}) => MaterialApp(
        theme: AppTheme.light,
        builder: (c, w) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
        home: Scaffold(body: SingleChildScrollView(child: child)),
      );

  FerrySchedule schedule({bool banned = false, List<Map<String, dynamic>>? days}) => FerrySchedule.fromJson({
        'source': 'cangsaky.com.vn',
        'scraped_at': '2026-12-28T00:10:00Z',
        'sea_status': {
          'level': banned ? 'suspended' : 'ok',
          'message': banned ? 'Tạm ngừng tàu đến hết 29/12' : 'Tàu chạy theo lịch cảng Sa Kỳ',
          'detail': '',
          'updated_at': '2026-12-28T00:10:00Z',
          if (banned) 'suspended_until': '2026-12-29',
        },
        'port_ban': banned ? {'from': '2026-12-28', 'until': '2026-12-29'} : null,
        'days': days ?? [],
      });
  final noon = DateTime.utc(2026, 12, 28, 8);

  for (final screen in const [Size(360, 800), Size(390, 844)]) {
    for (final english in [false, true]) {
      testWidgets(
          '${screen.width.round()}×${screen.height.round()} ${english ? 'EN' : 'VI'}: thấy ngay ba lối chính, một chạm mở trợ lý',
          (t) async {
        size(t, screen);
        AppLanguage.useEnglish(english);
        await t.pumpWidget(const LySonGoApp());
        await t.pump(const Duration(seconds: 1));
        final bar = t.getTopLeft(find.text(say('Chuyến đi', 'My trip')).last).dy - 40;
        for (final label in [say('Lập lịch trình', 'Plan a trip'), say('Hỏi trợ lý', 'Ask Lý Sơn Go')]) {
          expect(find.text(label), findsOneWidget);
          expect(t.getBottomLeft(find.text(label)).dy, lessThan(bar), reason: label);
        }
        final search = t.getRect(
            find.bySemanticsLabel(say('Quét mã QR để nghe thuyết minh', 'Scan a QR code for the audio guide')));
        expect(search.height, greaterThanOrEqualTo(48));
        expect(search.bottom, lessThan(t.getTopLeft(find.byType(HomeActions)).dy));
        final lang = t.getSize(find.byType(LanguageSwitch).hitTestable());
        expect(lang.width >= 48 && lang.height >= 48, isTrue);
        await t.tap(find.text(say('Hỏi trợ lý', 'Ask Lý Sơn Go')));
        await t.pump();
        await t.pump(const Duration(seconds: 1));
        expect(find.byType(ChatScreen), findsOneWidget);
        for (final q in defaultSuggestions) {
          expect(find.text(q).hitTestable(), findsOneWidget, reason: q);
        }
        expect(t.takeException(), isNull);
        appRouter.go('/home');
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(minutes: 1));
      });
    }
  }

  test('cả ba câu gợi ý đều được trả lời, ở hai thứ tiếng', () async {
    for (final english in [false, true]) {
      AppLanguage.useEnglish(english);
      expect(defaultSuggestions.length, 3);
      final replies = [for (final q in defaultSuggestions) await newChat().getResponse(q)];
      expect(replies[0].text, contains('Bến Đình'));
      expect(replies[1].routes, contains('/trip/edit?days=2'));
      expect(replies[2].routes, contains('/booking?seg=stay&island=main'));
    }
  });

  testWidgets('thẻ lịch trình: chưa có gì, đang giữ nơi đã thêm, đã có chuyến', (t) async {
    size(t, const Size(360, 900));
    await t.pumpWidget(app(HomeActions(schedule: schedule(), now: () => noon)));
    expect(find.text('Lập lịch trình'), findsOneWidget);
    expect(find.text('Lịch trình phù hợp với bạn'), findsOneWidget);
    Favorites.instance.toggle('sight_tovo');
    TripStore.instance.togglePlace('h1');
    await t.pump();
    expect(find.text('Đang giữ 1 nơi bạn đã thêm'), findsOneWidget);
    TripStore.instance.save(TripPlan(start: DateTime(2026, 12, 29), days: 2, people: 2));
    await t.pump();
    expect(find.text('Xem lịch trình'), findsOneWidget);
    expect(find.textContaining('29/12 – 30/12'), findsOneWidget);
    // Bỏ nơi khỏi chuyến không đụng tới mục yêu thích.
    TripStore.instance.togglePlace('h1');
    expect(TripStore.instance.placeIds, isEmpty);
    expect(Favorites.instance.contains('sight_tovo'), isTrue);
    Favorites.instance.toggle('sight_tovo');
    // Cảng báo ngừng tàu đúng ngày đi: thẻ nói ra ngay.
    await t.pumpWidget(app(HomeActions(key: UniqueKey(), schedule: schedule(banned: true), now: () => noon)));
    expect(find.textContaining('không xuất tàu ngày đi'), findsOneWidget);
  });

  testWidgets('hai thẻ rộng bằng nhau; chữ to hoặc máy hẹp thì xếp dọc, không tràn', (t) async {
    for (final (width, scale, stacked) in [
      (390.0, 1.0, false),
      (320.0, 1.0, false),
      (1120.0, 1.0, false),
      (360.0, 1.6, true),
      (320.0, 2.0, true)
    ]) {
      for (final english in [false, true]) {
        AppLanguage.useEnglish(english);
        size(t, Size(width, 1600));
        await t.pumpWidget(app(
            Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: HomeActions(schedule: schedule(), now: () => noon)),
            scale: scale));
        final plan = t.getRect(
            find.ancestor(of: find.text(say('Lập lịch trình', 'Plan a trip')), matching: find.byType(Container)).first);
        final ask = t.getRect(
            find.ancestor(of: find.text(say('Hỏi trợ lý', 'Ask Lý Sơn Go')), matching: find.byType(Container)).first);
        expect(plan.width, closeTo(ask.width, 0.1));
        expect(ask.top > plan.bottom, stacked, reason: '$width × $scale');
        if (!stacked) expect(plan.height, closeTo(ask.height, 0.1));
        expect(t.takeException(), isNull);
      }
    }
  });

  testWidgets('tin ngừng tàu: đủ ngày, chiều, nguồn và nút xử lý; bình thường thì không coi là cảnh báo', (t) async {
    final ban = schedule(banned: true);
    expect(ferryAlert(ban, noon), isTrue);
    expect(ferryAlert(schedule(), noon), isFalse);
    for (final (scale, width) in [(1.0, 360.0), (2.0, 320.0)]) {
      size(t, Size(width, 1600));
      await t
          .pumpWidget(app(FerryHomeCardView(key: UniqueKey(), schedule: ban, now: noon, urgent: true), scale: scale));
      expect(find.text('Tạm ngừng tàu đến hết 29/12'), findsOneWidget);
      expect(find.text('Cả hai chiều Sa Kỳ – Lý Sơn, từ 28/12 đến hết 29/12'), findsOneWidget);
      expect(find.textContaining('Nguồn: cảng Sa Kỳ, tin lúc 07:10 ngày 28/12'), findsOneWidget);
      expect(find.text('Xem lịch tàu'), findsOneWidget);
      expect(find.text('Gọi cảng'), findsOneWidget);
      expect(t.takeException(), isNull);
    }
    AppLanguage.useEnglish(true);
    await t.pumpWidget(app(FerryHomeCardView(key: UniqueKey(), schedule: ban, now: noon, urgent: true)));
    expect(find.text('Both ways between Sa Kỳ and Lý Sơn, from 28 Dec to 29 Dec'), findsOneWidget);
  });

  testWidgets('phân biệt hết chuyến, chưa có lịch và lỗi mạng', (t) async {
    Map<String, dynamic> day(String d, List<String> times) => {
          'date': d,
          'display': d.split('-').reversed.join('/'),
          'ferries': [
            for (final x in times) {'from': 'Sa Kỳ', 'to': 'Lý Sơn', 'depart': x, 'name': 'Tàu', 'duration': '35 phút'}
          ],
        };
    Future<void> show(FerrySchedule s) =>
        t.pumpWidget(app(FerryHomeCardView(key: UniqueKey(), schedule: s, now: noon)));
    await show(schedule(days: [
      day('2026-12-28', ['07:30'])
    ]));
    expect(find.text('Hôm nay đã hết chuyến ra đảo'), findsOneWidget);
    await show(schedule(days: [day('2026-12-28', [])]));
    expect(find.text('Hôm nay chưa có lịch tàu ra đảo'), findsOneWidget);
    await show(const FerrySchedule(
        source: '',
        scrapedAt: '',
        seaStatus: SeaStatus(level: SeaLevel.ok, message: 'Chưa có dữ liệu', detail: '', updatedAt: ''),
        days: []));
    expect(find.text('Chưa thể cập nhật lịch tàu'), findsOneWidget);
  });

  testWidgets('ô tìm: thiếu chỗ thì đổi câu ngắn, nút quét vẫn đủ lớn', (t) async {
    for (final (width, text) in [(430.0, 'Tìm điểm đến, quán ăn, chỗ ở'), (320.0, 'Bạn muốn đi đâu?')]) {
      size(t, Size(width, 800));
      await t.pumpWidget(app(const HomeHero()));
      await t.pump(const Duration(milliseconds: 300));
      expect(find.text(text), findsOneWidget);
      expect(t.getSize(find.bySemanticsLabel('Quét mã QR để nghe thuyết minh')).width, greaterThanOrEqualTo(48));
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 10));
    }
  });

  testWidgets('trợ lý: đổi thứ tiếng giữ chữ đang gõ và chỗ đang đọc; xoá xong lấy lại được', (t) async {
    size(t, const Size(390, 700));
    final session = ChatSession(newService: newChat);
    addTearDown(session.dispose);
    Future<void> settle() async {
      for (var i = 0; i < 12; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    await t.pumpWidget(MaterialApp.router(
      theme: AppTheme.light,
      routerConfig: GoRouter(routes: [GoRoute(path: '/', builder: (_, __) => ChatScreen(session: session))]),
    ));
    for (final q in ['Đi Đảo Bé bằng gì?', 'Tìm chỗ ở trên Đảo Lớn', 'Lên lịch 2 ngày 1 đêm']) {
      session.ask(q);
      await settle();
    }
    final list = find.descendant(of: find.byType(Expanded).first, matching: find.byType(Scrollable)).first;
    final position = t.state<ScrollableState>(list).position..jumpTo(120);
    await t.enterText(find.byType(TextField), 'giá vé ca nô');
    AppLanguage.useEnglish(true);
    await settle();
    expect(position.pixels, 120);
    expect(find.text('giá vé ca nô'), findsOneWidget);
    expect(session.messages.length, 6);
    AppLanguage.useEnglish(false);
    await settle();
    expect(position.pixels, 120);

    await t.tap(find.byTooltip('Trò chuyện mới, xoá nội dung hiện tại'));
    await settle();
    expect(session.isEmpty, isTrue);
    await t.tap(find.text('Lấy lại'));
    await settle();
    expect(session.messages.length, 6);
    expect(t.takeException(), isNull);
  });

  test('từ cũ vẫn tìm ra: lưu trú, tiệm thuốc tây, cây xăng', () {
    expect(ServiceKind.stay.title, 'Chỗ ở');
    expect(SearchQuery.parse('lưu trú', phraseCount: (_) => 0).category, 'stay');
    // Chưa có nhà thuốc nào trong app thì chỉ tới Trung tâm Y tế, như trước.
    expect(SearchQuery.parse('tiệm thuốc tây', phraseCount: (_) => 0).category, anyOf('pharmacy', 'health'));
    for (final word in ['cây xăng', 'trạm xăng', 'cay xang']) {
      expect(searchSpots(word).map((s) => s.id), contains('util_fuel'), reason: word);
    }
    AppLanguage.useEnglish(true);
    for (final word in ['gas station', 'fuel station']) {
      expect(searchSpots(word).map((s) => s.id), contains('util_fuel'), reason: word);
    }
  });

  test('bản quản trị cũ còn tên "Cây xăng" vẫn hiện theo tên mới', () {
    addTearDown(() => MapPoints.instance.debugSet({}));
    final old = {...builtInPoints.firstWhere((p) => p.id == 'util_fuel').toJson(), 'name': 'Cây xăng'};
    MapPoints.instance.debugSet({'util_fuel': old});
    final p = mapPoints.firstWhere((p) => p.id == 'util_fuel');
    expect(p.shownName, 'Trạm xăng');
    AppLanguage.useEnglish(true);
    expect(p.shownName, 'Fuel station');
  });

  testWidgets('biểu tượng trợ lý giữ chấm mặt trời khi đổi màu nét', (t) async {
    await t.pumpWidget(app(const Row(children: [IslandChat(color: Colors.white), IslandChat()])));
    for (final e in find.descendant(of: find.byType(IslandChat), matching: find.byType(CustomPaint)).evaluate()) {
      expect(
          e.renderObject,
          paints
            ..path()
            ..circle(color: AppColors.sunDot, x: 14.5, y: 8.4)
            ..path());
    }
  });
}
