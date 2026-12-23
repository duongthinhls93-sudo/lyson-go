import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'pressable.dart';

/// Thanh chuyển giữa các tab con trong một màn hình.
class PillTabs extends StatelessWidget {
  final List<(IconData, String)> tabs;
  final int index;
  final ValueChanged<int> onChanged;
  const PillTabs({super.key, required this.tabs, required this.index, required this.onChanged});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: AppColors.tealLight, borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            for (final (i, (icon, label)) in tabs.indexed)
              Expanded(
                child: Pressable(
                  selected: i == index,
                  onTap: () => onChanged(i),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 44),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == index ? AppColors.teal : null,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(icon, size: 18, color: i == index ? Colors.white : AppColors.tealDark),
                          const SizedBox(width: 8),
                          Text(
                            label,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: i == index ? Colors.white : AppColors.tealDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
}
