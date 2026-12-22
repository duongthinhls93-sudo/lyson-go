/// "07:00 – 21:00", "7h-21h30" hoặc "24/24" → số phút trong ngày lúc mở và đóng.
({int open, int close})? parseHours(String hours) {
  final s = hours.trim();
  if (RegExp(r'^24\s*/\s*24').hasMatch(s)) return (open: 0, close: 24 * 60);
  final m = RegExp(r'^(\d{1,2})(?:[:hg](\d{2})?)?\s*[-–—]\s*(\d{1,2})(?:[:hg](\d{2})?)?$', caseSensitive: false)
      .firstMatch(s);
  if (m == null) return null;
  int at(int h, int min) => int.parse(m[h]!) * 60 + int.parse(m[min] ?? '0');
  final open = at(1, 2), close = at(3, 4);
  if (open >= 24 * 60 || close > 24 * 60 || open == close) return null;
  return (open: open, close: close);
}

/// Đang mở cửa không, tính theo giờ Việt Nam. Null nếu không đọc được giờ.
bool? isOpenAt(String hours, [DateTime? now]) {
  final h = parseHours(hours);
  if (h == null) return null;
  final vn = (now ?? DateTime.now()).toUtc().add(const Duration(hours: 7));
  final t = vn.hour * 60 + vn.minute;
  // Đóng sau nửa đêm, ví dụ 18:00 – 02:00.
  return h.close > h.open ? t >= h.open && t < h.close : t >= h.open || t < h.close;
}
