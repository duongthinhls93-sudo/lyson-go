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
      LegState.past => ('Ngày này đã qua.', null),
      LegState.notPosted when leg != null => (
          schedule == null
              ? 'Chưa tải được lịch cảng để kiểm tra lại chuyến này.'
              : 'Cảng chưa đăng lịch ngày này. App sẽ so lại chuyến của bạn khi có lịch.',
          null
        ),
      LegState.notPosted => ('Cảng chưa đăng lịch ngày này. App thường có lịch trước 2 ngày.', null),
      LegState.suspended => ('Cảng báo không xuất tàu ngày này. Bạn có thể đổi ngày đi.', null),
      LegState.open => ('Cảng đã có lịch ngày này.', 'Chọn chuyến'),
      LegState.changed => ('Chuyến bạn chọn không còn trong lịch cảng.', 'Chọn chuyến khác'),
      LegState.soldOut => ('Chuyến này đã hết chỗ. Nếu bạn có vé rồi thì không sao.', 'Chọn chuyến khác'),
      LegState.ok => ('Có trong lịch cảng. Có mặt ở cảng lúc ${clock(((minutesOf(leg!.depart) ?? 60) - 60).clamp(0, 1439))}.', 'Đổi chuyến'),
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
              Text('${date.day}/${date.month}', style: const TextStyle(fontSize: 14, color: AppColors.muted)),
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
                child: Text('Chọn chuyến ngày ${day.display}',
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
                    switch (t.seats) { 0 => 'Hết chỗ', < 0 => 'Hỏi cảng', _ => 'Còn ${t.seats} ghế' },
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
              const Padding(
                padding: EdgeInsets.fromLTRB(18, 8, 18, 0),
                child: Text(
                  'Chọn ở đây chỉ để xếp lịch, chưa phải đặt vé. Cần kiểm tra lại với cảng Sa Kỳ trước khi đi.',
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
