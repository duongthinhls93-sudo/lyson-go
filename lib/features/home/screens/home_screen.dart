import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../widgets/weather_card.dart';
import '../widgets/sea_status_card.dart';
import '../widgets/today_ferry_card.dart';
import '../widgets/shortcut_grid.dart';
import '../widgets/listen_card.dart';
import '../widgets/trip_card.dart';
import '../widgets/spot_carousel.dart';
import '../widgets/season_tips.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/section_title.dart';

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
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_greeting(), style: const TextStyle(fontSize: 14, color: AppColors.muted)),
                    const SizedBox(height: 2),
                    const Text(
                      'Khám phá Lý Sơn',
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.6, height: 1.2),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Pressable(
                onTap: () => context.push('/chat'),
                label: 'Hỏi trợ lý Lý Sơn',
                child: const IconTile(Icons.chat_bubble_outline_rounded, size: 46),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _buildSearchBar(context),
          const SizedBox(height: 16),
          const SeaStatusCard(),
          const SizedBox(height: 12),
          const TodayFerryCard(),
          const SizedBox(height: 16),
          const ShortcutGrid(),
          const SizedBox(height: 16),
          const WeatherCard(),
          const SizedBox(height: 28),
          const SectionTitle('Điểm đến nổi bật'),
          const SizedBox(height: 12),
          const SpotCarousel(),
          const SizedBox(height: 16),
          const ListenCard(),
          const SizedBox(height: 12),
          const TripCard(),
          const SizedBox(height: 28),
          const SeasonTips(),
          const SizedBox(height: 28),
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
    final search = Pressable(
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
            const Icon(Icons.search_rounded, color: AppColors.teal, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Tìm chỗ ở, quán ăn, điểm đến',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 14, color: AppColors.muted),
              ),
            ),
          ],
        ),
      ),
    );
    return Row(
      children: [
        Expanded(child: search),
        const SizedBox(width: 10),
        Pressable(
          onTap: () => context.push('/scan'),
          label: 'Quét mã QR để nghe thuyết minh',
          child: const IconTile(
            Icons.qr_code_scanner_rounded,
            size: 50,
            color: Colors.white,
            background: AppColors.teal,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickStats() {
    const stats = [
      ('10 km²', 'Diện tích'),
      ('25.600', 'Dân số (2024)'),
      ('24 km', 'Vòng đảo (khoảng)'),
      ('35 phút', 'Tàu nhanh'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Lý Sơn trong con số'),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: AppShadows.soft,
          ),
          child: Column(
            children: [
              for (var i = 0; i < stats.length; i += 2)
                Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (value, label) in stats.skip(i).take(2))
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                value,
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.teal),
                              ),
                              Text(label, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
