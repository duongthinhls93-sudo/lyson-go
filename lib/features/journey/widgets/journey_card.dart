import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pressable.dart';

/// Khung thẻ chung ở tab Hành trình: biểu tượng, tiêu đề, rồi nội dung.
class JourneyCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? trailing;
  final Color color;
  final List<Widget> children;
  const JourneyCard({
    super.key,
    required this.icon,
    required this.title,
    this.trailing,
    this.color = AppColors.teal,
    required this.children,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(padding: const EdgeInsets.only(top: 2), child: Icon(icon, size: 20, color: color)),
                const SizedBox(width: 10),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(title, style: const TextStyle(fontSize: 17, height: 1.35, fontWeight: FontWeight.w700)),
                  ),
                ),
                if (trailing case final t?)
                  Padding(
                    padding: const EdgeInsets.only(left: 8, top: 2),
                    child: Text(t, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.muted)),
                  ),
              ],
            ),
            ...children,
          ],
        ),
      );
}

/// Một dòng bấm được trong thẻ.
class JourneyRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String? trailing;
  final VoidCallback onTap;
  const JourneyRow({
    super.key,
    required this.icon,
    this.color = AppColors.teal,
    required this.title,
    this.subtitle = '',
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Icon(icon, size: 20, color: color),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                      if (subtitle.isNotEmpty)
                        Text(subtitle, style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted)),
                    ],
                  ),
                ),
                if (trailing case final t?)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Text(t, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.teal)),
                  ),
                const SizedBox(width: 4),
                const Icon(LucideIcons.chevronRight, size: 18, color: AppColors.muted),
              ],
            ),
          ),
        ),
      );
}
