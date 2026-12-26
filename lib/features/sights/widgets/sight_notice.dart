import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';

/// Cảnh báo an toàn hoặc tạm đóng, đặt trước phần giới thiệu để khách không bỏ sót.
class SightNotice extends StatelessWidget {
  final String text;
  const SightNotice(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.alertBg,
          border: Border.all(color: AppColors.alertBorder),
          borderRadius: AppCard.radius,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(LucideIcons.triangleAlert, size: 20, color: AppColors.red),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(say('Cần biết trước khi đến', 'Current notice'),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.redText)),
                  const SizedBox(height: 3),
                  Text(text, style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.text)),
                ],
              ),
            ),
          ],
        ),
      );
}
