import '../../../core/services/language.dart';
import '../../../core/services/search_keyword.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/data/service_kinds.dart';
import '../../../core/theme/app_theme.dart';
import '../../map/data/map_focus.dart';
import '../../reviews/widgets/place_reviews.dart';
import '../../reviews/widgets/stars.dart';
import '../data/places.dart';
import '../widgets/place_card.dart';
import '../widgets/place_facts.dart';
import '../../../core/services/here.dart';
import '../../../core/widgets/favorite_button.dart';
import '../../../core/widgets/not_found_view.dart';
import '../../../core/widgets/home_leading.dart';
import '../../../core/widgets/section_title.dart';

class PlaceDetailScreen extends StatefulWidget {
  final String placeId;
  const PlaceDetailScreen({super.key, required this.placeId});

  @override
  State<PlaceDetailScreen> createState() => _PlaceDetailScreenState();
}

class _PlaceDetailScreenState extends State<PlaceDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => SearchKeyword.clear());
    Here.instance.refresh();
  }

  @override
  Widget build(BuildContext context) =>
      ListenableBuilder(listenable: Places.instance, builder: (context, _) => _page(context));

  Widget _page(BuildContext context) {
    final place = placeById(widget.placeId);
    if (place == null) {
      return NotFoundView(message: say('Cơ sở này không còn nữa', 'This place is no longer listed'));
    }

    final photo = place.photoAt != null;
    final kind = ServiceKind.of(place.category);
    final point = pointOf(place.id);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            leading: homeLeading(context),
            pinned: true,
            backgroundColor: AppColors.ground,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: FavoriteButton(id: place.id, name: place.shownName),
              ),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 32),
            sliver: SliverList.list(
              children: [
                if (photo)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: ClipRRect(
                      borderRadius: AppCard.radius,
                      child: AspectRatio(
                        aspectRatio: 4 / 3,
                        child: PlacePhoto(place, empty: const ColoredBox(color: AppColors.placeholder)),
                      ),
                    ),
                  ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!photo) ...[KindTile(place.category, size: 60), const SizedBox(width: 14)],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(kind?.title ?? place.category,
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: kind?.color ?? AppColors.teal)),
                          const SizedBox(height: 1),
                          Semantics(
                            header: true,
                            child: Text(place.shownName,
                                style: const TextStyle(
                                    fontSize: 22, height: 1.3, fontWeight: FontWeight.w700, letterSpacing: -0.3)),
                          ),
                          const SizedBox(height: 4),
                          VerifiedLine(place, full: true),
                          RatingLine(place.id, padding: const EdgeInsets.only(top: 3)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  decoration: AppCard.box,
                  child: Column(
                    children: [
                      if (!place.isUtility) ...[
                        _Fact(
                          LucideIcons.banknote,
                          text: place.shownPrice,
                          strong: place.hasPrice,
                          note: place.hasPrice ? say('Giá tham khảo, nên hỏi lại khi đặt', 'Guide price, ask when you book') : null,
                        ),
                        const _Line(),
                      ],
                      _Fact(LucideIcons.clock, child: PlaceStatus(place, icon: false)),
                      const _Line(),
                      _Fact(
                        LucideIcons.mapPin,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PlaceWhere(place, text: place.shownAddress, large: true),
                            if (point != null)
                              TextButton.icon(
                                onPressed: () {
                                  MapFocus.pointId.value = point.id;
                                  context.go('/map');
                                },
                                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(44, 44)),
                                icon: const Icon(LucideIcons.mapPinned, size: 18),
                                label: Text(say('Xem trên bản đồ', 'See on the map')),
                              )
                            // Tour không có một chỗ cố định để đánh dấu.
                            else if (place.category != 'tour')
                              Text(say('Chưa có thông tin vị trí', 'Location unavailable'), style: _small),
                          ],
                        ),
                      ),
                      const _Line(),
                      _Fact(
                        LucideIcons.phone,
                        text: place.hasPhone ? place.phone : say('Chưa có số điện thoại', 'No phone number yet'),
                        strong: place.hasPhone,
                      ),
                    ],
                  ),
                ),
                if (!place.isUtility) ...[const SizedBox(height: 12), AddToTripButton(place)],
                if (place.description.isNotEmpty || place.tags.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  SectionTitle(say('Giới thiệu', 'About')),
                ],
                if (place.description.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(place.shownDescription,
                      style: const TextStyle(fontSize: 15, height: 1.6, color: AppColors.textSecondary)),
                ],
                if (place.tags.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final tag in place.shownTags.split(' · '))
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(color: AppColors.tealLight, borderRadius: BorderRadius.circular(20)),
                          child: Text(tag,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.tealDark)),
                        ),
                    ],
                  ),
                ],
                if (!place.isUtility) ...[const SizedBox(height: 26), PlaceReviews(place)],
              ],
            ),
          ),
        ],
      ),
      // Gọi, Zalo, chỉ đường luôn ở tầm ngón cái dù cuộn tới đâu.
      bottomNavigationBar: !PlaceActions.any(place)
          ? null
          : DecoratedBox(
              decoration: const BoxDecoration(color: AppColors.surface, border: Border(top: AppCard.line)),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [PlaceActions(place, note: false)]),
                ),
              ),
            ),
    );
  }
}

const _small = TextStyle(fontSize: 13, height: 1.45, color: AppColors.muted);

class _Line extends StatelessWidget {
  const _Line();

  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, indent: 48, endIndent: 16, color: AppColors.borderLight);
}

/// Một dòng thông tin: biểu tượng bên trái, nội dung và lời giải thích bên phải.
class _Fact extends StatelessWidget {
  final IconData icon;
  final String? text;
  final bool strong;
  final String? note;
  final Widget? child;
  const _Fact(this.icon, {this.text, this.strong = false, this.note, this.child});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(padding: const EdgeInsets.only(top: 1.5), child: Icon(icon, size: 19, color: AppColors.teal)),
            const SizedBox(width: 13),
            Expanded(
              child: child ??
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        text!,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.4,
                          fontWeight: strong ? FontWeight.w700 : FontWeight.w400,
                          color: strong ? AppColors.text : AppColors.muted,
                        ),
                      ),
                      if (note case final n?) Text(n, style: _small),
                    ],
                  ),
            ),
          ],
        ),
      );
}
