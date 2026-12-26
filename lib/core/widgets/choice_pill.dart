import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'pressable.dart';

/// Nút lọc dùng chung cho mọi màn hình.
class ChoicePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const ChoicePill({super.key, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      selected: selected,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.tealLight : AppColors.surface,
          border: Border.all(color: selected ? AppColors.teal : AppColors.border),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? AppColors.tealDark : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
