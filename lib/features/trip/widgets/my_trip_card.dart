import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/app_refresh.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/pressable.dart';
import '../../booking/data/ferry_service.dart';
import '../data/departure.dart' show vnNow;
import '../data/trip_fit.dart';
import '../data/trip_plan.dart';

/// Lối vào chuyến đi của khách, hoặc lời mời lập chuyến đi khi chưa có.
class MyTripCard extends StatefulWidget {
  /// Mời lập chuyến mới, kể cả khi còn chuyến cũ đã đi xong.
  final bool invite;

  /// Nền xanh đậm, để nổi lên giữa các thẻ trắng ở Trang chủ.
  final bool dark;

  /// Chỉ truyền vào khi kiểm thử.
  final FerrySchedule? schedule;
  final DateTime Function() now;
  const MyTripCard({super.key, this.invite = false, this.dark = false, this.schedule, this.now = vnNow});

  @override
  State<MyTripCard> createState() => _MyTripCardState();
}

class _MyTripCardState extends State<MyTripCard> {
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

  /// Tình trạng chuyến đi, và có phải tin xấu không.
  (String, bool) _state(TripPlan p) {
    final now = widget.now();
    if (p.endIso.compareTo(isoDate(now)) < 0) return (say('Đã đi xong', 'Finished'), false);
    if (tripProblem(p, _schedule, now) case final problem?) {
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
    final legs = [for (final o in [true, false]) legState(p, _schedule, now, outbound: o)];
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

  @override
  Widget build(BuildContext context) {
    final dark = widget.dark;
    return ListenableBuilder(
      listenable: TripStore.instance,
      builder: (context, _) {
        final p = widget.invite ? null : TripStore.instance.plan;
        final kept = p == null ? TripStore.instance.placeIds.length : 0;
        final range = p == null
            ? ''
            : p.days == 1
                ? dayMonth(p.start.day, p.start.month)
                : '${dayMonth(p.start.day, p.start.month)} – ${dayMonth(p.end.day, p.end.month)}';
        final (state, bad) = p == null ? ('', false) : _state(p);
        final soft = TextStyle(fontSize: 13, height: 1.4, color: dark ? AppColors.onDark : AppColors.muted);
        return Pressable(
          onTap: () => context.push(p == null ? '/trip/edit' : '/trip'),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration:
                dark ? const BoxDecoration(color: AppColors.tealDark, borderRadius: AppCard.radius) : AppCard.box,
            child: Row(
              children: [
                dark
                    ? IconTile(LucideIcons.luggage, color: Colors.white, background: Colors.white.withValues(alpha: 0.14))
                    : const IconTile(LucideIcons.luggage),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p == null ? say('Lập chuyến đi của bạn', 'Plan your trip') : say('Chuyến đi $range', 'Your trip $range'),
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700, color: dark ? Colors.white : AppColors.text),
                      ),
                      const SizedBox(height: 2),
                      p == null
                          ? Text(
                              kept > 0
                                  ? say('Đang giữ $kept nơi bạn đã thêm. Lập chuyến để app xếp lịch.',
                                      '$kept ${kept == 1 ? 'place' : 'places'} kept. Plan a trip and the app will use ${kept == 1 ? 'it' : 'them'}.')
                                  : say('App xếp lịch theo giờ tàu, sở thích và tính chi phí',
                                      'A plan around ferry times and your interests, with costs'),
                              style: soft)
                          : Text.rich(
                              TextSpan(
                                text: '${say('${p.people} người', '${p.people} ${p.people == 1 ? 'person' : 'people'}')} · ',
                                children: [
                                  TextSpan(
                                    text: state,
                                    style: bad
                                        ? TextStyle(
                                            fontWeight: FontWeight.w600,
                                            color: dark ? AppColors.scanWarning : AppColors.redText)
                                        : null,
                                  ),
                                ],
                              ),
                              style: soft),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(LucideIcons.chevronRight, size: 20, color: dark ? Colors.white : AppColors.muted),
              ],
            ),
          ),
        );
      },
    );
  }
}
