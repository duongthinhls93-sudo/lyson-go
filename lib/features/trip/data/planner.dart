import 'dart:math' as math;
import '../../../core/services/language.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/open_hours.dart';
import '../../../core/utils/sun_times.dart';
import '../../booking/data/places.dart';
import '../../booking/data/sample_places.dart';
import 'trip_fit.dart';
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
      {Interest.culture, Interest.family},
      sightId: 'sight_nhatrungbay'),
  Activity('toi', 'Ngắm ruộng tỏi', 'Chụp ảnh từ lối đi, không bước vào ruộng.', 45,
      {Interest.culture, Interest.family, Interest.photo},
      sightId: 'sight_toi'),
  Activity('anvinh', 'Đình làng An Vĩnh', 'Nơi thờ tự: mặc kín đáo.', 45, {Interest.culture},
      sightId: 'sight_dinhanvinh'),
  Activity('amlinh', 'Âm Linh Tự', 'Nơi thờ tự: mặc kín đáo.', 45, {Interest.culture}, sightId: 'sight_amlinhtu'),
  Activity('chuaduc', 'Chùa Đục', 'Đi chậm. Vách đá có vết nứt: làm theo biển báo.', 45, {Interest.culture, Interest.nature},
      sightId: 'sight_chuaduc'),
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

/// Đủ thông tin để xếp lịch: giờ tàu đã chọn, ghép với giờ tạm tính, vẫn kịp tham quan.
bool canSchedule(TripPlan p) =>
    visitMinutes(p,
        arrive: minutesOf(p.out?.arrive ?? '') ?? assumedArrival,
        leave: minutesOf(p.back?.depart ?? '') ?? assumedDeparture) >=
    minVisitMinutes;

/// Cơ sở khách đã thêm vào chuyến, bỏ qua nơi không còn trong app.
List<Place> pickedPlaces(Iterable<String> ids, [String? category]) => [
      for (final id in ids)
        if (placeById(id) case final p? when category == null || p.category == category) p,
    ];

/// "Đã chọn: A, B. " để ghi vào lịch, rỗng nếu chưa chọn nơi nào.
String _chosen(Iterable<Place> places) => places.isEmpty
    ? ''
    : say('Đã chọn: ${places.map((p) => p.shownName).join(', ')}. ', 'Chosen: ${places.map((p) => p.shownName).join(', ')}. ');

/// Nơi thuê xe hợp với cách đi lại đã chọn: xe máy tính theo ngày, xe điện tính theo người.
Iterable<Place> _pickedRides(TripPlan p) {
  final other = p.vehicle == Vehicle.motorbike ? '/ người' : '/ ngày';
  return pickedPlaces(p.places, 'bike').where((x) => !x.priceRange.contains(other));
}

/// Quán đã chọn có mở vào giờ ăn. Chưa rõ giờ thì vẫn nhắc.
String _chosenFood(TripPlan p, int minute) => _chosen(pickedPlaces(p.places, 'eat').where((x) {
      final h = parseHours(x.hours);
      if (h == null) return true;
      return h.close > h.open ? minute >= h.open && minute < h.close : minute >= h.open || minute < h.close;
    }));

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
          ? PlanItem(assumedArrival - 45, 45, PlanKind.ferry, say('Tàu Sa Kỳ → Lý Sơn',
              'Ferry Sa Kỳ → Lý Sơn'), say('Chưa chọn chuyến, giờ tạm tính.',
              'No ferry chosen yet, the time is a guess.'))
          : PlanItem(minutesOf(leg.depart) ?? arrival - 45, arrival - (minutesOf(leg.depart) ?? arrival - 45),
              PlanKind.ferry, say('Tàu Sa Kỳ → Lý Sơn',
                  'Ferry Sa Kỳ → Lý Sơn'), say('${leg.boat}. Có mặt ở cảng trước 1 tiếng.',
                  '${leg.boat}. Be at the port 1 hour early.')));
      items.add(PlanItem(arrival, settleMinutes, PlanKind.port, [if (p.nights > 0) say('Nhận phòng',
          'Check in'), bike ? say('nhận xe',
          'pick up the motorbike') : say('gặp xe điện',
          'meet the electric cart')].join(', ').replaceFirstMapped(RegExp('^.'), (m) => m[0]!.toUpperCase()),
          _chosen([if (p.nights > 0) ...pickedPlaces(p.places, 'stay'), ..._pickedRides(p)]).trim()));
    }
    final start = first ? arrival + settleMinutes : dayStart;
    final end = last ? departure - portMinutes : 18 * 60 + 30;

    // Các mốc cố định trong ngày: ăn trưa, hoàng hôn, mua đặc sản.
    final fixed = <PlanItem>[];
    final dark = sunTimes(DateTime(p.start.year, p.start.month, p.start.day + d)).sunset;
    if (start <= 11 * 60 + 45 && end >= 12 * 60 + 45) {
      // Tàu về sớm thì ăn trưa ngắn lại, không lấn vào giờ ra cảng.
      fixed.add(PlanItem(11 * 60 + 45, math.min(90, end - (11 * 60 + 45)), PlanKind.meal, say('Ăn trưa, nghỉ ngơi',
          'Lunch and a rest'), _chosenFood(p, 12 * 60) + say('Hỏi giá trước khi gọi hải sản theo kg.',
          'Ask the price before you order seafood by the kilo.')));
    }
    if (needSunset) {
      final at = dark ~/ 5 * 5 - 45;
      if (at >= start && at + _sunset.minutes <= end) {
        needSunset = false;
        fixed.add(PlanItem(at, _sunset.minutes, PlanKind.activity, tr(_sunset.name), tr(_sunset.note), _sunset));
      }
    }
    if (last && !p.skipped.contains(_shopping.id)) {
      final at = end - _shopping.minutes;
      final free = fixed.every((f) => f.end <= at || f.start >= end);
      if (at >= start && free) {
        fixed.add(PlanItem(at, _shopping.minutes, PlanKind.activity, tr(_shopping.name), tr(_shopping.note), _shopping));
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
        items.add(PlanItem(cursor, next.minutes, PlanKind.activity, tr(next.name), tr(next.note), next));
        cursor += next.minutes + 15;
        placed++;
      }
      if (placed == 0 && until - cursor >= 90) {
        items.add(PlanItem(cursor, until - cursor, PlanKind.free, say('Thời gian tự do',
            'Free time'), say('Nghỉ ngơi, tắm biển hoặc đi lại nơi bạn thích.',
            'Rest, swim or go back to a place you like.')));
      }
      if (stop != null) {
        items.add(stop);
        cursor = stop.end + (stop.kind == PlanKind.activity ? 15 : 0);
      }
    }

    if (last) {
      final leg = p.back;
      if (departure - portMinutes >= (first ? arrival : 0)) {
        items.add(PlanItem(departure - portMinutes, portMinutes, PlanKind.port, bike ? say('Trả xe, có mặt ở cảng Bến Đình',
            'Return the motorbike, be at Bến Đình port') : say('Có mặt ở cảng Bến Đình',
            'Be at Bến Đình port')));
      }
      items.add(leg == null
          ? PlanItem(assumedDeparture, 45, PlanKind.ferry, say('Tàu Lý Sơn → Sa Kỳ',
              'Ferry Lý Sơn → Sa Kỳ'), say('Chưa chọn chuyến, giờ tạm tính.',
              'No ferry chosen yet, the time is a guess.'))
          : PlanItem(departure, (minutesOf(leg.arrive) ?? departure + 45) - departure, PlanKind.ferry,
              say('Tàu Lý Sơn → Sa Kỳ', 'Ferry Lý Sơn → Sa Kỳ'), leg.boat));
    } else {
      items.add(PlanItem(18 * 60 + 30, 90, PlanKind.meal, say('Ăn tối',
          'Dinner'), _chosenFood(p, 18 * 60 + 30) + say('Hỏi giá trước khi gọi hải sản theo kg.',
          'Ask the price before you order seafood by the kilo.')));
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
  // Đã chọn nơi cụ thể thì tính theo giá nơi đó. Nơi đó chưa có giá thì để "chưa có giá".
  final mine = pickedPlaces(p.places);
  Iterable<Place> of(String category, String unit) {
    final picked = mine.where((x) => x.category == category && (!x.hasPrice || x.priceRange.contains(unit))).toList();
    return picked.isNotEmpty ? picked : allPlaces.where((x) => x.category == category && x.priceRange.contains(unit));
  }
  final goesDaoBe = buildSchedule(p).any((day) => day.any((i) => i.activity?.id == _daoBe.id));
  final food = p.foodPerDay;
  return [
    CostLine(say('Vé tàu khứ hồi',
        'Return ferry tickets'), say('$n khách',
        '$n ${n == 1 ? 'person' : 'people'}'), out == null || back == null
        ? null
        : (low: (out.low + back.low) * n, high: (out.high + back.high) * n)),
    if (p.nights > 0)
      CostLine(say('Lưu trú',
          'Stay'), say('${p.nights} đêm, $pairs phòng (2 người một phòng)',
          '${p.nights} ${p.nights == 1 ? 'night' : 'nights'}, $pairs ${pairs == 1 ? 'room' : 'rooms'} (2 people per room)'),
          _times(_span(of('stay', '/ đêm')), p.nights * pairs)),
    if (p.vehicle == Vehicle.motorbike)
      CostLine(say('Thuê xe máy',
          'Motorbike rental'), say('$pairs xe, ${p.days} ngày',
          '$pairs ${pairs == 1 ? 'motorbike' : 'motorbikes'}, ${p.days} ${p.days == 1 ? 'day' : 'days'}'), _times(_span(of('bike', '/ ngày')), pairs * p.days))
    else
      CostLine(say('Xe điện',
          'Electric cart'), say('$n khách, một vòng đảo',
          '$n ${n == 1 ? 'person' : 'people'}, once around the island'), _times(_span(of('bike', '/ người')), n)),
    if (goesDaoBe)
      CostLine(say('Đi Đảo Bé', 'Trip to Đảo Bé'), say('$n khách', '$n ${n == 1 ? 'person' : 'people'}'),
          _times(_span(allPlaces.where((x) => x.id == 't1')), n)),
    // Tour khách tự chọn thêm. Tour Đảo Bé đã tính ở trên.
    for (final t in pickedPlaces(p.places, 'tour'))
      if (!(t.id == 't1' && goesDaoBe))
        CostLine(t.shownName, say('$n khách', '$n ${n == 1 ? 'person' : 'people'}'),
            t.priceRange.contains('/ người') ? _times(_span([t]), n) : null),
    CostLine(say('Ăn uống',
        'Food'), food == null ? say('Chưa nhập tiền ăn',
        'Food budget not entered') : say('${vnd(food)} mỗi người mỗi ngày',
        '${vnd(food)} per person per day'),
        food == null ? null : (low: food * n * p.days, high: food * n * p.days)),
  ];
}

({int low, int high}) totalOf(List<CostLine> lines) => (
      low: lines.fold(0, (s, l) => s + (l.amount?.low ?? 0)),
      high: lines.fold(0, (s, l) => s + (l.amount?.high ?? 0)),
    );
