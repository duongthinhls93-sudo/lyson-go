import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/favorites.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/favorite_button.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/section_title.dart';
import '../../sights/data/sights.dart';
import '../../sights/widgets/sight_thumb.dart';

/// Ba điểm hiện trong Bộ sưu tập: nơi khách vừa lưu đứng trước, còn chỗ thì gợi ý thêm.
List<Sight> collectionOf(Set<String> saved) {
  const suggested = ['sight_tovo', 'sight_daobe', 'sight_thoiloi'];
  final ids = {...saved.toList().reversed.where((id) => sightById(id) != null), ...suggested}.take(3).toSet();
  // Lưu ngay nơi đang được gợi ý thì các ô đứng yên, không nhảy chỗ dưới tay khách.
  return [for (final id in ids.containsAll(suggested) ? suggested : ids) sightById(id)!];
}

/// Bộ sưu tập ở tab Cá nhân: ảnh các điểm đã lưu và lối sang danh sách đầy đủ.
class Collection extends StatelessWidget {
  const Collection({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Favorites.instance,
        builder: (context, _) {
          final saved = Favorites.instance.ids, shown = collectionOf(saved);
          final none = !shown.any((s) => saved.contains(s.id));
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SectionTitle(say('Bộ sưu tập', 'Collection'), serif: true),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => context.push('/saved'),
                    style: TextButton.styleFrom(padding: const EdgeInsets.only(left: 8), minimumSize: const Size(44, 44)),
                    child: Text(say('Xem đã lưu', 'See saved')),
                  ),
                ],
              ),
              if (none)
                Text(
                  say('Bạn chưa lưu nơi nào. Chạm hình tim ở nơi bạn thích.', 'Nothing saved yet. Tap a heart on a place you like.'),
                  style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted),
                ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [for (final s in shown) Expanded(child: _Tile(s, saved: saved.contains(s.id)))],
              ),
            ],
          );
        },
      );
}

class _Tile extends StatelessWidget {
  final Sight sight;
  final bool saved;
  const _Tile(this.sight, {required this.saved});

  @override
  Widget build(BuildContext context) => Stack(
        children: [
          Pressable(
            onTap: () => context.push('/sight/${sight.id}'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: AspectRatio(aspectRatio: 1.12, child: SightThumb(sight)),
                ),
                const SizedBox(height: 7),
                Text(sight.shownName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, height: 1.3, fontWeight: FontWeight.w500, color: AppColors.ink)),
              ],
            ),
          ),
          // Nơi đã lưu thì không cần nút, ảnh thoáng hơn. Bỏ lưu ở trang của nơi đó.
          if (!saved) Positioned(top: 0, right: 0, child: FavoriteButton(id: sight.id, name: sight.shownName)),
        ],
      );
}
