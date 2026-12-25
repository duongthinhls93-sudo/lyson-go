import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/favorite_button.dart';
import '../../../core/widgets/pressable.dart';
import '../../listen/data/audio_guides.dart';
import '../data/sights.dart';

/// Thẻ một điểm đến: ảnh, nút lưu, độ dài bài nghe (nếu có), tên.
class SightCard extends StatelessWidget {
  final Sight sight;
  final double width;

  /// Ghi thêm cấp xếp hạng di tích dưới tên, dùng ở danh sách đầy đủ.
  final bool showHeritage;

  /// Thẻ trải hết bề ngang: ảnh thấp hơn và dùng ảnh lớn cho nét.
  final bool wide;
  const SightCard({
    super.key,
    required this.sight,
    required this.width,
    this.showHeritage = false,
    this.wide = false,
  });

  @override
  Widget build(BuildContext context) {
    final guide = audioGuideFor(sight.id);
    final name = sight.shownName;
    return SizedBox(
      width: width,
      child: Stack(
        children: [
          Pressable(
            onTap: () => context.push('/sight/${sight.id}'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    width: width,
                    height: width * (wide ? 0.5 : 0.68),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        sight.thumb == null
                            ? _NoPhoto(sight.group.icon)
                            : Image.asset(
                                wide ? sight.photos.first.asset : sight.thumb!,
                                fit: BoxFit.cover,
                                excludeFromSemantics: true,
                                errorBuilder: (_, __, ___) => _NoPhoto(sight.group.icon),
                              ),
                        if (guide != null) Positioned(left: 8, bottom: 8, child: _AudioBadge(guide.length)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(name, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, letterSpacing: -0.2)),
                const SizedBox(height: 1),
                Text(sight.shownSub, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                if (showHeritage && sight.heritage != null) ...[
                  const SizedBox(height: 3),
                  HeritageLabel(sight),
                ],
              ],
            ),
          ),
          Positioned(right: 2, top: 2, child: FavoriteButton(id: sight.id, name: name)),
        ],
      ),
    );
  }
}

class _AudioBadge extends StatelessWidget {
  final String length;
  const _AudioBadge(this.length);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: say('Có bài nghe $length', 'Audio guide $length'),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.tealDark.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(LucideIcons.headphones, size: 13, color: Colors.white),
            const SizedBox(width: 5),
            Text(length, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
          ],
        ),
      ),
    );
  }
}

/// "Di tích quốc gia · 2013", có hình huy hiệu.
class HeritageLabel extends StatelessWidget {
  final Sight sight;
  const HeritageLabel(this.sight, {super.key});

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(LucideIcons.award, size: 15, color: AppColors.gold),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              sight.shownHeritage!,
              style: const TextStyle(fontSize: 12.5, height: 1.35, fontWeight: FontWeight.w600, color: AppColors.gold),
            ),
          ),
        ],
      );
}

class _NoPhoto extends StatelessWidget {
  final IconData icon;
  const _NoPhoto(this.icon);

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: AppColors.tealLight,
        child: Center(child: Icon(icon, color: AppColors.teal, size: 32)),
      );
}
