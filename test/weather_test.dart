import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:lyson_go/features/home/data/weather_service.dart';

// Phản hồi thật từ Open-Meteo ngày 13/12/2026.
const _forecast = '{"current":{"time":"2026-12-13T11:00","interval":900,'
    '"temperature_2m":26.0,"wind_speed_10m":1.54,"wind_direction_10m":306,'
    '"weather_code":0,"is_day":1},"daily":{"time":["2026-12-13"],'
    '"temperature_2m_max":[27.6],"temperature_2m_min":[25.6]}}';
const _marine = '{"current":{"time":"2026-12-13T11:00","interval":900,'
    '"wave_height":0.72},"daily":{"time":["2026-12-13"],"wave_height_max":[0.76]}}';

void main() {
  test('đọc dữ liệu Open-Meteo', () {
    final w = WeatherService.parse(jsonDecode(_forecast), jsonDecode(_marine))!;
    expect(w.temp, 26.0);
    expect(w.windDirectionVi, 'TB');
    expect(w.beaufort, 1);
    expect(w.waveHeight, 0.72);
    expect(w.description, 'Trời quang');
    expect(w.isRoughSea, false);
  });

  test('dự báo sóng 5 ngày: đọc đúng từng ngày; nguồn một ngày thì không coi là dự báo', () {
    // Phản hồi thật từ Open-Meteo, số liệu ECMWF, tối 1/1/2027.
    const days = '{"current":{"time":"2027-01-01T21:00","interval":900,"wave_height":1.42},"daily":{"time":["2027-01-01",'
        '"2027-01-02","2027-01-03","2027-01-04","2027-01-05"],"wave_height_max":[1.50,2.44,3.12,2.52,null]}}';
    final w = WeatherService.parse(jsonDecode(_forecast), jsonDecode(days))!;
    expect(w.waveHeight, 1.42);
    expect(w.waves, [
      (date: '2027-01-01', max: 1.5),
      (date: '2027-01-02', max: 2.44),
      (date: '2027-01-03', max: 3.12),
      (date: '2027-01-04', max: 2.52),
    ]);
    expect(WeatherService.parse(jsonDecode(_forecast), jsonDecode(_marine))!.waves, isEmpty);
  });

  test('thiếu dữ liệu sóng vẫn hiện thời tiết', () {
    final w = WeatherService.parse(jsonDecode(_forecast), null)!;
    expect(w.waveHeight, isNull);
    expect(w.isRoughSea, false);
  });

  test('cảnh báo khi gió cấp 6 hoặc sóng từ 2m', () {
    final f = jsonDecode(_forecast) as Map<String, dynamic>;
    (f['current'] as Map)['wind_speed_10m'] = 11.0;
    expect(WeatherService.parse(f, null)!.beaufort, 6);
    expect(WeatherService.parse(f, null)!.isRoughSea, true);

    final m = jsonDecode(_marine) as Map<String, dynamic>;
    (m['daily'] as Map)['wave_height_max'] = [2.3];
    expect(WeatherService.parse(jsonDecode(_forecast), m)!.isRoughSea, true);
  });
}
