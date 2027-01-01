import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/sun_times.dart';
import '../../booking/data/ferry_service.dart';
import '../../trip/data/departure.dart';
import '../../trip/data/trip_fit.dart';
import '../../trip/data/trip_plan.dart';
import '../../trip/widgets/reminder_sheet.dart';
import '../../trip/widgets/trip_fit_card.dart' show problemText;
import '../data/trip_stage.dart';
import 'journey_card.dart';

/// Ngày đi, giờ ra cảng, và hai chuyến tàu đã chọn còn đúng với lịch cảng không.
class CountdownCard extends StatelessWidget {
  final TripPlan plan;
  final FerrySchedule? schedule;
  final DateTime now;
  const CountdownCard({super.key, required this.plan, required this.schedule, required this.now});


  Departure? get _outbound {
    final leg = plan.out, at = minutesOf(plan.out?.depart ?? '');
    if (leg == null || at == null) return null;
    final d = Departure(
      leg: leg,
      boatAt: DateTime(plan.start.year, plan.start.month, plan.start.day, at ~/ 60, at % 60),
      state: _state(outbound: true),
      outbound: true,
    );
    return !d.blocked && now.isBefore(d.portAt) ? d : null;
  }

  LegState _state({required bool outbound}) => legState(plan, schedule, now, outbound: outbound);

  @override
  Widget build(BuildContext context) {
    final d = _outbound;
    final range = plan.days == 1
        ? dayMonth(plan.start.day, plan.start.month)
        : '${dayMonth(plan.start.day, plan.start.month)} – ${dayMonth(plan.end.day, plan.end.month)}';
    final problem = tripProblem(plan, schedule, now);
    return JourneyCard(
      icon: LucideIcons.calendarClock,
      title: daysUntil(plan.start, now) == 0 ? say('Hôm nay ra đảo', 'Today is the day') : say('Chuyến đi của bạn', 'Your trip'),
      trailing: range,
      children: [
        if (d != null && d.daysFrom(now) <= 1)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              say('Có mặt ở cảng Sa Kỳ lúc ${hm(d.portAt)}.', 'Be at Sa Kỳ port by ${hm(d.portAt)}.'),
              style: const TextStyle(fontSize: 15, height: 1.5, fontWeight: FontWeight.w600),
            ),
          ),
        const SizedBox(height: 10),
        for (final outbound in [true, false]) _leg(outbound),
        if (problem != null && problem.wrongTimes)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(problem == TripProblem.tooShort
                ? say('Giờ hai chuyến tàu không hợp nhau, bạn cần đổi chuyến.', 'These ferry times do not work together. Please change one.')
                : problemText(plan, problem),
                style: const TextStyle(fontSize: 14, height: 1.45, fontWeight: FontWeight.w600, color: AppColors.redText)),
          ),
        Text(say('Cần kiểm tra lại với cảng Sa Kỳ trước khi đi.', 'Please check with Sa Kỳ port before you travel.'),
            style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            ElevatedButton(
              onPressed: () => context.push('/trip'),
              style: ElevatedButton.styleFrom(minimumSize: const Size(0, 44)),
              child: Text(say('Mở chuyến đi', 'Open my trip')),
            ),
            if (d != null)
              OutlinedButton.icon(
                onPressed: () => showReminderSheet(context, d),
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                icon: const Icon(LucideIcons.calendarPlus, size: 18),
                label: Text(say('Đặt chuông nhắc', 'Set a reminder')),
              ),
          ],
        ),
      ],
    );
  }

  Widget _leg(bool outbound) {
    final leg = outbound ? plan.out : plan.back;
    final state = _state(outbound: outbound);
    final (icon, color, text) = switch (state) {
      LegState.ok => (LucideIcons.circleCheck, AppColors.greenDark, say('Có trong lịch cảng', 'In the port schedule')),
      LegState.suspended || LegState.leftStopped => (LucideIcons.triangleAlert, AppColors.redText, say('Cảng báo không xuất tàu', 'The port says no ferries')),
      LegState.unsure => (LucideIcons.triangleAlert, AppColors.amber, say('Tàu đang ngừng, chuyến này có thể không chạy', 'Ferries have stopped, this one may not run')),
      LegState.left => (LucideIcons.clock, AppColors.muted, say('Đã qua giờ tàu chạy', 'The departure time has passed')),
      LegState.changed => (LucideIcons.triangleAlert, AppColors.redText, say('Không còn trong lịch cảng, cần đổi chuyến', 'No longer in the schedule, please change')),
      LegState.soldOut => (LucideIcons.triangleAlert, AppColors.redText, say('Đã hết chỗ. Có vé rồi thì không sao', 'Sold out. Fine if you have a ticket')),
      LegState.open => (LucideIcons.circleDashed, AppColors.peachText, say('Cảng đã có lịch, bạn chọn chuyến nhé', 'Times are posted, please choose a ferry')),
      LegState.notPosted when leg != null => (LucideIcons.clock, AppColors.muted,
          schedule == null ? say('Chưa tải được lịch cảng', 'Could not load the port schedule') : say('Cảng chưa đăng chuyến ngày này', 'The port has not posted this day')),
      LegState.notPosted => (LucideIcons.clock, AppColors.muted, say('Chưa chọn. Cảng chưa đăng chuyến ngày này', 'Not chosen. The port has not posted this day')),
      LegState.past => (LucideIcons.clock, AppColors.muted, say('Ngày này đã qua', 'This day has passed')),
    };
    final way = outbound ? say('Tàu đi', 'Ferry out') : say('Tàu về', 'Ferry back');
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.only(top: 2), child: Icon(icon, size: 18, color: color)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(leg == null ? way : '$way ${leg.depart} · ${leg.boat}',
                    style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600)),
                Text(text, style: TextStyle(fontSize: 13, height: 1.4, color: color)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
