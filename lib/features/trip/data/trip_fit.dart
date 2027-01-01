import 'dart:math' as math;
import '../../../core/utils/sun_times.dart';
import '../../booking/data/ferry_service.dart';
import 'trip_plan.dart';
import 'trip_stay.dart';

/// Xuống tàu rồi nhận xe, hoặc ra bến ca nô nếu ngủ ở Đảo Bé.
const settleMinutes = 45;

/// Có mặt ở cảng trước giờ tàu về.
const portMinutes = 60;

/// Ít hơn chừng này thì coi như không kịp tham quan.
const minVisitMinutes = 120;

/// Bắt đầu đi chơi những ngày không phải ngày ra đảo.
const dayStart = 7 * 60 + 30;

/// Số phút trời còn sáng để tham quan và ăn uống, đã trừ lúc nhận xe, lúc chờ ở cảng và các chặng
/// ca nô khi ngủ ở Đảo Bé.
/// Bỏ trống [arrive] hoặc [leave] thì tính như có cả đầu ngày hoặc cuối ngày: mức nhiều nhất có thể.
int visitMinutes(TripPlan p, {int? arrive, int? leave}) {
  var total = 0;
  final nights = nightsOnSmallIsland(p);
  for (var d = 0; d < p.days; d++) {
    final dark = sunTimes(DateTime(p.start.year, p.start.month, p.start.day + d)).sunset;
    final from = d == 0 && arrive != null ? arrive + settleMinutes : dayStart;
    final to = d == p.days - 1 && leave != null ? math.min(dark, leave - portMinutes) : dark;
    total += math.max(0, to - from - boatsOn(nights, d) * boatMinutes);
  }
  return total;
}

int visitOf(TripPlan p) =>
    visitMinutes(p, arrive: minutesOf(p.out?.arrive ?? ''), leave: minutesOf(p.back?.depart ?? ''));

/// Giờ hai chuyến đã chọn có đủ để tham quan không. Chưa chọn chuyến nào thì coi là còn kịp.
bool timesFit(TripPlan p) => visitOf(p) >= minVisitMinutes;

/// Như [timesFit], và nếu ngủ ở Đảo Bé thì còn kịp ca nô ở cả hai đầu chuyến đi.
bool tripFits(TripPlan p) => timesFit(p) && _boatOut(p) && _boatBack(p);

bool _boatOut(TripPlan p) => nightsOnSmallIsland(p).firstOrNull != true || boatOutFits(p);
bool _boatBack(TripPlan p) => nightsOnSmallIsland(p).lastOrNull != true || boatBackFits(p);

enum TripProblem {
  /// Cảng báo không xuất tàu ngày đi hoặc ngày về.
  suspendedOut,
  suspendedBack,

  /// Chuyến đã chọn không còn trong lịch cảng.
  changedOut,
  changedBack,

  /// Giờ tàu không để lại đủ thời gian trên đảo.
  tooShort,

  /// Đêm đầu ngủ ở Đảo Bé mà tàu tới đảo quá muộn để còn ca nô.
  noBoatOut,

  /// Đêm cuối ngủ ở Đảo Bé mà tàu về chạy quá sớm.
  noBoatBack;

  /// Cảng báo không xuất tàu.
  bool get suspended => this == suspendedOut || this == suspendedBack;

  /// Giờ hai chuyến không khớp với cách đi: chưa xếp lịch từng ngày, tránh khách làm theo.
  bool get wrongTimes => this == tooShort || this == noBoatOut || this == noBoatBack;
}

List<FerryTrip> _posted(FerrySchedule? s, DateTime date, {required bool outbound}) {
  final day = s?.days.where((d) => d.date == isoDate(date)).firstOrNull;
  return day == null ? const [] : legTrips(day, outbound: outbound);
}

/// Tàu [t] của ngày [date] đã rời bến.
bool hasLeft(DateTime date, String depart, DateTime now) {
  final m = minutesOf(depart) ?? 0;
  return !now.isBefore(DateTime(date.year, date.month, date.day, m ~/ 60, m % 60));
}

/// Tình trạng tàu đi hoặc tàu về của khách lúc này. Mọi thẻ về chuyến đi cùng hỏi ở đây.
LegState legState(TripPlan p, FerrySchedule? s, DateTime now, {required bool outbound}) {
  final leg = outbound ? p.out : p.back, date = outbound ? p.start : p.end;
  final state = checkLeg(s, isoDate(date), leg, outbound: outbound, today: isoDate(now));
  if (state == LegState.past || leg == null || !hasLeft(date, leg.depart, now)) return state;
  return state == LegState.suspended ? LegState.leftStopped : LegState.left;
}

/// Có cách nào ghép chuyến đã chọn với lịch cảng để [ok] không.
/// Ngày cảng chưa đăng lịch thì chưa kết luận được, coi là còn kịp.
bool _anyPair(TripPlan p, FerrySchedule? s, bool Function(TripPlan) ok) {
  if (!ok(p)) return false;
  final outs = p.out != null ? [p.out!] : [for (final t in _posted(s, p.start, outbound: true)) FerryLeg.of(t)];
  final backs = p.back != null ? [p.back!] : [for (final t in _posted(s, p.end, outbound: false)) FerryLeg.of(t)];
  if (outs.isEmpty || backs.isEmpty) return true;
  return outs.any((o) => backs.any((b) => ok(p.withLegs(o, b))));
}

/// Giờ tàu không khớp với cách đi vì lẽ gì, hoặc null nếu khớp.
TripProblem? timeProblem(TripPlan p, FerrySchedule? s) {
  if (_anyPair(p, s, tripFits)) return null;
  if (!_anyPair(p, s, timesFit)) return TripProblem.tooShort;
  return _anyPair(p, s, (q) => timesFit(q) && _boatOut(q)) ? TripProblem.noBoatBack : TripProblem.noBoatOut;
}

/// Lý do chuyến đi này không thực hiện được, hoặc null nếu ổn.
TripProblem? tripProblem(TripPlan p, FerrySchedule? s, DateTime now) {
  final out = legState(p, s, now, outbound: true), back = legState(p, s, now, outbound: false);
  if (out == LegState.suspended) return TripProblem.suspendedOut;
  if (back == LegState.suspended) return TripProblem.suspendedBack;
  if (timeProblem(p, s) case final problem?) return problem;
  if (out == LegState.changed) return TripProblem.changedOut;
  if (back == LegState.changed) return TripProblem.changedBack;
  return null;
}

/// Cặp chuyến còn chỗ cho cả nhóm và để lại nhiều thời gian tham quan nhất.
/// Giữ chuyến khách đã chọn nếu còn ghép được. Null khi cảng chưa đăng đủ lịch hoặc không có cặp nào.
TripPlan? bestFerries(TripPlan p, FerrySchedule? s, DateTime now) {
  final today = isoDate(now);
  List<FerryLeg> open(DateTime date, {required bool outbound}) => [
        if (s?.stopOn(isoDate(date), today: today) != FerryStop.stopped)
          for (final t in _posted(s, date, outbound: outbound))
            if ((t.seats < 0 || t.seats >= p.people) && !hasLeft(date, t.depart, now)) FerryLeg.of(t),
      ];
  bool same(FerryLeg? a, FerryLeg b) => a?.depart == b.depart && a?.boat == b.boat;
  var pairs = [
    for (final o in open(p.start, outbound: true))
      for (final b in open(p.end, outbound: false))
        if (p.withLegs(o, b) case final q when tripFits(q)) q,
  ];
  for (final keep in [(TripPlan q) => same(p.out, q.out!), (TripPlan q) => same(p.back, q.back!)]) {
    final kept = pairs.where(keep).toList();
    if (kept.isNotEmpty) pairs = kept;
  }
  if (pairs.isEmpty) return null;
  return pairs.reduce((a, b) => visitOf(b) > visitOf(a) ? b : a);
}

/// Cùng chuyến đi nhưng thêm ngày cho đủ thời gian, giữ tàu đi nếu được.
TripPlan? longerTrip(TripPlan p, FerrySchedule? s, DateTime now) {
  for (var days = p.days + 1; days <= TripPlan.maxDays; days++) {
    var q = p.withDays(days);
    // Tàu đi cũ đã bị cảng bỏ thì chọn lại cả hai chuyến.
    if (tripProblem(q, s, now) == TripProblem.changedOut) q = q.withLegs(null, null);
    if (tripProblem(q, s, now) == null) return bestFerries(q, s, now) ?? q;
  }
  return null;
}
