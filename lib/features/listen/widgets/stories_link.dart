import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/pressable.dart';

/// Lối vào các câu chuyện của đảo, dùng ở Trang chủ.
class StoriesLink extends StatelessWidget {
  const StoriesLink({super.key});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: () => context.push('/listen'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppShadows.card,
        ),
        child: const Row(
          children: [
            IconTile(LucideIcons.headphones),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Nghe chuyện đảo', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  SizedBox(height: 2),
                  Text(
                    'Núi lửa, nghề hành tỏi, lính Hoàng Sa. English audio available.',
                    style: TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted),
                  ),
                ],
              ),
            ),
            Icon(LucideIcons.chevronRight, size: 20, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}
