import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/core/utils/sun_times.dart';
import 'package:lyson_go/features/booking/data/ferry_service.dart';
import 'package:lyson_go/features/trip/data/departure.dart';
import 'package:lyson_go/features/trip/data/planner.dart';
import 'package:lyson_go/features/trip/data/trip_fit.dart';
import 'package:lyson_go/features/trip/data/trip_plan.dart';
import 'package:lyson_go/features/trip/data/trip_share.dart';
import 'package:lyson_go/features/trip/screens/trip_edit_screen.dart';
import 'package:lyson_go/features/trip/screens/trip_ferries_screen.dart';
import 'package:lyson_go/features/trip/screens/trip_screen.dart';
import 'package:lyson_go/features/trip/screens/trip_share_screen.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _boat = 'Siêu Tốc Hòa Bình';
FerryLeg _leg(String depart, String arrive) => FerryLeg(depart: depart, arrive: arrive, boat: _boat, price: '180.000đ');
final _am = _leg('08:00', '08:45'), _pm = _leg('15:00', '15:45');

/// Lịch thật của cảng ngày 24 và 25/12/2026: mỗi chiều có chuyến 08:00 và 15:00.
FerrySchedule _schedule({
  int seatsAm = 95,
  List<String> days = const ['2026-12-24', '2026-12-25'],
  List<String> out = const ['08:00', '15:00'],
  List<String> back = const ['08:00', '15:00'],
  String? stopped,
}) =>
    FerrySchedule.fromJson({
      'sea_status': {'level': 'ok'},
      'days': [
        for (final d in days)
          {
            'date': d,
            'display': d,
            'suspended': d == stopped,
            'ferries': [
              for (final (from, to, times) in [('Sa Kỳ', 'Lý Sơn', out), ('Lý Sơn', 'Sa Kỳ', back)])
                for (final t in times)
                  {
                    'depart': t, 'arrive': '${t.substring(0, 3)}45', 'from': from, 'to': to, 'boat': _boat, //
                    'price': '180.000đ', 'seats': from == 'Sa Kỳ' && t == '08:00' ? seatsAm : 100,
                  },
            ],
          },
      ],
    });

final _now = DateTime(2026, 12, 23, 17);
TripPlan _plan({int days = 1, FerryLeg? out, FerryLeg? back, int people = 2}) =>
    TripPlan(start: DateTime(2026, 12, 24), days: days, people: people, out: out, back: back);

(String?, String?) _times(TripPlan? p) => (p?.out?.depart, p?.back?.depart);

void main() {
  test('Tàu 15:00 đi, 15:00 về trong ngày: không thực hiện được, có hai cách sửa', () {
    final p = _plan(out: _pm, back: _pm);
    expect(tripProblem(p, _schedule(), _now), TripProblem.tooShort);
    expect(tripProblem(p, null, _now), TripProblem.tooShort, reason: 'mất mạng vẫn chặn');
    expect(visitOf(p), 0);
    expect(departureOf(p, _schedule(), _now), isNull, reason: 'không nhắc giờ ra cảng của chuyến không kịp');

    final best = bestFerries(p, _schedule(), _now)!;
    expect(_times(best), ('08:00', '15:00'));
    expect(visitOf(best), 270, reason: '09:30 đến 14:00');

    final longer = longerTrip(p, _schedule(), _now)!;
    expect(longer.days, 2);
    expect(_times(longer), ('15:00', '15:00'));
    expect(tripProblem(longer, _schedule(), _now), isNull);
    // Cảng đổi tên tàu: vẫn có gợi ý thêm ngày.
    const old = FerryLeg(depart: '15:00', arrive: '15:45', boat: 'Tàu cũ', price: '');
    expect(longerTrip(_plan(out: old, back: old), _schedule(), _now)?.days, 2);
  });

  test('Chỉ mới chọn một chuyến cũng biết là không kịp', () {
    expect(tripProblem(_plan(out: _pm), null, _now), TripProblem.tooShort);
    expect(tripProblem(_plan(back: _am), null, _now), TripProblem.tooShort);
    expect(tripProblem(_plan(out: _am), null, _now), isNull);
    expect(tripProblem(_plan(), null, _now), isNull);
    // Đi sáng nhưng cảng chỉ có tàu về buổi sáng.
    expect(tripProblem(_plan(out: _am), _schedule(back: ['08:00']), _now), TripProblem.tooShort);
    expect(tripProblem(_plan(), _schedule(out: ['15:00']), _now), TripProblem.tooShort);
  });

  test('Hai ngày một đêm: chiều đi, sáng về vẫn bị coi là quá ngắn', () {
    final p = _plan(days: 2, out: _pm, back: _am);
    expect(tripProblem(p, _schedule(), _now), TripProblem.tooShort);
    expect(_times(bestFerries(p, _schedule(), _now)), ('15:00', '15:00'), reason: 'giữ tàu đi khách đã chọn');
    expect(tripProblem(_plan(days: 2, out: _am, back: _am), _schedule(), _now), isNull);
    // Ngày 26 cảng chưa đăng lịch: thêm ngày thì để trống tàu về.
    final longer = longerTrip(p, _schedule(), _now)!;
    expect((longer.days, _times(longer)), (3, ('15:00', null)));
  });

  test('Gợi ý bỏ qua chuyến hết chỗ, không đủ ghế cho nhóm, hoặc đã chạy', () {
    expect(_times(bestFerries(_plan(), _schedule(), _now)), ('08:00', '15:00'));
    expect(bestFerries(_plan(), _schedule(seatsAm: 0), _now), isNull);
    expect(bestFerries(_plan(people: 5), _schedule(seatsAm: 4), _now), isNull);
    expect(bestFerries(_plan(people: 5), _schedule(seatsAm: -1), _now), isNotNull, reason: 'cảng không ghi số ghế');
    expect(bestFerries(_plan(), _schedule(), DateTime(2026, 12, 24, 9)), isNull);
    expect(bestFerries(_plan(), _schedule(days: ['2026-12-25']), _now), isNull);
    // Khách có vé rồi thì hết chỗ không phải lý do chặn.
    expect(tripProblem(_plan(out: _am, back: _pm), _schedule(seatsAm: 0), _now), isNull);
  });

  test('Cảng ngừng tàu hoặc bỏ chuyến thì chưa gửi được', () {
    final p = _plan(days: 2, out: _am, back: _pm);
    expect(tripProblem(p, _schedule(), _now), isNull);
    expect(tripProblem(p, _schedule(stopped: '2026-12-24'), _now), TripProblem.suspendedOut);
    expect(tripProblem(p, _schedule(stopped: '2026-12-25'), _now), TripProblem.suspendedBack);
    expect(tripProblem(p, _schedule(out: ['09:00']), _now), TripProblem.changedOut);
    expect(tripProblem(p, _schedule(back: ['09:00']), _now), TripProblem.changedBack);
    // Đã ở trên đảo thì chuyện tàu đi không còn quan trọng.
    expect(tripProblem(p, _schedule(out: ['09:00']), DateTime(2026, 12, 24, 10)), isNull);
  });

  test('Mọi gợi ý đều kịp giờ và xếp được lịch', () {
    const times = ['06:00', '08:00', '10:00', '12:00', '14:00', '15:00', '16:30'];
    for (final o in times) {
      for (final b in times) {
        for (var days = 1; days <= 3; days++) {
          final s = _schedule(out: [o], back: [b], days: ['2026-12-24', '2026-12-25', '2026-12-26']);
          final p = _plan(days: days);
          final why = '$o, $b, $days ngày';
          final best = bestFerries(p, s, _now);
          expect(best == null, tripProblem(p, s, _now) != null, reason: why);
          for (final q in [best, longerTrip(p, s, _now)]) {
            if (q == null) continue;
            expect(tripProblem(q, s, _now), isNull, reason: why);
            expect(canSchedule(q), isTrue, reason: why);
            final items = buildSchedule(q).first;
            for (var k = 1; k < items.length; k++) {
              expect(items[k].start, greaterThanOrEqualTo(items[k - 1].end), reason: why);
            }
            if (q.days == 1) {
              expect(minutesOf(q.back!.depart)! - minutesOf(q.out!.arrive)!, greaterThanOrEqualTo(225), reason: why);
            }
          }
        }
      }
    }
  });

  group('màn hình', () {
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
    });

    Future<void> show(WidgetTester t, Widget page, {double scale = 1.5}) async {
      t.view.physicalSize = const Size(320, 5000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(MaterialApp(
        theme: AppTheme.light,
        builder: (c, child) =>
            MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
        home: page,
      ));
      await t.pump();
    }

    Widget trip() => TripScreen(schedule: _schedule(), now: () => _now);
    Widget ferries() => TripFerriesScreen(schedule: _schedule(), now: () => _now);
    bool canSend(WidgetTester t) =>
        t.widget<ButtonStyleButton>(find.ancestor(of: find.text('Gửi cho nhóm'), matching: find.bySubtype<OutlinedButton>()).first).enabled;

    testWidgets('chặn gửi, giấu lịch sai, bấm một lần là sửa xong', (t) async {
      TripStore.instance.save(_plan(out: _pm, back: _pm).withNote('Vé AB12'));
      await show(t, trip());
      expect(find.text('Bạn tới đảo lúc 15:45, nhưng tàu về đã chạy lúc 15:00.'), findsOneWidget);
      expect(find.text('Ngày 1'), findsNothing);
      expect(canSend(t), isFalse);
      expect(find.text('Đổi thành 2 ngày 1 đêm'), findsOneWidget);
      expect(find.textContaining('Còn khoảng 7 giờ 15 phút'), findsOneWidget);
      await t.tap(find.text('Dùng cặp chuyến này'));
      await t.pumpAndSettle();
      expect(_times(TripStore.instance.plan), ('08:00', '15:00'));
      expect(TripStore.instance.plan!.note, 'Vé AB12');
      expect(find.text('Đã chọn tàu đi và về'), findsOneWidget);
      expect(find.text('Ngày 1'), findsOneWidget);
      expect(canSend(t), isTrue);
      await show(t, ferries());
      expect(find.text('Còn khoảng 4 giờ 30 phút để tham quan, ăn uống'), findsOneWidget);
      expect(t.takeException(), isNull);
    });

    testWidgets('chuyến về không kịp thì không bấm được', (t) async {
      TripStore.instance.save(_plan(out: _am));
      await show(t, ferries());
      await t.tap(find.text('Chọn chuyến'));
      await t.pumpAndSettle();
      expect(find.text('Rời đảo trước khi bạn tới (08:45)'), findsOneWidget);
      expect(find.text('Còn khoảng 4 giờ 30 phút tham quan'), findsOneWidget);
      await t.tap(find.text('08:00 – 08:45').last);
      await t.pumpAndSettle();
      expect(TripStore.instance.plan!.back, isNull);
      await t.tap(find.text('15:00 – 15:45'));
      await t.pumpAndSettle();
      expect(_times(TripStore.instance.plan), ('08:00', '15:00'));
    });

    testWidgets('đổi tàu đi làm tàu về không kịp thì bỏ tàu về', (t) async {
      TripStore.instance.save(_plan(days: 2, out: _am, back: _am));
      await show(t, ferries());
      await t.tap(find.text('Đổi chuyến').first);
      await t.pumpAndSettle();
      await t.tap(find.text('15:00 – 15:45').last);
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect(_times(TripStore.instance.plan), ('15:00', null));
      expect(find.textContaining('Tàu về cũ không còn kịp giờ'), findsOneWidget);
      expect(find.text('Gợi ý cặp chuyến'), findsOneWidget);
    });

    testWidgets('lập chuyến: báo ngay khi ngày đi hoặc ngày về không có tàu', (t) async {
      const three = ['2026-12-24', '2026-12-25', '2026-12-26'];
      Widget edit(String? stopped) =>
          TripEditScreen(key: UniqueKey(), schedule: _schedule(days: three, stopped: stopped), now: () => _now);

      await show(t, edit(null));
      expect(find.text('Thứ Năm, 24/12/2026'), findsOneWidget);
      expect(find.textContaining('không xuất tàu'), findsNothing);

      // Ngày đi: có nút đổi sang ngày gần nhất có chuyến ra đảo.
      await show(t, edit(three[0]));
      expect(find.textContaining('Cảng báo không xuất tàu ngày đi 24/12.'), findsOneWidget);
      expect(find.textContaining('Cần kiểm tra lại với cảng Sa Kỳ.'), findsOneWidget);
      await t.tap(find.text('Đổi sang ngày 25/12'));
      await t.pumpAndSettle();
      expect(find.text('Thứ Sáu, 25/12/2026'), findsOneWidget);
      expect(find.textContaining('không xuất tàu'), findsNothing);

      // Ngày về: thêm một ngày thì hết báo.
      await show(t, edit(three[1]));
      expect(find.textContaining('Cảng báo không xuất tàu ngày về 25/12.'), findsOneWidget);
      expect(find.textContaining('Đổi sang ngày'), findsNothing);
      await t.tap(find.byTooltip('Thêm số ngày'));
      await t.pumpAndSettle();
      expect(find.textContaining('không xuất tàu'), findsNothing);
    });

    testWidgets('mở thẳng trang gửi cũng không ra mã QR', (t) async {
      Widget share() => TripShareScreen(key: UniqueKey(), schedule: _schedule(), now: () => _now);
      TripStore.instance.save(_plan(out: _pm, back: _pm));
      await show(t, share());
      expect(find.byType(QrImageView), findsNothing);
      expect(find.text('Chép đường dẫn'), findsNothing);
      expect(find.text('Lịch này chưa gửi được'), findsOneWidget);
      TripStore.instance.save(_plan(out: _am, back: _pm));
      await show(t, share());
      expect(find.byType(QrImageView), findsOneWidget);
    });

    testWidgets('mã cũ có giờ sai thì người nhận được báo', (t) async {
      final code = tripCodeFromQr(tripShareUrl(_plan(out: _pm, back: _pm)))!;
      await show(t, TripJoinScreen(code: code));
      expect(find.textContaining('Lưu xong, bạn cần đổi chuyến tàu.'), findsOneWidget);
    });
  });
}
