import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lyson_go/core/services/app_settings.dart';
import 'package:lyson_go/core/services/language.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/core/utils/sun_times.dart';
import 'package:lyson_go/features/booking/data/ferry_service.dart';
import 'package:lyson_go/features/booking/data/places.dart';
import 'package:lyson_go/features/chat/data/chat_ferry.dart';
import 'package:lyson_go/features/ferry/widgets/ferry_section.dart';
import 'package:lyson_go/features/home/widgets/ferry_home_card.dart';
import 'package:lyson_go/features/journey/widgets/countdown_card.dart';
import 'package:lyson_go/features/journey/widgets/island_cards.dart';
import 'package:lyson_go/features/sights/data/sights.dart';
import 'package:lyson_go/features/trip/data/planner.dart';
import 'package:lyson_go/features/trip/data/trip_fit.dart';
import 'package:lyson_go/features/trip/data/trip_plan.dart';
import 'package:lyson_go/features/trip/data/trip_share.dart';
import 'package:lyson_go/features/trip/data/trip_stay.dart';
import 'package:lyson_go/features/trip/screens/trip_edit_screen.dart';
import 'package:lyson_go/features/trip/screens/trip_ferries_screen.dart';
import 'package:lyson_go/features/trip/screens/trip_screen.dart';
import 'package:lyson_go/features/trip/screens/trip_share_screen.dart';
import 'package:lyson_go/features/trip/widgets/chosen_places.dart';
import 'package:lyson_go/features/trip/widgets/my_trip_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _boat = 'Siêu Tốc Hòa Bình';
FerryLeg _leg(String depart, String arrive) => FerryLeg(depart: depart, arrive: arrive, boat: _boat, price: '180.000đ');
final _am = _leg('08:00', '08:45'), _pm = _leg('15:00', '15:45');

// h1 ở Đảo Lớn nhận phòng 13:00, h3 ở Đảo Lớn 14:00, h2 và h5 ở Đảo Bé, t2 là tour lặn ở Đảo Bé.
TripPlan _plan(int days, {Set<String> places = const {}, FerryLeg? out, FerryLeg? back, Set<String> skipped = const {},
        Set<Interest> interests = const {}, Vehicle vehicle = Vehicle.motorbike}) =>
    TripPlan(
        start: DateTime(2026, 12, 24), days: days, out: out ?? _am, back: back ?? _pm,
        places: places, skipped: skipped, interests: interests, vehicle: vehicle);

/// Lịch cảng 23 đến 25/12, mỗi chiều 08:00 và 15:00.
FerrySchedule _schedule({Map<String, dynamic> sea = const {'level': 'ok'}, Set<String> stopped = const {}, Map<String, dynamic>? ban}) =>
    FerrySchedule.fromJson({
      'scraped_at': '2026-12-23T01:30:00Z',
      'sea_status': {'message': 'Cảng báo không xuất tàu', 'detail': 'Biển động.', ...sea},
      'port_ban': ban,
      'days': [
        for (final d in ['23', '24', '25'])
          {
            'date': '2026-12-$d', 'display': '$d/12/2026', 'suspended': stopped.contains(d), //
            'ferries': [
              for (final (from, to) in [('Sa Kỳ', 'Lý Sơn'), ('Lý Sơn', 'Sa Kỳ')])
                for (final t in ['08:00', '15:00'])
                  {
                    'depart': t, 'arrive': '${t.substring(0, 3)}45', 'from': from, 'to': to, 'boat': _boat, //
                    'price': '180.000đ', 'duration': '45 phút', 'seats': 50,
                  },
            ],
          },
      ],
    });

final _now = DateTime(2026, 12, 23, 9);
const _today = '2026-12-23';

CostLine? _line(TripPlan p, String label) => estimateCost(p).where((l) => l.label == label).firstOrNull;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
    AppLanguage.useEnglish(false);
    TripStore.instance.clear(everything: true);
  });

  group('Giờ nhận phòng', () {
    test('đọc được giờ từ chữ của cơ sở', () {
      for (final (text, at) in [
        ('Nhận phòng từ 13:00', 780),
        ('Nhận phòng từ 14h', 840),
        ('Nhận phòng sau 14h30, trả phòng trước 12h', 870),
        ('Trả phòng 12:00, nhận phòng 14:00', 840),
        ('Nhận phòng từ 2 giờ chiều', 840),
        ('Từ 13:30', 810),
        ('Mở cửa 24/24', 0),
        ('Trả phòng trước 12:00', null),
        ('[cần cập nhật]', null),
        ('', null),
      ]) {
        expect(checkInMinute(text), at, reason: text);
      }
    });

    test('tàu cập cảng trước giờ nhận phòng thì chỉ gửi đồ, nhận phòng xếp đúng giờ', () {
      final day = buildSchedule(_plan(2, places: {'h1'})).first;
      final port = day.firstWhere((i) => i.kind == PlanKind.port);
      expect(port.title, 'Gửi hành lý, nhận xe');
      expect(port.note, contains('Chưa tới giờ nhận phòng'));
      final room = day.singleWhere((i) => i.kind == PlanKind.stay);
      expect(room.start, greaterThanOrEqualTo(13 * 60));
      expect(room.note, contains('Nơi ở nhận khách từ 13:00'));
    });

    test('tới sau giờ nhận phòng thì nhận luôn; đi trong ngày thì chỉ nhận xe', () {
      final late = buildSchedule(_plan(2, places: {'h1'}, out: _pm)).first;
      expect(late.firstWhere((i) => i.kind == PlanKind.port).title, 'Nhận phòng, nhận xe');
      expect(late.where((i) => i.kind == PlanKind.stay), isEmpty);
      expect(buildSchedule(_plan(1)).first.firstWhere((i) => i.kind == PlanKind.port).title, 'Nhận xe');
    });

    test('chưa chọn nơi ở, hoặc nơi ở chưa ghi giờ: nói rõ là giờ tạm tính', () {
      final room = buildSchedule(_plan(2)).first.singleWhere((i) => i.kind == PlanKind.stay);
      expect(room.start, greaterThanOrEqualTo(usualCheckIn));
      expect(room.note, contains('Giờ tạm tính'));
    });
  });

  for (final (name, boats) in const [
    ('chưa có giờ ca nô', <String, String>{}),
    ('nhiều chuyến ca nô', {'boat_out': '07:30, 09:00, 13:30, 16:00', 'boat_back': '07:00, 10:00, 15:00'}),
    ('ít chuyến ca nô', {'boat_out': '08:00, 14:00', 'boat_back': '08:30, 15:30'}),
  ]) {
  test('Mọi cách chọn, $name: đủ chặng ca nô, không nhận phòng sớm, không chơi ở đảo mình không có mặt', () {
    AppSettings.instance.debugSet(boats);
    addTearDown(() => AppSettings.instance.debugSet({}));
    bool? island(PlanItem i) {
      final id = i.activity?.sightId;
      return id == null ? null : sights.firstWhere((s) => s.id == id).group == SightGroup.smallIsland;
    }

    var checked = 0;
    for (final days in [1, 2, 3, 4, 5]) {
      for (final places in [
        <String>{}, {'h1'}, {'h2'}, {'h1', 'h2'}, {'h3', 'h5'}, {'h2', 't2'}, {'h1', 't2'}, {'t1'}, {'h1', 'h2', 't1', 't2'}, //
      ]) {
        for (final skipped in [const <String>{}, {'daobe'}, {'daobe', 'hoanghon', 'hondun'}]) {
          for (final interests in [const <Interest>{}, {Interest.sea}, {Interest.culture, Interest.family}]) {
            for (final (out, back) in [(_am, _pm), (_pm, _pm), (_am, _am), (_leg('10:30', '11:15'), _leg('13:00', '13:45'))]) {
              final p = _plan(days, places: places, out: out, back: back, skipped: skipped, interests: interests);
              if (!tripFits(p)) continue;
              checked++;
              final why = '$days ngày $places bỏ $skipped $interests ${out.depart}-${back.depart}';
              final nights = nightsOnSmallIsland(p), plan = buildSchedule(p);
              expect(nights, hasLength(p.nights), reason: why);
              var small = false, legs = 0;
              for (final (d, items) in plan.indexed) {
                var roomTonight = false;
                for (final (k, i) in items.indexed) {
                  if (k > 0) expect(i.start, greaterThanOrEqualTo(items[k - 1].end), reason: '$why ngày ${d + 1}: ${i.title}');
                  if (i.kind == PlanKind.boat && i.minutes == boatMinutes) {
                    small = !small;
                    legs++;
                    if (hasBoatTimes) {
                      expect(small ? boatsOut : boatsBack, contains(i.start + boatWait), reason: '$why ngày ${d + 1}: ${i.title}');
                    } else {
                      expect(i.start, inInclusiveRange(firstBoat, lastBoat), reason: '$why: ${i.title}');
                    }
                  }
                  if (island(i) case final there? when i.activity!.id != 'daobe' || small) {
                    expect(there, small, reason: '$why ngày ${d + 1}: ${i.title}');
                  }
                  final room = i.kind == PlanKind.stay || i.title.contains(RegExp('nhận phòng', caseSensitive: false));
                  if (room) {
                    roomTonight = true;
                    expect(i.start + 15, greaterThanOrEqualTo(checkInOf(p, small: small).at), reason: '$why: ${i.title}');
                  }
                  if (i.kind == PlanKind.ferry) expect(small, isFalse, reason: '$why: ra tàu từ Đảo Lớn');
                }
                if (d < nights.length) {
                  expect(small, nights[d], reason: '$why: đêm ${d + 1}');
                  final moved = d == 0 || nights[d - 1] != nights[d];
                  expect(roomTonight, moved, reason: '$why: nhận phòng ngày ${d + 1}');
                }
              }
              // Tiền ca nô đi theo số chặng, không theo hoạt động vui chơi.
              final boats = _line(p, 'Ca nô đi Đảo Bé');
              if (legs > 0) expect(boats?.detail, contains('$legs lượt'), reason: why);
              if (nights.contains(true)) {
                expect(places.any({'h2', 'h5'}.contains), isTrue, reason: why);
                expect(legs, greaterThanOrEqualTo(2), reason: why);
              }
              final goes = plan.any((d) => d.any((i) => i.byBoat));
              if (goes) expect(boats ?? _line(p, 'Đi Đảo Bé'), isNotNull, reason: why);
            }
          }
        }
      }
    }
    expect(checked, greaterThan(800));
  });
  }

  group('Ngủ ở Đảo Bé', () {
    test('có ca nô sang lúc tới và ca nô về trước giờ tàu', () {
      final plan = buildSchedule(_plan(2, places: {'h2'}));
      final [there, home] = [for (final d in plan) ...d.where((i) => i.kind == PlanKind.boat)];
      expect(there.title, 'Ca nô sang Đảo Bé');
      expect(home.title, 'Trả phòng, ca nô về Đảo Lớn');
      expect('${there.note}${home.note}', allOf(contains('tạm tính'), contains('Biển động')));
      expect(plan.first.any((i) => i.title.contains('hoàng hôn')), isFalse, reason: 'Cổng Tò Vò ở Đảo Lớn');
      expect(plan.last.any((i) => i.title.startsWith('Nhận xe')), isTrue);
    });

    test('tàu tới quá muộn hoặc về quá sớm: báo rõ và gợi ý tàu khác', () {
      final late = _plan(2, places: {'h2'}, out: _pm), early = _plan(2, places: {'h2'}, back: _am);
      expect(tripProblem(late, _schedule(), _now), TripProblem.noBoatOut);
      expect(tripProblem(early, _schedule(), _now), TripProblem.noBoatBack);
      expect(scheduleFor(late, _schedule(), _now), isEmpty, reason: 'không xếp lịch không đi được');
      expect(bestFerries(late, _schedule(), _now)?.out?.depart, '08:00');
      expect(bestFerries(early, _schedule(), _now)?.back?.depart, '15:00');
      // Ngủ ở Đảo Lớn thì hai cặp giờ này vẫn đi được.
      expect(tripProblem(_plan(2, places: {'h1'}, out: _pm), _schedule(), _now), isNull);
    });

    test('chọn chỗ ở trên cả hai đảo: đêm cuối ngủ Đảo Lớn, và nói rõ', () {
      expect(nightsOnSmallIsland(_plan(3, places: {'h1', 'h2'})), [true, false]);
      expect(nightsOnSmallIsland(_plan(4, places: {'h1', 'h2'})), [false, true, false]);
      expect(nightsOnSmallIsland(_plan(3, places: {'h1', 'h2'}, out: _pm)), [false, true], reason: 'tới muộn, đêm đầu ở Đảo Lớn');
      expect(nightsOnSmallIsland(_plan(2, places: {'h1', 'h2'})), [false]);
      expect(bothIslandsNote(_plan(4, places: {'h1', 'h2'})), contains('đêm thứ 2 ngủ ở Đảo Bé'));
      expect(bothIslandsNote(_plan(2, places: {'h1', 'h2'})), contains('bỏ bớt một nơi'));
      expect(bothIslandsNote(_plan(2, places: {'h2'})), isNull);
    });

    test('chỉ thuê xe những ngày ở Đảo Lớn', () {
      expect(_line(_plan(3, places: {'h2'}), 'Thuê xe máy')?.detail, '1 xe, 1 ngày');
      expect(_line(_plan(3, places: {'h1'}), 'Thuê xe máy')?.detail, '1 xe, 3 ngày');
      expect(_line(_plan(3, places: {'h2'}, back: _leg('10:00', '10:45')), 'Thuê xe máy'), isNull);
    });
  });

  group('Tiền đi Đảo Bé', () {
    test('ngủ ở Đảo Bé: bỏ phần vui chơi vẫn còn khoản ca nô', () {
      for (final skipped in [const <String>{}, {'daobe'}]) {
        final line = _line(_plan(2, places: {'h2'}, skipped: skipped), 'Ca nô đi Đảo Bé')!;
        expect(line.detail, contains('2 lượt'));
        expect(line.amount, isNull, reason: 'chưa có giá thì ghi chưa tính, không đoán');
      }
    });

    test('đi trong ngày: bỏ vui chơi thì hết khoản này, trừ khi còn nơi hẹn ở Đảo Bé', () {
      final p = _plan(3, places: {'h1'});
      expect(_line(p, 'Đi Đảo Bé')!.amount, isNotNull);
      expect(_line(p, 'Ca nô đi Đảo Bé'), isNull, reason: 'giá tour đã gồm ca nô, không tính hai lần');
      final none = p.withSkipped({'daobe'});
      expect(_line(none, 'Đi Đảo Bé') ?? _line(none, 'Ca nô đi Đảo Bé'), isNull);
      final dive = none.withPlaces({'h1', 't2'});
      expect(_line(dive, 'Ca nô đi Đảo Bé')!.detail, contains('2 lượt'));
      final trip = buildSchedule(dive).expand((d) => d).singleWhere((i) => i.kind == PlanKind.boat);
      expect(trip.note, contains(placeById('t2')!.shownName));
      expect(trip.activity, isNull, reason: 'không có nút bỏ: muốn bỏ thì bỏ nơi đã chọn');
    });

    test('không còn buổi sáng nào để sang Đảo Bé thì báo', () {
      final p = _plan(1, places: {'t2'});
      expect(unreachedVisits(p, buildSchedule(p)).map((x) => x.id), ['t2']);
      final q = _plan(2, places: {'t2'});
      expect(unreachedVisits(q, buildSchedule(q)), isEmpty);
    });
  });

  group('Một cách tính ngừng tàu', () {
    FerryStop on(FerrySchedule s, String d) => s.stopOn('2026-12-$d', today: _today);

    test('từng nguồn tin', () {
      final ok = _schedule();
      expect([for (final d in ['22', '23', '24']) on(ok, d)], everyElement(FerryStop.none));
      expect(on(_schedule(stopped: {'24'}), '24'), FerryStop.stopped);

      // Chủ app báo ngừng, không ghi ngày chạy lại.
      final unknown = _schedule(sea: {'level': 'suspended'});
      expect([on(unknown, '23'), on(unknown, '24'), on(unknown, '30')], [FerryStop.stopped, FerryStop.unsure, FerryStop.unsure]);

      // Mới là dự kiến: trước ngày đó chắc chắn chưa có, từ ngày đó chưa chắc.
      final maybe = _schedule(sea: {'level': 'suspended', 'resume_estimate': 'Sáng 25/12, chờ thông báo của cảng'});
      expect([on(maybe, '24'), on(maybe, '25')], [FerryStop.stopped, FerryStop.unsure]);
      final from = _schedule(sea: {'level': 'suspended', 'resume_estimate': 'Từ ngày 25/12/2026'});
      expect([on(from, '24'), on(from, '25')], [FerryStop.stopped, FerryStop.none]);
      final until = _schedule(sea: {'level': 'suspended', 'suspended_until': '2026-12-24', 'resume_estimate': 'Sau ngày 24/12/2026'});
      expect([on(until, '24'), on(until, '25')], [FerryStop.stopped, FerryStop.none]);

      // Lệnh cấm sắp tới, cả ngày cảng chưa đăng lịch.
      final later = _schedule(sea: {'level': 'warning'}, ban: {'kind': 'ban', 'from': '2026-12-26', 'until': '2026-12-28'});
      expect([on(later, '23'), on(later, '25'), on(later, '27'), on(later, '29')],
          [FerryStop.none, FerryStop.none, FerryStop.stopped, FerryStop.none]);
    });

    test('đọc ngày chạy lại, kể cả qua năm mới và bản tin cũ', () {
      SeaStatus sea(String text) => SeaStatus(level: SeaLevel.suspended, message: '', detail: '', updatedAt: '', resumeEstimate: text);
      expect(sea('Ngày 2/1').resumeOn('2026-12-30')?.date, '2027-01-02');
      expect(sea('Sau ngày 31/12/2026').resumeOn('2026-12-30')?.date, '2027-01-01');
      expect(sea('Dự kiến từ ngày 2/1/2027').resumeOn('2026-12-30')?.sure, isFalse);
      expect(sea('Sáng 24/12').resumeOn('2026-12-30'), isNull, reason: 'ngày đã qua thì coi như chưa rõ');
      expect(sea('Khi cảng có thông báo mới').resumeOn('2026-12-30'), isNull);
      expect(sea('31/2').resumeOn('2026-12-30'), isNull);
    });

    test('gợi ý tàu và ngày kế tiếp không lấy ngày đang ngừng', () {
      final s = _schedule(sea: {'level': 'suspended', 'resume_estimate': 'Từ ngày 25/12'});
      expect(bestFerries(_plan(2).withLegs(null, null), s, _now), isNull, reason: 'ngày đi 24/12 còn ngừng');
      expect(defaultDay(s, _now), 2, reason: 'mở sẵn ngày 25/12');
    });
  });

  group('Các màn hình nói cùng một điều', () {
    final plan = _plan(2);
    Future<void> show(WidgetTester t, Widget child) async {
      t.view.physicalSize = const Size(390, 6000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(MaterialApp(
          key: UniqueKey(), theme: AppTheme.light, home: Scaffold(body: SingleChildScrollView(child: SizedBox(child: child)))));
      await t.pump();
    }

    Future<void> page(WidgetTester t, Widget child) async {
      t.view.physicalSize = const Size(390, 6000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(MaterialApp(key: UniqueKey(), theme: AppTheme.light, home: child));
      await t.pump();
    }

    final stopped = {
      'máy chủ đánh dấu ngày đi': _schedule(sea: {'level': 'warning', 'message': 'Từ 24/12 không xuất tàu'}, stopped: {'24'}),
      'chủ app báo ngừng tới 25/12': _schedule(sea: {'level': 'suspended', 'resume_estimate': 'Từ ngày 25/12/2026'}),
      'cảng ngừng đến hết 24/12': _schedule(sea: {'level': 'suspended', 'suspended_until': '2026-12-24', 'resume_estimate': 'Sau ngày 24/12/2026'}),
    };
    for (final MapEntry(key: name, value: s) in stopped.entries) {
      testWidgets('ngày đi bị ngừng ($name)', (t) async {
        TripStore.instance.save(plan);
        await show(t, MyTripCard(schedule: s, now: () => _now));
        expect(find.textContaining('Cảng báo không xuất tàu ngày đi'), findsOneWidget);
        await show(t, CountdownCard(plan: plan, schedule: s, now: _now));
        expect(find.text('Cảng báo không xuất tàu'), findsOneWidget);
        expect(find.text('Có trong lịch cảng'), findsOneWidget, reason: 'tàu về 25/12 vẫn chạy');
        await page(t, TripScreen(schedule: s, now: () => _now));
        expect(find.text('Cảng báo không xuất tàu ngày đi 24/12.'), findsOneWidget);
        expect(find.text('Cần sửa'), findsOneWidget);
        expect(find.textContaining('Cảng báo không xuất tàu ngày này'), findsOneWidget, reason: 'dòng tàu trong lịch');
        expect(t.widget<OutlinedButton>(find.ancestor(of: find.text('Gửi cho nhóm'), matching: find.byWidgetPredicate((w) => w is OutlinedButton))).onPressed, isNull);
        await page(t, TripFerriesScreen(schedule: s, now: () => _now));
        expect(find.textContaining('Cảng báo không xuất tàu ngày này'), findsOneWidget, reason: 'thẻ tàu đi');
        await page(t, TripJoinScreen(code: tripCodeFromQr(tripShareUrl(plan))!, schedule: s, now: () => _now));
        expect(find.textContaining('Cảng báo không xuất tàu ngày đi 24/12. Lưu xong, bạn cần đổi ngày.'), findsOneWidget);
        await show(t, FerryScheduleView(schedule: s, onFindStay: () {}, now: _now));
        await t.tap(find.text('24/12'));
        await t.pump();
        expect(find.text('Tạm ngừng tàu chiều Sa Kỳ – Lý Sơn ngày 24/12/2026'), findsOneWidget);
        expect(find.textContaining('chuyến ra đảo'), findsNothing);
        expect(ferryAnswer(s, now: _now, day: DateTime(2026, 12, 24)), contains('24/12/2026: cảng báo không xuất tàu.'));
      });
    }

    testWidgets('chưa rõ ngày chạy lại: mọi nơi ghi chưa chắc, không ghi là ổn', (t) async {
      final s = _schedule(sea: {'level': 'suspended'});
      TripStore.instance.save(plan);
      await show(t, MyTripCard(schedule: s, now: () => _now));
      expect(find.textContaining('chưa chắc ngày chạy lại'), findsOneWidget);
      expect(find.textContaining('Đã chọn tàu đi và về'), findsNothing);
      await show(t, CountdownCard(plan: plan, schedule: s, now: _now));
      expect(find.text('Tàu đang ngừng, chuyến này có thể không chạy'), findsNWidgets(2));
      await page(t, TripScreen(schedule: s, now: () => _now));
      expect(find.text('Tàu đang ngừng, chưa chắc ngày chạy lại'), findsOneWidget);
      expect(find.text('Tàu đang ngừng, chuyến này có thể không chạy.'), findsOneWidget, reason: 'dòng tàu đi trong Ngày 1');
      await t.tap(find.text('Ngày 2'));
      await t.pump();
      expect(find.text('Tàu đang ngừng, chuyến này có thể không chạy.'), findsOneWidget, reason: 'dòng tàu về trong Ngày 2');
      await page(t, TripFerriesScreen(schedule: s, now: () => _now));
      expect(find.textContaining('cảng chưa chắc ngày này có tàu'), findsNWidgets(2));
      await show(t, FerryScheduleView(schedule: s, onFindStay: () {}, now: _now));
      expect(find.text('Ngày này chưa chắc có tàu, gọi cảng trước khi đi.'), findsOneWidget);
      final said = ferryAnswer(s, now: _now, day: DateTime(2026, 12, 24));
      expect(said, contains('24/12/2026: chưa chắc có tàu'));
      expect(said, isNot(matches(RegExp(r'\d{2}:\d{2}'))));
    });

    testWidgets('Trang chủ báo đỏ khi chính hôm nay bị ngừng, dù bản tin chung không ghi', (t) async {
      final s = _schedule(stopped: {'23'});
      await show(t, FerryHomeCardView(schedule: s, now: _now));
      expect(find.text('Hôm nay không xuất tàu'), findsOneWidget);
      expect(t.widget<Text>(find.text('Hôm nay không xuất tàu')).style?.color, AppColors.redText);
      expect(find.textContaining('24/12', findRichText: true), findsOneWidget);
    });

    testWidgets('Lịch hôm nay ở Hành trình ghi tàu về và ca nô đang vướng tin ngừng tàu', (t) async {
      final s = _schedule(sea: {'level': 'suspended'});
      final onIsland = TripPlan(start: DateTime(2026, 12, 22), days: 2, out: _am, back: _pm, places: const {'h2'});
      await show(t, TodayPlanCard(plan: onIsland, schedule: s, now: DateTime(2026, 12, 23, 7, 35)));
      expect(find.textContaining('Ca nô có thể cũng nghỉ'), findsOneWidget);
      await show(t, TodayPlanCard(plan: onIsland, schedule: s, now: DateTime(2026, 12, 23, 13, 30)));
      expect(find.text('Cảng báo không xuất tàu ngày này.'), findsOneWidget);
      await show(t, TodayPlanCard(plan: onIsland, schedule: _schedule(), now: DateTime(2026, 12, 23, 13, 30)));
      expect(find.text('Cảng báo không xuất tàu ngày này.'), findsNothing);
    });

    testWidgets('lập chuyến vào ngày chưa chắc có tàu thì được nhắc trước', (t) async {
      await page(t, TripEditScreen(schedule: _schedule(sea: {'level': 'suspended'}), now: () => _now));
      expect(find.textContaining('cảng chưa chắc những ngày này có tàu'), findsOneWidget);
    });

    test('đã qua giờ tàu mà cảng báo ngừng: nhắc, nhưng không coi là chuyến đi hỏng', () {
      final s = _schedule(sea: {'level': 'suspended'});
      final p = TripPlan(start: DateTime(2026, 12, 23), days: 2, out: _am, back: _pm);
      expect(legState(p, s, _now, outbound: true), LegState.leftStopped);
      expect(tripProblem(p, s, _now), isNull);
      expect(legState(p, _schedule(), _now, outbound: true), LegState.left);
    });

    testWidgets('chỗ ở Đảo Bé: danh sách nơi đã chọn nhắc phải đi ca nô', (t) async {
      final p = _plan(1, places: {'t2'});
      TripStore.instance.save(p);
      await show(t, ChosenPlaces(p));
      expect(find.textContaining('Có nơi ở Đảo Bé: đi ca nô'), findsOneWidget);
      expect(find.textContaining('Chưa xếp được buổi sáng nào'), findsOneWidget);
      await show(t, ChosenPlaces(_plan(2, places: {'h1'})));
      expect(find.textContaining('Đảo Bé'), findsNothing);
    });
  });

  test('Tiếng Anh: lịch ngủ ở Đảo Bé không sót tiếng Việt', () {
    AppLanguage.useEnglish(true);
    addTearDown(() => AppLanguage.useEnglish(false));
    final p = _plan(4, places: {'h1', 'h2', 't2'});
    final names = [for (final x in pickedPlaces(p.places)) x.shownName];
    final all = [
      for (final d in buildSchedule(p)) for (final i in d) '${i.title} ${i.note}',
      for (final l in estimateCost(p)) '${l.label} ${l.detail}',
      bothIslandsNote(p)!,
      for (final s in LegState.values) legAlert(s),
    ];
    final vi = RegExp(r'\b(ca nô|nhận|trả|giờ|phòng|khách|lượt|hỏi|ngày|chưa|đêm)\b', caseSensitive: false, unicode: true);
    for (var t in all) {
      for (final n in names) {
        t = t.replaceAll(n, '');
      }
      expect(vi.hasMatch(t), isFalse, reason: t);
    }
    expect(clock(buildSchedule(p).first.first.start), '08:00');
  });
}
