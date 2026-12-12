import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../widgets/weather_card.dart';
import '../widgets/sea_status_card.dart';
import '../widgets/today_ferry_card.dart';
import '../widgets/shortcut_grid.dart';
import '../widgets/trip_card.dart';
import '../widgets/spot_carousel.dart';
import '../widgets/season_tips.dart';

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
                  Text(_greeting(), style: TextStyle(fontSize: 14, color: AppColors.muted)),
                  const SizedBox(height: 2),
                  const Text(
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
          const SizedBox(height: 16),
          _buildSearchBar(context),
          const SizedBox(height: 16),
          const WeatherCard(),
          const SizedBox(height: 14),
          const SeaStatusCard(),
          const SizedBox(height: 14),
          const TodayFerryCard(),
          const SizedBox(height: 20),
          const ShortcutGrid(),
          const SizedBox(height: 20),
          const TripCard(),
          const SizedBox(height: 20),
          const Text('Điểm đến nổi bật', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          const SpotCarousel(),
          const SizedBox(height: 20),
          const SeasonTips(),
          const SizedBox(height: 20),
          _buildQuickStats(),
        ],
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().toUtc().add(const Duration(hours: 7)).hour;
    if (hour < 12) return 'Chào buổi sáng,';
    if (hour < 18) return 'Chào buổi chiều,';
    return 'Chào buổi tối,';
  }

  Widget _buildSearchBar(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/search'),
      child: Container(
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
                'Tìm homestay, quán ăn, điểm đến...',
                style: TextStyle(fontSize: 15, color: AppColors.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Lý Sơn trong con số', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.muted)),
          const SizedBox(height: 10),
          Row(
            children: [
              _statItem('10 km²', 'Diện tích'),
              _statItem('~22.000', 'Dân cư'),
              _statItem('~24 km', 'Vòng đảo'),
              _statItem('35 phút', 'Tàu nhanh nhất'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statItem(String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.teal)),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 11, color: AppColors.muted), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
