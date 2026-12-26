import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/favorites.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/language_switch.dart';
import '../../../core/widgets/link_card.dart';
import '../../../core/widgets/section_title.dart';
import '../../booking/data/places.dart';
import '../../booking/widgets/place_card.dart';
import '../data/sight_photos.dart';
import '../data/sights.dart';
import '../widgets/sight_card.dart';
import '../../../core/widgets/home_leading.dart';

/// Tất cả điểm đến, hoặc chỉ những điểm khách đã lưu.
class SightListScreen extends StatefulWidget {
  final bool savedOnly;
  const SightListScreen({super.key, this.savedOnly = false});

  @override
  State<SightListScreen> createState() => _SightListScreenState();
}

class _SightListScreenState extends State<SightListScreen> {
  /// Nhóm đang lọc, null là xem tất cả.
  SightGroup? _group;

  bool get savedOnly => widget.savedOnly;

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder(valueListenable: AppLanguage.changes, builder: (context, _, __) => _page(context));

  Widget _page(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: homeLeading(context),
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
          if (!savedOnly) return _byGroup(context);
          final shown = sights.where((s) => Favorites.instance.contains(s.id)).toList();
          final places = allPlaces.where((p) => Favorites.instance.contains(p.id)).toList();
          final none = shown.isEmpty && places.isEmpty;
          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
            children: [
              if (none)
                EmptyView(
                  icon: LucideIcons.heart,
                  title: say('Bạn chưa lưu địa điểm nào', 'You have no saved places yet'),
                  text: say('Bấm hình trái tim ở một nơi bạn thích để giữ lại đây.', 'Tap a heart on a place you like to keep it here.'),
                  action: say('Xem điểm đến', 'See places'),
                  onAction: () => context.push('/sights'),
                ),
              _cards(shown),
              if (places.isNotEmpty) ...[
                if (shown.isNotEmpty) const SizedBox(height: 26),
                SectionTitle(say('Cơ sở dịch vụ', 'Stays, food and services')),
                const SizedBox(height: 12),
                for (final p in places) Padding(padding: const EdgeInsets.only(bottom: 14), child: PlaceCard(p)),
              ],
            ],
          );
        },
      ),
    );
  }

  /// Lưới hai cột. Số thẻ lẻ thì thẻ đầu trải hết bề ngang, để không hở một ô.
  static Widget _cards(List<Sight> list, {bool showHeritage = false}) => LayoutBuilder(
        builder: (_, box) => Wrap(
          spacing: 14,
          runSpacing: 20,
          children: [
            for (final (i, s) in list.indexed)
              if (i == 0 && list.length.isOdd && showsPhoto(s))
                SightCard(sight: s, width: box.maxWidth, showHeritage: showHeritage, wide: true)
              else
                SightCard(sight: s, width: (box.maxWidth - 14) / 2, showHeritage: showHeritage),
          ],
        ),
      );

  /// Danh sách đầy đủ: lọc theo nhóm, nơi có ảnh hiện thẻ lớn, nơi chưa có ảnh hiện một dòng.
  Widget _byGroup(BuildContext context) {
    const side = EdgeInsets.symmetric(horizontal: 18);
    return ListView(
      padding: const EdgeInsets.only(top: 8, bottom: 32),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: side,
          child: Row(
            spacing: 8,
            children: [
              for (final g in [null, ...SightGroup.values])
                ChoicePill(
                  label: g == null
                      ? say('Tất cả (${sights.length})', 'All (${sights.length})')
                      : '${g.title} (${_in(g).length})',
                  selected: _group == g,
                  onTap: () => setState(() => _group = g),
                ),
            ],
          ),
        ),
        for (final g in SightGroup.values)
          if (_group == null || _group == g) ...[
            const SizedBox(height: 22),
            Padding(
              padding: side,
              child: Row(
                children: [
                  Icon(g.icon, size: 20, color: AppColors.teal),
                  const SizedBox(width: 8),
                  Expanded(child: SectionTitle(g.title)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (_in(g).where((s) => showsPhoto(s)).toList() case final list when list.isNotEmpty)
              Padding(padding: side, child: _cards(list, showHeritage: true)),
            if (_in(g).where((s) => !showsPhoto(s)).toList() case final list when list.isNotEmpty) ...[
              if (list.length < _in(g).length) const SizedBox(height: 18),
              Padding(
                padding: side,
                child: LinkCard([
                  for (final s in list)
                    LinkRow(
                      g.icon,
                      s.shownName,
                      () => context.push('/sight/${s.id}'),
                      sub: [s.shownSub, if (s.shownHeritage case final h?) h].join('\n'),
                    ),
                ]),
              ),
            ],
          ],
        const SizedBox(height: 24),
        Padding(
          padding: side,
          child: OutlinedButton.icon(
            onPressed: () => context.push('/listen'),
            icon: const Icon(LucideIcons.headphones, size: 18),
            label: Text(say('Các bài nghe thuyết minh', 'All audio guides')),
          ),
        ),
      ],
    );
  }

  static List<Sight> _in(SightGroup g) => sights.where((s) => s.group == g).toList();
}
