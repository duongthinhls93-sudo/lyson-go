import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/features/booking/data/ferry_service.dart';
import 'package:lyson_go/features/trip/data/departure.dart';
import 'package:lyson_go/features/trip/data/trip_plan.dart';
import 'package:lyson_go/features/trip/widgets/departure_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _back = FerryLeg(depart: '15:00', arrive: '15:45', boat: 'Tàu A', price: '');

TripPlan _plan([FerryLeg? back = _back]) => TripPlan(start: DateTime(2026, 12, 22), days: 2, back: back);

FerrySchedule _schedule({String depart = '15:00', bool suspended = false, String scraped = '2026-12-23T05:00:00Z'}) =>
    FerrySchedule.fromJson({
      'scraped_at': scraped,
      'sea_status': {'level': suspended ? 'suspended' : 'ok', 'message': 'm', 'detail': 'd'},
      'days': [
        {
          'date': '2026-12-23',
          'display': '23/12/2026',
          'ferries': [
            {'from': 'Lý Sơn', 'to': 'Sa Kỳ', 'depart': depart, 'arrive': '15:45', 'boat': 'Tàu A', 'price': '', 'seats': 5}
          ],
        }
      ],
    });

final _noon = DateTime(2026, 12, 23, 12);

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
  });

  test('Có mặt ở cảng trước tàu 60 phút, tính đúng trạng thái', () {
    final d = departureOf(_plan(), _schedule(), _noon)!;
    expect(d.portAt, DateTime(2026, 12, 23, 14));
    expect(d.state, LegState.ok);
    expect(d.leaveAt(const Duration(minutes: 12)), DateTime(2026, 12, 23, 13, 35));
    expect(d.daysFrom(DateTime(2026, 12, 22, 23, 59)), 1);
    expect(departureOf(_plan(), _schedule(depart: '16:00'), _noon)!.blocked, isTrue);
    expect(departureOf(_plan(), _schedule(suspended: true), _noon)!.state, LegState.suspended);
    expect(departureOf(_plan(), null, _noon)!.state, LegState.notPosted);
  });

  test('Không nhắc khi chưa chọn tàu về hoặc tàu đã chạy', () {
    expect(departureOf(null, null, _noon), isNull);
    expect(departureOf(_plan(null), null, _noon), isNull);
    expect(departureOf(_plan(), null, DateTime(2026, 12, 23, 14, 59)), isNotNull);
    expect(departureOf(_plan(), null, DateTime(2026, 12, 23, 15)), isNull);
  });

  test('Đường ra cảng: trên đảo, Đảo Bé, đất liền', () {
    final near = wayToPort(const LatLng(15.3790, 109.1200));
    expect(near.where, Whereabouts.mainIsland);
    expect(near.travel!.inMinutes, lessThan(15));
    expect(wayToPort(const LatLng(15.4285, 109.0805)).where, Whereabouts.smallIsland);
    expect(wayToPort(const LatLng(15.12, 108.80)).where, Whereabouts.offIsland);
  });

  test('Nhắc từ lịch tàu: đúng cảng theo chiều đi, hết giờ thì thôi', () {
    FerryTrip trip(String from, String to) => FerryTrip(
        depart: '8:00', arrive: '08:45', from: from, to: to, boat: 'Tàu A', duration: '', price: '', seats: 5);
    final go = Departure.ofTrip(trip('Sa Kỳ', 'Lý Sơn'), '2026-12-24', _noon)!;
    final ics = calendarFile(go, createdUtc: DateTime.utc(2026, 12, 23, 5)).replaceAll('\r\n ', '');
    expect(ics, contains('DTSTART:20261224T000000Z'));
    expect(ics, contains(r'SUMMARY:Có mặt ở cảng Sa Kỳ\, tàu 8:00'));
    expect(ics, contains('Sa Kỳ → Lý Sơn'));
    expect(ics, contains('UID:lysongo-di-2026-12-24'));
    final back = Departure.ofTrip(trip('Lý Sơn', 'Sa Kỳ'), '2026-12-24', _noon)!;
    expect(googleCalendarLink(back).queryParameters['location'], startsWith('Cảng Bến Đình'));
    expect(Departure.ofTrip(trip('Lý Sơn', 'Sa Kỳ'), '2026-12-24', DateTime(2026, 12, 24, 7)), isNull);
    expect(Departure.ofTrip(trip('Lý Sơn', 'Sa Kỳ'), '2026-12-24', DateTime(2026, 12, 24, 6, 59)), isNotNull);
  });

  test('File lịch: giờ quốc tế, hai chuông, dòng không quá 75 byte', () {
    final d = departureOf(_plan(), _schedule(), _noon)!;
    final ics = calendarFile(d, createdUtc: DateTime.utc(2026, 12, 23, 5));
    // 14:00 và 15:00 giờ Việt Nam.
    expect(ics, contains('DTSTART:20261223T070000Z\r\n'));
    expect(ics, contains('DTEND:20261223T080000Z\r\n'));
    expect(ics, contains('DTSTAMP:20261223T050000Z\r\n'));
    expect('TRIGGER:-PT'.allMatches(ics).length, 2);
    for (final line in ics.split('\r\n')) {
      expect(utf8.encode(line).length, lessThanOrEqualTo(75));
    }
    final joined = ics.replaceAll('\r\n ', '');
    expect(joined, contains(r'SUMMARY:Có mặt ở cảng Bến Đình\, tàu 15:00'));
    expect(joined, contains('Cần kiểm tra lại với cảng Sa Kỳ'));
    expect(googleCalendarLink(d).queryParameters['dates'], '20261223T070000Z/20261223T080000Z');
  });

  Future<void> show(WidgetTester tester, DateTime now, FerrySchedule? s,
      {LatLng? here, bool soonOnly = false, double scale = 1.5}) async {
    tester.view.physicalSize = const Size(320, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(MaterialApp(
      builder: (c, child) =>
          MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: DepartureCard(schedule: s, now: () => now, locate: () async => here, soonOnly: soonOnly),
        ),
      ),
    ));
    expect(tester.takeException(), isNull);
  }

  testWidgets('Thẻ nhắc theo từng lúc, không tràn ở máy hẹp chữ to', (tester) async {
    TripStore.instance.save(_plan());
    await show(tester, _noon, _schedule());
    expect(find.text('Có mặt ở cảng lúc 14:00'), findsOneWidget);
    expect(find.textContaining('Còn 2 giờ nữa'), findsOneWidget);

    await show(tester, DateTime(2026, 12, 23, 14, 10), _schedule());
    expect(find.text('Ra cảng ngay'), findsOneWidget);
    expect(find.textContaining('còn 50 phút'), findsOneWidget);
    expect(find.text('Gọi cảng Bến Đình'), findsOneWidget);

    await show(tester, _noon, _schedule(suspended: true));
    expect(find.text('Hỏi cảng trước khi ra'), findsOneWidget);
    expect(find.text('Đặt chuông nhắc'), findsNothing);
    expect(find.text('Đường ra cảng'), findsNothing);

    await show(tester, _noon, _schedule(scraped: '2026-12-22T23:00:00Z'));
    expect(find.textContaining('lấy lúc 06:00 ngày 23/12'), findsOneWidget);

    await show(tester, DateTime(2026, 12, 21, 12), null, soonOnly: true);
    expect(find.textContaining('Có mặt'), findsNothing);
    await show(tester, DateTime(2026, 12, 22, 20), null, soonOnly: true);
    expect(find.textContaining('ngày mai'), findsOneWidget);
    expect(find.text('Tính giờ đi'), findsNothing);
  });

  testWidgets('Tính giờ nên đi từ vị trí của khách', (tester) async {
    TripStore.instance.save(_plan());
    await show(tester, _noon, _schedule(), here: const LatLng(15.3790, 109.1200));
    await tester.tap(find.text('Tính giờ đi'));
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('Nên đi lúc 13:'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await show(tester, _noon, _schedule(), here: const LatLng(15.4285, 109.0805));
    await tester.tap(find.text('Tính giờ đi'));
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('Đảo Bé'), findsOneWidget);

    await show(tester, _noon, _schedule());
    await tester.tap(find.text('Tính giờ đi'));
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('Chưa lấy được vị trí'), findsOneWidget);

    await tester.tap(find.text('Đặt chuông nhắc'));
    await tester.pumpAndSettle();
    expect(find.text('Google Lịch'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
