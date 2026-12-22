/// 1410000 → "1.410.000đ".
String vnd(int amount) => '${amount.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => '.')}đ';

/// Khoảng giá, gộp lại khi hai đầu bằng nhau.
String vndRange(int low, int high) => low == high ? vnd(low) : '${vnd(low)} – ${vnd(high)}';

/// Số tiền đầu và cuối trong chuỗi giá như "80.000 – 150.000đ / ngày".
/// Null nếu chưa có giá.
({int low, int high})? priceRangeOf(String text) {
  if (text.startsWith('[')) return null;
  final found = [
    for (final m in RegExp(r'\d{1,3}(?:\.\d{3})+').allMatches(text)) int.parse(m[0]!.replaceAll('.', '')),
  ];
  return found.isEmpty ? null : (low: found.first, high: found.last);
}

/// Số tiền khách gõ bằng lời: "2 triệu", "1,5 triệu", "400k", "400.000 đồng".
int? moneyIn(String text) {
  final t = text.toLowerCase();
  final full = RegExp(r'\d{1,3}(?:[.,]\d{3})+').firstMatch(t);
  if (full != null) return int.parse(full[0]!.replaceAll(RegExp('[.,]'), ''));
  final m = RegExp(r'(\d+(?:[.,]\d+)?)\s*(triệu|trieu|tr|nghìn|nghin|ngàn|ngan|k)(?![\p{L}])', unicode: true).firstMatch(t);
  if (m != null) {
    final unit = m[2]!.startsWith('tr') ? 1000000 : 1000;
    return (double.parse(m[1]!.replaceAll(',', '.')) * unit).round();
  }
  final plain = RegExp(r'\d{5,9}').firstMatch(t);
  return plain == null ? null : int.parse(plain[0]!);
}
