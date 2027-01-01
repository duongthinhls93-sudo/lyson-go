import '../../../core/services/language.dart';
import '../../booking/data/ferry_service.dart';
import 'trip_fit.dart';
import 'trip_plan.dart';

bool tripOver(TripPlan p, DateTime now) => p.endIso.compareTo(isoDate(now)) < 0;

bool tripRunning(TripPlan p, DateTime now) => !tripOver(p, now) && p.startIso.compareTo(isoDate(now)) <= 0;

/// Tình trạng tàu của chuyến đi, và có phải tin xấu không. Thẻ ở Trang chủ và trang Chuyến đi cùng hỏi ở đây.
(String, bool) tripStatus(TripPlan p, FerrySchedule? s, DateTime now) {
  if (tripOver(p, now)) return (say('Đã đi xong', 'Finished'), false);
  if (tripProblem(p, s, now) case final problem?) {
    return (
      switch (problem) {
        TripProblem.suspendedOut => say('Cảng báo không xuất tàu ngày đi', 'No ferries on the day you go'),
        TripProblem.suspendedBack => say('Cảng báo không xuất tàu ngày về', 'No ferries on the day you return'),
        TripProblem.changedOut || TripProblem.changedBack =>
          say('Chuyến đã chọn không còn trong lịch cảng', 'Your ferry is no longer in the port schedule'),
        _ => say('Giờ tàu chưa ổn, cần đổi chuyến', 'Ferry times do not work, please change'),
      },
      true,
    );
  }
  final legs = [for (final o in [true, false]) legState(p, s, now, outbound: o)];
  if (legs.contains(LegState.leftStopped)) {
    return (say('Cảng báo hôm nay không xuất tàu', 'The port says no ferries today'), true);
  }
  if (legs.contains(LegState.unsure)) {
    return (say('Tàu đang ngừng, chưa chắc ngày chạy lại', 'Ferries have stopped, restart not certain'), true);
  }
  return (
    p.out == null || p.back == null
        ? say('Chưa chọn đủ chuyến tàu', 'Ferries not chosen yet')
        : say('Đã chọn tàu đi và về', 'Both ferries chosen'),
    false,
  );
}

/// "12/1 – 13/1", hoặc một ngày khi đi về trong ngày.
String tripDates(TripPlan p) => p.days == 1
    ? dayMonth(p.start.day, p.start.month)
    : '${dayMonth(p.start.day, p.start.month)} – ${dayMonth(p.end.day, p.end.month)}';

/// "2 ngày 1 đêm".
String tripLength(TripPlan p) => p.days == 1
    ? say('Đi về trong ngày', 'Day trip')
    : say('${p.days} ngày ${p.nights} đêm', '${p.days} days, ${p.nights} ${p.nights == 1 ? 'night' : 'nights'}');

/// "12/1 – 13/1 · 2 ngày 1 đêm · 2 người". Xuống dòng thì xuống giữa các phần, không cắt đôi "2 người".
String tripSummary(TripPlan p) => [
      tripDates(p),
      tripLength(p),
      say('${p.people} người', '${p.people} ${p.people == 1 ? 'person' : 'people'}'),
    ].map((t) => t.replaceAll(' ', '\u00A0')).join(' · ');

/// Tên lớn trên ảnh: "Hai ngày ở Lý Sơn".
String tripName(TripPlan p) {
  const vi = ['', 'Một', 'Hai', 'Ba', 'Bốn', 'Năm', 'Sáu', 'Bảy'];
  const en = ['', 'One', 'Two', 'Three', 'Four', 'Five', 'Six', 'Seven'];
  final known = p.days < vi.length;
  return say('${known ? vi[p.days] : p.days} ngày ở Lý Sơn',
      '${known ? en[p.days] : p.days} ${p.days == 1 ? 'day' : 'days'} on Lý Sơn');
}
