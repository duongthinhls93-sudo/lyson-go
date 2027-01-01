import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../../core/services/app_settings.dart';
import '../../../core/services/language.dart';
import '../../../core/services/storage_service.dart';

/// Sóng cao nhất của một ngày. [date] dạng "2027-01-02".
typedef WaveDay = ({String date, double max});

class WeatherNow {
  final double temp;
  final double tempMin;
  final double tempMax;
  final double windSpeed; // m/s
  final double windDirection; // độ
  final int weatherCode; // mã WMO
  final bool isDay;
  final double? waveHeight; // m
  final double? waveMax; // m, cao nhất trong ngày
  final DateTime fetchedAt;

  /// Dự báo sóng 5 ngày, kể cả hôm nay. Trống khi chủ app chưa bật.
  final List<WaveDay> waves;

  const WeatherNow({
    required this.temp,
    required this.tempMin,
    required this.tempMax,
    required this.windSpeed,
    required this.windDirection,
    required this.weatherCode,
    required this.isDay,
    required this.waveHeight,
    required this.waveMax,
    required this.fetchedAt,
    this.waves = const [],
  });

  int get beaufort {
    const limits = [
      0.3,
      1.6,
      3.4,
      5.5,
      8.0,
      10.8,
      13.9,
      17.2,
      20.8,
      24.5,
      28.5,
      32.7
    ];
    for (var i = 0; i < limits.length; i++) {
      if (windSpeed < limits[i]) return i;
    }
    return 12;
  }

  String get windDirectionVi {
    const dirs = ['B', 'ĐB', 'Đ', 'ĐN', 'N', 'TN', 'T', 'TB'];
    return dirs[((windDirection + 22.5) / 45).floor() % 8];
  }

  String get windDirectionEn {
    const dirs = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    return dirs[((windDirection + 22.5) / 45).floor() % 8];
  }

  String get description {
    final c = weatherCode;
    if (c == 0) return say('Trời quang', 'Clear');
    if (c <= 2) return say('Ít mây', 'Partly cloudy');
    if (c == 3) return say('Nhiều mây', 'Cloudy');
    if (c == 45 || c == 48) return say('Sương mù', 'Fog');
    if (c >= 51 && c <= 57) return say('Mưa phùn', 'Drizzle');
    if (c >= 61 && c <= 67) return say('Mưa', 'Rain');
    if (c >= 80 && c <= 82) return say('Mưa rào', 'Showers');
    if (c >= 95) return say('Dông', 'Thunderstorm');
    return say('Có mây', 'Cloudy');
  }

  /// Sóng từ mức chủ app đặt, hoặc gió từ cấp 6. Chỉ để nhắc cẩn thận ở biển, không phải tin về tàu.
  bool get isRoughSea {
    final wave =
        [waveHeight ?? 0, waveMax ?? 0].reduce((a, b) => a > b ? a : b);
    return wave >= AppSettings.instance.roughWave || beaufort >= 6;
  }

  bool get isCalmSea => (waveMax ?? waveHeight ?? 9) < 1.25 && beaufort <= 4;

  Map<String, dynamic> toJson() => {
        'temp': temp,
        'tempMin': tempMin,
        'tempMax': tempMax,
        'windSpeed': windSpeed,
        'windDirection': windDirection,
        'weatherCode': weatherCode,
        'isDay': isDay,
        'waveHeight': waveHeight,
        'waveMax': waveMax,
        'fetchedAt': fetchedAt.toIso8601String(),
        'waves': {for (final d in waves) d.date: d.max},
      };

  factory WeatherNow.fromJson(Map<String, dynamic> j) => WeatherNow(
        temp: (j['temp'] as num).toDouble(),
        tempMin: (j['tempMin'] as num).toDouble(),
        tempMax: (j['tempMax'] as num).toDouble(),
        windSpeed: (j['windSpeed'] as num).toDouble(),
        windDirection: (j['windDirection'] as num).toDouble(),
        weatherCode: j['weatherCode'] as int,
        isDay: j['isDay'] as bool,
        waveHeight: (j['waveHeight'] as num?)?.toDouble(),
        waveMax: (j['waveMax'] as num?)?.toDouble(),
        fetchedAt: DateTime.parse(j['fetchedAt'] as String),
        waves: [
          for (final e in (j['waves'] as Map<String, dynamic>? ?? const {}).entries) (date: e.key, max: (e.value as num).toDouble()),
        ],
      );
}

class WeatherResult {
  final WeatherNow? data;
  final bool fromCache;
  const WeatherResult(this.data, {this.fromCache = false});
}

/// Thời tiết và sóng biển thực tế tại Lý Sơn từ Open-Meteo (open-meteo.com).
class WeatherService {
  static const _lat = 15.38;
  static const _lng = 109.12;
  static const _cacheKey = 'weather_cache_v1';

  static final _forecastUrl = Uri.https('api.open-meteo.com', '/v1/forecast', {
    'latitude': '$_lat',
    'longitude': '$_lng',
    'current':
        'temperature_2m,wind_speed_10m,wind_direction_10m,weather_code,is_day',
    'daily': 'temperature_2m_max,temperature_2m_min',
    'forecast_days': '1',
    'wind_speed_unit': 'ms',
    'timezone': 'Asia/Ho_Chi_Minh',
  });

  static final _marineUrl =
      Uri.https('marine-api.open-meteo.com', '/v1/marine', {
    'latitude': '$_lat',
    'longitude': '$_lng',
    'current': 'wave_height',
    'daily': 'wave_height_max',
    'forecast_days': '1',
    'timezone': 'Asia/Ho_Chi_Minh',
  });

  /// Số liệu ECMWF trên đường tàu Sa Kỳ – Lý Sơn. Nguồn mặc định ở trên hay báo thấp hơn sóng thật.
  static final _marineDaysUrl = Uri.https('marine-api.open-meteo.com', '/v1/marine', {
    'latitude': '15.30',
    'longitude': '108.98',
    'current': 'wave_height',
    'daily': 'wave_height_max',
    'forecast_days': '5',
    'models': 'ecmwf_wam025',
    'timezone': 'Asia/Ho_Chi_Minh',
  });

  static Future<Map<String, dynamic>?> _get(Uri url) async {
    try {
      final resp = await http.get(url).timeout(const Duration(seconds: 8));
      if (resp.statusCode != 200) return null;
      return json.decode(resp.body) as Map<String, dynamic>;
    } catch (e) {
      debugPrint('Weather fetch failed: $e');
      return null;
    }
  }

  static WeatherNow? parse(
      Map<String, dynamic> forecast, Map<String, dynamic>? marine) {
    try {
      final cur = forecast['current'] as Map<String, dynamic>;
      final daily = forecast['daily'] as Map<String, dynamic>;
      final mCur = marine?['current'] as Map<String, dynamic>?;
      final mDaily = marine?['daily'] as Map<String, dynamic>?;
      final days = mDaily?['time'] as List? ?? const [], highs = mDaily?['wave_height_max'] as List? ?? const [];
      return WeatherNow(
        waves: [
          if (days.length > 1)
            for (final (i, d) in days.indexed)
              if (i < highs.length && highs[i] is num) (date: '$d', max: (highs[i] as num).toDouble()),
        ],
        temp: (cur['temperature_2m'] as num).toDouble(),
        tempMin:
            ((daily['temperature_2m_min'] as List).first as num).toDouble(),
        tempMax:
            ((daily['temperature_2m_max'] as List).first as num).toDouble(),
        windSpeed: (cur['wind_speed_10m'] as num).toDouble(),
        windDirection: (cur['wind_direction_10m'] as num).toDouble(),
        weatherCode: (cur['weather_code'] as num).toInt(),
        isDay: cur['is_day'] == 1,
        waveHeight: (mCur?['wave_height'] as num?)?.toDouble(),
        waveMax:
            ((mDaily?['wave_height_max'] as List?)?.first as num?)?.toDouble(),
        fetchedAt: DateTime.now(),
      );
    } catch (e) {
      debugPrint('Weather parse failed: $e');
      return null;
    }
  }

  static WeatherNow? _cached() {
    final raw = StorageService.getString(_cacheKey);
    if (raw == null) return null;
    try {
      return WeatherNow.fromJson(json.decode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  static Future<WeatherResult> load() async {
    final more = featureOn(AppFeature.forecast);
    final results = await Future.wait<Map<String, dynamic>?>([
      _get(_forecastUrl),
      // Nguồn mới hỏng thì dùng nguồn cũ, để vẫn có số liệu hôm nay.
      more ? _get(_marineDaysUrl).then((m) => m ?? _get(_marineUrl)) : _get(_marineUrl),
    ]);
    final forecast = results[0];
    final live = forecast == null ? null : parse(forecast, results[1]);
    if (live != null) {
      StorageService.setString(_cacheKey, json.encode(live.toJson()));
      return WeatherResult(live);
    }
    final cached = _cached();
    return WeatherResult(cached, fromCache: cached != null);
  }
}
