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
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _greeting(),
                    style: TextStyle(fontSize: 13, color: AppColors.muted, letterSpacing: 0.3),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Khám phá Lý Sơn',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.8, height: 1.1),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => context.go('/chat'),
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0B6E78), Color(0xFF0E8A96)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.teal.withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text('LS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15, letterSpacing: 0.5)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _buildSearchBar(context),
          const SizedBox(height: 18),
          const WeatherCard(),
          const SizedBox(height: 14),
          const SeaStatusCard(),
          const SizedBox(height: 14),
          const TodayFerryCard(),
          const SizedBox(height: 24),
          const ShortcutGrid(),
          const SizedBox(height: 24),
          const TripCard(),
          const SizedBox(height: 28),
          Row(
            children: [
              Container(width: 3, height: 18, decoration: BoxDecoration(color: AppColors.teal, borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 8),
              const Text('Điểm đến nổi bật', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.3)),
            ],
          ),
          const SizedBox(height: 14),
          const SpotCarousel(),
          const SizedBox(height: 28),
          const SeasonTips(),
          const SizedBox(height: 24),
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppShadows.card,
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.teal.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.search_rounded, color: AppColors.teal, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Tìm homestay, quán ăn, điểm đến...',
                style: TextStyle(fontSize: 14, color: AppColors.muted),
              ),
            ),
            Icon(Icons.tune_rounded, color: AppColors.muted.withValues(alpha: 0.5), size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'LÝ SƠN TRONG CON SỐ',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.muted, letterSpacing: 1.2),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _statItem('10 km²', 'Diện tích', Icons.crop_square_rounded),
              _statDivider(),
              _statItem('22.000', 'Dân cư (khoảng)', Icons.people_outline_rounded),
              _statDivider(),
              _statItem('24 km', 'Vòng đảo (khoảng)', Icons.route_rounded),
              _statDivider(),
              _statItem('35 phút', 'Tàu nhanh', Icons.speed_rounded),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statDivider() {
    return Container(
      width: 1,
      height: 32,
      color: AppColors.border,
      margin: const EdgeInsets.symmetric(horizontal: 2),
    );
  }

  Widget _statItem(String value, String label, IconData icon) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 16, color: AppColors.teal.withValues(alpha: 0.5)),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.teal)),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 10, color: AppColors.muted), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
