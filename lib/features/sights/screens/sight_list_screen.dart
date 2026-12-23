import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/favorites.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/language_switch.dart';
import '../../../core/widgets/section_title.dart';
import '../../booking/data/places.dart';
import '../../booking/data/sample_places.dart' show Place;
import '../../booking/widgets/place_card.dart';
import '../data/sights.dart';
import '../widgets/sight_card.dart';
import '../../../core/widgets/home_leading.dart';

/// Tất cả điểm đến, hoặc chỉ những điểm khách đã lưu.
class SightListScreen extends StatelessWidget {
  final bool savedOnly;
  const SightListScreen({super.key, this.savedOnly = false});

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder(valueListenable: AppLanguage.changes, builder: (context, _, __) => _page(context));

  Widget _page(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: homeLeading(context),
        titleSpacing: 4,
        // Máy hẹp: thu nhỏ tên trang thay vì cắt thành "Địa điểm …".
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(savedOnly
              ? say('Địa điểm đã lưu', 'Saved places')
              : say('Điểm đến nổi bật', 'Places to see')),
        ),
        actions: const [Padding(padding: EdgeInsets.only(right: 14), child: LanguageSwitch())],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([Favorites.instance, Places.instance]),
        builder: (context, _) {
          final shown = savedOnly ? sights.where((s) => Favorites.instance.contains(s.id)).toList() : sights;
          final places = savedOnly ? allPlaces.where((p) => Favorites.instance.contains(p.id)).toList() : const <Place>[];
          final none = shown.isEmpty && places.isEmpty;
          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
            children: [
              if (none)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 12),
                  child: Text(
                    say('Bạn chưa lưu địa điểm nào. Bấm hình trái tim để lưu lại đây.',
                        'You have no saved places yet. Tap a heart to keep it here.'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 15, height: 1.5, color: AppColors.muted),
                  ),
                ),
              if (savedOnly && none)
                OutlinedButton(onPressed: () => context.push('/sights'), child: Text(say('Xem điểm đến', 'See places'))),
              LayoutBuilder(
                builder: (_, box) => Wrap(
                  spacing: 14,
                  runSpacing: 20,
                  children: [for (final s in shown) SightCard(sight: s, width: (box.maxWidth - 14) / 2)],
                ),
              ),
              if (places.isNotEmpty) ...[
                if (shown.isNotEmpty) const SizedBox(height: 26),
                SectionTitle(say('Cơ sở dịch vụ', 'Stays, food and services')),
                const SizedBox(height: 12),
                for (final p in places) Padding(padding: const EdgeInsets.only(bottom: 14), child: PlaceCard(p)),
              ],
              if (!savedOnly) ...[
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: () => context.push('/listen'),
                  icon: const Icon(LucideIcons.headphones, size: 18),
                  label: Text(say('Các bài nghe thuyết minh', 'All audio guides')),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
