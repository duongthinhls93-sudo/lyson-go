import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/pressable.dart';
import '../../booking/screens/booking_screen.dart';

class ShortcutGrid extends StatelessWidget {
  const ShortcutGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final items = <(IconData, String, VoidCallback)>[
      (Icons.directions_boat_rounded, 'Lịch tàu', () => context.push('/ferry')),
      (Icons.hotel_rounded, 'Lưu trú', () => BookingScreen.open(context, 'stay')),
      (Icons.restaurant_rounded, 'Ăn uống', () => BookingScreen.open(context, 'eat')),
      (Icons.sailing_rounded, 'Tour', () => BookingScreen.open(context, 'tour')),
      (Icons.two_wheeler_rounded, 'Thuê xe', () => BookingScreen.open(context, 'bike')),
      (Icons.menu_book_rounded, 'Cẩm nang', () => context.push('/handbook')),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        children: [
          for (var row = 0; row < items.length; row += 3)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (icon, label, onTap) in items.skip(row).take(3))
                  Expanded(
                    child: Pressable(
                      onTap: onTap,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                        child: Column(
                          children: [
                            IconTile(icon),
                            const SizedBox(height: 6),
                            Text(
                              label,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
