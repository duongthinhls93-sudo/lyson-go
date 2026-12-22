import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../booking/data/ferry_service.dart';
import '../../../core/services/app_refresh.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../ferry/widgets/suspended_day_notice.dart';

class TodayFerryCard extends StatefulWidget {
  const TodayFerryCard({super.key});

  @override
  State<TodayFerryCard> createState() => _TodayFerryCardState();
}

class _TodayFerryCardState extends State<TodayFerryCard> {
  FerrySchedule? _schedule;
  bool _loading = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
    AppRefresh.instance.tick.addListener(_load);
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    AppRefresh.instance.tick.removeListener(_load);
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final schedule = await FerryService.load();
    if (mounted) setState(() { _schedule = schedule; _loading = false; });
  }

  String _todayStr() {
    final vn = DateTime.now().toUtc().add(const Duration(hours: 7));
    return '${vn.year}-${vn.month.toString().padLeft(2, '0')}-${vn.day.toString().padLeft(2, '0')}';
  }

  FerryDay? _todayData() {
    if (_schedule == null) return null;
    final todayStr = _todayStr();
    for (final day in _schedule!.days) {
      if (day.date == todayStr) return day;
    }
    return null;
  }

  FerryTrip? _nextFerry(FerryDay day) {
    final now = DateTime.now().toUtc().add(const Duration(hours: 7));
    for (final f in day.ferries) {
      final parts = f.depart.split(':');
      if (parts.length < 2) continue;
      final dt = DateTime.utc(now.year, now.month, now.day, int.parse(parts[0]), int.parse(parts[1]));
      if (dt.isAfter(now)) return f;
    }
    return null;
  }

  String _countdown(FerryTrip f) {
    final now = DateTime.now().toUtc().add(const Duration(hours: 7));
    final parts = f.depart.split(':');
    if (parts.length < 2) return '';
    final dt = DateTime.utc(now.year, now.month, now.day, int.parse(parts[0]), int.parse(parts[1]));
    final diff = dt.difference(now);
    if (diff.isNegative) return 'Đã khởi hành';
    final h = diff.inHours;
    final m = diff.inMinutes % 60;
    if (h > 0) return '${h}h ${m}p';
    return '$m phút';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const SizedBox(height: 110); // giữ chỗ để trang không nhảy

    final today = _todayData();
    if (today == null || today.suspended || today.ferries.isEmpty) return _buildUpcoming();

    final next = _nextFerry(today);
    final toLS = today.ferries.where((f) => f.to == 'Lý Sơn').length;
    final toSK = today.ferries.where((f) => f.to == 'Sa Kỳ').length;

    return Pressable(
      onTap: () => context.push('/ferry'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: AppShadows.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: AppColors.teal.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(Icons.directions_boat_rounded, size: 16, color: AppColors.teal),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text('Tàu hôm nay', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: -0.2)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.teal.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${today.ferries.length} chuyến',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.teal),
                  ),
                ),
                const SizedBox(width: 6),
                Icon(Icons.chevron_right, size: 18, color: AppColors.teal),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildRouteInfo('Sa Kỳ → Lý Sơn', toLS, Icons.arrow_forward),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildRouteInfo('Lý Sơn → Sa Kỳ', toSK, Icons.arrow_back),
                ),
              ],
            ),
            if (next != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.teal.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.teal.withValues(alpha: 0.15)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.teal.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.schedule, size: 18, color: AppColors.teal),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Chuyến kế: ${next.depart} ${next.from} → ${next.to}',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                          Text(
                            '${next.boat} · ${next.duration}',
                            style: TextStyle(fontSize: 12, color: AppColors.muted),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          _countdown(next),
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.teal),
                        ),
                        Text('còn lại', style: TextStyle(fontSize: 11, color: AppColors.muted)),
                      ],
                    ),
                  ],
                ),
              ),
            ] else ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.muted.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle_outline, size: 16, color: AppColors.muted),
                    const SizedBox(width: 6),
                    Text('Hết chuyến hôm nay', style: TextStyle(fontSize: 13, color: AppColors.muted)),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Hôm nay không có chuyến: cho biết ngày gần nhất có lịch.
  Widget _buildUpcoming() {
    final days = _schedule?.days ?? const <FerryDay>[];
    final i = nextDayWithTrips(days, days.indexWhere((d) => d.date == _todayStr()));
    final day = i < 0 ? null : days[i];
    final times = day == null
        ? ''
        : (day.ferries.where((f) => f.to == 'Lý Sơn').map((f) => f.depart).toSet().toList()..sort()).join(', ');
    return Pressable(
      onTap: () => context.push('/ferry'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppShadows.soft,
        ),
        child: Row(
          children: [
            const IconTile(Icons.directions_boat_rounded),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    day == null ? 'Chưa có lịch tàu những ngày tới' : 'Lịch cảng ngày ${day.display}',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    times.isEmpty
                        ? 'Xem lịch tàu và số điện thoại cảng'
                        : 'Sa Kỳ → Lý Sơn: $times. Lịch có thể đổi, cần kiểm tra lại với cảng.',
                    style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
          ],
        ),
      ),
    );
  }

  Widget _buildRouteInfo(String route, int count, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.ground,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppColors.teal),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(route, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                Text('$count chuyến', style: TextStyle(fontSize: 13, color: AppColors.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
