import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/app_refresh.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/home_leading.dart';
import '../../booking/data/ferry_service.dart';
import '../../booking/screens/booking_screen.dart';
import '../data/departure.dart';
import '../data/trip_fit.dart';
import '../data/trip_plan.dart';
import '../data/trip_status.dart';
import '../widgets/departure_card.dart';
import '../widgets/leg_card.dart';
import '../widgets/trip_fit_card.dart';
import '../widgets/trip_view.dart';

/// Chọn và đổi tàu đi, tàu về của chuyến, kèm nhắc giờ ra cảng.
class TripFerriesScreen extends StatefulWidget {
  /// Chỉ truyền vào khi kiểm thử.
  final FerrySchedule? schedule;
  final DateTime Function() now;
  const TripFerriesScreen({super.key, this.schedule, this.now = vnNow});

  @override
  State<TripFerriesScreen> createState() => _TripFerriesScreenState();
}

class _TripFerriesScreenState extends State<TripFerriesScreen> {
  late FerrySchedule? _schedule = widget.schedule;

  @override
  void initState() {
    super.initState();
    if (widget.schedule == null) {
      _load();
      AppRefresh.instance.tick.addListener(_load);
    }
  }

  @override
  void dispose() {
    AppRefresh.instance.tick.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final s = await FerryService.load();
    if (mounted) setState(() => _schedule = s);
  }

  void _choose(FerryLeg? leg, {required bool outbound}) {
    var next = TripStore.instance.plan!.withLeg(outbound: outbound, leg: leg);
    if (outbound && next.back != null && !tripFits(next)) {
      next = next.withLegs(leg, null);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(say('Tàu về cũ không còn kịp giờ. Bạn chọn lại tàu về nhé.',
            'Your old ferry back no longer fits. Please choose another one.')),
      ));
    }
    TripStore.instance.save(next);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          leading: homeLeading(context, to: '/itinerary'),
          title: Text(say('Tàu đi và về', 'Your ferries')),
        ),
        body: ListenableBuilder(
          listenable: TripStore.instance,
          builder: (context, _) {
            final plan = TripStore.instance.plan, now = widget.now();
            return ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
              children: [
                if (plan == null)
                  const TripInvite()
                else ...[
                  Text(
                    tripSummary(plan),
                    style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.muted),
                  ),
                  const SizedBox(height: 12),
                  TripFitCard(
                    plan: plan,
                    schedule: _schedule,
                    now: now,
                    onApply: (p) => TripStore.instance.save(p.withNote(TripStore.instance.plan!.note)),
                  ),
                  for (final outbound in [true, false]) ...[
                    LegCard(
                      plan: plan,
                      outbound: outbound,
                      schedule: _schedule,
                      now: now,
                      onChoose: (leg) => _choose(leg, outbound: outbound),
                    ),
                    const SizedBox(height: 10),
                  ],
                  DepartureCard(schedule: _schedule, now: widget.now, gap: 10),
                  OutlinedButton.icon(
                    onPressed: () => BookingScreen.open(context, 'tau'),
                    icon: const Icon(LucideIcons.ship, size: 18),
                    label: Text(say('Xem lịch tàu và hỏi vé', 'Ferry times and tickets')),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    say('Giờ tàu có thể đổi theo thời tiết, cần kiểm tra lại với cảng Sa Kỳ trước khi đi.',
                        'Ferry times can change with the weather. Please check with Sa Kỳ port before you go.'),
                    style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted),
                  ),
                ],
              ],
            );
          },
        ),
      );
}
