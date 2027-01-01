import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/sun_times.dart';
import '../../booking/data/ferry_service.dart';
import '../data/departure.dart';
import '../data/trip_fit.dart';
import '../data/trip_plan.dart';
import '../data/trip_stay.dart';

String _day(DateTime d) => dayMonth(d.day, d.month);

String _length(int days) =>
    say('$days ngày ${days - 1} đêm', '$days days, ${days - 1} ${days == 2 ? 'night' : 'nights'}');

/// Nói rõ vì sao chuyến đi chưa thực hiện được.
String problemText(TripPlan p, TripProblem problem) {
  final arrive = p.out?.arrive, leave = p.back?.depart;
  switch (problem) {
    case TripProblem.suspendedOut:
      return say('Cảng báo không xuất tàu ngày đi ${_day(p.start)}.', 'No ferries are running on ${_day(p.start)}, the day you go.');
    case TripProblem.suspendedBack:
      return say('Cảng báo không xuất tàu ngày về ${_day(p.end)}.', 'No ferries are running on ${_day(p.end)}, the day you return.');
    case TripProblem.changedOut:
      return say('Tàu đi ${p.out?.depart} bạn chọn không còn trong lịch cảng.',
          'Your ${p.out?.depart} ferry to the island is no longer in the port schedule.');
    case TripProblem.changedBack:
      return say('Tàu về ${p.back?.depart} bạn chọn không còn trong lịch cảng.',
          'Your ${p.back?.depart} ferry back is no longer in the port schedule.');
    case TripProblem.noBoatOut:
      return arrive != null
          ? say('Tới đảo lúc $arrive thì khó còn ca nô sang Đảo Bé trong ngày. Chọn tàu sớm hơn, hoặc ngủ đêm đầu ở Đảo Lớn.',
              'If you arrive at $arrive, there may be no boat left to Đảo Bé that day. Take an earlier ferry or sleep the first night on the main island.')
          : say('Không có chuyến đi nào ngày ${_day(p.start)} tới kịp ca nô sang Đảo Bé. Ngủ đêm đầu ở Đảo Lớn thì hợp hơn.',
              'No ferry on ${_day(p.start)} arrives in time for a boat to Đảo Bé. Sleeping the first night on the main island works better.');
    case TripProblem.noBoatBack:
      return leave != null
          ? say('Tàu về lúc $leave quá sớm, sáng đó không kịp đi ca nô từ Đảo Bé về cảng. Chọn tàu trễ hơn, hoặc ngủ đêm cuối ở Đảo Lớn.',
              'The $leave ferry is too early to get back from Đảo Bé that morning. Take a later ferry or sleep the last night on the main island.')
          : say('Không có chuyến về nào ngày ${_day(p.end)} kịp cho người ngủ ở Đảo Bé. Ngủ đêm cuối ở Đảo Lớn thì hợp hơn.',
              'No ferry back on ${_day(p.end)} works after a night on Đảo Bé. Sleeping the last night on the main island works better.');
    case TripProblem.tooShort:
      if (arrive != null && leave != null) {
        if (p.days == 1 && (minutesOf(leave) ?? 0) <= (minutesOf(arrive) ?? 0)) {
          return say('Bạn tới đảo lúc $arrive, nhưng tàu về đã chạy lúc $leave.',
              'You arrive at $arrive, but the ferry back leaves at $leave.');
        }
        return visitOf(p) == 0
            ? say('Tới đảo lúc $arrive, tàu về lúc $leave thì không còn giờ tham quan.',
                'Arriving at $arrive and leaving at $leave leaves no time to visit.')
            : say('Tới đảo lúc $arrive, tàu về lúc $leave thì chỉ còn khoảng ${visitText(p)} tham quan.',
                'Arriving at $arrive and leaving at $leave leaves only about ${visitText(p)} to visit.');
      }
      if (arrive != null) {
        return say('Tới đảo lúc $arrive thì không có chuyến về nào phù hợp ngày ${_day(p.end)}.',
            'If you arrive at $arrive, no ferry back on ${_day(p.end)} works.');
      }
      if (leave != null) {
        return say('Tàu về lúc $leave quá sớm, không có chuyến đi nào kịp.',
            'The $leave ferry back is too early. No ferry to the island gets you there in time.');
      }
      return p.days == 1
          ? say('Ngày ${_day(p.start)} không có cặp chuyến nào đủ giờ đi về trong ngày.',
              'On ${_day(p.start)} no pair of ferries leaves enough time for a day trip.')
          : say('Giờ tàu ngày ${_day(p.start)} và ${_day(p.end)} không đủ thời gian tham quan.',
              'The ferries on ${_day(p.start)} and ${_day(p.end)} do not leave enough time to visit.');
  }
}

/// Báo giờ tàu có hợp lý không, còn bao lâu để tham quan, và cách sửa bằng một lần bấm.
class TripFitCard extends StatelessWidget {
  final TripPlan plan;
  final FerrySchedule? schedule;
  final DateTime now;
  final ValueChanged<TripPlan> onApply;
  const TripFitCard({super.key, required this.plan, required this.schedule, required this.now, required this.onApply});

  @override
  Widget build(BuildContext context) {
    final problem = tripProblem(plan, schedule, now);
    if (problem != null) return _problem(context, problem);
    if (plan.out != null && plan.back != null) return _time();
    final best = bestFerries(plan, schedule, now);
    if (best == null) return const SizedBox.shrink();
    return _box(
      icon: LucideIcons.sparkles,
      title: say('Gợi ý cặp chuyến', 'Suggested ferries'),
      children: [_choice(best, primary: true)],
    );
  }

  Widget _time() {
    final byBoat = nightsOnSmallIsland(plan).contains(true);
    final onIsland = (minutesOf(plan.back!.depart) ?? 0) - (minutesOf(plan.out!.arrive) ?? 0);
    return _box(
      icon: LucideIcons.clock,
      title: say('Còn khoảng ${visitText(plan)} để tham quan, ăn uống', 'About ${visitText(plan)} to visit and eat'),
      children: [
        Text(
          plan.days == 1
              ? say(
                  'Ở đảo ${spell(Duration(minutes: onIsland))}, đã trừ $settleMinutes phút nhận xe và $portMinutes phút có mặt sớm ở cảng.',
                  '${spell(Duration(minutes: onIsland))} on the island, minus $settleMinutes min to pick up your ride and $portMinutes min at the port.')
              : say('Chỉ tính lúc trời sáng của cả ${plan.days} ngày, đã trừ lúc mới tới đảo${byBoat ? ', giờ ca nô Đảo Bé' : ''} và giờ ra cảng.',
                  'Daylight hours over ${plan.days} days, minus settling in${byBoat ? ', the boats to Đảo Bé' : ''} and time at the port.'),
          style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _problem(BuildContext context, TripProblem problem) {
    final best = problem.suspended ? null : bestFerries(plan, schedule, now);
    final longer = problem == TripProblem.tooShort ? longerTrip(plan, schedule, now) : null;
    return _box(
      alert: true,
      icon: LucideIcons.triangleAlert,
      title: problem == TripProblem.noBoatOut || problem == TripProblem.noBoatBack
          ? say('Không kịp ca nô Đảo Bé', 'The Đảo Bé boat does not fit')
          : problem == TripProblem.tooShort
          ? say('Không đủ thời gian trên đảo', 'Not enough time on the island')
          : say('Chuyến đi này chưa thực hiện được', 'This trip cannot go ahead yet'),
      children: [
        Text(problemText(plan, problem), style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.redText)),
        if (problem.suspended && schedule?.seaStatus.resume != null)
          Text(say('Dự kiến chạy lại: ${schedule!.seaStatus.resume}', 'Expected to run again: ${schedule!.seaStatus.resume}'),
              style: const TextStyle(fontSize: 14, height: 1.5, fontWeight: FontWeight.w600, color: AppColors.redText)),
        if (problem == TripProblem.noBoatOut || problem == TripProblem.noBoatBack)
          Text(hasBoatTimes
              ? '${say('Giờ ca nô.', 'Boat times.')} $boatTimesText ${say('Hỏi lại ở bến.', 'Check at the pier.')}'
              : say('App chưa có giờ ca nô chính thức nên tính khoảng ${clock(firstBoat)} đến ${clock(lastBoat)}. Hỏi lại ở bến.',
              'The app has no official boat times, so it assumes ${clock(firstBoat)} to ${clock(lastBoat)}. Ask at the pier.'),
              style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.textSecondary)),
        if (best != null) _choice(best, primary: true),
        if (longer != null) _choice(longer, primary: best == null),
        if (best == null && longer == null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: ElevatedButton(
              onPressed: () => context.push('/trip/edit'),
              child: Text(problem == TripProblem.suspendedBack
                  ? say('Đổi ngày về', 'Change dates')
                  : say('Đổi ngày đi', 'Change dates')),
            ),
          ),
      ],
    );
  }

  /// Một cách sửa: giờ tàu, thời gian tham quan và nút áp dụng.
  Widget _choice(TripPlan p, {required bool primary}) {
    final added = p.days - plan.days;
    final lines = [
      if (p.out != null)
        say('Đi ${p.out!.depart} ngày ${_day(p.start)}, tới đảo ${p.out!.arrive}',
            'Go at ${p.out!.depart} on ${_day(p.start)}, arrive ${p.out!.arrive}'),
      p.back != null
          ? say('Về ${p.back!.depart} ngày ${_day(p.end)}', 'Return at ${p.back!.depart} on ${_day(p.end)}')
          : say('Về ngày ${_day(p.end)}, chọn giờ khi cảng đăng lịch',
              'Return on ${_day(p.end)}, choose a time once the port posts it'),
      if (p.out != null && p.back != null)
        say('Còn khoảng ${visitText(p)} để tham quan, ăn uống', 'About ${visitText(p)} to visit and eat'),
      if (added > 0) say('Cần thêm $added đêm lưu trú', 'You need $added more ${added == 1 ? 'night' : 'nights'} of lodging'),
    ];
    final label = added > 0
        ? say('Đổi thành ${_length(p.days)}', 'Change to ${_length(p.days)}')
        : say('Dùng cặp chuyến này', 'Use these ferries');
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final l in lines) Text(l, style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.text)),
          const SizedBox(height: 8),
          primary
              ? ElevatedButton(onPressed: () => onApply(p), child: Text(label, textAlign: TextAlign.center))
              : OutlinedButton(onPressed: () => onApply(p), child: Text(label, textAlign: TextAlign.center)),
        ],
      ),
    );
  }

  Widget _box({required IconData icon, required String title, required List<Widget> children, bool alert = false}) =>
      Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: alert ? AppColors.alertBg : AppColors.tealLight,
          border: alert ? Border.all(color: AppColors.alertBorder) : null,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(icon, size: 18, color: alert ? AppColors.redText : AppColors.tealDark),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(title,
                      style: TextStyle(
                          fontSize: 15,
                          height: 1.4,
                          fontWeight: FontWeight.w700,
                          color: alert ? AppColors.redText : AppColors.tealDark)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            ...children,
          ],
        ),
      );
}
