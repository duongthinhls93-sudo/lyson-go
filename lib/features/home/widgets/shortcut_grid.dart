import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';

class ShortcutGrid extends StatelessWidget {
  const ShortcutGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      _Item(Icons.directions_boat_outlined, 'Vé tàu', () => context.push('/ferry')),
      _Item(Icons.home_outlined, 'Lưu trú', () => context.go('/booking')),
      _Item(Icons.restaurant_outlined, 'Ăn uống', () => context.go('/booking')),
      _Item(Icons.terrain_outlined, 'Tour', () => context.go('/booking')),
      _Item(Icons.map_outlined, 'Bản đồ', () => context.go('/map')),
      _Item(Icons.calendar_today_outlined, 'Lịch trình', () => context.go('/itinerary')),
    ];

    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.05,
      children: items.map((item) {
        return Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppColors.border),
          ),
          child: InkWell(
            onTap: item.onTap,
            borderRadius: BorderRadius.circular(14),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(item.icon, color: AppColors.teal, size: 26),
                const SizedBox(height: 8),
                Text(
                  item.label,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _Item {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  _Item(this.icon, this.label, this.onTap);
}
