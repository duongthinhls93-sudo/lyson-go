import '../../../core/services/language.dart';
import '../../../core/services/search_keyword.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/data/service_kinds.dart';
import '../../../core/theme/app_theme.dart';
import '../../map/data/map_focus.dart';
import '../data/places.dart';
import '../widgets/place_card.dart';
import '../widgets/place_facts.dart';
import '../../../core/services/here.dart';
import '../../../core/widgets/favorite_button.dart';
import '../../../core/widgets/not_found_view.dart';
import '../../../core/widgets/home_leading.dart';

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
          if (place.photoAt != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: AspectRatio(
                    aspectRatio: 4 / 3,
                    child: PlacePhoto(place, empty: const ColoredBox(color: AppColors.placeholder)),
                  ),
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(place.shownName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  _categoryBadge(place.category),
                  const SizedBox(height: 10),
                  VerifiedLine(place, full: true),
                  const SizedBox(height: 14),
                  PriceLine(place),
                  const SizedBox(height: 10),
                  PlaceStatus(place),
                  const SizedBox(height: 16),
                  PlaceActions(place),
                  const SizedBox(height: 8),
                  AddToTripButton(place),
                  const SizedBox(height: 18),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(LucideIcons.mapPin, size: 18, color: AppColors.muted),
                      const SizedBox(width: 8),
                      Expanded(child: PlaceWhere(place, text: place.shownAddress)),
                    ],
                  ),
                  if (place.hasPhone) ...[
                    const SizedBox(height: 10),
                    _infoRow(LucideIcons.phone, place.phone),
                  ],
                  const SizedBox(height: 10),
                  _infoRow(LucideIcons.messageSquareText, say('Chưa có đánh giá', 'No reviews yet')),
                  if (pointOf(place.id) case final point?) ...[
                    const SizedBox(height: 6),
                    TextButton.icon(
                      onPressed: () {
                        MapFocus.pointId.value = point.id;
                        context.go('/map');
                      },
                      style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(44, 44)),
                      icon: const Icon(LucideIcons.map, size: 18),
                      label: Text(say('Xem trên bản đồ', 'See on the map')),
                    ),
                  ],
                  if (place.description.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(say('Giới thiệu', 'About'), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        Text(
                          place.shownDescription,
                          style: const TextStyle(fontSize: 14, height: 1.6, color: AppColors.text),
                        ),
                      ],
                    ),
                  ),
                  ],
                  if (place.tags.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: place.shownTags.split(' · ').map((tag) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.teal.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(tag, style: TextStyle(fontSize: 13, color: AppColors.teal, fontWeight: FontWeight.w500)),
                    )).toList(),
                  ),
                  ],
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoryBadge(String cat) {
    final kind = ServiceKind.of(cat);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.teal.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(kind?.icon ?? LucideIcons.mapPin, size: 14, color: AppColors.teal),
          const SizedBox(width: 4),
          Text(kind?.title ?? cat, style: TextStyle(fontSize: 12, color: AppColors.teal, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.muted),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 14, height: 1.4))),
      ],
    );
  }
}
