import 'package:flutter_test/flutter_test.dart';
import 'package:lyson_go/core/utils/lunar.dart';

void main() {
  test('mùng 1 Tết các năm đã biết', () {
    for (final (year, month, day, name) in [
      (2020, 1, 25, 'Canh Tý'), (2021, 2, 12, 'Tân Sửu'), (2022, 2, 1, 'Nhâm Dần'), (2023, 1, 22, 'Quý Mão'),
      (2024, 2, 10, 'Giáp Thìn'), //
      (2025, 1, 29, 'Ất Tỵ'), (2026, 2, 17, 'Bính Ngọ'), (2027, 2, 6, 'Đinh Mùi'), (2028, 1, 26, 'Mậu Thân'),
      (2030, 2, 2, 'Canh Tuất'),
      // Các năm lịch Việt Nam lệch lịch Trung Quốc.
      (1985, 1, 21, 'Ất Sửu'), (2007, 2, 17, 'Đinh Hợi'),
    ]) {
      expect(fromLunar(1, 1, year), DateTime(year, month, day));
      expect(lunarYearName(year), name);
    }
  });

  test('đổi qua đổi lại ra đúng ngày cũ, kể cả năm nhuận', () {
    for (var d = DateTime(2024); d.isBefore(DateTime(2032)); d = DateTime(d.year, d.month, d.day + 1)) {
      final l = toLunar(d);
      if (!l.leap) expect(fromLunar(l.day, l.month, l.year), d, reason: '$d');
    }
  });

  test('ngày rằm, tháng nhuận, ngày không có', () {
    expect(toLunar(DateTime(2024, 9, 17)), (day: 15, month: 8, year: 2024, leap: false));
    expect(toLunar(DateTime(2025, 7, 25)), (day: 1, month: 6, year: 2025, leap: true));
    expect(toLunar(DateTime(2027, 2, 5)).month, 12);
    expect([for (var m = 1; m <= 12; m++) fromLunar(30, m, 2027)], contains(null));
  });
}
