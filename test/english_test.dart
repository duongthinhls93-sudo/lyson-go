import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lyson_go/core/services/language.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/core/widgets/language_switch.dart';
import 'package:lyson_go/features/booking/data/ferry_service.dart';
import 'package:lyson_go/features/ferry/widgets/ferry_section.dart';
import 'package:lyson_go/features/ferry/widgets/sea_status_banner.dart';
import 'package:lyson_go/features/home/screens/home_screen.dart';
import 'package:lyson_go/features/home/widgets/ferry_home_card.dart';
import 'package:lyson_go/features/home/widgets/weather_card.dart';
import 'package:lyson_go/features/home/widgets/weather_chip.dart';
import 'package:lyson_go/features/listen/data/audio_guides.dart';
import 'package:lyson_go/features/booking/data/sample_places.dart';
import 'package:lyson_go/features/map/data/map_data.dart';
import 'package:lyson_go/features/map/data/map_points.dart';
import 'package:lyson_go/features/map/data/road_network.dart';
import 'package:lyson_go/features/map/screens/map_screen.dart';
import 'package:lyson_go/features/map/widgets/place_sheet.dart';
import 'package:lyson_go/features/map/widgets/route_panel.dart';
import 'package:lyson_go/features/sights/data/sights.dart';
import 'package:lyson_go/features/sights/screens/sight_detail_screen.dart';
import 'package:lyson_go/features/sights/screens/sight_list_screen.dart';
import 'package:lyson_go/features/trip/data/departure.dart';
import 'package:lyson_go/features/trip/widgets/reminder_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'sight_names.dart';

FerryTrip _trip(String depart, String from, int seats) => FerryTrip(
      depart: depart,
      arrive: '16:45',
      from: from,
      to: from == 'Sa Kỳ' ? 'Lý Sơn' : 'Sa Kỳ',
      boat: 'Express',
      duration: '45 phút',
      price: '180.000đ',
      seats: seats,
    );

FerrySchedule _schedule(SeaStatus sea, {bool stopped = false}) => FerrySchedule(
      source: 'cangsaky.com.vn',
      scrapedAt: '2026-12-22T04:30:00Z',
      seaStatus: sea,
      days: [
        FerryDay(
          date: '2026-12-22',
          display: '22/12/2026',
          suspended: stopped,
          note: stopped ? 'Không xuất tàu' : null,
          noteEn: stopped ? 'Sa Kỳ port says ferries are not running' : null,
          ferries: stopped ? const [] : [_trip('08:00', 'Sa Kỳ', 3), _trip('15:00', 'Sa Kỳ', 0), _trip('16:00', 'Sa Kỳ', 1)],
        ),
        FerryDay(date: '2026-12-23', display: '23/12/2026', ferries: [_trip('09:00', 'Sa Kỳ', 115)]),
      ],
    );

const _stopped = SeaStatus(
  level: SeaLevel.suspended,
  message: 'Cảng thông báo không xuất tàu',
  detail: 'Cảng Sa Kỳ thông báo không xuất tàu từ ngày 22/12/2026.',
  updatedAt: '2026-12-22T04:30:00Z',
  resumeEstimate: 'Ngày 24/12/2026',
  messageEn: 'Ferries are not running',
  detailEn: 'Sa Kỳ port says ferries are not running from 22 Dec 2026.',
  resumeEstimateEn: '24 Dec 2026',
);
const _running = SeaStatus(
  level: SeaLevel.ok,
  message: 'Tàu chạy theo lịch cảng Sa Kỳ',
  detail: 'Lịch lấy tự động.',
  updatedAt: '2026-12-22T04:30:00Z',
  messageEn: 'Ferries are running to schedule',
  detailEn: 'Times come from cangsaky.com.vn.',
);

/// 11:45 trưa 22/12 giờ Việt Nam.
final _noon = DateTime.utc(2026, 12, 22, 11, 45);

Widget _app(Widget child, {double scale = 1, bool scroll = true}) => MaterialApp(
      theme: AppTheme.light,
      builder: (context, c) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
        child: c!,
      ),
      home: Scaffold(body: scroll ? SingleChildScrollView(padding: const EdgeInsets.all(18), child: child) : child),
    );

/// Chữ tiếng Việt còn sót, đã bỏ các tên riêng.
List<String> _leftover(WidgetTester tester) {
  final names = RegExp('Tiếng Việt|Sa Kỳ|Lý Sơn|Bến Đình|Quảng Ngãi|Đảo Bé|ĐẢO BÉ|Tò Vò|Thới Lới|Chùa Hang|Hang Câu|'
      'Hoàng Sa|Đôi Ta Đi|Bờ Bãi|Bắc An Bình|Giếng Tiền|tò vò|Thiên Khổng Thạch Tự|Tết|Chùa Đục|Hòn Vung|An Vĩnh|'
      'Chợ Huyện|Mường Thanh|Đại Dương|Hiệp Sĩ|$sightNames|Thôn [^,]+, [^,]+, tỉnh');
  final viet = RegExp('[ăâđêôơưàáảãạằắẳẵặầấẩẫậèéẻẽẹềếểễệìíỉĩịòóỏõọồốổỗộờớởỡợùúủũụừứửữựỳýỷỹỵ]', caseSensitive: false);
  return [
    for (final t in tester.widgetList<Text>(find.byType(Text)))
      if (viet.hasMatch(samplePlaces.fold(t.data ?? '', (s, p) => s.replaceAll(p.name, '')).replaceAll(names, ''))) t.data!,
  ];
}

void main() {
  setUpAll(() async {
    final loader = FontLoader(AppTheme.fontFamily);
    for (final f in Directory('assets').listSync(recursive: true).whereType<File>()) {
      if (f.path.contains('BeVietnamPro') && f.path.endsWith('.ttf')) {
        loader.addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
      }
    }
    await loader.load();
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
    GuideVoice.chosen.value = GuideVoice.english;
  });
  tearDown(() => GuideVoice.chosen.value = GuideVoice.female);

  void size(WidgetTester tester, Size s) {
    tester.view.physicalSize = s;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  for (final (name, sea) in [('chạy', _running), ('ngừng', _stopped)]) {
    for (final scale in [1.0, 1.5]) {
      testWidgets('lịch tàu tiếng Anh, tàu $name, chữ ${scale}x: đủ bản dịch, không tràn', (tester) async {
        size(tester, const Size(320, 5000));
        final s = _schedule(sea, stopped: sea.isSuspended);
        await tester.pumpWidget(_app(
          Column(children: [
            FerryHomeCardView(schedule: s, now: _noon),
            FerryScheduleView(schedule: s, onFindStay: () {}, now: _noon),
          ]),
          scale: scale,
        ));
        await tester.pumpAndSettle();
        // Mở sẵn ngày có chuyến; xem thêm ngày hôm nay rồi mở phần mẹo.
        await tester.tap(find.text('Today'));
        await tester.pumpAndSettle();
        await tester.tap(find.textContaining('First time on the speedboat'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(_leftover(tester), isEmpty);
        expect(find.text('Arrive 60 minutes early'), findsOneWidget);
        if (sea.isSuspended) {
          expect(find.text('Ferries are not running'), findsWidgets);
          expect(find.text('Expected again 24 Dec'), findsOneWidget);
          expect(find.text('Ferries suspended on Sa Kỳ – Lý Sơn on 22 Dec'), findsOneWidget);
          expect(find.text('Expected to run again: 24 Dec 2026'), findsOneWidget);
        } else {
          expect(find.text('3 ferries to the island'), findsOneWidget);
          expect(find.text('Sold out'), findsOneWidget);
          expect(find.text('1 seat left'), findsOneWidget);
          expect(find.text('180,000 VND'), findsNWidgets(3));
          expect(find.text('Express  ·  45 min'), findsNWidgets(3));
        }
      });
    }
  }

  testWidgets('bản tin admin gõ tay: nói mức độ bằng tiếng Anh, giữ nguyên văn tiếng Việt', (tester) async {
    const admin = SeaStatus(level: SeaLevel.suspended, message: 'Ngưng tàu do gió lớn', detail: '', updatedAt: '');
    await tester.pumpWidget(_app(SeaStatusBanner(schedule: _schedule(admin))));
    expect(find.text('Ferries are not running'), findsOneWidget);
    expect(find.textContaining('Original notice, in Vietnamese: Ngưng tàu do gió lớn'), findsOneWidget);
    // Bản lưu lên máy chủ giữ nguyên dạng cũ.
    expect(admin.toJson().keys, isNot(contains('message_en')));
  });

  testWidgets('cảng ngừng tàu đến hết ngày 24: không nói ngày 24 có tàu', (tester) async {
    const until = SeaStatus(
      level: SeaLevel.suspended,
      message: 'Cảng thông báo không xuất tàu',
      detail: '',
      updatedAt: '',
      resumeEstimate: 'Sau ngày 24/12/2026',
      messageEn: 'Ferries are not running',
      resumeEstimateEn: 'After 24 Dec 2026',
    );
    await tester.pumpWidget(_app(FerryHomeCardView(schedule: _schedule(until, stopped: true), now: _noon)));
    expect(find.text('None until after 24 Dec'), findsOneWidget);
    AppLanguage.useEnglish(false);
    await tester.pumpWidget(_app(FerryHomeCardView(schedule: _schedule(until, stopped: true), now: _noon, key: UniqueKey())));
    expect(find.text('Chưa có tàu đến hết 24/12'), findsOneWidget);
    expect(find.textContaining('Dự kiến có tàu'), findsNothing);
  });

  testWidgets('nút đổi thứ tiếng: đổi cả Trang chủ, nhớ giọng tiếng Việt đã chọn', (tester) async {
    size(tester, const Size(390, 5000));
    GuideVoice.male.choose();
    await tester.pumpWidget(_app(const HomeScreen(), scroll: false));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Khám phá Lý Sơn'), findsOneWidget);
    expect(find.text('Emergency numbers'), findsNothing);
    // Tên app, nút đổi thứ tiếng và thời tiết nằm chung một hàng, thời tiết sát phải.
    final lang = tester.getRect(find.byType(LanguageSwitch)), weather = tester.getRect(find.byType(WeatherChip));
    expect((weather.right, lang.right < weather.left, (lang.center.dy - weather.center.dy).abs() < 1), (370.0, true, true));
    await tester.tap(find.byType(LanguageSwitch));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Explore Lý Sơn'), findsOneWidget);
    expect(find.text('Emergency numbers'), findsOneWidget);
    expect(find.text('Ambulance'), findsOneWidget);
    expect(_leftover(tester), isEmpty);
    await tester.tap(find.byType(LanguageSwitch));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Khám phá Lý Sơn'), findsOneWidget);
    expect(GuideVoice.chosen.value, GuideVoice.male);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('nhắc giờ ra cảng và thời tiết bằng tiếng Anh', (tester) async {
    size(tester, const Size(390, 3000));
    final d = Departure.ofTrip(_trip('15:00', 'Sa Kỳ', 5), '2026-12-22', DateTime(2026, 12, 22, 9))!;
    await tester.pumpWidget(_app(Builder(
      builder: (context) => Column(children: [
        const WeatherCard(),
        TextButton(onPressed: () => showReminderSheet(context, d), child: const Text('open')),
      ]),
    )));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('open'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Be at Sa Kỳ port by 14:00 on 22 Dec, 60 minutes before departure.'), findsOneWidget);
    expect(_leftover(tester), isEmpty);
    final file = calendarFile(d, createdUtc: DateTime.utc(2026)).replaceAll('\r\n ', '');
    expect(file, contains(r'SUMMARY:Be at Sa Kỳ port\, ferry 15:00'));
    expect(file, contains('Please check with Sa Kỳ port'));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });

  test('điểm đến và điểm bản đồ: đủ bản dịch, tên trùng với bài nghe', () {
    for (final x in sights) {
      expect(x.english.facts.length, x.facts.length, reason: x.id);
      expect(x.english.tips.length, x.tips.length, reason: x.id);
      if (audioGuideFor(x.id) case final g?) {
        expect([x.english.name, x.english.sub], [g.english.title, g.english.sub], reason: x.id);
      }
    }
    for (final p in builtInPoints) {
      expect(p.english, isNotNull, reason: p.id);
      if (sightById(p.id) case final x?) expect(p.english!.name, x.english.name);
      expect(p.shownName, p.english!.name);
      expect(p.shownDescription, p.english!.description);
    }
    // Số trong bản dịch phải khớp bản tiếng Việt.
    List<String> numbers(String t) => RegExp(r'\d+(?:[.,]\d+)?').allMatches(t).map((m) => m[0]!.replaceAll(',', '.')).toList()..sort();
    for (final x in sights) {
      for (final (vi, en) in [(x.intro, x.english.intro), for (var i = 0; i < x.facts.length; i++) (x.facts[i], x.english.facts[i])]) {
        // Tháng Chín, tháng Giêng viết bằng chữ ở một bên.
        if (vi.contains('tháng')) continue;
        // 30 vạn là 300,000.
        final plain = vi.replaceAllMapped(RegExp(r'(\d+) vạn'), (m) => '${m[1]}0.000');
        expect(numbers(en), numbers(plain), reason: vi);
      }
    }
  });

  test('điểm admin sửa: phần còn nguyên dùng bản dịch, phần mới ghi rõ là tiếng Việt', () {
    addTearDown(() => MapPoints.instance.debugSet({}));
    final fuel = builtInPoints.firstWhere((p) => p.id == 'util_fuel');
    MapPoints.instance.debugSet({
      'util_fuel': {...fuel.toJson(), 'description': 'Mở tới 21 giờ.', 'hours': '24/24'},
      'x1': {...fuel.toJson(), 'name': 'ATM Agribank', 'description': ''},
    });
    final edited = mapPoints.firstWhere((p) => p.id == 'util_fuel');
    expect(edited.shownName, 'Fuel station');
    expect(edited.shownDescription, 'In Vietnamese: Mở tới 21 giờ.');
    expect(edited.shownHours, '24 hours');
    final added = mapPoints.firstWhere((p) => p.id == 'x1');
    expect([added.shownName, added.shownDescription], ['ATM Agribank', '']);
    AppLanguage.useEnglish(false);
    expect([edited.shownName, edited.shownDescription, edited.shownHours], ['Trạm xăng', 'Mở tới 21 giờ.', '24/24']);
  });

  for (final scale in [1.0, 1.5]) {
    testWidgets('trang điểm đến tiếng Anh, chữ ${scale}x: đủ bản dịch, không tràn', (tester) async {
      size(tester, const Size(320, 6000));
      await tester.pumpWidget(_app(const SightListScreen(), scale: scale, scroll: false));
      await tester.pump();
      expect(find.text('Places to see'), findsOneWidget);
      expect(find.text('Chùa Hang (Cave Pagoda)'), findsOneWidget);
      expect(_leftover(tester), isEmpty);
      for (final x in sights) {
        await tester.pumpWidget(_app(SightDetailScreen(id: x.id), scale: scale, scroll: false));
        await tester.pump();
        expect(tester.takeException(), isNull, reason: x.id);
        expect(find.text(x.english.intro), findsOneWidget);
        expect(_leftover(tester), isEmpty, reason: x.id);
      }
      await tester.pumpWidget(_app(const SightDetailScreen(id: 'khong_co'), scale: scale, scroll: false));
      expect(find.text('This place is no longer listed'), findsOneWidget);
      expect(_leftover(tester), isEmpty);
    });

    testWidgets('bảng thông tin và chỉ đường tiếng Anh, chữ ${scale}x', (tester) async {
      size(tester, const Size(320, 1400));
      for (final p in builtInPoints) {
        await tester.pumpWidget(_app(
          PlaceSheet(point: p, onClose: () {}, onDirections: () {}, onShowPort: () {}),
          scale: scale,
        ));
        expect(tester.takeException(), isNull, reason: p.id);
        expect(_leftover(tester), isEmpty, reason: p.id);
      }
      final to = builtInPoints.firstWhere((p) => p.id == 'sight_chuahang');
      final route = OfflineRouter.findRoute(builtInPoints.firstWhere((p) => p.id == 'sight_cang').position, to.position)!;
      for (final (r, away) in [(route, 2400.0), (route, 12.0), (null, 29800.0)]) {
        await tester.pumpWidget(_app(
          RoutePanel(
            point: to,
            route: r,
            straight: away,
            accuracy: away == 12 ? 10 : 200,
            mode: TravelMode.bike,
            following: false,
            onMode: (_) {},
            onClose: () {},
            onGoogleMaps: () {},
            onFollow: () {},
            onRetry: () {},
          ),
          scale: scale,
        ));
        expect(tester.takeException(), isNull);
        expect(_leftover(tester), isEmpty);
        if (r == null) expect(find.textContaining('29.8 km away'), findsOneWidget);
      }
    });
  }

  testWidgets('bấm thẻ điểm đến khi chọn English: mở trang điểm đến, không nhảy sang bài nghe', (tester) async {
    size(tester, const Size(390, 1400));
    final router = GoRouter(initialLocation: '/sights', routes: [
      GoRoute(path: '/sights', builder: (_, __) => const SightListScreen()),
      GoRoute(path: '/sight/:id', builder: (_, s) => SightDetailScreen(id: s.pathParameters['id']!)),
    ]);
    await tester.pumpWidget(MaterialApp.router(theme: AppTheme.light, routerConfig: router));
    await tester.tap(find.text('Tò Vò Gate'));
    await tester.pumpAndSettle();
    expect(find.text('Before you go'), findsOneWidget);
    // Đổi thứ tiếng ngay trên trang.
    await tester.tap(find.byType(LanguageSwitch));
    await tester.pumpAndSettle();
    expect(find.text('Lưu ý khi đến'), findsOneWidget);
    expect(find.text('Before you go'), findsNothing);
  });

  testWidgets('bản đồ tiếng Anh: bộ lọc, danh sách, tìm bằng cả hai thứ tiếng, đổi thứ tiếng', (tester) async {
    size(tester, const Size(390, 844));
    await tester.pumpWidget(_app(const MapScreen(), scroll: false));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Search the Lý Sơn map'), findsOneWidget);
    expect(find.text('Sights'), findsOneWidget);
    expect(find.text('Chùa Hang'), findsOneWidget);
    expect(_leftover(tester), isEmpty);

    for (final (typed, name) in [('gas', 'Fuel station'), ('cây xăng', 'Fuel station'), ('cave pagoda', 'Chùa Hang (Cave Pagoda)')]) {
      await tester.enterText(find.byType(TextField), typed);
      await tester.pump();
      expect(find.widgetWithText(ListTile, name), findsOneWidget, reason: typed);
      expect(_leftover(tester), isEmpty);
    }
    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pump();
    expect(find.text('Nothing found'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();

    await tester.tap(find.textContaining(RegExp(r'^\d+ places$')));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Places'), findsOneWidget);
    expect(_leftover(tester), isEmpty);
    Navigator.of(tester.element(find.text('Places'))).pop();
    await tester.pump(const Duration(seconds: 1));

    await tester.tap(find.bySemanticsLabel('Map filters'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('The island map works offline.'), findsOneWidget);
    expect(_leftover(tester), isEmpty);
    await tester.tap(find.byType(LanguageSwitch));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Bộ lọc bản đồ'), findsOneWidget);
    expect(find.text('Tìm trên bản đồ Lý Sơn'), findsOneWidget);
    expect(find.text('Sights'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });

  test('ngày có chữ tháng, đủ 12 tháng', () {
    expect({for (var m = 1; m <= 12; m++) dayMonth(5, m)}.length, 12);
    expect(dayMonth(24, 12), '24 Dec');
    AppLanguage.useEnglish(false);
    expect(dayMonth(24, 12), '24/12');
  });
}
