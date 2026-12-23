import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/pressable.dart';

/// Lối vào trang Đặc sản, dùng ở Trang chủ, mục Ăn uống và Tìm kiếm.
class SpecialtyLink extends StatelessWidget {
  const SpecialtyLink({super.key});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: () => context.push('/specialties'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppShadows.card,
        ),
        child: Row(
          children: [
            const IconTile(LucideIcons.shoppingBasket, color: AppColors.sandText, background: AppColors.sand),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(say('Đặc sản, quà mang về', 'Local food and gifts'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(
                    say('Tỏi, hành tím, rong biển và cách chọn mua', 'Garlic, shallots, seaweed and how to choose'),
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
  }
}
