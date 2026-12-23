import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/pressable.dart';
import '../data/trip_fit.dart';
import '../data/trip_plan.dart';

/// Lối vào chuyến đi của khách, hoặc lời mời lập chuyến đi khi chưa có.
class MyTripCard extends StatelessWidget {
  /// Mời lập chuyến mới, kể cả khi còn chuyến cũ đã đi xong.
  final bool invite;
  const MyTripCard({super.key, this.invite = false});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: TripStore.instance,
      builder: (context, _) {
        final p = invite ? null : TripStore.instance.plan;
        final kept = p == null ? TripStore.instance.placeIds.length : 0;
        final range = p == null
            ? ''
            : p.days == 1
                ? dayMonth(p.start.day, p.start.month)
                : '${dayMonth(p.start.day, p.start.month)} – ${dayMonth(p.end.day, p.end.month)}';
        return Pressable(
          onTap: () => context.push(p == null ? '/trip/edit' : '/trip'),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              boxShadow: AppShadows.card,
            ),
            child: Row(
              children: [
                const IconTile(LucideIcons.luggage),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p == null ? say('Lập chuyến đi của bạn', 'Plan your trip') : say('Chuyến đi $range', 'Your trip $range'),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        kept > 0
                            ? say('Đang giữ $kept nơi bạn đã thêm. Lập chuyến để app xếp lịch.',
                                '$kept ${kept == 1 ? 'place' : 'places'} kept. Plan a trip and the app will use ${kept == 1 ? 'it' : 'them'}.')
                            : p == null
                            ? say('App xếp lịch theo giờ tàu, sở thích và tính chi phí',
                                'A plan around ferry times and your interests, with costs')
                            : '${say('${p.people} người', '${p.people} ${p.people == 1 ? 'person' : 'people'}')} · ${!timesFit(p) ? say('Giờ tàu chưa ổn, cần đổi chuyến', 'Ferry times do not work, please change') : p.out == null || p.back == null ? say('Chưa chọn đủ chuyến tàu', 'Ferries not chosen yet') : say('Đã chọn tàu đi và về', 'Both ferries chosen')}',
                        style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                const Icon(LucideIcons.chevronRight, size: 20, color: AppColors.muted),
              ],
            ),
          ),
        );
      },
    );
  }
}
