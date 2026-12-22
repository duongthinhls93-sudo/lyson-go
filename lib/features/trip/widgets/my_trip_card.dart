import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/pressable.dart';
import '../data/trip_plan.dart';

/// Lối vào chuyến đi của khách, hoặc lời mời lập chuyến đi khi chưa có.
class MyTripCard extends StatelessWidget {
  const MyTripCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: TripStore.instance,
      builder: (context, _) {
        final p = TripStore.instance.plan;
        final range = p == null
            ? ''
            : p.days == 1
                ? '${p.start.day}/${p.start.month}'
                : '${p.start.day}/${p.start.month} – ${p.end.day}/${p.end.month}';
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
                        p == null ? 'Lập chuyến đi của bạn' : 'Chuyến đi $range',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        p == null
                            ? 'App xếp lịch theo giờ tàu, sở thích và tính chi phí'
                            : '${p.people} người · ${p.out == null || p.back == null ? 'Chưa chọn đủ chuyến tàu' : 'Đã chọn tàu đi và về'}',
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
