import '../../../core/services/language.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/sun_times.dart';
import '../../booking/data/ferry_service.dart';
import '../data/departure.dart';
import '../data/trip_fit.dart';
import '../data/trip_plan.dart';

/// Chuyến tàu đi hoặc về trong chuyến của khách, so với lịch mới nhất của cảng.
class LegCard extends StatelessWidget {
  final TripPlan plan;
  final bool outbound;
  final FerrySchedule? schedule;
  final DateTime now;
  final ValueChanged<FerryLeg?> onChoose;

  const LegCard({
    super.key,
    required this.plan,
    required this.outbound,
    required this.schedule,
    required this.now,
    required this.onChoose,
  });

  @override
  Widget build(BuildContext context) {
    final date = outbound ? plan.start : plan.end;
    final leg = outbound ? plan.out : plan.back;
    final state = legState(plan, schedule, now, outbound: outbound);
    final listed = schedule?.dayOf(isoDate(date));
    final choices = listed == null ? 0 : legTrips(listed, outbound: outbound).length;
    final alert = state == LegState.suspended || state == LegState.changed || state == LegState.soldOut;
    final caution = state == LegState.unsure || state == LegState.leftStopped;
    final (message, action) = switch (state) {
      LegState.past => (say('Ngày này đã qua.', 'This day has passed.'), null),
      LegState.leftStopped => (say('Đã qua giờ tàu chạy. Cảng báo không xuất tàu ngày này, nếu chưa đi được thì bạn đổi ngày.',
          'The departure time has passed. The port says no ferries on this day, so if you did not get on, change your dates.'), null),
      LegState.left => (say('Đã qua giờ tàu chạy.', 'The departure time has passed.'),
          _laterToday(date) ? say('Đổi chuyến', 'Change ferry') : null),
      LegState.notPosted when leg != null => (
          schedule == null
              ? say('Chưa tải được lịch cảng để kiểm tra lại chuyến này.',
                  'Could not load the port schedule to check this ferry.')
              : say('Cảng chưa đăng lịch ngày này. App sẽ so lại chuyến của bạn khi có lịch.',
                  'The port has not posted this day yet. The app will check your ferry when it does.'),
          null
        ),
      // Cảng có khi mới đăng một chiều của ngày này.
      LegState.notPosted when listed != null => (say('Cảng chưa đăng chuyến chiều này. App tự cập nhật khi cảng đăng.',
          'The port has not posted this direction yet. The app updates when it does.'), null),
      LegState.notPosted => (say('Cảng chưa đăng lịch ngày này. App thường có lịch trước 2 ngày.',
          'The port has not posted this day yet. The app usually has times 2 days ahead.'), null),
      LegState.suspended => (say('Cảng báo không xuất tàu ngày này. Bạn có thể đổi ngày đi.',
          'The port says no ferries are running on this day. You may want to change your dates.'), null),
      LegState.unsure => (say('Tàu đang ngừng, cảng chưa chắc ngày này có tàu. Chuyến này có thể không chạy, gọi cảng trước khi đi.',
          'Ferries have stopped and the port is not certain about this day. This ferry may not run, so call the port before you go.'),
          leg == null ? say('Chọn chuyến', 'Choose a ferry') : say('Đổi chuyến', 'Change ferry')),
      LegState.open => (say('Cảng đã có lịch ngày này.',
          'The port has posted times for this day.'), say('Chọn chuyến',
          'Choose a ferry')),
      LegState.changed when choices == 0 => (say('Chuyến bạn chọn không còn trong lịch cảng, và cảng chưa đăng chuyến nào khác chiều này.',
          'The ferry you chose is no longer in the port schedule, and no other ferry this way is posted yet.'), null),
      LegState.changed => (say('Chuyến bạn chọn không còn trong lịch cảng.',
          'The ferry you chose is no longer in the port schedule.'), say('Chọn chuyến khác',
          'Choose another ferry')),
      LegState.soldOut => (say('Chuyến này đã hết chỗ. Nếu bạn có vé rồi thì không sao.',
          'This ferry is sold out. If you already have a ticket, you are fine.'), say('Chọn chuyến khác',
          'Choose another ferry')),
      LegState.ok => (say('Có trong lịch cảng. Có mặt ở cảng lúc ${clock(((minutesOf(leg!.depart) ?? 60) - 60).clamp(0, 1439))}.',
          'In the port schedule. Be at the port by ${clock(((minutesOf(leg.depart) ?? 60) - 60).clamp(0, 1439))}.'), say('Đổi chuyến',
          'Change ferry')),
    };
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: alert ? AppColors.alertBg : caution ? AppColors.amberBg : AppColors.surface,
        border: Border.all(
            color: alert ? AppColors.alertBorder : caution ? AppColors.amber.withValues(alpha: 0.25) : AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(alert || caution ? LucideIcons.triangleAlert : LucideIcons.ship,
                  size: 18, color: alert ? AppColors.redText : caution ? AppColors.amber : AppColors.teal),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  outbound ? 'Sa Kỳ – Lý Sơn' : 'Lý Sơn – Sa Kỳ',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
              Text(dayMonth(date.day, date.month), style: const TextStyle(fontSize: 14, color: AppColors.muted)),
            ],
          ),
          if (leg != null) ...[
            const SizedBox(height: 8),
            Text('${leg.depart} – ${leg.arrive}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            Text(leg.boat, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
          ],
          const SizedBox(height: 6),
          Text(message, style: TextStyle(fontSize: 13, height: 1.45, color: alert ? AppColors.redText : caution ? AppColors.amberBody : AppColors.textSecondary)),
          if (action != null) ...[
            const SizedBox(height: 10),
            OutlinedButton(onPressed: () => _choose(context), child: Text(action)),
          ],
        ],
      ),
    );
  }

  /// Trong ngày còn chuyến khác chưa chạy không.
  bool _laterToday(DateTime date) {
    final day = schedule?.days.where((d) => d.date == isoDate(date)).firstOrNull;
    return day != null && legTrips(day, outbound: outbound).any((t) => !hasLeft(date, t.depart, now));
  }

  /// Vì sao không chọn được chuyến [t], hoặc null nếu chọn được.
  String? _blocked(FerryTrip t) {
    if (hasLeft(outbound ? plan.start : plan.end, t.depart, now)) return say('Tàu đã chạy', 'Already left');
    final leg = FerryLeg.of(t);
    // Đổi tàu đi thì được chọn lại tàu về, nên chỉ chặn khi không còn chuyến về nào hợp.
    final next = plan.withLegs(outbound ? leg : plan.out, outbound ? null : leg);
    final problem = timeProblem(next, schedule);
    if (problem == null) return null;
    if (problem == TripProblem.noBoatOut) return say('Khó còn ca nô sang Đảo Bé', 'May be too late for the Đảo Bé boat');
    if (problem == TripProblem.noBoatBack) return say('Không kịp ca nô từ Đảo Bé về', 'Too early to get back from Đảo Bé');
    if (outbound) {
      return plan.days == 1
          ? say('Không kịp về trong ngày', 'Too late to return the same day')
          : say('Không đủ giờ tham quan', 'Not enough time to visit');
    }
    final arrive = minutesOf(plan.out?.arrive ?? ''), leave = minutesOf(t.depart);
    if (plan.days == 1 && arrive != null && leave != null && leave <= arrive) {
      return say('Rời đảo trước khi bạn tới (${plan.out!.arrive})', 'Leaves before you arrive (${plan.out!.arrive})');
    }
    return say('Không đủ giờ tham quan', 'Not enough time to visit');
  }

  Widget _tile(BuildContext sheet, FerryTrip t) {
    final blocked = _blocked(t);
    final next = plan.withLeg(outbound: outbound, leg: FerryLeg.of(t));
    final both = next.out != null && next.back != null && tripFits(next);
    return ListTile(
      enabled: t.seats != 0 && blocked == null,
      onTap: () => Navigator.pop(sheet, t),
      title: Text('${t.depart} – ${t.arrive}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text([t.boat, t.price].where((s) => s.isNotEmpty).join(' · '), style: const TextStyle(fontSize: 13)),
          if (blocked != null)
            Text(blocked,
                style: const TextStyle(fontSize: 13, height: 1.5, fontWeight: FontWeight.w600, color: AppColors.redText))
          else if (both && t.seats != 0)
            Text(
              say('Còn khoảng ${visitText(next)} tham quan',
                  'About ${visitText(next)} to visit'),
              style: const TextStyle(fontSize: 13, height: 1.5, fontWeight: FontWeight.w600, color: AppColors.tealDark),
            ),
        ],
      ),
      trailing: Text(
        switch (t.seats) {
          0 => say('Hết chỗ', 'Sold out'),
          < 0 => say('Hỏi cảng', 'Ask the port'),
          _ => say('Còn ${t.seats} ghế', '${t.seats} ${t.seats == 1 ? 'seat' : 'seats'} left'),
        },
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    );
  }

  Future<void> _choose(BuildContext context) async {
    final date = isoDate(outbound ? plan.start : plan.end);
    final day = schedule!.days.firstWhere((d) => d.date == date);
    final picked = await showModalBottomSheet<FerryTrip>(
      context: context,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Text(say('Chọn chuyến ngày ${day.display}', 'Choose a ferry on ${day.shownDate}'),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 8),
              for (final t in legTrips(day, outbound: outbound))
                _tile(sheet, t),
              Padding(
                padding: EdgeInsets.fromLTRB(18, 8, 18, 0),
                child: Text(
                  say('Chọn ở đây chỉ để xếp lịch, chưa phải đặt vé. Cần kiểm tra lại với cảng Sa Kỳ trước khi đi.',
                      'This only adds the ferry to your plan, it does not book a ticket. Please check with Sa Kỳ port before you travel.'),
                  style: TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) onChoose(FerryLeg.of(picked));
  }
}
