import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/sun_times.dart';
import '../../../core/widgets/pressable.dart';
import '../../sights/data/sight_photos.dart';
import '../../sights/data/sights.dart';
import '../../sights/widgets/sight_thumb.dart';
import '../data/planner.dart';

/// Tên ngắn và dòng phụ của một việc trong ngày: "Cổng Tò Vò", "Ngắm hoàng hôn".
({String title, String sub}) briefOf(PlanItem i) {
  if (i.brief case final brief?) return brief;
  final sight = sightById(i.activity?.sightId ?? '');
  if (sight != null) return (title: sight.shownName, sub: sight.shownSub);
  return (title: i.title, sub: RegExp(r'^.*?[.!?](?=\s|$)').stringMatch(i.note)?.replaceFirst(RegExp(r'\.$'), '') ?? i.note);
}

IconData _iconOf(PlanItem i) => switch (i.kind) {
      PlanKind.ferry => LucideIcons.ship,
      PlanKind.port => LucideIcons.anchor,
      PlanKind.stay => LucideIcons.bedDouble,
      PlanKind.boat => LucideIcons.sailboat,
      PlanKind.meal => LucideIcons.utensils,
      PlanKind.free => LucideIcons.treePalm,
      PlanKind.activity => switch (i.activity?.id) {
          'tovo' => LucideIcons.sunset,
          'dacsan' => LucideIcons.shoppingBag,
          _ => sightById(i.activity?.sightId ?? '')?.group.icon ?? LucideIcons.mapPin,
        },
    };

/// Lịch một ngày: giờ, hình tròn nối nhau bằng đường kẻ dọc, tên nơi và ảnh nhỏ.
/// Bấm một dòng thì mở lời dặn đầy đủ.
class DayTimeline extends StatelessWidget {
  final List<PlanItem> items;

  /// Bỏ một nơi khỏi lịch.
  final ValueChanged<Activity> onSkip;
  const DayTimeline({super.key, required this.items, required this.onSkip});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          for (final (i, item) in items.indexed)
            _Row(
              item: item,
              first: i == 0,
              last: i == items.length - 1,
              onTap: () => _open(context, item),
            ),
        ],
      );

  void _open(BuildContext context, PlanItem item) => showModalBottomSheet<void>(
        context: context,
        backgroundColor: AppColors.surface,
        showDragHandle: true,
        isScrollControlled: true,
        useRootNavigator: true,
        builder: (sheet) => _Sheet(
          item: item,
          onSkip: item.activity == null
              ? null
              : () {
                  Navigator.pop(sheet);
                  onSkip(item.activity!);
                },
          onSight: item.activity?.sightId == null
              ? null
              : () {
                  Navigator.pop(sheet);
                  context.push('/sight/${item.activity!.sightId}');
                },
        ),
      );
}

class _Row extends StatelessWidget {
  final PlanItem item;
  final bool first, last;
  final VoidCallback onTap;
  const _Row({required this.item, required this.first, required this.last, required this.onTap});

  static const _dot = 32.0, _top = 15.0, _line = Color(0xFFC7DCD2);

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    // Chữ phóng to thì giờ nằm trên tên nơi, nhường bề ngang cho chữ.
    final stacked = scale > 1.3;
    final brief = briefOf(item), sight = sightById(item.activity?.sightId ?? '');
    final photo = sight != null && showsPhoto(sight) && !stacked;
    final time = Text(clock(item.start),
        style: const TextStyle(fontSize: 15, height: 1.3, fontWeight: FontWeight.w700, color: AppColors.ink));
    return Pressable(
      onTap: onTap,
      child: Stack(
        children: [
          // Đường kẻ nối các hình tròn, chạy theo đúng chiều cao của dòng.
          Positioned(
            left: (stacked ? 0 : 54 * scale) + _dot / 2 - 0.75,
            top: first ? _top + _dot / 2 : 0,
            bottom: last ? null : 0,
            height: last && !first ? _top + _dot / 2 : null,
            child: last && first ? const SizedBox.shrink() : const SizedBox(width: 1.5, child: ColoredBox(color: _line)),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!stacked)
                SizedBox(
                  width: 54 * scale,
                  child: Padding(padding: const EdgeInsets.only(top: _top + 6), child: time),
                ),
              Padding(
                padding: const EdgeInsets.only(top: _top),
                child: Container(
                  width: _dot,
                  height: _dot,
                  decoration: const BoxDecoration(color: Color(0xFFE3F0E9), shape: BoxShape.circle),
                  child: Icon(_iconOf(item), size: 17, color: AppColors.passport),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Container(
                  constraints: const BoxConstraints(minHeight: 74),
                  decoration: last
                      ? null
                      : const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.borderLight))),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (stacked) time,
                            Text(brief.title,
                                style: const TextStyle(
                                    fontSize: 15, height: 1.35, fontWeight: FontWeight.w600, color: AppColors.ink)),
                            if (brief.sub.isNotEmpty)
                              Text(brief.sub,
                                  style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.textSecondary)),
                            if (item.alert.isNotEmpty)
                              Text(item.alert,
                                  style: const TextStyle(
                                      fontSize: 13, height: 1.4, fontWeight: FontWeight.w600, color: AppColors.redText)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      if (photo)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(width: 66, height: 54, child: SightThumb(sight)),
                        )
                      else
                        const Icon(LucideIcons.chevronRight, size: 20, color: AppColors.muted),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Sheet extends StatelessWidget {
  final PlanItem item;
  final VoidCallback? onSkip, onSight;
  const _Sheet({required this.item, this.onSkip, this.onSight});

  @override
  Widget build(BuildContext context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                item.minutes > 0 ? '${clock(item.start)} – ${clock(item.end)}' : clock(item.start),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.teal),
              ),
              const SizedBox(height: 2),
              Text(item.title, style: AppTheme.display(20)),
              if (item.note.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(item.note, style: const TextStyle(fontSize: 15, height: 1.5, color: AppColors.textSecondary)),
              ],
              if (item.alert.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(item.alert,
                    style: const TextStyle(
                        fontSize: 15, height: 1.5, fontWeight: FontWeight.w600, color: AppColors.redText)),
              ],
              const SizedBox(height: 16),
              if (onSight != null) ...[
                ElevatedButton(onPressed: onSight, child: Text(say('Xem điểm đến', 'See this place'))),
                const SizedBox(height: 10),
              ],
              if (onSkip != null)
                OutlinedButton(
                  onPressed: onSkip,
                  style: OutlinedButton.styleFrom(foregroundColor: AppColors.redText),
                  child: Text(say('Bỏ khỏi lịch', 'Remove from the plan')),
                )
              else
                OutlinedButton(onPressed: () => Navigator.pop(context), child: Text(say('Đóng', 'Close'))),
            ],
          ),
        ),
      );
}
