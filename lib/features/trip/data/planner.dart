import 'dart:math' as math;
import '../../../core/services/language.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/open_hours.dart';
import '../../../core/utils/sun_times.dart';
import '../../booking/data/places.dart';
import '../../booking/data/sample_places.dart';
import '../../booking/data/ferry_service.dart';
import 'trip_fit.dart';
import 'trip_plan.dart';
import 'trip_stay.dart';

export '../../booking/data/places.dart' show pickedPlaces;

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

/// Khách ngủ lại ở Đảo Bé: cùng hoạt động trên nhưng không tính ca nô.
const _daoBeStay = Activity(
  'daobe',
  'Đảo Bé: tắm biển, ngắm san hô',
  'Chỉ tắm khi biển êm. Hỏi người dân chỗ nước sâu.',
  150,
  {Interest.sea, Interest.photo},
  sightId: 'sight_daobe',
);

/// Các nơi khác trên Đảo Bé, chỉ xếp khi khách ngủ lại đó.
const _smallPool = [
  Activity('hondun', 'Hòn Đụn', 'Đá núi lửa vụn và dễ trượt: đi giày kín, đừng đứng sát mép.', 45,
      {Interest.nature, Interest.photo},
      sightId: 'sight_hondun'),
  Activity('bichhoa', 'Làng bích họa An Bình', 'Tranh trên tường nhà dân: không vào sân khi chưa hỏi.', 45,
      {Interest.culture, Interest.photo},
      sightId: 'sight_bichhoa'),
  Activity('baisau', 'Bãi Sau', 'Chỉ tắm khi biển êm, không bơi một mình.', 90, {Interest.sea, Interest.nature},
      sightId: 'sight_baisau'),
];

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
  for (final a in [_sunset, _daoBe, _shopping, ..._pool, ..._smallPool]) a.id: a,
};

enum PlanKind { ferry, port, stay, boat, meal, activity, free }

class PlanItem {
  final int start;
  final int minutes;
  final PlanKind kind;
  final String title;
  final String note;
  final Activity? activity;

  /// Tin tàu làm việc này có thể không thực hiện được, hiện chữ đỏ. Rỗng nếu không có gì.
  final String alert;

  /// Tên nơi và một dòng ngắn cho dòng thời gian, khi [title] và [note] dài. Null thì dùng hai chữ đó.
  final ({String title, String sub})? brief;

  const PlanItem(this.start, this.minutes, this.kind, this.title,
      [this.note = '', this.activity, this.alert = '', this.brief]);
  int get end => start + minutes;

  /// Việc này có đoạn đi ca nô giữa hai đảo.
  bool get byBoat => kind == PlanKind.boat || identical(activity, _daoBe);

  PlanItem withAlert(String text) => PlanItem(start, minutes, kind, title, note, activity, text, brief);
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

/// "Đã chọn: A, B. " để ghi vào lịch, rỗng nếu chưa chọn nơi nào.
String _chosen(Iterable<Place> places) => places.isEmpty
    ? ''
    : say('Đã chọn: ${places.map((p) => p.shownName).join(', ')}. ', 'Chosen: ${places.map((p) => p.shownName).join(', ')}. ');

/// Nơi thuê xe hợp với cách đi lại đã chọn: xe máy tính theo ngày, xe điện tính theo người.
Iterable<Place> _pickedRides(TripPlan p) {
  final other = p.vehicle == Vehicle.motorbike ? '/ người' : '/ ngày';
  return pickedPlaces(p.places, 'bike').where((x) => !x.priceRange.contains(other));
}

/// Quán đã chọn trên đảo khách đang ở, có mở vào giờ ăn. Chưa rõ giờ thì vẫn nhắc.
String _chosenFood(TripPlan p, int minute, {required bool small}) => _chosen(pickedPlaces(p.places, 'eat').where((x) {
      if (placeOnSmallIsland(x) != small) return false;
      final h = parseHours(x.hours);
      if (h == null) return true;
      return h.close > h.open ? minute >= h.open && minute < h.close : minute >= h.open || minute < h.close;
    }));

({String title, String sub}) _pier(String sub) => (title: say('Cảng Bến Đình', 'Bến Đình port'), sub: sub);

String _upperFirst(String s) => s.replaceFirstMapped(RegExp('^.'), (m) => m[0]!.toUpperCase());

/// Lịch từng ngày, và những ngày khách cần xe trên Đảo Lớn.
typedef _Schedule = ({List<List<PlanItem>> days, int rideDays});

/// Xếp lịch từng ngày theo giờ tàu, chỗ ngủ, giờ mặt trời lặn và sở thích.
/// Cùng một chuyến đi luôn cho cùng một lịch, nên đổi tàu là lịch tự xếp lại.
List<List<PlanItem>> buildSchedule(TripPlan p) => _build(p).days;

/// Lịch để hiện cho khách: rỗng khi giờ tàu chưa ổn, có ghi rõ chuyến nào đang vướng tin của cảng.
/// Trang Chuyến đi và thẻ Lịch hôm nay cùng lấy ở đây.
List<List<PlanItem>> scheduleFor(TripPlan p, FerrySchedule? s, DateTime now) {
  if (!canSchedule(p) || (tripProblem(p, s, now)?.wrongTimes ?? false)) return const [];
  final today = isoDate(now);
  return [
    for (final (d, items) in buildSchedule(p).indexed)
      () {
        final date = DateTime(p.start.year, p.start.month, p.start.day + d), iso = isoDate(date);
        final stop = s?.stopOn(iso, today: today) ?? FerryStop.none;
        final boat = switch (stop) {
          FerryStop.none => '',
          _ when iso.compareTo(today) < 0 => '',
          _ => say('Cảng đang báo ngừng tàu. Ca nô có thể cũng nghỉ, hỏi ở bến trước.',
              'The port says ferries have stopped. This boat may have stopped too, so ask at the pier first.'),
        };
        return [
          for (final i in items)
            if (i.kind == PlanKind.ferry)
              i.withAlert(legAlert(legState(p, s, now, outbound: d == 0 && i == items.first)))
            else
              i.byBoat && boat.isNotEmpty ? i.withAlert(boat) : i,
        ];
      }(),
  ];
}

_Schedule _build(TripPlan p) {
  final arrival = minutesOf(p.out?.arrive ?? '') ?? assumedArrival;
  final departure = minutesOf(p.back?.depart ?? '') ?? assumedDeparture;
  final nights = nightsOnSmallIsland(p);
  bool small(int night) => night >= 0 && night < nights.length && nights[night];
  final sleepsSmall = nights.contains(true);

  // Quán ăn, tour đã chọn trên Đảo Bé: bỏ hoạt động vui chơi thì vẫn phải sang đó.
  final visits = visitsOnSmallIsland(p);
  final wantsBeach = !p.skipped.contains(_daoBe.id);
  final left = [
    if (!sleepsSmall && (wantsBeach || visits.isNotEmpty)) _daoBe,
    ..._pool.where((a) => !p.skipped.contains(a.id)),
  ];
  final leftSmall = [
    if (wantsBeach || visits.any((v) => v.category == 'tour')) _daoBeStay,
    ..._smallPool.where((a) => !p.skipped.contains(a.id)),
  ];
  int score(Activity a) => a.interests.intersection(p.interests).length;
  var needSunset = !p.skipped.contains(_sunset.id);

  final bike = p.vehicle == Vehicle.motorbike;
  final ride = bike ? say('nhận xe', 'pick up the motorbike') : say('gặp xe điện', 'meet the electric cart');
  final rideNames = _chosen(_pickedRides(p)).trim();
  var rideDays = 0;

  /// Một hoạt động, hoặc chặng sang Đảo Bé còn cần dù khách đã bỏ phần vui chơi.
  PlanItem visit(int at, Activity a) {
    if (a.id != _daoBe.id) return PlanItem(at, a.minutes, PlanKind.activity, tr(a.name), tr(a.note), a);
    final names = _chosen(visits.where((v) => v.category != 'eat' || !sleepsSmall));
    if (wantsBeach) return PlanItem(at, a.minutes, PlanKind.activity, tr(a.name), '$names${tr(a.note)}', a);
    return sleepsSmall
        ? PlanItem(at, a.minutes, PlanKind.activity, say('Nơi bạn đã chọn ở Đảo Bé', 'Places you chose on Đảo Bé'), names.trim())
        : PlanItem(at, a.minutes, PlanKind.boat, say('Sang Đảo Bé, về trong buổi sáng', 'Trip to Đảo Bé and back'),
            '$names${tr(a.note)}');
  }

  PlanItem checkIn(int at, {required bool onSmall}) {
    final time = checkInOf(p, small: onSmall), stays = staysOn(p, small: onSmall);
    return PlanItem(
        at,
        checkInMinutes,
        PlanKind.stay,
        onSmall ? say('Nhận phòng ở Đảo Bé', 'Check in on Đảo Bé') : say('Nhận phòng', 'Check in'),
        _chosen(stays) +
            (time.known
                ? say('Nơi ở nhận khách từ ${clock(time.at)}.', 'Check-in starts at ${clock(time.at)}.')
                : say('Giờ tạm tính, gọi hỏi lại nơi ở.', 'This time is a guess. Call to ask.')),
        null,
        '',
        (
          title: say('Nhận phòng', 'Check in'),
          sub: stays.isNotEmpty
              ? stays.map((s) => s.shownName).join(', ')
              : onSmall
                  ? say('Chỗ ở trên Đảo Bé', 'Your stay on Đảo Bé')
                  : say('Chỗ ở trên Đảo Lớn', 'Your stay on the main island'),
        ));
  }

  final result = <List<PlanItem>>[];
  for (var d = 0; d < p.days; d++) {
    final first = d == 0, last = d == p.days - 1;
    final wokeSmall = small(d - 1), onSmall = small(d);
    final items = <PlanItem>[];
    final end = last ? departure - portMinutes : 18 * 60 + 30;
    var start = first ? arrival + settleMinutes : dayStart;
    var hasRide = !wokeSmall && !onSmall;

    // Tối nay ngủ ở chỗ mới: phải nhận phòng, nhưng không sớm hơn giờ nơi ở nhận khách.
    final newStay = !last && (first || wokeSmall != onSmall);
    final opens = checkInOf(p, small: onSmall).at;

    if (first) {
      final leg = p.out;
      items.add(leg == null
          ? PlanItem(assumedArrival - 45, 45, PlanKind.ferry, say('Tàu Sa Kỳ – Lý Sơn',
              'Ferry Sa Kỳ – Lý Sơn'), say('Chưa chọn chuyến, giờ tạm tính.',
              'No ferry chosen yet, the time is a guess.'))
          : PlanItem(minutesOf(leg.depart) ?? arrival - 45, arrival - (minutesOf(leg.depart) ?? arrival - 45),
              PlanKind.ferry, say('Tàu Sa Kỳ – Lý Sơn',
                  'Ferry Sa Kỳ – Lý Sơn'), say('${leg.boat}. Có mặt ở cảng trước 1 tiếng.',
                  '${leg.boat}. Be at the port 1 hour early.')));
      if (onSmall) {
        items.add(PlanItem(arrival, settleMinutes, PlanKind.port, say('Xuống tàu, ra bến ca nô', 'Get off and find the boat to Đảo Bé'),
            say('Hỏi giờ ca nô và giá vé ngay tại bến.', 'Ask at the pier for the boat times and fare.'), null, '', _pier(
                say('Đến Đảo Lớn, ra bến ca nô', 'Arrive, then find the boat to Đảo Bé'))));
      } else {
        // Tới sớm hơn giờ nhận phòng thì chỉ gửi đồ, nhận phòng xếp sau.
        final early = newStay && arrival + 15 < opens;
        final jobs = [
          if (early) say('gửi hành lý', 'drop your bags') else if (newStay) say('nhận phòng', 'check in'),
          ride,
        ].join(', ');
        items.add(PlanItem(
            arrival,
            settleMinutes,
            PlanKind.port,
            _upperFirst(jobs),
            [
              if (newStay && !early) _chosen(staysOn(p, small: false)).trim(),
              rideNames,
              if (early)
                say('Chưa tới giờ nhận phòng, gọi nơi ở hỏi gửi đồ trước.', 'It is too early to check in. Call to ask about leaving your bags.'),
            ].where((t) => t.isNotEmpty).join(' '),
            null,
            '',
            _pier(say('Đến Đảo Lớn, $jobs', 'Arrive, $jobs'))));
      }
    }

    if (wokeSmall != onSmall) {
      final planned = last ? math.min(start, end - boatMinutes) : start;
      final at = boatStart(planned, onSmall ? boatsOut : boatsBack, latest: last ? end - boatMinutes : null);
      final early = newStay && at + boatMinutes + 15 < opens;
      final bags = early
          ? say(' Chưa tới giờ nhận phòng, gọi nơi ở hỏi gửi đồ trước.', ' It will be too early to check in. Call to ask about leaving your bags.')
          : '';
      if (onSmall) {
        items.add(PlanItem(
            at,
            boatMinutes,
            PlanKind.boat,
            first
                ? say('Ca nô sang Đảo Bé', 'Boat to Đảo Bé')
                : bike
                    ? say('Trả phòng, trả xe, ca nô sang Đảo Bé', 'Check out, return the motorbike, boat to Đảo Bé')
                    : say('Trả phòng, ca nô sang Đảo Bé', 'Check out, boat to Đảo Bé'),
            (boatTimesText == null
                    ? say('Đi khoảng 30 phút. Giờ app tạm tính, hỏi lại ở cảng Bến Đình. Biển động thì ca nô nghỉ.',
                        'About 30 minutes. The time is a guess, so ask at Bến Đình port. Boats stop when the sea is rough.')
                    : say('Đi khoảng 30 phút. $boatTimesText Hỏi lại ở cảng Bến Đình. Biển động thì ca nô nghỉ.',
                        'About 30 minutes. $boatTimesText Check at Bến Đình port. Boats stop when the sea is rough.')) +
                bags));
      } else {
        items.add(PlanItem(at, boatMinutes, PlanKind.boat, say('Trả phòng, ca nô về Đảo Lớn', 'Check out, boat to the main island'),
            boatTimesText == null
                ? say('Giờ app tạm tính, hỏi chủ nhà giờ ca nô từ hôm trước. Biển động thì ca nô nghỉ.',
                    'The time is a guess, so ask your host the day before. Boats stop when the sea is rough.')
                : say('$boatTimesText Hỏi lại chủ nhà từ hôm trước. Biển động thì ca nô nghỉ.',
                    '$boatTimesText Check with your host the day before. Boats stop when the sea is rough.')));
      }
      start = at + boatMinutes;
      // Về Đảo Lớn mà còn đủ giờ đi chơi thì mới cần xe.
      if (!onSmall && end - start >= 90) {
        hasRide = true;
        items.add(PlanItem(start, 30, PlanKind.port,
            early ? _upperFirst([say('Gửi hành lý', 'Drop your bags'), ride].join(', ')) : _upperFirst(ride),
            '$rideNames$bags'.trim()));
        start += 30;
      }
    }
    if (hasRide) rideDays++;

    // Các mốc cố định trong ngày: ăn trưa, nhận phòng, hoàng hôn, mua đặc sản.
    final fixed = <PlanItem>[];
    PlanItem? lateCheckIn;
    final dark = sunTimes(DateTime(p.start.year, p.start.month, p.start.day + d)).sunset;
    final lunch = math.max(11 * 60 + 45, start);
    if (lunch <= 12 * 60 + 45 && end >= lunch + 60) {
      // Tàu về sớm thì ăn trưa ngắn lại, không lấn vào giờ ra cảng.
      fixed.add(PlanItem(lunch, math.min(90, end - lunch), PlanKind.meal, say('Ăn trưa, nghỉ ngơi',
          'Lunch and a rest'), _chosenFood(p, 12 * 60 + 15, small: onSmall) + say('Hỏi giá trước khi gọi hải sản theo kg.',
          'Ask the price before you order seafood by the kilo.')));
    }
    final sunset = dark ~/ 5 * 5 - 45;
    final seesSunset = needSunset && !onSmall && sunset >= start && sunset + _sunset.minutes <= end;
    // Tới sau giờ nhận phòng thì ở Đảo Lớn đã nhận lúc xuống tàu.
    if (newStay && (onSmall || !first || arrival + 15 < opens)) {
      var at = math.max(opens, start);
      for (final f in fixed) {
        if (at < f.end && at + checkInMinutes > f.start) at = f.end;
      }
      if (seesSunset && at < sunset + _sunset.minutes && at + checkInMinutes > sunset) at = sunset + _sunset.minutes;
      if (at + checkInMinutes <= end) {
        fixed.add(checkIn(at, onSmall: onSmall));
      } else {
        lateCheckIn = checkIn(math.max(20 * 60, at), onSmall: onSmall);
      }
    }
    if (seesSunset) {
      needSunset = false;
      fixed.add(PlanItem(sunset, _sunset.minutes, PlanKind.activity, tr(_sunset.name), tr(_sunset.note), _sunset));
    }
    if (last && !p.skipped.contains(_shopping.id)) {
      final at = end - _shopping.minutes;
      final free = fixed.every((f) => f.end <= at || f.start >= end);
      if (at >= start && free) {
        fixed.add(PlanItem(at, _shopping.minutes, PlanKind.activity, tr(_shopping.name), tr(_shopping.note), _shopping));
      }
    }
    fixed.sort((a, b) => a.start.compareTo(b.start));

    final pool = onSmall ? leftSmall : left;
    var cursor = start;
    for (final stop in [...fixed, null]) {
      final until = stop?.start ?? end;
      var placed = 0;
      // Mỗi buổi tối đa ba nơi, chừa 15 phút di chuyển giữa các nơi.
      while (placed < 3) {
        final fits = pool.where((a) {
          // Trời tối thì không ra hang, bờ đá hay đường núi.
          if (cursor + a.minutes > until || cursor + a.minutes > dark) return false;
          return !identical(a, _daoBe) || cursor <= 8 * 60 + 30;
        }).toList();
        if (fits.isEmpty) break;
        // Sang Đảo Bé chỉ hợp buổi sáng, nên có buổi sáng trống là ưu tiên.
        final beach = fits.where((a) => a.id == _daoBe.id).firstOrNull;
        final next = beach != null && (p.interests.isEmpty || score(beach) > 0 || visits.isNotEmpty)
            ? beach
            : fits.reduce((a, b) => score(b) > score(a) ? b : a);
        pool.remove(next);
        items.add(visit(cursor, next));
        cursor += next.minutes + 15;
        placed++;
      }
      if (placed == 0 && until - cursor >= 90) {
        items.add(PlanItem(cursor, until - cursor, PlanKind.free, say('Thời gian tự do',
            'Free time'), onSmall
            ? say('Nghỉ ngơi, tắm biển hoặc đi bộ quanh Đảo Bé.', 'Rest, swim or walk around Đảo Bé.')
            : say('Nghỉ ngơi, tắm biển hoặc đi lại nơi bạn thích.',
            'Rest, swim or go back to a place you like.')));
      }
      if (stop != null) {
        items.add(stop);
        cursor = stop.end + (stop.kind == PlanKind.activity || stop.kind == PlanKind.stay ? 15 : 0);
      }
    }

    if (last) {
      final leg = p.back;
      if (departure - portMinutes >= (first ? arrival : 0)) {
        items.add(PlanItem(departure - portMinutes, portMinutes, PlanKind.port, bike && hasRide ? say('Trả xe, có mặt ở cảng Bến Đình',
            'Return the motorbike, be at Bến Đình port') : say('Có mặt ở cảng Bến Đình',
            'Be at Bến Đình port'), p.nights > 0 && !wokeSmall
            ? say('Nhớ trả phòng trước. Hỏi nơi ở giờ trả phòng.', 'Check out before this. Ask your host for the check-out time.')
            : '',
            null,
            '',
            _pier(bike && hasRide
                ? say('Trả xe, chờ tàu về', 'Return the motorbike, wait for the ferry')
                : say('Chờ tàu về', 'Wait for the ferry'))));
      }
      items.add(leg == null
          ? PlanItem(assumedDeparture, 45, PlanKind.ferry, say('Tàu Lý Sơn – Sa Kỳ',
              'Ferry Lý Sơn – Sa Kỳ'), say('Chưa chọn chuyến, giờ tạm tính.',
              'No ferry chosen yet, the time is a guess.'))
          : PlanItem(departure, (minutesOf(leg.arrive) ?? departure + 45) - departure, PlanKind.ferry,
              say('Tàu Lý Sơn – Sa Kỳ', 'Ferry Lý Sơn – Sa Kỳ'), leg.boat));
    } else {
      items.add(PlanItem(18 * 60 + 30, 90, PlanKind.meal, say('Ăn tối',
          'Dinner'), _chosenFood(p, 18 * 60 + 30, small: onSmall) + (onSmall
          ? say('Nên báo chủ nhà trước nếu ăn tại nhà.', 'Tell your host in advance if you want to eat there.')
          : say('Hỏi giá trước khi gọi hải sản theo kg.',
          'Ask the price before you order seafood by the kilo.'))));
      if (lateCheckIn != null) items.add(lateCheckIn);
    }
    result.add(items);
  }
  return (days: result, rideDays: rideDays);
}

/// Quán ăn, tour ở Đảo Bé mà lịch chưa có buổi sáng nào để sang. Rỗng nếu đã xếp được.
List<Place> unreachedVisits(TripPlan p, List<List<PlanItem>> schedule) {
  final visits = visitsOnSmallIsland(p);
  final goes = nightsOnSmallIsland(p).contains(true) || schedule.any((day) => day.any((i) => i.byBoat));
  return goes ? const [] : visits;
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
  final plan = _build(p);
  // Ngủ ở Đảo Bé thì tiền ca nô là khoản riêng, còn nguyên dù khách bỏ phần vui chơi.
  // Đi trong ngày thì giá Tour Đảo Bé đã gồm ca nô; bỏ vui chơi mà vẫn có nơi hẹn ở đó thì còn tiền ca nô.
  final sleepsSmall = nightsOnSmallIsland(p).contains(true);
  final tour = placeById('t1');
  final goesDaoBe = !sleepsSmall &&
      (p.places.contains('t1') || plan.days.any((day) => day.any((i) => identical(i.activity, _daoBe))));
  final boats = sleepsSmall
      ? [for (var d = 0; d < p.days; d++) boatsOn(nightsOnSmallIsland(p), d)].reduce((a, b) => a + b)
      : !goesDaoBe && visitsOnSmallIsland(p).isNotEmpty
          ? 2
          : 0;
  final food = p.foodPerDay;
  return [
    CostLine(say('Vé tàu khứ hồi',
        'Return ferry tickets'), say('$n khách',
        '$n ${n == 1 ? 'person' : 'people'}'), out == null || back == null
        ? null
        : (low: (out.low + back.low) * n, high: (out.high + back.high) * n)),
    if (p.nights > 0)
      CostLine(say('Chỗ ở',
          'Stay'), say('${p.nights} đêm, $pairs phòng (2 người một phòng)',
          '${p.nights} ${p.nights == 1 ? 'night' : 'nights'}, $pairs ${pairs == 1 ? 'room' : 'rooms'} (2 people per room)'),
          _times(_span(of('stay', '/ đêm')), p.nights * pairs)),
    if (plan.rideDays == 0)
      ...const <CostLine>[]
    else if (p.vehicle == Vehicle.motorbike)
      CostLine(say('Thuê xe máy',
          'Motorbike rental'), say('$pairs xe, ${plan.rideDays} ngày',
          '$pairs ${pairs == 1 ? 'motorbike' : 'motorbikes'}, ${plan.rideDays} ${plan.rideDays == 1 ? 'day' : 'days'}'), _times(_span(of('bike', '/ ngày')), pairs * plan.rideDays))
    else
      CostLine(say('Xe điện',
          'Electric cart'), say('$n khách, một vòng đảo',
          '$n ${n == 1 ? 'person' : 'people'}, once around the island'), _times(_span(of('bike', '/ người')), n)),
    if (goesDaoBe)
      CostLine(say('Đi Đảo Bé', 'Trip to Đảo Bé'), say('$n khách', '$n ${n == 1 ? 'person' : 'people'}'),
          _times(_span([if (tour != null) tour]), n)),
    if (boats > 0)
      CostLine(say('Ca nô đi Đảo Bé', 'Boats to Đảo Bé'),
          say('$n khách, $boats lượt. Hỏi giá tại bến', '$n ${n == 1 ? 'person' : 'people'}, $boats trips. Ask the fare at the pier'),
          _times(boatCost(boats), n)),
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
