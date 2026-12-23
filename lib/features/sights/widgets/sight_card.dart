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
  const SightCard({super.key, required this.sight, required this.width});

  @override
  Widget build(BuildContext context) {
    final guide = audioGuideFor(sight.id);
    final name = say(sight.name, guide?.english.title ?? sight.name);
    // Trang điểm đến chưa có tiếng Anh: khách chọn English thì mở thẳng bài nghe tiếng Anh.
    final english = GuideVoice.inEnglish && guide != null;
    return SizedBox(
      width: width,
      child: Stack(
        children: [
          Pressable(
            onTap: () => english
                ? context.push('/listen/${sight.id}', extra: listenFromApp)
                : context.push('/sight/${sight.id}'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    width: width,
                    height: width * 0.68,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        sight.thumb == null
                            ? const _NoPhoto()
                            : Image.asset(
                                sight.thumb!,
                                fit: BoxFit.cover,
                                excludeFromSemantics: true,
                                errorBuilder: (_, __, ___) => const _NoPhoto(),
                              ),
                        if (guide != null) Positioned(left: 8, bottom: 8, child: _AudioBadge(guide.length)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(name, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, letterSpacing: -0.2)),
                const SizedBox(height: 1),
                Text(say(sight.sub, guide?.english.sub ?? 'In Vietnamese'), style: const TextStyle(fontSize: 13, color: AppColors.muted)),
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

class _NoPhoto extends StatelessWidget {
  const _NoPhoto();

  @override
  Widget build(BuildContext context) => const ColoredBox(
        color: AppColors.tealLight,
        child: Center(child: Icon(LucideIcons.image, color: AppColors.teal, size: 32)),
      );
}
