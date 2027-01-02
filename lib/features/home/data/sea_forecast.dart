import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../../core/services/app_settings.dart';
import '../../../core/services/language.dart';
import '../../../core/services/storage_service.dart';

/// Mức của biển trong một ngày.
enum SeaState { calm, moderate, maybe, rough }

/// Biển của một ngày, tính từ 5 giờ đến 18 giờ là lúc tàu và ca nô chạy.
class SeaDay {
  /// Dạng "2027-01-03".
  final String date;

  /// Sóng cao nhất (mét) theo từng nguồn dự báo, ECMWF đứng đầu.
  final List<double> waves;
  const SeaDay(this.date, this.waves);

  double get wave => waves.first;
  DateTime get day => DateTime.parse(date);

  /// Mọi nguồn cùng thấy sóng từ mức chủ app đặt thì báo động, mới một phần nguồn thấy thì là có thể.
  SeaState get state {
    final limit = AppSettings.instance.roughWave, votes = waves.where((w) => w >= limit).length;
    if (votes == waves.length) return SeaState.rough;
    if (votes > 0) return SeaState.maybe;
    return wave < 1.25 ? SeaState.calm : SeaState.moderate;
  }

  String get word => switch (state) {
        SeaState.rough => say('Động', 'Rough'),
        SeaState.maybe => say('Có thể động', 'May be rough'),
        SeaState.moderate => say('Sóng vừa', 'Some waves'),
        SeaState.calm => say('Êm', 'Calm'),
      };
}

String meters(double v) => say(v.toStringAsFixed(1).replaceAll('.', ','), v.toStringAsFixed(1));

/// Biển hôm qua, hôm nay và ba ngày tới. Chỉ nói về sóng, không bao giờ đoán thay cảng là tàu có chạy hay không.
class SeaOutlook {
  /// Hôm qua nếu có, rồi hôm nay và các ngày tới.
  final List<SeaDay> days;
  final String today;

  /// Sóng lúc này theo ECMWF.
  final double? now;
  const SeaOutlook(this.days, {required this.today, this.now});

  SeaDay? get current => days.where((d) => d.date == today).firstOrNull;
  List<SeaDay> get next => days.where((d) => d.date.compareTo(today) > 0).take(3).toList();

  /// Những ngày biển động, từ hôm nay.
  List<SeaDay> get roughDays => [
        for (final d in [if (current != null) current!, ...next])
          if (d.state == SeaState.rough) d
      ];

  /// "ngày mai 3/1", "ngày kia 4/1", "ngày 5/1".
  String label(SeaDay d) {
    final n = DateTime.parse('${d.date}T00:00:00Z').difference(DateTime.parse('${today}T00:00:00Z')).inDays;
    final date = dayMonth(d.day.day, d.day.month);
    return switch (n) {
      0 => say('hôm nay', 'today'),
      1 => say('ngày mai $date', 'tomorrow, $date'),
      2 => say('ngày kia $date', 'on $date'),
      _ => say('ngày $date', 'on $date'),
    };
  }

  String get title {
    final later = next,
        rough = [
          for (final d in later)
            if (d.state == SeaState.rough) d
        ];
    if (current?.state == SeaState.rough) {
      final last = later.lastIndexWhere((d) => d.state.index >= SeaState.maybe.index);
      if (last + 1 < later.length) {
        final d = later[last + 1];
        return say('Biển đang động, dự báo dịu từ ${label(d)}', 'Rough sea now, expected to ease ${_from(d)}');
      }
      return later.isEmpty
          ? say('Hôm nay biển động', 'Rough sea today')
          : say('Biển đang động, chưa thấy dịu trong ${later.length} ngày tới',
              'Rough sea now, no sign of easing in the next ${later.length} days');
    }
    if (rough.isNotEmpty) {
      final a = rough.first, i = later.indexOf(a);
      var j = i;
      while (j + 1 < later.length && later[j + 1].state == SeaState.rough) {
        j++;
      }
      return i == j
          ? say('Dự báo biển động ${label(a)}', 'Rough sea expected ${label(a)}')
          : say('Dự báo biển động từ ${label(a)} đến ${dayMonth(later[j].day.day, later[j].day.month)}',
              'Rough sea expected ${_from(a)} to ${dayMonth(later[j].day.day, later[j].day.month)}');
    }
    final maybe = later.where((d) => d.state == SeaState.maybe).firstOrNull;
    if (maybe != null) return say('Có thể biển động ${label(maybe)}', 'The sea may be rough ${label(maybe)}');
    if (later.isEmpty) return say('Chưa có dự báo những ngày tới', 'No forecast for the coming days yet');
    final n = later.length;
    return later.every((d) => d.state == SeaState.calm)
        ? say('Biển êm trong $n ngày tới', 'Calm sea for the next $n days')
        : say('$n ngày tới chưa thấy biển động', 'No rough sea expected in the next $n days');
  }

  String _from(SeaDay d) => 'from ${label(d).replaceFirst('on ', '')}';

  /// Sóng đang tăng hay giảm so với hôm nay.
  String get trend {
    final a = current, later = next;
    if (a == null || later.isEmpty) return '';
    final high = later.reduce((x, y) => y.wave > x.wave ? y : x), last = later.last;
    if (high.wave - a.wave >= 0.5) {
      return say('Sóng tăng từ ${meters(a.wave)} m hôm nay lên ${meters(high.wave)} m ${label(high)}.',
          'Waves rise from ${meters(a.wave)} m today to ${meters(high.wave)} m ${label(high)}.');
    }
    if (a.wave - last.wave >= 0.5) {
      return say('Sóng giảm từ ${meters(a.wave)} m hôm nay còn ${meters(last.wave)} m ${label(last)}.',
          'Waves drop from ${meters(a.wave)} m today to ${meters(last.wave)} m ${label(last)}.');
    }
    return say(
        'Sóng ít thay đổi so với hôm nay (${meters(a.wave)} m).', 'Waves stay close to today (${meters(a.wave)} m).');
  }
}

/// Dự báo sóng trên đường tàu Sa Kỳ – Lý Sơn từ ba trung tâm: châu Âu (ECMWF), Đức (DWD), Mỹ (NOAA), lấy qua Open-Meteo.
/// Thử lại 92 ngày (2/10/2026 – 1/1/2027) với mức 2 m, báo trước ba ngày: trúng 18/21 ngày biển động, báo thừa 1 ngày.
/// Sáu ngày cảng không xuất tàu trong 12/2026 đều có sóng từ 2,3 m; những ngày có tàu đều từ 2,0 m trở xuống.
class SeaForecast {
  static const _key = 'sea_forecast_v1';
  static const models = ['ecmwf_wam025', 'gwam', 'ncep_gfswave025'];
  static final url = Uri.https('marine-api.open-meteo.com', '/v1/marine', {
    'latitude': '15.30',
    'longitude': '108.98',
    'hourly': 'wave_height',
    'models': models.join(','),
    'past_days': '1',
    'forecast_days': '4',
    'timezone': 'Asia/Ho_Chi_Minh',
  });

  static SeaOutlook? parse(Map<String, dynamic> body, DateTime vnNow) {
    try {
      final hourly = body['hourly'] as Map<String, dynamic>, times = (hourly['time'] as List).cast<String>();
      final tops = <String, List<double>>{};
      double? now;
      for (final m in models) {
        final values = hourly['wave_height_$m'] as List? ?? const [];
        final day = <String, List<double>>{};
        for (var i = 0; i < times.length && i < values.length; i++) {
          final v = values[i], hour = int.parse(times[i].substring(11, 13));
          if (v is! num) continue;
          if (m == models.first && times[i] == '${vnNow.toIso8601String().substring(0, 13)}:00') now = v.toDouble();
          if (hour >= 5 && hour <= 18) (day[times[i].substring(0, 10)] ??= []).add(v.toDouble());
        }
        for (final e in day.entries) {
          // Thiếu nhiều giờ thì con số cao nhất không còn đúng cho cả ngày.
          if (e.value.length < 10) continue;
          // Không có ECMWF thì không dùng ngày đó: nguồn khác hay báo thấp hơn.
          if (m != models.first && !tops.containsKey(e.key)) continue;
          (tops[e.key] ??= []).add(e.value.reduce((a, b) => a > b ? a : b));
        }
      }
      final today = vnNow.toIso8601String().substring(0, 10);
      final dates = tops.keys.toList()..sort();
      final out = SeaOutlook([for (final d in dates) SeaDay(d, tops[d]!)], today: today, now: now);
      // Bản lưu đã quá cũ, không còn ngày nào của hôm nay hay về sau.
      return out.current == null && out.next.isEmpty ? null : out;
    } catch (e) {
      debugPrint('SeaForecast: $e');
      return null;
    }
  }

  static DateTime _vn() => DateTime.now().toUtc().add(const Duration(hours: 7));

  static Future<Map<String, dynamic>?>? _running;
  static (DateTime, Map<String, dynamic>)? _fresh;

  /// Nhiều thẻ cùng hỏi thì chỉ tải một lần, số liệu dùng lại trong 10 phút. Mất mạng thì dùng bản đã lưu.
  static Future<SeaOutlook?> load() async {
    final f = _fresh;
    if (f != null && DateTime.now().difference(f.$1).inMinutes < 10) return parse(f.$2, _vn());
    final body = await (_running ??= _get().whenComplete(() => _running = null));
    if (body != null) return parse(body, _vn());
    try {
      return parse(jsonDecode(StorageService.getString(_key)!) as Map<String, dynamic>, _vn());
    } catch (_) {
      return null;
    }
  }

  static Future<Map<String, dynamic>?> _get() async {
    try {
      final r = await http.get(url).timeout(const Duration(seconds: 8));
      if (r.statusCode != 200) return null;
      final body = jsonDecode(r.body) as Map<String, dynamic>;
      if (parse(body, _vn()) == null) return null;
      _fresh = (DateTime.now(), body);
      StorageService.setString(_key, r.body);
      return body;
    } catch (e) {
      debugPrint('SeaForecast: $e');
      return null;
    }
  }

  @visibleForTesting
  static void debugSet(Map<String, dynamic>? body) => _fresh = body == null ? null : (DateTime.now(), body);
}
