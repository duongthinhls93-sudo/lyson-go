import 'package:flutter/material.dart';
import '../../booking/screens/booking_screen.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';

class ShortcutGrid extends StatelessWidget {
  const ShortcutGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      _Item(Icons.directions_boat_rounded, 'Vé tàu', const Color(0xFF0B6E78), const Color(0xFF0E8A96), () => context.push('/ferry')),
      _Item(Icons.home_rounded, 'Lưu trú', const Color(0xFF6A1B9A), const Color(0xFF9C4DCC), () => BookingScreen.open(context, 'stay')),
      _Item(Icons.restaurant_rounded, 'Ăn uống', const Color(0xFFE65100), const Color(0xFFFF8A50), () => BookingScreen.open(context, 'eat')),
      _Item(Icons.terrain_rounded, 'Tour', const Color(0xFF2E7D32), const Color(0xFF4CAF50), () => BookingScreen.open(context, 'tour')),
      _Item(Icons.map_rounded, 'Bản đồ', const Color(0xFF1565C0), const Color(0xFF42A5F5), () => context.go('/map')),
      _Item(Icons.calendar_today_rounded, 'Lịch trình', const Color(0xFF5E4E1E), const Color(0xFF8D7B3E), () => context.go('/itinerary')),
    ];

    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.05,
      children: items.map((item) {
        return GestureDetector(
          onTap: item.onTap,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: AppShadows.soft,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [item.color1.withValues(alpha: 0.12), item.color2.withValues(alpha: 0.06)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(item.icon, color: item.color1, size: 22),
                ),
                const SizedBox(height: 8),
                Text(
                  item.label,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: -0.1),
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
  final Color color1;
  final Color color2;
  final VoidCallback onTap;
  _Item(this.icon, this.label, this.color1, this.color2, this.onTap);
}
