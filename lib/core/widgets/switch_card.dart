import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Thẻ có một công tắc: biểu tượng, tên, lời giải thích. [onChanged] null là chưa bấm được.
class SwitchCard extends StatelessWidget {
  final IconData icon;
  final String title, text;
  final bool value, busy;
  final ValueChanged<bool>? onChanged;
  final String? error;

  /// Phần thêm bên dưới lời giải thích.
  final Widget? more;

  const SwitchCard({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
    required this.value,
    required this.onChanged,
    this.busy = false,
    this.error,
    this.more,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(16, 13, 8, 13),
        decoration: AppCard.box,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(padding: const EdgeInsets.only(top: 2), child: Icon(icon, color: AppColors.teal, size: 22)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                      const SizedBox(height: 2),
                      Text(text, style: const TextStyle(fontSize: 13, height: 1.45, color: AppColors.muted)),
                      if (more != null) more!,
                    ],
                  ),
                ),
                SizedBox(
                  height: 44,
                  child: busy
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                        )
                      : Switch(value: value, activeColor: AppColors.teal, onChanged: onChanged),
                ),
              ],
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 34, right: 6),
                child: Text(error!, style: const TextStyle(fontSize: 12.5, color: AppColors.red)),
              ),
          ],
        ),
      );
}
