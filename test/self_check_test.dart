import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:lyson_go/core/data/spots.dart';
import 'package:lyson_go/core/services/language.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/core/utils/contact.dart';
import 'package:lyson_go/core/utils/money.dart';
import 'package:lyson_go/features/booking/data/ferry_service.dart';
import 'package:lyson_go/features/chat/data/chat_service.dart';
import 'package:lyson_go/features/chat/screens/chat_screen.dart';
import 'package:lyson_go/features/ferry/widgets/ferry_section.dart';
import 'package:lyson_go/features/ferry/widgets/port_info.dart';
import 'package:lyson_go/features/handbook/data/handbook_data.dart';
import 'package:lyson_go/features/handbook/screens/handbook_screen.dart';
import 'package:lyson_go/features/home/widgets/ferry_home_card.dart';
import 'package:lyson_go/features/itinerary/data/itinerary_data.dart';
import 'package:lyson_go/features/listen/screens/listen_list_screen.dart';
import 'package:lyson_go/features/listen/screens/listen_screen.dart';
import 'package:lyson_go/features/listen/services/guide_audio.dart';
import 'package:lyson_go/features/passport/data/passport.dart';
import 'package:lyson_go/features/passport/screens/passport_screen.dart';
import 'package:lyson_go/features/specialty/screens/specialty_screen.dart';
import 'package:lyson_go/features/trip/data/day_label.dart';
import 'package:lyson_go/features/trip/data/trip_plan.dart';
import 'package:lyson_go/features/trip/data/trip_share.dart';
import 'package:lyson_go/features/trip/screens/trip_edit_screen.dart';
import 'package:lyson_go/features/trip/screens/trip_share_screen.dart';
import 'package:lyson_go/features/trip/widgets/leg_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _boat = 'Siêu Tốc Hòa Bình';
Map<String, dynamic> _trip(String depart, String from, [int seats = 50]) => {
      'depart': depart, 'arrive': '${depart.split(':').first}:45', 'from': from, //
      'to': from == 'Sa Kỳ' ? 'Lý Sơn' : 'Sa Kỳ', 'boat': _boat, 'price': '180.000đ', 'seats': seats,
    };

/// Đúng tình hình thật ngày 24/12/2026: cảng đổi lịch ngày 25 vì thời tiết.
FerrySchedule _changed({String level = 'warning', String scraped = '2026-12-24T14:46:13Z', bool stopped = false}) =>
    FerrySchedule.fromJson({
      'scraped_at': scraped,
      'sea_status': {
        'level': level,
        'message': 'Cảng đổi lịch tàu ngày 25/12/2026',
        'detail': 'Do thời tiết, ngày 25/12 có 2 chuyến.',
        'message_en': 'Ferry times changed for 25 Dec 2026',
        'detail_en': 'Because of the weather, 2 ferries on 25 Dec.',
        'updated_at': scraped,
      },
      'days': [
        {
          'date': '2026-12-24', 'display': '24/12/2026', 'suspended': stopped,
          'ferries': [_trip('08:00', 'Sa Kỳ'), _trip('15:00', 'Sa Kỳ'), _trip('08:00', 'Lý Sơn'), _trip('15:00', 'Lý Sơn', 0)],
        },
        {
          'date': '2026-12-25', 'display': '25/12/2026',
          'ferries': [_trip('09:00', 'Sa Kỳ'), _trip('08:00', 'Lý Sơn')],
        },
      ],
    });

final _night = DateTime(2026, 12, 24, 21, 50), _noon = DateTime(2026, 12, 24, 12);

Widget _app(Widget child, {double scale = 1}) => MaterialApp.router(
      theme: AppTheme.light,
      builder: (c, child) =>
          MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
      routerConfig: GoRouter(routes: [
        GoRoute(path: '/', builder: (_, __) => child),
        GoRoute(path: '/trip', builder: (_, __) => const Text('trang chuyến đi')),
      ]),
    );

Widget _card(Widget child) =>
    Scaffold(body: SingleChildScrollView(padding: const EdgeInsets.all(18), child: child));

void _narrow(WidgetTester t, [double height = 3000]) {
  t.view.physicalSize = Size(320, height);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

class _FakeAudio extends GuideAudio {
  final calls = <String>[];
  @override
  void play() {
    calls.add('play');
    state.value = state.value.copyWith(status: GuideStatus.playing);
  }

  @override
  void pause() {
    calls.add('pause');
    state.value = state.value.copyWith(status: GuideStatus.paused);
  }

  @override
  void seek(Duration to) {}
  @override
  void setSpeed(double speed) {}
}

/// Máy đang đứng ở [at].
class _Gps extends GeolocatorPlatform {
  final LatLng at;
  _Gps(this.at);
  @override
  Future<bool> isLocationServiceEnabled() async => true;
  @override
  Future<LocationPermission> checkPermission() async => LocationPermission.whileInUse;
  @override
  Future<Position> getCurrentPosition({LocationSettings? locationSettings}) async => Position(
      latitude: at.latitude, longitude: at.longitude, timestamp: DateTime(2026), accuracy: 5, altitude: 0, //
      altitudeAccuracy: 0, heading: 0, headingAccuracy: 0, speed: 0, speedAccuracy: 0);
}

Color? _colorOf(WidgetTester t, String text) => t.widget<Text>(find.text(text)).style?.color;

void main() {
  setUpAll(() async {
    final font = FontLoader(AppTheme.fontFamily);
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      font.addFont(Future.value(ByteData.sublistView(File('assets/fonts/BeVietnamPro-$w.ttf').readAsBytesSync())));
    }
    await font.load();
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
    TripStore.instance.reload();
  });
  tearDown(() => AppLanguage.useEnglish(false));

  group('Cảng đổi lịch tàu', () {
    testWidgets('Trang chủ hiện tin của cảng kể cả khi đã hết chuyến hôm nay, màu vàng chứ không đỏ', (t) async {
      _narrow(t);
      await t.pumpWidget(_app(_card(FerryHomeCardView(schedule: _changed(), now: _night)), scale: 2));
      expect(find.text('Cảng đổi lịch tàu ngày 25/12/2026'), findsOneWidget);
      expect(find.text('Có lịch ngày 25/12'), findsOneWidget);
      expect(find.textContaining('hết chuyến'), findsNothing);
      expect(_colorOf(t, 'Cảng đổi lịch tàu ngày 25/12/2026'), AppColors.amber);

      AppLanguage.useEnglish(true);
      await t.pumpWidget(_app(_card(FerryHomeCardView(schedule: _changed(), now: _noon, key: UniqueKey()))));
      expect(find.text('Ferry times changed for 25 Dec 2026'), findsOneWidget);
      expect(find.text('Next at 15:00'), findsOneWidget);
      expect(t.takeException(), isNull);
    });

    testWidgets('ngừng tàu thì vẫn màu đỏ', (t) async {
      await t.pumpWidget(_app(_card(FerryHomeCardView(schedule: _changed(level: 'suspended'), now: _noon))));
      expect(_colorOf(t, 'Cảng đổi lịch tàu ngày 25/12/2026'), AppColors.redText);
    });

    testWidgets('dòng nhắc trong Lịch tàu cũng theo mức độ', (t) async {
      _narrow(t);
      for (final (level, color) in [('warning', AppColors.amber), ('suspended', AppColors.redText)]) {
        await t.pumpWidget(_app(_card(FerryScheduleView(
            key: UniqueKey(), schedule: _changed(level: level), onFindStay: () {}, now: _night))));
        await t.pump();
        expect(_colorOf(t, 'Cảng đổi lịch tàu ngày 25/12/2026'), color, reason: level);
      }
    });
  });

  // Đúng lịch thật cảng đăng tối 24/12/2026: ngày 26 mới có chiều ra đảo.
  group('Cảng mới đăng một chiều', () {
    final oneWay = FerrySchedule.fromJson({
      'scraped_at': '2026-12-25T02:00:00Z',
      'sea_status': {'level': 'ok', 'message': 'Tàu chạy', 'updated_at': '2026-12-25T02:00:00Z'},
      'days': [
        {'date': '2026-12-25', 'display': '25/12/2026', 'ferries': [_trip('08:00', 'Lý Sơn'), _trip('09:00', 'Sa Kỳ')]},
        {'date': '2026-12-26', 'display': '26/12/2026', 'ferries': [_trip('08:00', 'Sa Kỳ'), _trip('15:00', 'Sa Kỳ')]},
      ],
    });
    final morning = DateTime(2026, 12, 25, 9, 30);

    testWidgets('thẻ tàu về không nói có lịch khi cảng chỉ đăng chiều ra đảo', (t) async {
      _narrow(t);
      for (final (outbound, title, right) in [
        (false, 'Hôm nay đã hết chuyến về', 'Chưa có lịch ngày tới'),
        (true, 'Hôm nay đã hết chuyến ra đảo', 'Có lịch ngày 26/12'),
      ]) {
        await t.pumpWidget(_app(_card(
            FerryHomeCardView(key: UniqueKey(), schedule: oneWay, outbound: outbound, now: morning))));
        expect(find.text(title), findsOneWidget);
        expect(find.text(right), findsOneWidget);
      }
      await t.pumpWidget(_app(_card(
          FerryHomeCardView(key: UniqueKey(), schedule: oneWay, outbound: false, now: DateTime(2026, 12, 26, 6)))));
      expect(find.text('Hôm nay chưa có lịch tàu về'), findsOneWidget);
    });

    testWidgets('Lịch tàu mở ngày gần nhất có chuyến theo đúng chiều đang xem', (t) async {
      _narrow(t);
      await t.pumpWidget(_app(_card(FerryScheduleView(schedule: oneWay, onFindStay: () {}, now: morning))));
      await t.pump();
      expect(find.text('2 chuyến ra đảo'), findsOneWidget);
      expect(find.text('26/12/2026'), findsOneWidget);
      await t.tap(find.bySemanticsLabel(RegExp('Đổi chiều')));
      await t.pump();
      expect(find.text('1 chuyến về đất liền'), findsOneWidget);
      expect(find.text('25/12/2026'), findsOneWidget);
      await t.tap(find.text('26/12'));
      await t.pump();
      expect(find.text('Chưa có lịch chuyến về đất liền cho ngày 26/12'), findsOneWidget);
    });

    testWidgets('thẻ tàu trong chuyến đi: nói đúng chiều, không mở danh sách trống', (t) async {
      _narrow(t);
      Future<void> show(FerryLeg? back) => t.pumpWidget(_app(_card(LegCard(
          key: UniqueKey(),
          plan: TripPlan(start: DateTime(2026, 12, 25), days: 2, back: back),
          outbound: false, schedule: oneWay, now: morning, onChoose: (_) {}))));
      await show(null);
      expect(find.text('Cảng chưa đăng chuyến chiều này. App tự cập nhật khi cảng đăng.'), findsOneWidget);
      await show(const FerryLeg(depart: '15:00', arrive: '15:45', boat: _boat, price: '180.000đ'));
      expect(find.textContaining('cảng chưa đăng chuyến nào khác chiều này'), findsOneWidget);
      expect(find.text('Chọn chuyến khác'), findsNothing);
      expect(t.takeException(), isNull);
    });

    test('trợ lý nói rõ chiều chưa có lịch', () {
      expect(ferryAnswer(oneWay, now: morning),
          contains('26/12/2026:\n• Từ Sa Kỳ: 08:00, 15:00\n• Từ Lý Sơn: cảng chưa đăng chuyến'));
      AppLanguage.useEnglish(true);
      expect(ferryAnswer(oneWay, now: morning), contains('• From Lý Sơn: not posted yet'));
    });
  });

  group('Trợ lý nói giờ tàu', () {
    test('chỉ kể chuyến còn đi được, ghi chuyến hết chỗ', () {
      final a = ferryAnswer(_changed(), now: _noon);
      expect(a, contains('24/12/2026:\n• Từ Sa Kỳ: 15:00\n• Từ Lý Sơn: 15:00 (hết chỗ)'));
      expect(a, contains('25/12/2026:\n• Từ Sa Kỳ: 09:00\n• Từ Lý Sơn: 08:00'));
      expect(a, contains('Cảng đổi lịch tàu ngày 25/12/2026'));
      expect(a, isNot(contains('có thể đã thay đổi')));
    });

    test('hết chuyến hôm nay thì nói hết', () {
      expect(ferryAnswer(_changed(), now: _night), contains('24/12/2026:\n• Từ Sa Kỳ: đã hết chuyến\n• Từ Lý Sơn: đã hết chuyến'));
      AppLanguage.useEnglish(true);
      expect(ferryAnswer(_changed(), now: _night), contains('24 Dec:\n• From Sa Kỳ: no more ferries'));
    });

    test('lịch cũ thì nói rõ giờ lấy', () {
      final old = _changed(scraped: '2026-12-23T20:00:00Z');
      expect(ferryAnswer(old, now: _noon), contains('Lịch này lấy lúc 03:00 ngày 24/12, có thể đã thay đổi.'));
      AppLanguage.useEnglish(true);
      expect(ferryAnswer(old, now: _noon), contains('These times are from 03:00 on 24 Dec and may have changed.'));
    });

    test('ngày đã qua thì không kể nữa; hết ngày thì nói chưa có lịch, không đoán', () {
      expect(ferryAnswer(_changed(), now: DateTime(2026, 12, 25, 6)),
          allOf(isNot(contains('24/12/2026:')), contains('25/12/2026:\n• Từ Sa Kỳ: 09:00')));
      expect(ferryAnswer(_changed(), now: DateTime(2026, 12, 27, 6)),
          allOf(contains('chưa tải được lịch tàu mới nhất'), isNot(matches(RegExp(r'\d\d:\d\d')))));
      // Cảng đang ngừng tàu thì vẫn báo ngừng, dù chưa có lịch ngày mới.
      expect(ferryAnswer(_changed(level: 'suspended'), now: DateTime(2026, 12, 27, 6)),
          contains('Cảng đổi lịch tàu ngày 25/12/2026'));
    });

    testWidgets('máy hẹp, chữ lớn vẫn vừa; nút gửi có tên để đọc', (t) async {
      _narrow(t, 700);
      await t.pumpWidget(_app(const ChatScreen(), scale: 2));
      expect(t.takeException(), isNull);
      expect(find.bySemanticsLabel('Gửi câu hỏi'), findsOneWidget);
    });
  });

  test('có tin mới thì hỏi lại máy chủ, không dùng bản trong bộ nhớ hay bản trình duyệt đã lưu', () async {
    var level = 'ok';
    final asked = <Uri>[];
    final client = MockClient((r) async {
      if (!r.url.path.endsWith('ferries.json')) return http.Response('', 503);
      asked.add(r.url);
      final at = DateTime.now().toUtc().toIso8601String();
      return http.Response.bytes(
          utf8.encode(jsonEncode({
            'scraped_at': at,
            'sea_status': {'level': level, 'message': level, 'updated_at': at},
            'days': [],
          })),
          200);
    });
    await http.runWithClient(() async {
      FerryService.clearCache();
      expect((await FerryService.load()).seaStatus.isOk, isTrue);
      level = 'suspended';
      expect((await FerryService.load()).seaStatus.isOk, isTrue, reason: 'vừa tải xong thì dùng lại');
      await Future<void>.delayed(const Duration(milliseconds: 5));
      FerryService.clearCache();
      expect((await FerryService.load()).seaStatus.isSuspended, isTrue);
    }, () => client);
    expect(asked, hasLength(2));
    expect(asked.first, isNot(asked.last));
  });

  group('Sửa chuyến đi', () {
    final today = vnToday();
    DateTime day(int n) => DateTime(today.year, today.month, today.day + n);
    const out = FerryLeg(depart: '08:00', arrive: '08:45', boat: _boat, price: '180.000đ');
    const back = FerryLeg(depart: '15:00', arrive: '15:45', boat: _boat, price: '180.000đ');

    testWidgets('đang ở giữa chuyến thì giữ ngày đi và tàu đã chọn', (t) async {
      _narrow(t);
      TripStore.instance.save(TripPlan(start: day(-1), days: 3, out: out, back: back, skipped: const {'x'}));
      await t.pumpWidget(_app(const TripEditScreen()));
      expect(find.text('Sửa chuyến đi'), findsOneWidget);
      expect(find.text(dayLabel(day(-1))), findsOneWidget);
      // Mở lịch chọn ngày không được lỗi dù ngày đi nằm trước hôm nay.
      await t.tap(find.text('Đổi'));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      await t.tapAt(const Offset(5, 5));
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Thêm số người'));
      await t.pump();
      await t.tap(find.text('Lưu và xếp lại lịch'));
      await t.pumpAndSettle();
      final p = TripStore.instance.plan!;
      expect((p.startIso, p.days, p.people), (isoDate(day(-1)), 3, 3));
      expect((p.out?.depart, p.back?.depart, p.skipped.length), ('08:00', '15:00', 1));
    });

    testWidgets('chuyến cũ đã đi xong thì là lập chuyến mới', (t) async {
      _narrow(t);
      TripStore.instance.save(TripPlan(
          start: day(-9), days: 2, people: 4, out: out, back: back, note: 'Vé cũ', skipped: const {'x'}, places: const {'h1'}));
      await t.pumpWidget(_app(const TripEditScreen()));
      expect(find.text('Lập chuyến đi'), findsOneWidget);
      expect(find.text(dayLabel(day(1))), findsOneWidget);
      await t.tap(find.text('Xếp lịch cho tôi'));
      await t.pumpAndSettle();
      final p = TripStore.instance.plan!;
      expect((p.startIso, p.people, p.out, p.back), (isoDate(day(1)), 4, null, null));
      expect([...p.skipped, ...p.places], isEmpty);
    });
  });

  group('Thẻ tàu trong chuyến đi', () {
    final plan = TripPlan(
      start: DateTime(2026, 12, 24),
      out: const FerryLeg(depart: '08:00', arrive: '08:45', boat: _boat, price: '180.000đ'),
    );
    Future<void> show(WidgetTester t, FerrySchedule s, DateTime now) => t.pumpWidget(_app(_card(LegCard(
          key: UniqueKey(), plan: plan, outbound: true, schedule: s, now: now, onChoose: (_) {}))));

    testWidgets('qua giờ tàu chạy thì không bảo ra cảng nữa', (t) async {
      _narrow(t);
      await show(t, _changed(), DateTime(2026, 12, 24, 6));
      expect(find.textContaining('Có mặt ở cảng lúc 07:00'), findsOneWidget);
      await show(t, _changed(), _noon);
      expect(find.text('Đã qua giờ tàu chạy.'), findsOneWidget);
      expect(find.text('Đổi chuyến'), findsOneWidget, reason: 'còn chuyến 15:00');
      await show(t, _changed(), _night);
      expect(find.text('Đổi chuyến'), findsNothing);
    });

    testWidgets('cảng báo không xuất tàu thì vẫn báo, dù đã qua giờ', (t) async {
      _narrow(t);
      await show(t, _changed(stopped: true), _noon);
      expect(find.textContaining('Cảng báo không xuất tàu ngày này'), findsOneWidget);
    });
  });

  testWidgets('Lịch được gửi đã qua ngày thì báo, và ghi số người cả khi đi về trong ngày', (t) async {
    _narrow(t);
    Future<void> show(DateTime start) async {
      final code = tripCodeFromQr(tripShareUrl(TripPlan(start: start, days: 1, people: 5)))!;
      await t.pumpWidget(_app(TripJoinScreen(key: UniqueKey(), code: code), scale: 1.5));
      expect(t.takeException(), isNull);
      expect(find.text('Đi về trong ngày, 5 người'), findsOneWidget);
    }

    await show(DateTime(2026, 1, 5));
    expect(find.textContaining('Ngày đi trong lịch này đã qua'), findsOneWidget);
    final today = vnToday();
    await show(DateTime(today.year, today.month, today.day + 3));
    expect(find.textContaining('Ngày đi trong lịch này đã qua'), findsNothing);
  });

  test('Zalo chỉ hiện với số di động', () {
    for (final (phone, has) in [
      ('0912 345 678', true), ('+84 912 345 678', true), ('0382.111.222', true), //
      ('0255 3867 231', false), ('+84 255 3867 231', false), ('1900 1234', false), ('1800 6838', false), ('', false),
    ]) {
      expect(hasZalo(phone), has, reason: phone);
    }
  });

  test('hiểu số tiền nói tắt', () {
    for (final (text, value) in [
      ('Tôi có 2tr5, đi 2 ngày', 2500000), ('có 2 triệu rưỡi', 2500000), ('1tr200', 1200000), ('co 3 trieu ruoi', 3500000), //
      ('Tôi có 2 triệu 3 ngày', 2000000), ('2tr', 2000000), ('1,5 triệu', 1500000), ('2 triệu', 2000000), ('dưới 400k', 400000),
    ]) {
      expect(moneyIn(text), value, reason: text);
    }
    expect(findSpots('khách sạn dưới 1tr2')!.query.maxPrice, 1200000);
    expect(findSpots('homestay dưới 1 triệu rưỡi')!.query.maxPrice, 1500000);
  });

  test('giờ tàu cảng ghi thiếu số 0 vẫn hiểu đúng', () {
    final t = FerryTrip.fromJson(_trip('8:00', 'Sa Kỳ'));
    expect((t.depart, t.arrive), ('08:00', '08:45'));
    expect(const FerryLeg(depart: '08:00', arrive: '08:45', boat: _boat, price: '').matches(t), isTrue);
  });

  testWidgets('Mở bài nghe khác thì bài đang phát dừng lại, không nói chồng tiếng', (t) async {
    _narrow(t);
    final players = <_FakeAudio>[];
    final original = GuideAudio.create;
    GuideAudio.create = (_, __) {
      players.add(_FakeAudio());
      return players.last;
    };
    addTearDown(() => GuideAudio.create = original);
    await t.pumpWidget(MaterialApp.router(
      theme: AppTheme.light,
      routerConfig: GoRouter(initialLocation: '/listen', routes: [
        GoRoute(path: '/listen', builder: (_, __) => const ListenListScreen()),
        GoRoute(path: '/listen/:id', builder: (_, s) => ListenScreen(sightId: s.pathParameters['id']!, fromApp: true)),
      ]),
    ));
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await tap(find.text('Cổng Tò Vò'));
    await tap(find.byTooltip('Nghe'));
    await tap(find.byTooltip('Danh sách bài nghe'));
    expect(players.single.calls, ['play'], reason: 'xem danh sách thì vẫn nghe tiếp');
    await tap(find.text('Chùa Hang'));
    await tap(find.byTooltip('Nghe'));
    expect([for (final p in players) p.calls], [['play', 'pause'], ['play']]);
    // Quay lại bài đầu và nghe tiếp: bài sau đã đóng, không còn gì để dừng.
    await tap(find.byTooltip('Quay lại'));
    await tap(find.byType(BackButton));
    await tap(find.byTooltip('Nghe'));
    expect([for (final p in players) p.calls], [['play', 'pause', 'play'], ['play']]);
    expect(t.takeException(), isNull);
  });

  testWidgets('Đóng dấu đủ thì báo danh hiệu ngay trong bảng đang mở', (t) async {
    _narrow(t);
    await StorageService.remove('passport_v1');
    Passport.instance.reload();
    final gps = GeolocatorPlatform.instance;
    GeolocatorPlatform.instance = _Gps(stampPosition('sight_tovo')!);
    addTearDown(() {
      GeolocatorPlatform.instance = gps;
      Passport.instance.reload();
    });
    for (final id in ['sight_daobe', 'sight_toi']) {
      Passport.instance.stamp(id);
    }
    await t.pumpWidget(_app(const PassportScreen(), scale: 1.5));
    await t.tap(find.text('Cổng Tò Vò'));
    await t.pumpAndSettle();
    await t.tap(find.text('Tôi đang ở đây'));
    await t.pumpAndSettle();
    expect(find.descendant(of: find.byType(BottomSheet), matching: find.text('Bạn vừa đạt danh hiệu "Người khám phá".')),
        findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('Mục đang mở không tự đóng khi cuộn đi rồi quay lại', (t) async {
    t.view.physicalSize = const Size(390, 600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(_app(const SpecialtyScreen()));
    const inFirst = 'Tỏi cô đơn là củ chỉ có một tép.', inThird = 'Chọn củ chắc, khô vỏ, chưa mọc mầm.';
    final list = find.byType(Scrollable).first;
    await t.tap(find.text('Tỏi Lý Sơn'));
    await t.pumpAndSettle();
    await t.tap(find.text('Hành tím'));
    await t.pumpAndSettle();
    expect(find.text(inFirst), findsNothing);
    expect(find.text(inThird), findsOneWidget);
    await t.fling(list, const Offset(0, -3000), 5000);
    await t.pumpAndSettle();
    expect(find.text('Hành tím'), findsNothing, reason: 'đã cuộn xa');
    await t.fling(list, const Offset(0, 3000), 5000);
    await t.pumpAndSettle();
    expect(find.text(inFirst), findsNothing);
    expect(find.text(inThird), findsOneWidget);
  });

  testWidgets('Cẩm nang: tên mục dùng phông chữ của app', (t) async {
    _narrow(t);
    await t.pumpWidget(_app(const HandbookScreen()));
    await t.tap(find.text(handbookSections.first.title));
    await t.pumpAndSettle();
    final title = t.renderObject<RenderParagraph>(find.text(handbookSections.first.items.first.title));
    expect(title.text.style?.fontFamily, AppTheme.fontFamily);
  });

  testWidgets('Mẹo đi tàu ghi rõ lấy từ đâu và nhắc hỏi lại cảng', (t) async {
    _narrow(t);
    for (final english in [false, true]) {
      AppLanguage.useEnglish(english);
      await t.pumpWidget(_app(_card(PortInfoSection(key: UniqueKey(), schedule: null)), scale: 1.5));
      await t.tap(find.text(english ? 'First time on the speedboat? Tips' : 'Mẹo đi tàu cao tốc lần đầu'));
      await t.pump();
      expect(find.textContaining('cangsaky.com.vn'), findsNWidgets(2));
      expect(find.textContaining(english ? 'Please check with Sa Kỳ port' : 'kiểm tra lại với cảng Sa Kỳ'), findsOneWidget);
      expect(t.takeException(), isNull);
    }
  });

  test('nội dung không còn điều đã sai hoặc không có nguồn', () {
    final text = [
      for (final s in handbookSections)
        for (final i in s.items) ...[i.title, i.content, i.warning ?? ''],
      for (final e in lySonEvents) ...[e.name, e.time, e.description],
      for (final i in sampleItineraries) ...[
        ...i.includes,
        ...i.tips,
        for (final day in i.dayStops)
          for (final s in day) ...[s.name, s.description, s.tip ?? ''],
      ],
    ].join('\n');
    for (final wrong in ['CMND', 'đáy kính', 'Viettel', 'hơn 400 năm']) {
      expect(text, isNot(contains(wrong)));
    }
  });
}
