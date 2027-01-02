import 'dart:math' as math;

/// Âm lịch Việt Nam (múi giờ 7), tính theo thuật toán của Hồ Ngọc Đức.
/// Chỉ dùng cho các năm 1900–2100.
typedef LunarDate = ({int day, int month, int year, bool leap});

int _jd(int d, int m, int y) {
  final a = (14 - m) ~/ 12, yy = y + 4800 - a, mm = m + 12 * a - 3;
  return d + (153 * mm + 2) ~/ 5 + 365 * yy + yy ~/ 4 - yy ~/ 100 + yy ~/ 400 - 32045;
}

DateTime _date(int jd) {
  final a = jd + 32044, b = (4 * a + 3) ~/ 146097, c = a - (b * 146097) ~/ 4;
  final d = (4 * c + 3) ~/ 1461, e = c - (1461 * d) ~/ 4, m = (5 * e + 2) ~/ 153;
  return DateTime(b * 100 + d - 4800 + m ~/ 10, m + 3 - 12 * (m ~/ 10), e - (153 * m + 2) ~/ 5 + 1);
}

/// Ngày có trăng mới thứ [k] kể từ 1/1/1900.
int _newMoon(int k) {
  const dr = math.pi / 180;
  final t = k / 1236.85, t2 = t * t, t3 = t2 * t;
  final jd1 = 2415020.75933 +
      29.53058868 * k +
      0.0001178 * t2 -
      0.000000155 * t3 +
      0.00033 * math.sin((166.56 + 132.87 * t - 0.009173 * t2) * dr);
  final m = 359.2242 + 29.10535608 * k - 0.0000333 * t2 - 0.00000347 * t3;
  final mpr = 306.0253 + 385.81691806 * k + 0.0107306 * t2 + 0.00001236 * t3;
  final f = 21.2964 + 390.67050646 * k - 0.0016528 * t2 - 0.00000239 * t3;
  final c1 = (0.1734 - 0.000393 * t) * math.sin(m * dr) +
      0.0021 * math.sin(2 * dr * m) -
      0.4068 * math.sin(mpr * dr) +
      0.0161 * math.sin(dr * 2 * mpr) -
      0.0004 * math.sin(dr * 3 * mpr) +
      0.0104 * math.sin(dr * 2 * f) -
      0.0051 * math.sin(dr * (m + mpr)) -
      0.0074 * math.sin(dr * (m - mpr)) +
      0.0004 * math.sin(dr * (2 * f + m)) -
      0.0004 * math.sin(dr * (2 * f - m)) -
      0.0006 * math.sin(dr * (2 * f + mpr)) +
      0.0010 * math.sin(dr * (2 * f - mpr)) +
      0.0005 * math.sin(dr * (2 * mpr + m));
  final delta = t < -11
      ? 0.001 + 0.000839 * t + 0.0002261 * t2 - 0.00000845 * t3 - 0.000000081 * t * t3
      : -0.000278 + 0.000265 * t + 0.000262 * t2;
  return (jd1 + c1 - delta + 0.5 + 7 / 24).floor();
}

/// Cung hoàng đạo của mặt trời lúc nửa đêm, 0–11.
int _sun(int jd) {
  const dr = math.pi / 180;
  final t = (jd - 2451545.5 - 7 / 24) / 36525, t2 = t * t;
  final m = 357.52910 + 35999.05030 * t - 0.0001559 * t2 - 0.00000048 * t * t2;
  final l0 = 280.46645 + 36000.76983 * t + 0.0003032 * t2;
  final dl = (1.914600 - 0.004817 * t - 0.000014 * t2) * math.sin(dr * m) +
      (0.019993 - 0.000101 * t) * math.sin(dr * 2 * m) +
      0.000290 * math.sin(dr * 3 * m);
  final l = (l0 + dl) * dr;
  return ((l - math.pi * 2 * (l / (math.pi * 2)).floor()) / math.pi * 6).floor();
}

/// Ngày bắt đầu tháng 11 âm của năm [y].
int _month11(int y) {
  final k = ((_jd(31, 12, y) - 2415021) / 29.530588853).floor();
  final nm = _newMoon(k);
  return _sun(nm) >= 9 ? _newMoon(k - 1) : nm;
}

int _leapOffset(int a11) {
  final k = ((a11 - 2415021.076998695) / 29.530588853 + 0.5).floor();
  var i = 1, arc = _sun(_newMoon(k + 1)), last = arc;
  do {
    last = arc;
    i++;
    arc = _sun(_newMoon(k + i));
  } while (arc != last && i < 14);
  return i - 1;
}

LunarDate toLunar(DateTime date) {
  final day = _jd(date.day, date.month, date.year);
  final k = ((day - 2415021.076998695) / 29.530588853).floor();
  var start = _newMoon(k + 1);
  if (start > day) start = _newMoon(k);
  var a11 = _month11(date.year), b11 = a11;
  int year;
  if (a11 >= start) {
    year = date.year;
    a11 = _month11(date.year - 1);
  } else {
    year = date.year + 1;
    b11 = _month11(date.year + 1);
  }
  final diff = (start - a11) ~/ 29;
  var month = diff + 11;
  var leap = false;
  if (b11 - a11 > 365) {
    final off = _leapOffset(a11);
    if (diff >= off) {
      month = diff + 10;
      leap = diff == off;
    }
  }
  if (month > 12) month -= 12;
  if (month >= 11 && diff < 4) year--;
  return (day: day - start + 1, month: month, year: year, leap: leap);
}

/// Ngày dương của ngày [day] tháng [month] âm, năm âm [year] (không tính tháng nhuận).
/// Null khi tháng đó không có ngày này, như ngày 30 của tháng thiếu.
DateTime? fromLunar(int day, int month, int year) {
  final a11 = _month11(month < 11 ? year - 1 : year), b11 = _month11(month < 11 ? year : year + 1);
  final k = (0.5 + (a11 - 2415021.076998695) / 29.530588853).floor();
  var off = month - 11;
  if (off < 0) off += 12;
  if (b11 - a11 > 365 && off >= _leapOffset(a11)) off++;
  final start = _newMoon(k + off);
  if (day < 1 || start + day - 1 >= _newMoon(k + off + 1)) return null;
  return _date(start + day - 1);
}

/// "Đinh Mùi" là năm 2027.
String lunarYearName(int year) {
  const can = ['Giáp', 'Ất', 'Bính', 'Đinh', 'Mậu', 'Kỷ', 'Canh', 'Tân', 'Nhâm', 'Quý'];
  const chi = ['Tý', 'Sửu', 'Dần', 'Mão', 'Thìn', 'Tỵ', 'Ngọ', 'Mùi', 'Thân', 'Dậu', 'Tuất', 'Hợi'];
  return '${can[(year + 6) % 10]} ${chi[(year + 8) % 12]}';
}
