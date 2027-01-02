import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lyson_go/core/services/app_settings.dart';
import 'package:lyson_go/core/services/language.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/features/booking/data/ferry_service.dart';
import 'package:lyson_go/features/chat/data/chat_service.dart';
import 'package:lyson_go/features/home/data/sea_forecast.dart';
import 'package:lyson_go/features/home/data/weather_service.dart';
import 'package:lyson_go/features/home/widgets/sea_outlook_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Phản hồi kiểu Open-Meteo: mỗi ngày một cặp (ECMWF, hai nguồn kia). Ban đêm sóng 9 m để chắc app chỉ xét ban ngày.
Map<String, dynamic> body(DateTime first, List<(double, double)> days) {
  final times = <String>[], a = <double>[], b = <double>[];
  for (final (i, d) in days.indexed) {
    for (var h = 0; h < 24; h++) {
      times.add('${first.add(Duration(days: i)).toIso8601String().substring(0, 10)}T${'$h'.padLeft(2, '0')}:00');
      final night = h < 5 || h > 18;
      a.add(night ? 9 : d.$1 - (h == 12 ? 0 : 0.3));
      b.add(night ? 9 : d.$2 - (h == 12 ? 0 : 0.3));
    }
  }
  return {
    'hourly': <String, dynamic>{'time': times, 'wave_height_ecmwf_wam025': a, 'wave_height_gwam': b, 'wave_height_ncep_gfswave025': b}
  };
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
    AppSettings.instance.debugSet({});
    SeaForecast.debugSet(null);
    AppLanguage.useEnglish(false);
  });

  final now = DateTime(2027, 1, 2, 12);
  SeaOutlook sea(List<(double, double)> days) => SeaForecast.parse(body(DateTime.utc(2027, 1, 1), days), now)!;

  test('số thật ngày 2/1/2027: biển động ngày mai, sóng tăng', () {
    final s = sea([(1.1, 0.9), (2.06, 1.7), (2.98, 2.3), (2.1, 1.9), (1.7, 1.5)]);
    expect([for (final d in s.days) d.state],
        [SeaState.calm, SeaState.maybe, SeaState.rough, SeaState.maybe, SeaState.moderate]);
    expect(s.now, closeTo(2.06, .001));
    expect(s.title, 'Dự báo biển động ngày mai 3/1');
    expect(s.trend, 'Sóng tăng từ 2,1 m hôm nay lên 3,0 m ngày mai 3/1.');
    expect([for (final d in s.roughDays) d.date], ['2027-01-03']);
  });

  test('mỗi tình huống một câu, không câu nào nói tàu ngừng chạy', () {
    String title(List<(double, double)> d) => sea([(1, 1), ...d]).title;
    final all = [
      title([(1, 1), (1, 1), (1, 1), (1.1, 1)]),
      title([(1, 1), (1.6, 1), (1, 1), (1.1, 1)]),
      title([(1, 1), (1.6, 1), (1, 1), (2.1, 1.8)]),
      title([(1, 1), (1.6, 1), (3, 3), (3, 3)]),
      title([(3, 3), (3, 3), (2.1, 1.8), (1.5, 1)]),
      title([(3, 3), (3, 3), (3, 3), (3, 3)]),
    ];
    expect(all, [
      'Biển êm trong 3 ngày tới',
      '3 ngày tới chưa thấy biển động',
      'Có thể biển động ngày 5/1',
      'Dự báo biển động từ ngày kia 4/1 đến 5/1',
      'Biển đang động, dự báo dịu từ ngày 5/1',
      'Biển đang động, chưa thấy dịu trong 3 ngày tới',
    ]);
    AppLanguage.useEnglish(true);
    expect(title([(1, 1), (1.6, 1), (3, 3), (3, 3)]), 'Rough sea expected from 4 Jan to 5 Jan');
    expect(title([(3, 3), (1, 1), (1, 1), (1, 1)]), 'Rough sea now, expected to ease from tomorrow, 3 Jan');
  });

  test('chủ app đổi mức sóng thì dự báo đổi theo', () {
    AppSettings.instance.debugSet({'rough_wave': '1.5'});
    expect(sea([(1, 1), (1, 1), (1.6, 1.6), (1, 1), (1, 1)]).title, 'Dự báo biển động ngày mai 3/1');
  });

  test('thiếu nguồn ECMWF, thiếu giờ, hoặc bản lưu quá cũ thì không đoán', () {
    final b = body(DateTime.utc(2027, 1, 1), [(1, 1), (3, 3), (3, 3)]);
    (b['hourly'] as Map).remove('wave_height_ecmwf_wam025');
    expect(SeaForecast.parse(b, now), isNull);
    expect(SeaForecast.parse(body(DateTime.utc(2026, 12, 20), [(3, 3), (3, 3)]), now), isNull);
    expect(SeaForecast.parse({'error': true}, now), isNull);
    final c = body(DateTime.utc(2027, 1, 1), [(1, 1), (1, 1), (3, 3)]);
    final hours = (c['hourly'] as Map)['wave_height_ecmwf_wam025'] as List<double>;
    (c['hourly'] as Map)['wave_height_ecmwf_wam025'] = [for (final (i, v) in hours.indexed) i >= 60 ? null : v];
    expect(SeaForecast.parse(c, now)!.next, isEmpty);
  });

  Map<String, dynamic> live(List<(double, double)> days) =>
      body(DateTime.now().toUtc().add(const Duration(hours: 7)).subtract(const Duration(days: 1)), days);
  Widget app(Widget w) => MaterialApp(
      home: MediaQuery(
          data: const MediaQueryData(size: Size(360, 800), textScaler: TextScaler.linear(1.3)),
          child: Scaffold(backgroundColor: Colors.teal, body: SingleChildScrollView(child: w))));
  Future<void> show(WidgetTester t, Widget w) async {
    t.view.physicalSize = const Size(360, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(app(w));
    await t.pump();
    await t.pump();
  }

  testWidgets('thẻ báo trước: có ngày động mới hiện, tắt tính năng thì ẩn, chuyến đi ngoài ngày động thì ẩn',
      (t) async {
    SeaForecast.debugSet(live([(1, 1), (1, 1), (1, 1), (3, 3), (1, 1)]));
    await show(t, const SeaOutlookCard());
    expect(find.textContaining('Biển động ngày kia'), findsOneWidget);
    expect(find.textContaining('Có thể cấm tàu ngày'), findsOneWidget);
    expect(find.textContaining('Đây là dự báo. Tàu có chạy hay không, xem tin của cảng Sa Kỳ'), findsOneWidget);
    AppSettings.instance.debugSet({'switches': 'forecast:off'});
    await t.pump();
    await t.pump();
    expect(find.textContaining('Biển động'), findsNothing);
    AppSettings.instance.debugSet({});
    String day(int n) => DateTime.now().toUtc().add(Duration(hours: 7 + 24 * n)).toIso8601String().substring(0, 10);
    await show(t, SeaOutlookCard(key: const Key('a'), trip: (from: day(0), to: day(1))));
    expect(find.textContaining('Chuyến đi'), findsNothing);
    await show(t, SeaOutlookCard(key: const Key('b'), trip: (from: day(1), to: day(4))));
    expect(find.textContaining('Chuyến đi gặp biển động'), findsOneWidget);
    SeaForecast.debugSet(live([(1, 1), (1, 1), (1, 1), (2.1, 1.5), (1, 1)]));
    await show(t, const SeaOutlookCard(key: Key('c')));
    expect(find.byType(Text), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('cột sóng: đủ năm ngày, chữ to trên máy hẹp không tràn', (t) async {
    for (final en in [false, true]) {
      AppLanguage.useEnglish(en);
      await show(t, SeaBars(key: ValueKey(en), sea([(1.1, 0.9), (2.06, 1.7), (2.98, 2.3), (2.1, 1.9), (1.7, 1.5)])));
      expect(find.text(en ? '3.0 m' : '3,0 m'), findsOneWidget);
      expect(find.text(en ? 'May be rough' : 'Có thể động'), findsNWidgets(2));
      expect(t.takeException(), isNull);
    }
  });

  test('trợ lý trả lời câu hỏi về biển ba ngày tới', () async {
    final w = WeatherNow(
        temp: 27,
        tempMin: 24,
        tempMax: 29,
        windSpeed: 4,
        windDirection: 45,
        weatherCode: 1,
        isDay: true, //
        waveHeight: 1.2,
        waveMax: 1.5,
        fetchedAt: DateTime.now());
    final s = sea([(1.1, 0.9), (2.06, 1.7), (2.98, 2.3), (2.1, 1.9), (1.7, 1.5)]);
    for (final (q, en) in [
      ('3 ngày tới biển có động không', false),
      ('dự báo biển động', false),
      ('ngày mai biển có động không', false),
      ('mai sóng có to không', false),
      ('mấy hôm nữa biển êm', false),
      ('will the sea be rough in the next 3 days', true),
      ('sea forecast', true),
    ]) {
      AppLanguage.useEnglish(en);
      final r = await ChatService(loadFerry: () async => FerrySchedule.fromJson(const {'days': <Object>[]}), loadWeather: () async => w.withSea(s), now: () => now)
          .getResponse(q);
      expect(r.text, contains(en ? 'Rough sea expected' : 'Dự báo biển động'), reason: q);
      expect(r.text, contains(en ? '3.0 m' : '3,0 m'), reason: q);
    }
  });
}
