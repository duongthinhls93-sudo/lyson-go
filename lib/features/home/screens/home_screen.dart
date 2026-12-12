import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../widgets/sea_status_card.dart';
import '../widgets/shortcut_grid.dart';
import '../widgets/trip_card.dart';
import '../widgets/spot_carousel.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Xin chào,', style: TextStyle(fontSize: 14, color: AppColors.muted)),
                  const SizedBox(height: 2),
                  Text(
                    'Khám phá Lý Sơn',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: -0.5),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => context.go('/chat'),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.teal,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const Center(
                    child: Text('LS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildSearchBar(context),
          const SizedBox(height: 20),
          const SeaStatusCard(),
          const SizedBox(height: 20),
          const ShortcutGrid(),
          const SizedBox(height: 20),
          const TripCard(),
          const SizedBox(height: 20),
          Text('Điểm đến nổi bật', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          const SpotCarousel(),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.search, color: AppColors.muted, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Tìm homestay, quán ăn, điểm đến…',
              style: TextStyle(fontSize: 15, color: AppColors.muted),
            ),
          ),
        ],
      ),
    );
  }
}
