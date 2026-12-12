import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';

class SpotCarousel extends StatelessWidget {
  const SpotCarousel({super.key});

  static const _spots = [
    _Spot(
      id: 'sight_daobe',
      name: 'Đảo Bé',
      sub: 'San hô, biển xanh',
      icon: Icons.scuba_diving,
      gradient: [Color(0xFF00B4D8), Color(0xFF0077B6)],
      rating: 4.9,
      route: '/map',
    ),
    _Spot(
      id: 'sight_tovo',
      name: 'Cổng Tò Vò',
      sub: 'Hoàng hôn, vòm đá',
      icon: Icons.landscape,
      gradient: [Color(0xFFFF8A65), Color(0xFFD84315)],
      rating: 4.8,
      route: '/map',
    ),
    _Spot(
      id: 'h1',
      name: 'Homestay Cô Thuần',
      sub: 'Thân thiện, đón cảng',
      image: 'assets/images/h1.png',
      rating: 4.9,
      route: '/place/h1',
    ),
    _Spot(
      id: 'sight_thoiloi',
      name: 'Đỉnh Thới Lới',
      sub: 'Miệng núi lửa',
      icon: Icons.terrain,
      gradient: [Color(0xFF66BB6A), Color(0xFF2E7D32)],
      rating: 4.7,
      route: '/map',
    ),
    _Spot(
      id: 'e1',
      name: 'NH Long Hiền',
      sub: 'Hải sản, gỏi tỏi non',
      image: 'assets/images/e1.png',
      rating: 4.3,
      route: '/place/e1',
    ),
    _Spot(
      id: 't1',
      name: 'Tour Đảo Bé',
      sub: 'Lặn san hô, cano',
      image: 'assets/images/t1.png',
      rating: 4.7,
      route: '/place/t1',
    ),
    _Spot(
      id: 'sight_chuahang',
      name: 'Chùa Hang',
      sub: 'Hang đá, tâm linh',
      icon: Icons.temple_buddhist,
      gradient: [Color(0xFFAB47BC), Color(0xFF6A1B9A)],
      rating: 4.6,
      route: '/map',
    ),
    _Spot(
      id: 'sight_hangcau',
      name: 'Hang Câu',
      sub: 'Vách đá, nước trong',
      icon: Icons.water,
      gradient: [Color(0xFF26C6DA), Color(0xFF00838F)],
      rating: 4.5,
      route: '/map',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _spots.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) {
          final spot = _spots[i];
          return GestureDetector(
            onTap: () => context.push(spot.route),
            child: SizedBox(
              width: 156,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 120,
                      width: double.infinity,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          _buildImage(spot),
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: Container(
                              height: 40,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Colors.transparent, Colors.black.withValues(alpha: 0.5)],
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 6,
                            right: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.9),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.star_rounded, color: Color(0xFFFFA726), size: 14),
                                  const SizedBox(width: 2),
                                  Text(
                                    spot.rating.toString(),
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF3D3210)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Container(
                        color: Colors.white,
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              spot.name,
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              spot.sub,
                              style: TextStyle(fontSize: 12, color: AppColors.muted),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildImage(_Spot spot) {
    if (spot.image != null) {
      return Image.asset(
        spot.image!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildGradientPlaceholder(spot),
      );
    }
    return _buildGradientPlaceholder(spot);
  }

  Widget _buildGradientPlaceholder(_Spot spot) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: spot.gradient ?? [AppColors.teal, const Color(0xFF0A5A63)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(spot.icon ?? Icons.place, color: Colors.white.withValues(alpha: 0.6), size: 40),
      ),
    );
  }
}

class _Spot {
  final String id;
  final String name;
  final String sub;
  final String? image;
  final IconData? icon;
  final List<Color>? gradient;
  final double rating;
  final String route;

  const _Spot({
    required this.id,
    required this.name,
    required this.sub,
    this.image,
    this.icon,
    this.gradient,
    required this.rating,
    required this.route,
  });
}
