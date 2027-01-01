import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lyson_go/features/listen/data/audio_guides.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/core/widgets/choice_pill.dart';
import 'package:lyson_go/features/account/screens/account_screen.dart';
import 'package:lyson_go/features/booking/data/ferry_service.dart';
import 'package:lyson_go/features/booking/data/sample_places.dart';
import 'package:lyson_go/features/booking/screens/booking_screen.dart';
import 'package:lyson_go/features/booking/screens/place_detail_screen.dart';
import 'package:lyson_go/features/ferry/widgets/sea_status_banner.dart';
import 'package:lyson_go/features/ferry/widgets/suspended_day_notice.dart';
import 'package:lyson_go/features/handbook/screens/handbook_screen.dart';
import 'package:lyson_go/features/help/data/help_topics.dart';
import 'package:lyson_go/features/help/screens/help_screen.dart';
import 'package:lyson_go/features/home/screens/home_screen.dart';
import 'package:lyson_go/features/itinerary/data/itinerary_data.dart';
import 'package:lyson_go/features/itinerary/screens/itinerary_detail_screen.dart';
import 'package:lyson_go/features/itinerary/screens/itinerary_screen.dart';
import 'package:lyson_go/features/sights/screens/sight_list_screen.dart';
import 'package:lyson_go/features/passport/data/passport.dart';
import 'package:lyson_go/features/passport/screens/passport_screen.dart';
import 'package:lyson_go/features/specialty/data/specialties.dart';
import 'package:lyson_go/features/specialty/screens/specialty_screen.dart';
import 'package:lyson_go/features/trip/data/trip_money.dart';
import 'package:lyson_go/features/trip/data/trip_plan.dart';
import 'package:lyson_go/features/trip/screens/trip_money_screen.dart';
import 'package:lyson_go/features/trip/screens/trip_share_screen.dart';
import 'package:lyson_go/features/trip/screens/trip_edit_screen.dart';
import 'package:lyson_go/features/trip/screens/trip_screen.dart';

FerrySchedule _stopped() => FerrySchedule.fromJson({
      'source': 'cangsaky.com.vn',
      'scraped_at': '2026-12-22T09:00:00Z',
      'sea_status': {
        'level': 'suspended',
        'message': 'Hôm nay chưa xuất tàu',
        'detail': 'Dự kiến sẽ có tàu vào ngày 23/12/2026, theo thông báo của cảng Sa Kỳ. '
            'Cần kiểm tra lại với cảng Sa Kỳ trước khi đi. Bấm "Xem thông báo của cảng Sa Kỳ" để xem bản gốc.',
        'updated_at': '2026-12-22T09:00:00Z',
        'resume_estimate': 'Ngày 23/12/2026',
        'notice_image': 'https://cangsaky.com.vn/a.png',
      },
      'days': [],
    });

const _posted = FerrySchedule(
  source: '',
  scrapedAt: '',
  seaStatus: SeaStatus(level: SeaLevel.ok, message: '', detail: '', updatedAt: ''),
  days: [],
);

Widget _app(Widget child, {double scale = 1}) => MaterialApp(
      theme: AppTheme.light,
      builder: (context, c) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
        child: c!,
      ),
      home: Material(child: child),
    );

void main() {
  setUpAll(() async {
    // Font thật: chiều rộng chữ như trên máy, để bắt lỗi tràn.
    final loader = FontLoader(AppTheme.fontFamily);
    for (final f in Directory('assets').listSync(recursive: true).whereType<File>()) {
      if (f.path.contains('BeVietnamPro') && f.path.endsWith('.ttf')) {
        loader.addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
      }
    }
    await loader.load();
  });

  final screens = <String, Widget Function()>{
    'Trang chủ': () => const HomeScreen(),
    'Trang chủ tiếng Anh': () {
      GuideVoice.chosen.value = GuideVoice.english;
      return const HomeScreen();
    },
    'Dịch vụ tiếng Anh': () {
      GuideVoice.chosen.value = GuideVoice.english;
      return const BookingScreen();
    },
    'Điểm đến': () => const SightListScreen(),
    'Đã lưu': () => const SightListScreen(savedOnly: true),
    'Dịch vụ': () => const BookingScreen(),
    'Chuyến đi': () => const ItineraryScreen(),
    'Hành trình': () => const ItineraryScreen(journey: true),
    for (final it in sampleItineraries) 'Lịch trình ${it.id}': () => ItineraryDetailScreen(itineraryId: it.id),
    'Lập chuyến đi': () => const TripEditScreen(),
    'Chuyến đi của tôi': () {
      const leg = FerryLeg(depart: '09:00', arrive: '09:45', boat: 'Siêu Tốc Hòa Bình', price: '180.000đ');
      TripStore.instance.save(TripPlan(
        start: DateTime(2026, 12, 22), days: 3, people: 5, budget: 2000000, foodPerDay: 200000,
        interests: Interest.values.toSet(), out: leg, back: leg, skipped: const {'toi'}, //
      ));
      return TripScreen(schedule: _stopped(), now: () => DateTime(2026, 12, 22, 9));
    },
    'Gửi lịch cho nhóm': () {
      TripStore.instance.save(TripPlan(start: DateTime(2026, 12, 22), interests: Interest.values.toSet()));
      return TripShareScreen(schedule: _posted, now: () => DateTime(2026, 12, 22, 7));
    },
    'Chia tiền': () {
      final book = TripMoney.instance..clear();
      const names = ['Nguyễn Thị Thu Hương', 'Bình', 'Trần Văn Quốc Cường'];
      names.forEach(book.addMember);
      book.addExpense(Expense(what: 'Ăn trưa hải sản ở Đảo Bé cho cả nhóm', amount: 100000000, payer: names[0], sharers: {...names}));
      book.addExpense(Expense(what: 'Xăng', amount: 50000, payer: names[1], sharers: {names[1], names[2]}));
      return const TripMoneyScreen();
    },
    'Ghi khoản chi': () => const ExpenseForm(),
    'Đặc sản': () => const SpecialtyScreen(),
    'Hộ chiếu': () {
      Passport.instance.stamp('sight_tovo', at: DateTime(2026, 12, 22));
      return const PassportScreen();
    },
    'Cẩm nang': () => const HandbookScreen(),
    'Trợ giúp': () => const HelpScreen(),
    'Cá nhân': () => const AccountScreen(),
    'Cơ sở': () => PlaceDetailScreen(placeId: samplePlaces.first.id),
  };
  for (final MapEntry(key: name, value: build) in screens.entries) {
    for (final scale in [1.0, 1.5]) {
      testWidgets('$name không tràn trên máy rộng 320, chữ ${scale}x', (tester) async {
        addTearDown(() => GuideVoice.chosen.value = GuideVoice.female);
        // Màn hình rất cao để dựng hết nội dung cuộn.
        tester.view.physicalSize = const Size(320, 6000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(_app(build(), scale: scale));
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(minutes: 1));
      });
    }
  }

  testWidgets('Mở hết các mục Trợ giúp không tràn', (tester) async {
    tester.view.physicalSize = const Size(320, 14000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(const HelpScreen(), scale: 1.5));
    for (final t in [...troubleTopics, ...howToTopics]) {
      await tester.tap(find.text(t.title));
      await tester.pumpAndSettle();
      expect(find.text(t.steps.last), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('Mở hết các thẻ đặc sản không tràn', (tester) async {
    tester.view.physicalSize = const Size(320, 9000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(const SpecialtyScreen(), scale: 1.5));
    for (final name in specialties.skip(1).map((s) => s.name)) {
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
    expect(find.text('Khi mua'), findsNWidgets(specialties.length));
  });

  testWidgets('Thẻ trạng thái tàu: không lặp ngày dự kiến, có đủ nút, không tràn', (tester) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var stay = 0;
    for (final scale in [1.0, 2.0]) {
      await tester.pumpWidget(_app(
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [SeaStatusBanner(schedule: _stopped(), onFindStay: () => stay++)]),
        ),
        scale: scale,
      ));
      expect(tester.takeException(), isNull);
      expect(find.textContaining('23/12/2026'), findsOneWidget);
      expect(find.textContaining('cần kiểm tra lại với cảng Sa Kỳ', findRichText: true).evaluate().isEmpty, isTrue);
      expect(find.textContaining('Cần kiểm tra lại với cảng Sa Kỳ'), findsOneWidget);
      expect(find.textContaining('Bấm "'), findsNothing);
      expect(find.text('Xem thông báo'), findsOneWidget);
      expect(find.text('Gọi cảng'), findsOneWidget);
    }
    await tester.tap(find.textContaining('Tìm chỗ ở'));
    expect(stay, 1);
  });

  testWidgets('Nút lọc báo cho trình đọc màn hình là nút và đang chọn', (tester) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await tester.pumpWidget(_app(Center(child: ChoicePill(label: 'Đảo Bé', selected: true, onTap: () => taps++))));
    expect(
      tester.getSemantics(find.byType(ChoicePill)),
      matchesSemantics(
        label: 'Đảo Bé',
        isButton: true,
        isSelected: true,
        isEnabled: true,
        hasEnabledState: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(taps, 1);
    handle.dispose();
  });

  test('ngày kế tiếp có chuyến bỏ qua ngày ngừng chạy', () {
    FerryDay day(String d, int trips, {bool suspended = false}) => FerryDay.fromJson({
          'date': d,
          'display': d,
          'suspended': suspended,
          'ferries': [
            for (var i = 0; i < trips; i++)
              {'depart': '08:00', 'arrive': '08:35', 'from': 'Sa Kỳ', 'to': 'Lý Sơn', 'boat': 'A', 'duration': '35 phút', 'price': '', 'seats': 1},
          ],
        });
    final days = [day('a', 0, suspended: true), day('b', 2, suspended: true), day('c', 2)];
    final s = FerrySchedule.fromJson(const {}).withDays(days);
    expect(nextDayWithTrips(s, 0, today: 'a'), 2);
    expect(nextDayWithTrips(s, 2, today: 'a'), -1);
  });

  test('chữ trên nút luôn khai báo phông Be Vietnam Pro', () {
    // Thiếu phông thì điện thoại tự thay phông khác, chữ tiếng Việt bị lệch.
    final bad = <String>[];
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      for (final m in RegExp(r'(textStyle|[lL]abelStyle|titleTextStyle): (const )?TextStyle\(([^)]*)').allMatches(f.readAsStringSync())) {
        if (!m[3]!.contains('fontFamily')) bad.add('${f.path}: ${m[0]}');
      }
    }
    expect(bad, isEmpty);
  });
}
