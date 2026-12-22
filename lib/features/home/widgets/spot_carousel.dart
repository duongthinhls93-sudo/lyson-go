import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../sights/data/sights.dart';

/// Dãy thẻ "Điểm đến nổi bật" ở Trang chủ. Bấm vào thẻ để mở trang chi tiết.
class SpotCarousel extends StatelessWidget {
  const SpotCarousel({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 210,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: sights.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) => _SpotCard(sight: sights[i]),
      ),
    );
  }
}

class _SpotCard extends StatelessWidget {
  final Sight sight;
  const _SpotCard({required this.sight});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${sight.name}. ${sight.sub}',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: AppShadows.card,
        ),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.push('/sight/${sight.id}'),
            child: SizedBox(
              width: 164,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 128,
                    width: double.infinity,
                    child: sight.thumb != null
                        ? Image.asset(
                            sight.thumb!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const _Placeholder(),
                          )
                        : const _Placeholder(),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            sight.name,
                            style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.2),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            sight.sub,
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textSecondary),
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
        ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.tealLight,
      child: Center(
          child: Icon(Icons.photo_outlined, color: AppColors.teal, size: 36)),
    );
  }
}
