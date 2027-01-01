import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lyson_go/core/services/favorites.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/features/booking/data/ferry_service.dart';
import 'package:lyson_go/features/ferry/widgets/ferry_section.dart';
import 'package:lyson_go/features/home/widgets/ferry_home_card.dart';
import 'package:lyson_go/features/map/data/map_data.dart';
import 'package:lyson_go/features/map/widgets/place_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _trip(String depart, String from, int? seats) => {
      'depart': depart, 'arrive': '23:59', 'from': from, 'to': from == 'Sa Kỳ' ? 'Lý Sơn' : 'Sa Kỳ',
      'boat': 'Siêu Tốc Hòa Bình', 'duration': '45 phút', 'price': '180.000đ', 'seats': seats, //
    };

FerrySchedule _schedule({bool stopped = true}) => FerrySchedule.fromJson({
      'source': 'cangsaky.com.vn',
      'scraped_at': '2026-12-22T09:00:00Z',
      'sea_status': {
        'level': stopped ? 'suspended' : 'ok',
        'message': stopped ? 'Hôm nay chưa xuất tàu' : 'Tàu chạy',
        'detail': 'Theo cảng.',
        'updated_at': '2026-12-22T09:00:00Z',
        if (stopped) 'resume_estimate': 'Ngày 23/12/2026',
      },
      'days': [
        {
          'date': '2026-12-22', 'display': '22/12/2026', 'suspended': stopped,
          'ferries': [_trip('8:00', 'Sa Kỳ', 20), _trip('15:00', 'Sa Kỳ', 30)], //
        },
        {
          'date': '2026-12-23', 'display': '23/12/2026',
          'ferries': [_trip('09:00', 'Sa Kỳ', 0), _trip('15:00', 'Sa Kỳ', 115), _trip('16:00', 'Lý Sơn', null)], //
        },
        {
          'date': '2026-12-24', 'display': '24/12/2026',
          'ferries': [_trip('09:00', 'Sa Kỳ', 9)], //
        },
      ],
    });

final _noon = DateTime.utc(2026, 12, 22, 12);

Widget _app(Widget child, {double scale = 1}) => MaterialApp(
      theme: AppTheme.light,
      builder: (context, c) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
        child: c!,
      ),
      home: Scaffold(body: SingleChildScrollView(padding: const EdgeInsets.all(18), child: child)),
    );

void _narrow(WidgetTester tester, [double height = 3000]) {
  tester.view.physicalSize = Size(320, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    final loader = FontLoader(AppTheme.fontFamily);
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      final bytes = File('assets/fonts/BeVietnamPro-$w.ttf').readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  });

  group('Thẻ tàu ở Trang chủ', () {
    for (final scale in [1.0, 2.0]) {
      testWidgets('nói đúng tình hình, chữ ${scale}x', (tester) async {
        _narrow(tester);
        await tester.pumpWidget(_app(FerryHomeCardView(schedule: _schedule(), now: _noon), scale: scale));
        expect(find.text('Hôm nay chưa xuất tàu'), findsOneWidget);
        expect(find.text('Dự kiến có tàu 23/12'), findsOneWidget);

        await tester.pumpWidget(_app(FerryHomeCardView(schedule: _schedule(stopped: false), now: _noon), scale: scale));
        expect(find.text('Hôm nay có tàu ra đảo'), findsOneWidget);
        expect(find.text('Chuyến kế 15:00'), findsOneWidget);

        final night = DateTime.utc(2026, 12, 22, 20);
        await tester.pumpWidget(_app(FerryHomeCardView(schedule: _schedule(stopped: false), now: night), scale: scale));
        expect(find.text('Hôm nay đã hết chuyến ra đảo'), findsOneWidget);
        expect(find.text('Có lịch ngày 23/12'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  testWidgets('Thẻ tàu dùng tin cũ thì nói rõ giờ lấy tin', (tester) async {
    _narrow(tester);
    FerrySchedule at(String iso) {
      final s = _schedule(stopped: false);
      return FerrySchedule(
          source: s.source,
          scrapedAt: iso,
          seaStatus: s.seaStatus,
          saKyPort: s.saKyPort,
          lySonPort: s.lySonPort,
          days: s.days);
    }

    final hm = _noon.subtract(const Duration(hours: 7));
    String before(int hours) => '${hm.subtract(Duration(hours: hours)).toIso8601String().split('Z').first}Z';
    await tester.pumpWidget(_app(FerryHomeCardView(schedule: at(before(2)), now: _noon)));
    expect(find.text('Hôm nay có tàu ra đảo'), findsOneWidget);
    expect(find.textContaining('Tin lấy lúc'), findsNothing);
    await tester.pumpWidget(_app(FerryHomeCardView(schedule: at(before(20)), now: _noon), scale: 2));
    expect(find.text('Hôm nay có tàu ra đảo'), findsNothing);
    expect(find.text('Hôm nay có lịch tàu'), findsOneWidget);
    expect(find.textContaining('ngày 21/12, có thể đã thay đổi'), findsOneWidget);
    expect(find.text('Cần kiểm tra lại với cảng'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  group('Lịch tàu trong Đặt chỗ', () {
    test('mở sẵn ngày có chuyến gần nhất', () {
      expect(defaultDay(_schedule(), _noon), 1);
      expect(defaultDay(_schedule(stopped: false), _noon), 0);
      expect(defaultDay(_schedule(stopped: false), DateTime.utc(2026, 12, 22, 20)), 1);
      expect(defaultDay(_schedule().withDays(const []), _noon), 0);
    });

    test('giờ một chữ số vẫn so đúng', () {
      final day = _schedule(stopped: false).days.first;
      expect(hasDeparted(day.ferries.first, day, DateTime.utc(2026, 12, 22, 12)), isTrue);
      expect(hasDeparted(day.ferries.first, day, DateTime.utc(2026, 12, 22, 7)), isFalse);
    });

    for (final scale in [1.0, 1.5]) {
      testWidgets('hết chỗ, đổi ngày, đổi chiều, cỡ chữ ${scale}x', (tester) async {
        _narrow(tester, 5000);
        await tester.pumpWidget(_app(
          FerryScheduleView(schedule: _schedule(), onFindStay: () {}, now: _noon),
          scale: scale,
        ));
        expect(tester.takeException(), isNull);
        // Mở sẵn 23/12, vẫn nhắc hôm nay tàu ngừng.
        expect(find.text('2 chuyến ra đảo'), findsOneWidget);
        expect(find.text('Hôm nay chưa xuất tàu'), findsOneWidget);
        expect(find.text('Hết chỗ'), findsOneWidget);
        expect(find.text('Còn 115 ghế'), findsOneWidget);
        expect(find.text('Xem chuyến khác'), findsOneWidget);
        expect(find.textContaining('Cần kiểm tra lại với cảng Sa Kỳ'), findsOneWidget);

        expect(find.text('Nhắc tôi giờ ra cảng'), findsNWidgets(2));
        await tester.tap(find.text('Nhắc tôi giờ ra cảng').first);
        await tester.pumpAndSettle();
        expect(find.textContaining('Có mặt ở cảng Sa Kỳ lúc'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        // Trang cảng không ghi số ghế: không được nói là hết chỗ.
        await tester.tap(find.bySemanticsLabel(RegExp('Đổi chiều')));
        await tester.pump();
        expect(find.text('1 chuyến về đất liền'), findsOneWidget);
        expect(find.text('Hết chỗ'), findsNothing);
        expect(find.textContaining('ghế'), findsNothing);

        // Ngày ngừng tàu: không có thẻ chuyến nào, có nút xem ngày sau.
        await tester.tap(find.text('22/12'));
        await tester.pump();
        expect(find.text('Hỏi vé qua Zalo'), findsNothing);
        expect(find.textContaining('Tạm ngừng tàu chiều Lý Sơn – Sa Kỳ ngày'), findsOneWidget);
        await tester.tap(find.textContaining('Xem ngày mai'));
        await tester.pump();
        expect(find.text('1 chuyến về đất liền'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  testWidgets('Bảng thông tin trên bản đồ không tràn, đúng nút cho từng điểm', (tester) async {
    _narrow(tester);
    for (final scale in [1.0, 1.5]) {
      for (final p in mapPoints) {
        await tester.pumpWidget(_app(
          PlaceSheet(point: p, onClose: () {}, onDirections: () {}, onShowPort: () {}),
          scale: scale,
        ));
        expect(tester.takeException(), isNull, reason: '${p.name} $scale');
        expect(find.text('Xem bến tàu'), p.needsBoat ? findsOneWidget : findsNothing);
        expect(find.text('Lịch tàu'), p.id == 'sight_cang' ? findsOneWidget : findsNothing);
      }
    }
  });

  test('Lưu và bỏ lưu địa điểm', () {
    final f = Favorites.instance;
    f.toggle('sight_tovo');
    expect(f.contains('sight_tovo'), isTrue);
    f.toggle('sight_tovo');
    expect(f.contains('sight_tovo'), isFalse);
  });
}
