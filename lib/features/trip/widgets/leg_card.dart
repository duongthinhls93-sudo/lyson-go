import '../../../core/services/language.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/sun_times.dart';
import '../../booking/data/ferry_service.dart';
import '../data/trip_plan.dart';

/// Chuyến tàu đi hoặc về trong chuyến của khách, so với lịch mới nhất của cảng.
class LegCard extends StatelessWidget {
  final TripPlan plan;
  final bool outbound;
  final FerrySchedule? schedule;
  final String today;
  final ValueChanged<FerryLeg?> onChoose;

  const LegCard({
    super.key,
    required this.plan,
    required this.outbound,
    required this.schedule,
    required this.today,
    required this.onChoose,
  });

  @override
  Widget build(BuildContext context) {
    final date = outbound ? plan.start : plan.end;
    final leg = outbound ? plan.out : plan.back;
    final state = checkLeg(schedule, isoDate(date), leg, outbound: outbound, today: today);
    final alert = state == LegState.suspended || state == LegState.changed || state == LegState.soldOut;
    final (message, action) = switch (state) {
      LegState.past => (say('Ngày này đã qua.', 'This day has passed.'), null),
      LegState.notPosted when leg != null => (
          schedule == null
              ? say('Chưa tải được lịch cảng để kiểm tra lại chuyến này.',
                  'Could not load the port schedule to check this ferry.')
              : say('Cảng chưa đăng lịch ngày này. App sẽ so lại chuyến của bạn khi có lịch.',
                  'The port has not posted this day yet. The app will check your ferry when it does.'),
          null
        ),
      LegState.notPosted => (say('Cảng chưa đăng lịch ngày này. App thường có lịch trước 2 ngày.',
          'The port has not posted this day yet. The app usually has times 2 days ahead.'), null),
      LegState.suspended => (say('Cảng báo không xuất tàu ngày này. Bạn có thể đổi ngày đi.',
          'The port says no ferries are running on this day. You may want to change your dates.'), null),
      LegState.open => (say('Cảng đã có lịch ngày này.',
          'The port has posted times for this day.'), say('Chọn chuyến',
          'Choose a ferry')),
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
        color: alert ? AppColors.alertBg : AppColors.surface,
        border: Border.all(color: alert ? AppColors.alertBorder : AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(alert ? LucideIcons.triangleAlert : LucideIcons.ship,
                  size: 18, color: alert ? AppColors.redText : AppColors.teal),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  outbound ? 'Sa Kỳ → Lý Sơn' : 'Lý Sơn → Sa Kỳ',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
              Text(dayMonth(date.day, date.month), style: const TextStyle(fontSize: 14, color: AppColors.muted)),
            ],
          ),
          if (leg != null) ...[
            const SizedBox(height: 8),
            Text('${leg.depart} → ${leg.arrive}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            Text(leg.boat, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
          ],
          const SizedBox(height: 6),
          Text(message, style: TextStyle(fontSize: 13, height: 1.45, color: alert ? AppColors.redText : AppColors.textSecondary)),
          if (action != null) ...[
            const SizedBox(height: 10),
            OutlinedButton(onPressed: () => _choose(context), child: Text(action)),
          ],
        ],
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
                ListTile(
                  enabled: t.seats != 0,
                  onTap: () => Navigator.pop(sheet, t),
                  title: Text('${t.depart} → ${t.arrive}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  subtitle: Text([t.boat, t.price].where((s) => s.isNotEmpty).join(' · '),
                      style: const TextStyle(fontSize: 13)),
                  trailing: Text(
                    switch (t.seats) { 0 => say('Hết chỗ',
                        'Sold out'), < 0 => say('Hỏi cảng',
                        'Ask the port'), _ => say('Còn ${t.seats} ghế',
                        '${t.seats} ${t.seats == 1 ? 'seat' : 'seats'} left') },
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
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
