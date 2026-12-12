import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';

class SpotCarousel extends StatelessWidget {
  const SpotCarousel({super.key});

  static const _spots = [
    _Spot('Đảo Bé', 'Biển, san hô'),
    _Spot('Chùa Hang', 'Địa chất, tâm linh'),
    _Spot('Đỉnh Thới Lới', 'Địa chất, tâm linh'),
    _Spot('Cổng Tò Vò', 'Ngắm cảnh'),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 170,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _spots.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) {
          final spot = _spots[i];
          return GestureDetector(
            onTap: () => context.go('/map'),
            child: SizedBox(
              width: 150,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(14),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 96,
                      width: double.infinity,
                      color: AppColors.placeholder,
                      alignment: Alignment.bottomLeft,
                      padding: const EdgeInsets.all(8),
                      child: Text('Ảnh minh họa', style: TextStyle(fontSize: 11, color: AppColors.tealDark)),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(spot.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 2),
                          Text(spot.kind, style: TextStyle(fontSize: 12, color: AppColors.muted)),
                        ],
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
}

class _Spot {
  final String name, kind;
  const _Spot(this.name, this.kind);
}
