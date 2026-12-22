import 'package:latlong2/latlong.dart';

/// Đọc toạ độ từ chữ dán vào: dãy số sao chép trong Google Maps, đường dẫn
/// Google Maps đầy đủ, hoặc dạng độ phút giây. Null nếu không có toạ độ.
LatLng? parseLatLng(String text) {
  var s = text.trim();
  try {
    s = Uri.decodeFull(s);
  } catch (_) {}
  const n = r'(-?\d{1,3}\.\d+)';
  for (final pattern in [
    // Đúng điểm ghim; "@..." chỉ là tâm khung nhìn nên xét sau.
    '!3d$n!4d$n',
    '[?&](?:q|query|destination|ll)=(?:loc:)?$n,\\s*$n',
    '@$n,$n',
    '^\\(?$n\\s*[,;\\s]\\s*$n\\)?\$',
  ]) {
    final m = RegExp(pattern).firstMatch(s);
    if (m != null) return _latLng(double.parse(m[1]!), double.parse(m[2]!));
  }
  final dms = RegExp(r'''(\d{1,3})°\s*(\d{1,2})['′’]\s*([\d.]+)["″”]?\s*([NSEW])''').allMatches(s).toList();
  if (dms.length == 2) {
    double deg(RegExpMatch m) {
      final v = int.parse(m[1]!) + int.parse(m[2]!) / 60 + (double.tryParse(m[3]!) ?? 0) / 3600;
      return 'SW'.contains(m[4]!) ? -v : v;
    }

    return _latLng(deg(dms[0]), deg(dms[1]));
  }
  return null;
}

LatLng? _latLng(double lat, double lng) => lat.abs() <= 90 && lng.abs() <= 180 ? LatLng(lat, lng) : null;

/// Đường dẫn rút gọn không chứa toạ độ, app không mở ra đọc được.
bool isShortMapLink(String text) => RegExp(r'(maps\.app\.goo\.gl|goo\.gl/maps)').hasMatch(text);
