import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/here.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/favorite_button.dart';
import '../../../core/widgets/pressable.dart';
import '../../passport/data/passport.dart' show formatMeters;
import '../data/sample_places.dart';
import 'place_facts.dart';

/// Thẻ khách sạn, quán ăn, tour, thuê xe. Có ảnh thật thì ảnh lớn nằm trên cùng;
/// chưa có thì chỉ chừa một ô nhỏ bên trái.
class PlaceCard extends StatelessWidget {
  final Place place;
  const PlaceCard(this.place, {super.key});

  @override
  Widget build(BuildContext context) {
    final p = place, hasPhoto = p.photoAt != null;
    final heart = FavoriteButton(id: p.id, name: p.shownName, background: hasPhoto ? Colors.white : AppColors.ground);
    return Pressable(
      onTap: () => context.push('/place/${p.id}'),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          boxShadow: AppShadows.card,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasPhoto)
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PlacePhoto(p, empty: const ColoredBox(color: AppColors.placeholder)),
                    Positioned(top: 6, right: 6, child: heart),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!hasPhoto) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: SizedBox.square(dimension: 84, child: NoPhoto(p.category)),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(child: _Title(p)),
                      if (!hasPhoto) Transform.translate(offset: const Offset(6, -6), child: heart),
                    ],
                  ),
                  const SizedBox(height: 12),
                  PriceLine(p),
                  const SizedBox(height: 8),
                  PlaceStatus(p),
                  const SizedBox(height: 12),
                  PlaceActions(p),
                  const SizedBox(height: 8),
                  AddToTripButton(p),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  final Place place;
  const _Title(this.place);

  @override
  Widget build(BuildContext context) {
    final p = place;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(p.shownName, style: const TextStyle(fontSize: 16, height: 1.3, fontWeight: FontWeight.w700)),
        const SizedBox(height: 3),
        VerifiedLine(p),
        const SizedBox(height: 3),
        PlaceWhere(p),
        if (p.tags.isNotEmpty) ...[
          const SizedBox(height: 3),
          Text(p.shownTags, style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.textSecondary)),
        ],
      ],
    );
  }
}

/// "An Hải, Đảo Lớn · cách bạn 850 m".
class PlaceWhere extends StatelessWidget {
  final Place place;
  final String? text;
  const PlaceWhere(this.place, {super.key, this.text});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Here.instance,
        builder: (_, __) {
          final m = metersTo(place);
          return Text.rich(
            TextSpan(
              text: text ?? place.shownArea,
              children: [
                if (m != null)
                  TextSpan(
                    // Dấu cách không ngắt dòng, để số và đơn vị luôn đi cùng nhau.
                    text: ' · ${say('cách bạn ${formatMeters(m)}', '${formatMeters(m)} away').replaceAll(' ', '\u00A0')}',
                    style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.teal),
                  ),
              ],
            ),
            style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted),
          );
        },
      );
}

class PriceLine extends StatelessWidget {
  final Place place;
  const PriceLine(this.place, {super.key});

  @override
  Widget build(BuildContext context) => Text.rich(
        TextSpan(
          text: place.hasPrice ? '${say('Giá tham khảo', 'Guide price')}  ' : '',
          style: const TextStyle(fontSize: 13, color: AppColors.muted),
          children: [
            TextSpan(
              text: place.shownPrice,
              style: TextStyle(
                fontSize: place.hasPrice ? 15 : 13.5,
                fontWeight: place.hasPrice ? FontWeight.w700 : FontWeight.w500,
                color: place.hasPrice ? AppColors.text : AppColors.muted,
              ),
            ),
          ],
        ),
      );
}
