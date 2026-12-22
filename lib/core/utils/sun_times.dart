import 'dart:math' as math;

/// Giờ mặt trời mọc và lặn ở Lý Sơn (giờ Việt Nam, tính bằng phút từ 0 giờ).
/// Tính bằng công thức thiên văn nên không cần mạng, lệch thực tế vài phút.
({int sunrise, int sunset}) sunTimes(DateTime date, {double lat = 15.38, double lng = 109.12}) {
  double rad(double d) => d * math.pi / 180;
  final day = DateTime.utc(date.year, date.month, date.day).difference(DateTime.utc(date.year)).inDays + 1;
  final g = 2 * math.pi / 365 * (day - 1 + 0.25);
  final eqTime = 229.18 *
      (0.000075 +
          0.001868 * math.cos(g) -
          0.032077 * math.sin(g) -
          0.014615 * math.cos(2 * g) -
          0.040849 * math.sin(2 * g));
  final decl = 0.006918 -
      0.399912 * math.cos(g) +
      0.070257 * math.sin(g) -
      0.006758 * math.cos(2 * g) +
      0.000907 * math.sin(2 * g) -
      0.002697 * math.cos(3 * g) +
      0.00148 * math.sin(3 * g);
  final cosH = math.cos(rad(90.833)) / (math.cos(rad(lat)) * math.cos(decl)) - math.tan(rad(lat)) * math.tan(decl);
  final half = math.acos(cosH) * 180 / math.pi * 4;
  final noon = 720 - 4 * lng - eqTime + 7 * 60;
  return (sunrise: (noon - half).round(), sunset: (noon + half).round());
}

/// 1045 → "17:25".
String clock(int minutes) => '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';

/// "8:05" → 485; null nếu không đọc được.
int? minutesOf(String time) {
  final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(time.trim());
  return m == null ? null : int.parse(m[1]!) * 60 + int.parse(m[2]!);
}
