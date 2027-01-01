import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/app_settings.dart';
import '../../../core/services/app_refresh.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/island_chat.dart';
import '../../../core/widgets/pressable.dart';
import '../../booking/data/ferry_service.dart';
import '../../trip/data/departure.dart' show vnNow;
import '../../trip/data/trip_plan.dart';
import '../../trip/data/trip_status.dart';

/// Hai việc chính ở Trang chủ, rộng bằng nhau: lập hoặc xem lịch trình, và hỏi trợ lý.
class HomeActions extends StatefulWidget {
  /// Chỉ truyền vào khi kiểm thử.
  final FerrySchedule? schedule;
  final DateTime Function() now;
  const HomeActions({super.key, this.schedule, this.now = vnNow});

  @override
  State<HomeActions> createState() => _HomeActionsState();
}

class _HomeActionsState extends State<HomeActions> {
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

  /// Dòng dưới nút lịch trình: ngày đi, tin xấu về tàu nếu có, hoặc số nơi khách đã thêm mà chưa lập chuyến.
  (String, bool) _planLine() {
    final store = TripStore.instance, p = store.plan;
    if (p == null) {
      final kept = store.placeIds.length;
      return (
        kept == 0
            ? say('Lịch trình phù hợp với bạn', 'A trip tailored to you')
            : say('Đang giữ $kept nơi bạn đã thêm', '$kept ${kept == 1 ? 'place' : 'places'} kept for your trip'),
        false
      );
    }
    final (state, bad) = tripStatus(p, _schedule, widget.now());
    return ('${tripDates(p)}\n$state', bad);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: TripStore.instance,
        builder: (context, _) {
          final has = TripStore.instance.plan != null;
          final (line, bad) = _planLine();
          final plan = _Action(
            art: const Icon(LucideIcons.calendarDays, size: 24, color: Colors.white),
            artBackground: Colors.white.withValues(alpha: 0.14),
            title: has ? say('Xem lịch trình', 'View itinerary') : say('Lập lịch trình', 'Plan a trip'),
            line: line,
            color: Colors.white,
            lineColor: bad ? AppColors.scanWarning : AppColors.onDark,
            background: AppColors.tealDark,
            onTap: () => context.push(has ? '/trip' : '/trip/edit'),
          );
          final ask = _Action(
            art: const IslandChat(),
            artBackground: Colors.white.withValues(alpha: 0.6),
            title: say('Hỏi trợ lý', 'Ask Lý Sơn Go'),
            line: say('Trợ lý tự động của Lý Sơn Go', 'Lý Sơn Go automated assistant'),
            color: AppColors.tealDark,
            lineColor: AppColors.textSecondary,
            background: AppColors.sand,
            onTap: () => context.push('/chat'),
          );
          if (!featureOn(AppFeature.assistant)) return plan;
          return LayoutBuilder(builder: (context, box) {
            // Chữ phóng to thì xếp dọc, để mỗi thẻ không bị ngắt giữa từng chữ.
            if (box.maxWidth / 2 / (MediaQuery.textScalerOf(context).scale(16) / 16) < 125) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [plan, ask],
              );
            }
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [Expanded(child: plan), Expanded(child: ask)],
              ),
            );
          });
        },
      );
}

class _Action extends StatelessWidget {
  final Widget art;
  final Color artBackground, color, lineColor, background;
  final String title, line;
  final VoidCallback onTap;
  const _Action({
    required this.art,
    required this.artBackground,
    required this.title,
    required this.line,
    required this.color,
    required this.lineColor,
    required this.background,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(18)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: artBackground, borderRadius: BorderRadius.circular(14)),
                child: art,
              ),
              const SizedBox(height: 10),
              Text(title, style: TextStyle(fontSize: 16, height: 1.3, fontWeight: FontWeight.w700, color: color)),
              const SizedBox(height: 2),
              Text(line, style: TextStyle(fontSize: 13, height: 1.4, color: lineColor)),
            ],
          ),
        ),
      );
}
