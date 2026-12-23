import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/features/trip/screens/trip_screen.dart';
import 'package:lyson_go/core/utils/money.dart';
import 'package:lyson_go/core/utils/sun_times.dart';
import 'package:lyson_go/features/booking/data/ferry_service.dart';
import 'package:lyson_go/features/chat/data/chat_service.dart';
import 'package:lyson_go/features/chat/data/chat_smart.dart';
import 'package:lyson_go/features/passport/data/passport.dart';
import 'package:lyson_go/features/sights/data/sights.dart';
import 'package:lyson_go/features/trip/data/planner.dart';
import 'package:lyson_go/features/trip/data/trip_plan.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

FerryLeg _leg(String depart, String arrive, {String boat = 'An Vĩnh Express 01'}) =>
    FerryLeg(depart: depart, arrive: arrive, boat: boat, price: '180.000đ');

FerrySchedule _schedule({int seats = 20, bool stopped = false, String depart = '09:00'}) => FerrySchedule.fromJson({
      'sea_status': {'level': 'ok'},
      'days': [
        {
          'date': '2026-12-23',
          'suspended': stopped,
          'ferries': [
            {'depart': depart, 'arrive': '09:35', 'from': 'Sa Kỳ', 'to': 'Lý Sơn', 'boat': 'An Vĩnh Express 01', 'seats': seats},
          ],
        },
      ],
    });

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Giờ mặt trời mọc, lặn ở Lý Sơn hợp lý quanh năm', () {
    // Hạ chí ngày dài hơn đông chí; ngày xuân phân dài xấp xỉ 12 giờ.
    final summer = sunTimes(DateTime(2026, 6, 21)), winter = sunTimes(DateTime(2026, 12, 21));
    final spring = sunTimes(DateTime(2026, 3, 20));
    expect(summer.sunset - summer.sunrise, inInclusiveRange(770, 790));
    expect(winter.sunset - winter.sunrise, inInclusiveRange(670, 690));
    expect(spring.sunset - spring.sunrise, inInclusiveRange(720, 735));
    expect((spring.sunset + spring.sunrise) / 2, closeTo(12 * 60 - 9, 3));
    expect(clock(winter.sunset), startsWith('17:'));
  });

  test('Đọc số tiền khách gõ', () {
    expect(moneyIn('dưới 400.000 đồng'), 400000);
    expect(moneyIn('homestay dưới 400k'), 400000);
    expect(moneyIn('có 2 triệu'), 2000000);
    expect(moneyIn('1,5 triệu'), 1500000);
    expect(moneyIn('500 nghìn'), 500000);
    expect(moneyIn('đi 2 ngày 1 đêm'), isNull);
    expect(moneyIn('có 3 trẻ nhỏ'), isNull);
    expect(vnd(1410000), '1.410.000đ');
    expect(priceRangeOf('80.000 – 150.000đ / ngày'), (low: 80000, high: 150000));
    expect(priceRangeOf('[cần cập nhật]'), isNull);
  });

  test('Lịch không chồng giờ, không lặp nơi, kịp giờ tàu với mọi cách chọn', () {
    const arrivals = [null, ('06:00', '06:45'), ('09:00', '09:45'), ('11:30', '12:10'), ('15:00', '15:35')];
    const departures = [null, ('08:00', '08:35'), ('11:00', '11:40'), ('15:00', '15:45'), ('16:30', '17:10')];
    for (var days = 1; days <= 5; days++) {
      for (final a in arrivals) {
        for (final b in departures) {
          for (final interests in [<Interest>{}, for (final i in Interest.values) {i}, Interest.values.toSet()]) {
            for (final month in [1, 6, 12]) {
              final p = TripPlan(
                start: DateTime(2026, month, 30),
                days: days,
                interests: interests,
                out: a == null ? null : _leg(a.$1, a.$2),
                back: b == null ? null : _leg(b.$1, b.$2),
              );
              final arrive = minutesOf(p.out?.arrive ?? '') ?? assumedArrival;
              final leave = minutesOf(p.back?.depart ?? '') ?? assumedDeparture;
              if (days == 1 && leave - arrive < 120) continue;
              final why = '$days ngày, $a, $b, $interests, tháng $month';
              final schedule = buildSchedule(p);
              expect(schedule, hasLength(days), reason: why);
              final seen = <String>{};
              for (final (d, items) in schedule.indexed) {
                for (final (k, item) in items.indexed) {
                  if (k > 0) expect(item.start, greaterThanOrEqualTo(items[k - 1].end), reason: '$why: ${item.title}');
                  final act = item.activity;
                  if (act == null) continue;
                  expect(seen.add(act.id), isTrue, reason: '$why: lặp ${act.id}');
                  if (d == 0) expect(item.start, greaterThanOrEqualTo(arrive), reason: why);
                  if (d == days - 1) expect(item.end, lessThanOrEqualTo(leave - 60), reason: why);
                  if (act.id != 'tovo' && act.id != 'dacsan') {
                    expect(item.end, lessThanOrEqualTo(sunTimes(DateTime(2026, month, 30 + d)).sunset),
                        reason: '$why: ${act.id} lúc trời tối');
                  }
                  if (act.id == 'daobe') expect(item.start, lessThanOrEqualTo(8 * 60 + 30), reason: why);
                }
              }
            }
          }
        }
      }
    }
  });

  test('Sở thích đổi thứ tự, nơi đã bỏ không quay lại', () {
    List<String> ids(TripPlan p) =>
        [for (final day in buildSchedule(p)) for (final i in day) if (i.activity != null) i.activity!.id];
    final start = DateTime(2026, 12, 23);
    final sea = ids(TripPlan(start: start, interests: const {Interest.sea}));
    final culture = ids(TripPlan(start: start, days: 1, interests: const {Interest.culture}, back: _leg('16:30', '17:10')));
    expect(sea, contains('daobe'));
    expect(culture.toSet().intersection({'chuahang', 'hoangsa', 'toi', 'anvinh', 'amlinh', 'chuaduc'}), isNotEmpty);
    expect(culture, isNot(contains('thoiloi')));
    expect(ids(TripPlan(start: start, skipped: const {'daobe', 'tovo'})), isNot(anyElement(isIn(['daobe', 'tovo']))));
  });

  test('Chi phí: tính đúng số người, không đoán khoản chưa có giá', () {
    final p = TripPlan(start: DateTime(2026, 12, 23), people: 3, out: _leg('09:00', '09:35'), back: _leg('15:00', '15:35'));
    CostLine line(TripPlan p, String label) => estimateCost(p).firstWhere((l) => l.label == label);
    expect(line(p, 'Vé tàu khứ hồi').amount, (low: 1080000, high: 1080000));
    expect(line(p, 'Lưu trú').amount, (low: 500000, high: 1200000), reason: '3 người là 2 phòng, 1 đêm');
    expect(line(p, 'Thuê xe máy').amount, (low: 320000, high: 600000), reason: '2 xe, 2 ngày');
    expect(line(p, 'Ăn uống').amount, isNull);
    expect(line(TripPlan(start: p.start), 'Vé tàu khứ hồi').amount, isNull);
    expect(estimateCost(TripPlan(start: p.start), ferryPrice: '180.000đ').first.amount, (low: 720000, high: 720000));
    final day = TripPlan(start: p.start, days: 1, foodPerDay: 200000, vehicle: Vehicle.electric);
    expect(estimateCost(day).map((l) => l.label), isNot(contains('Lưu trú')));
    expect(line(day, 'Ăn uống').amount, (low: 400000, high: 400000));
    expect(line(day, 'Xe điện').amount, (low: 100000, high: 160000));
  });

  testWidgets('Ngân sách: ba trạng thái, thiếu khoản chi thì chưa kết luận', (tester) async {
    BudgetState state(int low, int high, {bool complete = true}) =>
        budgetState(budget: 900000, low: low, high: high, complete: complete);
    expect(state(800000, 870000, complete: false), BudgetState.unknown, reason: 'chưa có tiền ăn');
    expect(state(800000, 870000), BudgetState.within);
    expect(state(800000, 970000), BudgetState.unknown, reason: 'tuỳ mức giá');
    expect(state(1000000, 1070000), BudgetState.over);
    expect(state(910000, 950000, complete: false), BudgetState.over, reason: 'chưa kể ăn uống đã vượt');

    // Đúng ví dụ: 900.000đ, 2 người, đi trong ngày.
    TripPlan day({int? food, int budget = 900000}) => TripPlan(
          start: DateTime(2026, 12, 23), days: 1, people: 2, budget: budget, foodPerDay: food,
          out: _leg('09:00', '09:35'), back: _leg('15:00', '15:35'), skipped: const {'daobe'}, //
        );
    tester.view.physicalSize = const Size(320, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Future<void> show(TripPlan p) => tester.pumpWidget(MaterialApp(
          theme: AppTheme.light,
          builder: (c, w) =>
              MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: const TextScaler.linear(1.5)), child: w!),
          home: Scaffold(body: SingleChildScrollView(child: CostCard(plan: p))),
        ));
    await show(day());
    expect(find.text('Chưa đủ dữ liệu để kết luận'), findsOneWidget);
    expect(find.textContaining('còn thiếu tiền ăn uống'), findsOneWidget);
    expect(find.textContaining('Còn khoảng'), findsNothing);
    expect(find.text('Nhập tiền ăn'), findsOneWidget);
    await show(day(food: 100000));
    expect(find.text('Vượt ngân sách'), findsOneWidget);
    expect(find.text('Nhập tiền ăn'), findsNothing);
    await show(day(food: 100000, budget: 1200000));
    expect(find.text('Trong ngân sách'), findsOneWidget);
    expect(find.textContaining('Còn khoảng 130.000đ'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('So chuyến đã chọn với lịch cảng', () {
    LegState check(FerrySchedule? s, {FerryLeg? leg, String date = '2026-12-23', bool outbound = true}) =>
        checkLeg(s, date, leg, outbound: outbound, today: '2026-12-22');
    final leg = _leg('09:00', '09:35');
    expect(check(_schedule()), LegState.open);
    expect(check(_schedule(), leg: leg), LegState.ok);
    expect(check(_schedule(seats: -1), leg: leg), LegState.ok);
    expect(check(_schedule(seats: 0), leg: leg), LegState.soldOut);
    expect(check(_schedule(depart: '10:00'), leg: leg), LegState.changed);
    expect(check(_schedule(stopped: true), leg: leg), LegState.suspended);
    expect(check(_schedule(), date: '2026-12-30'), LegState.notPosted);
    expect(check(null, leg: leg), LegState.notPosted);
    expect(check(_schedule(), outbound: false), LegState.notPosted);
    expect(check(_schedule(), date: '2026-12-21'), LegState.past);
  });

  test('Chuyến đi và con dấu còn nguyên sau khi mở lại app', () async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
    final p = TripPlan(
      start: DateTime(2026, 12, 23), days: 3, people: 4, interests: const {Interest.sea, Interest.family},
      vehicle: Vehicle.electric, budget: 5000000, out: _leg('09:00', '09:35'), note: 'Vé AB12', skipped: const {'toi'}, //
    );
    TripStore.instance.save(p);
    await pumpEventQueue(); // chờ ghi xong xuống máy
    TripStore.instance.reload();
    expect(TripStore.instance.plan!.toJson(), p.toJson());
    TripStore.instance.clear();
    await pumpEventQueue(); // chờ ghi xong xuống máy
    TripStore.instance.reload();
    expect(TripStore.instance.plan, isNull);

    Passport.instance.reload();
    expect(Passport.instance.stamp('sight_tovo'), isTrue);
    expect(Passport.instance.stamp('sight_tovo'), isFalse);
    expect(Passport.instance.stamp('khong_co'), isFalse);
    await pumpEventQueue(); // chờ ghi xong xuống máy
    Passport.instance.reload();
    expect(Passport.instance.stamps.keys, ['sight_tovo']);
  });

  test('Danh hiệu cao nhất đạt được với số điểm đang có', () {
    expect(passportLevels.last.$1, lessThanOrEqualTo(sights.length));
    expect([levelFor(2), levelFor(3), levelFor(6)], [null, 'Người khám phá', 'Nhà thám hiểm']);
  });

  group('Trợ lý', () {
    test('trả lời năm câu mẫu', () {
      final plan = smartAnswer('Tôi có 2 triệu đồng, hãy lên lịch trình 2 ngày 1 đêm.')!;
      expect(Uri.parse(plan.route!).queryParameters, {'days': '2', 'budget': '2000000'});
      final stay = smartAnswer('Tôi muốn tìm homestay dưới 400.000 đồng.')!;
      expect(stay.text, contains('250.000đ'));
      expect(stay.text, contains('chưa có giá'));
      expect(smartAnswer('Tôi đang ở Hang Câu, gần đây có quán ăn nào?')!.route, '/booking?seg=eat');
      expect(smartAnswer('Gia đình có trẻ nhỏ nên đi những đâu?')!.route, contains('family'));
      expect(smartAnswer('Chiều nay nên đi đâu để ngắm hoàng hôn?', now: DateTime(2026, 12, 22))!.text, contains('17:'));
      expect(smartAnswer('gần Chùa Hang có gì')!.text, contains('Đỉnh Thới Lới: '));
      expect(smartAnswer('homestay duoi 100k')!.text, contains('chưa có nơi ở nào'));
    });

    test('không giành câu hỏi thường và chuyện khẩn cấp', () async {
      for (final q in ['Lịch tàu hôm nay', 'Thuê xe máy ở đâu?', 'Giá phòng', 'Mua tỏi ở đâu', 'Tour Đảo Bé']) {
        expect(smartAnswer(q), isNull, reason: q);
      }
      final sos = await ChatService().getResponse('em bé bị thương, gần đây có bệnh viện không');
      expect(sos.text, contains('115'));
    });
  });
}
