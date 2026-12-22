import '../../../core/utils/money.dart';
import '../../../core/utils/sun_times.dart';
import '../../booking/data/sample_places.dart';
import 'trip_plan.dart';

/// Một hoạt động app có thể xếp vào lịch.
class Activity {
  final String id;
  final String name;
  final String note;
  final int minutes;
  final Set<Interest> interests;

  /// Trang điểm đến có ảnh và lưu ý, nếu có.
  final String? sightId;

  const Activity(this.id, this.name, this.note, this.minutes, this.interests, {this.sightId});
}

const _sunset = Activity(
  'tovo',
  'Ngắm hoàng hôn ở Cổng Tò Vò',
  'Đá trơn và sắc, giữ khoảng cách với mép sóng.',
  60,
  {Interest.photo, Interest.nature},
  sightId: 'sight_tovo',
);

const _daoBe = Activity(
  'daobe',
  'Đảo Bé: tắm biển, ngắm san hô',
  'Ca nô phụ thuộc thời tiết. Hỏi giờ chạy ở cảng từ hôm trước.',
  240,
  {Interest.sea, Interest.photo},
  sightId: 'sight_daobe',
);

const _shopping = Activity('dacsan', 'Mua tỏi và đặc sản', 'Hỏi rõ giá theo kg trước khi mua.', 30, {});

/// Xếp theo thứ tự nên đi khi khách không chọn sở thích.
const _pool = [
  Activity('chuahang', 'Chùa Hang', 'Nơi thờ tự: mặc kín đáo, giữ yên lặng.', 60,
      {Interest.culture, Interest.nature, Interest.photo},
      sightId: 'sight_chuahang'),
  Activity('hangcau', 'Hang Câu', 'Đi giày bám tốt.', 45, {Interest.nature, Interest.photo, Interest.sea},
      sightId: 'sight_hangcau'),
  Activity('thoiloi', 'Đỉnh Thới Lới', 'Đường dốc, nhiều khúc cua. Mang nước và mũ.', 60,
      {Interest.nature, Interest.photo},
      sightId: 'sight_thoiloi'),
  Activity('hoangsa', 'Nhà trưng bày Hải đội Hoàng Sa', 'Hỏi giờ mở cửa trước khi đến.', 60,
      {Interest.culture, Interest.family}),
  Activity('toi', 'Ngắm ruộng tỏi', 'Chụp ảnh từ lối đi, không bước vào ruộng.', 45,
      {Interest.culture, Interest.family, Interest.photo},
      sightId: 'sight_toi'),
  Activity('anvinh', 'Đình làng An Vĩnh', 'Nơi thờ tự: mặc kín đáo.', 45, {Interest.culture}),
  Activity('amlinh', 'Âm Linh Tự', 'Nơi thờ tự: mặc kín đáo.', 45, {Interest.culture}),
  Activity('chuaduc', 'Chùa Đục', 'Chùa nằm trên vách núi, đi chậm.', 45, {Interest.culture, Interest.nature}),
];

final activities = {
  for (final a in [_sunset, _daoBe, _shopping, ..._pool]) a.id: a,
};

enum PlanKind { ferry, port, meal, activity, free }

class PlanItem {
  final int start;
  final int minutes;
  final PlanKind kind;
  final String title;
  final String note;
  final Activity? activity;

  const PlanItem(this.start, this.minutes, this.kind, this.title, [this.note = '', this.activity]);
  int get end => start + minutes;
}

/// Giờ tạm tính khi khách chưa chọn chuyến tàu.
const assumedArrival = 10 * 60;
const assumedDeparture = 15 * 60;

/// Xếp lịch từng ngày theo giờ tàu, giờ mặt trời lặn và sở thích.
/// Cùng một chuyến đi luôn cho cùng một lịch, nên đổi tàu là lịch tự xếp lại.
List<List<PlanItem>> buildSchedule(TripPlan p) {
  final arrival = minutesOf(p.out?.arrive ?? '') ?? assumedArrival;
  final departure = minutesOf(p.back?.depart ?? '') ?? assumedDeparture;
  final left = [
    if (!p.skipped.contains(_daoBe.id)) _daoBe,
    ..._pool.where((a) => !p.skipped.contains(a.id)),
  ];
  int score(Activity a) => a.interests.intersection(p.interests).length;
  var needSunset = !p.skipped.contains(_sunset.id);

  final bike = p.vehicle == Vehicle.motorbike;

  final result = <List<PlanItem>>[];
  for (var d = 0; d < p.days; d++) {
    final first = d == 0, last = d == p.days - 1;
    final items = <PlanItem>[];
    if (first) {
      final leg = p.out;
      items.add(leg == null
          ? const PlanItem(assumedArrival - 45, 45, PlanKind.ferry, 'Tàu Sa Kỳ → Lý Sơn', 'Chưa chọn chuyến, giờ tạm tính.')
          : PlanItem(minutesOf(leg.depart) ?? arrival - 45, arrival - (minutesOf(leg.depart) ?? arrival - 45),
              PlanKind.ferry, 'Tàu Sa Kỳ → Lý Sơn', '${leg.boat}. Có mặt ở cảng trước 1 tiếng.'));
      items.add(PlanItem(arrival, 45, PlanKind.port, [if (p.nights > 0) 'Nhận phòng', bike ? 'nhận xe' : 'gặp xe điện'].join(', ').replaceFirstMapped(RegExp('^.'), (m) => m[0]!.toUpperCase())));
    }
    final start = first ? arrival + 45 : 7 * 60 + 30;
    final end = last ? departure - 60 : 18 * 60 + 30;

    // Các mốc cố định trong ngày: ăn trưa, hoàng hôn, mua đặc sản.
    final fixed = <PlanItem>[];
    final dark = sunTimes(DateTime(p.start.year, p.start.month, p.start.day + d)).sunset;
    if (start <= 11 * 60 + 45 && end >= 12 * 60 + 45) {
      fixed.add(const PlanItem(11 * 60 + 45, 90, PlanKind.meal, 'Ăn trưa, nghỉ ngơi', 'Hỏi giá trước khi gọi hải sản theo kg.'));
    }
    if (needSunset) {
      final at = dark ~/ 5 * 5 - 45;
      if (at >= start && at + _sunset.minutes <= end) {
        needSunset = false;
        fixed.add(PlanItem(at, _sunset.minutes, PlanKind.activity, _sunset.name, _sunset.note, _sunset));
      }
    }
    if (last && !p.skipped.contains(_shopping.id)) {
      final at = end - _shopping.minutes;
      final free = fixed.every((f) => f.end <= at || f.start >= end);
      if (at >= start && free) {
        fixed.add(PlanItem(at, _shopping.minutes, PlanKind.activity, _shopping.name, _shopping.note, _shopping));
      }
    }
    fixed.sort((a, b) => a.start.compareTo(b.start));

    var cursor = start;
    for (final stop in [...fixed, null]) {
      final until = stop?.start ?? end;
      var placed = 0;
      // Mỗi buổi tối đa ba nơi, chừa 15 phút di chuyển giữa các nơi.
      while (placed < 3) {
        final fits = left.where((a) {
          // Trời tối thì không ra hang, bờ đá hay đường núi.
          if (cursor + a.minutes > until || cursor + a.minutes > dark) return false;
          return a.id != _daoBe.id || cursor <= 8 * 60 + 30;
        }).toList();
        if (fits.isEmpty) break;
        // Ra Đảo Bé chỉ hợp buổi sáng, nên có buổi sáng trống là ưu tiên.
        final wantsSea = p.interests.isEmpty || score(_daoBe) > 0;
        final next = fits.contains(_daoBe) && wantsSea
            ? _daoBe
            : fits.reduce((a, b) => score(b) > score(a) ? b : a);
        left.remove(next);
        items.add(PlanItem(cursor, next.minutes, PlanKind.activity, next.name, next.note, next));
        cursor += next.minutes + 15;
        placed++;
      }
      if (placed == 0 && until - cursor >= 90) {
        items.add(PlanItem(cursor, until - cursor, PlanKind.free, 'Thời gian tự do', 'Nghỉ ngơi, tắm biển hoặc đi lại nơi bạn thích.'));
      }
      if (stop != null) {
        items.add(stop);
        cursor = stop.end + (stop.kind == PlanKind.activity ? 15 : 0);
      }
    }

    if (last) {
      final leg = p.back;
      if (departure - 60 >= (first ? arrival : 0)) {
        items.add(PlanItem(departure - 60, 60, PlanKind.port, bike ? 'Trả xe, có mặt ở cảng Bến Đình' : 'Có mặt ở cảng Bến Đình'));
      }
      items.add(leg == null
          ? const PlanItem(assumedDeparture, 45, PlanKind.ferry, 'Tàu Lý Sơn → Sa Kỳ', 'Chưa chọn chuyến, giờ tạm tính.')
          : PlanItem(departure, (minutesOf(leg.arrive) ?? departure + 45) - departure, PlanKind.ferry,
              'Tàu Lý Sơn → Sa Kỳ', leg.boat));
    } else {
      items.add(const PlanItem(18 * 60 + 30, 90, PlanKind.meal, 'Ăn tối', 'Hỏi giá trước khi gọi hải sản theo kg.'));
    }
    result.add(items);
  }
  return result;
}

class CostLine {
  final String label;
  final String detail;

  /// Null khi chưa có giá: vẫn hiện dòng này để khách biết là chưa tính.
  final ({int low, int high})? amount;
  const CostLine(this.label, this.detail, this.amount);
}

({int low, int high})? _span(Iterable<Place> places) {
  final prices = [for (final p in places) priceRangeOf(p.priceRange)].nonNulls.toList();
  if (prices.isEmpty) return null;
  return (
    low: prices.map((r) => r.low).reduce((a, b) => a < b ? a : b),
    high: prices.map((r) => r.high).reduce((a, b) => a > b ? a : b),
  );
}

({int low, int high})? _times(({int low, int high})? r, int n) => r == null ? null : (low: r.low * n, high: r.high * n);

/// Dự tính chi phí cả nhóm từ giá có trong app. Không tự đoán khoản chưa có giá.
/// [ferryPrice] là giá vé trong lịch cảng, dùng khi khách chưa chọn chuyến.
List<CostLine> estimateCost(TripPlan p, {String? ferryPrice}) {
  final n = p.people;
  final pairs = (n + 1) ~/ 2;
  final out = priceRangeOf(p.out?.price ?? '') ?? priceRangeOf(ferryPrice ?? '');
  final back = priceRangeOf(p.back?.price ?? '') ?? priceRangeOf(ferryPrice ?? '');
  Iterable<Place> of(String category, String unit) =>
      samplePlaces.where((x) => x.category == category && x.priceRange.contains(unit));
  final goesDaoBe = buildSchedule(p).any((day) => day.any((i) => i.activity?.id == _daoBe.id));
  final food = p.foodPerDay;
  return [
    CostLine('Vé tàu khứ hồi', '$n khách', out == null || back == null
        ? null
        : (low: (out.low + back.low) * n, high: (out.high + back.high) * n)),
    if (p.nights > 0)
      CostLine('Lưu trú', '${p.nights} đêm, $pairs phòng (2 người một phòng)',
          _times(_span(of('stay', '/ đêm')), p.nights * pairs)),
    if (p.vehicle == Vehicle.motorbike)
      CostLine('Thuê xe máy', '$pairs xe, ${p.days} ngày', _times(_span(of('bike', '/ ngày')), pairs * p.days))
    else
      CostLine('Xe điện', '$n khách, một vòng đảo', _times(_span(of('bike', '/ người')), n)),
    if (goesDaoBe)
      CostLine('Đi Đảo Bé', '$n khách',
          _times(_span(samplePlaces.where((x) => x.id == 't1')), n)),
    CostLine('Ăn uống', food == null ? 'Chưa nhập tiền ăn' : '${vnd(food)} mỗi người mỗi ngày',
        food == null ? null : (low: food * n * p.days, high: food * n * p.days)),
  ];
}

({int low, int high}) totalOf(List<CostLine> lines) => (
      low: lines.fold(0, (s, l) => s + (l.amount?.low ?? 0)),
      high: lines.fold(0, (s, l) => s + (l.amount?.high ?? 0)),
    );
