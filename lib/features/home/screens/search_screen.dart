import '../../../core/services/app_settings.dart';
import '../../../core/data/spots.dart';
import '../../../core/services/language.dart';
import '../../../core/services/search_keyword.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/link_card.dart';
import '../../../core/widgets/section_title.dart';
import '../../../core/widgets/search_again.dart';
import '../../../core/widgets/search_notes.dart';
import '../../booking/screens/booking_screen.dart';
import '../../map/data/map_data.dart' show mapPoints;
import '../../map/data/map_focus.dart';
import '../../map/widgets/place_marker.dart' show pointIcon;
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data/service_kinds.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/vi_text.dart';
import '../../booking/data/places.dart';
import '../../specialty/data/specialties.dart';
import '../widgets/link_rows.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/home_leading.dart';
import '../../sights/widgets/sight_thumb.dart';

/// Khi khách chọn English thì tìm được bằng cả hai thứ tiếng.
String _english(String shown) => AppLanguage.english ? shown : '';

/// Từ khoá có chạm tới trang Đặc sản không.
bool matchesSpecialty(String q) =>
    q.trim().length > 1 && specialties.any((s) => matchesVi('đặc sản quà ${s.name} ${s.sub} ${_english('specialty gift ${tr(s.name)} ${tr(s.sub)}')}', q));

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  /// Gợi ý lúc chưa gõ gì. Câu nào cũng phải tìm ra kết quả.
  static List<String> get suggestions => AppLanguage.english
      ? const ['Chùa Hang', 'Hotel near the port', 'Seafood', 'Đảo Bé tour', 'Motorbike under 150k', 'Sunset', 'Good for kids']
      : const ['Chùa Hang', 'Khách sạn gần cảng', 'Quán ăn hải sản', 'Tour Đảo Bé', 'Thuê xe dưới 150 nghìn', 'Ngắm hoàng hôn', 'Hợp với trẻ em'];

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = KeywordController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_changed);
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _open(Spot s) {
    if (s.route case final route?) {
      context.push(route);
    } else {
      // Cây xăng, ATM... chỉ có trên bản đồ.
      MapFocus.pointId.value = s.id;
      context.go('/map');
    }
  }

  @override
  Widget build(BuildContext context) {
    final query = _controller.text;
    final specialty = matchesSpecialty(query);
    final search = findSpots(query);
    final found = search?.found ?? const <Spot>[], similar = search?.similar ?? const <Spot>[];
    return Scaffold(
      appBar: AppBar(
        leading: homeLeading(context),
        title: Text(say('Tìm kiếm', 'Search')),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
            child: TextField(
              controller: _controller,
              autofocus: true,
              decoration: InputDecoration(
                hintText: say('Tìm điểm đến, quán ăn, homestay...', 'Find sights, food, homestays...'),
                prefixIcon: const Icon(LucideIcons.search),
                suffixIcon: query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(LucideIcons.x),
                        tooltip: say('Xoá chữ đã gõ', 'Clear search'),
                        onPressed: _controller.clear,
                      )
                    : null,
              ),
            ),
          ),
          if (query.trim().isEmpty)
            Expanded(child: _buildSuggestions())
          else if (found.isEmpty && similar.isEmpty && !specialty)
            Expanded(
              child: SingleChildScrollView(
                child: EmptyView(
                  icon: LucideIcons.searchX,
                  title: say('Không tìm thấy kết quả', 'Nothing found'),
                  text: featureOn(AppFeature.assistant)
                      ? say('Thử gõ ngắn hơn, hoặc hỏi trợ lý Lý Sơn.', 'Try a shorter search, or ask the Lý Sơn assistant.')
                      : say('Thử gõ ngắn hơn.', 'Try a shorter search.'),
                  action: featureOn(AppFeature.assistant) ? say('Hỏi trợ lý', 'Ask Lý Sơn Go') : null,
                  onAction: () => context.push('/chat'),
                ),
              ),
            )
          else
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                children: [
                  _buildShortcuts(found),
                  SearchNotes(search!),
                  if (specialty)
                    Padding(padding: const EdgeInsets.only(bottom: 10), child: LinkCard([specialtyRow(context)])),
                  for (final s in found) ...[
                    if (s != found.first) const Divider(height: 1),
                    _buildResultItem(s, search),
                  ],
                  if (similar.isNotEmpty) ...[
                    if (found.isEmpty && !specialty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(say('Chưa có nơi nào khớp đủ các ý.', 'No place matches everything you asked for.'),
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(top: 16, bottom: 4),
                      child: Text(similarTitle(), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.muted)),
                    ),
                    for (final s in similar) _buildResultItem(s, search),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// Mở cùng kết quả này ở Bản đồ hoặc Dịch vụ, từ khoá đi theo.
  Widget _buildShortcuts(List<Spot> found) {
    final onMap = found.where((s) => s.point != null).length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          if (onMap > 0)
            ChoicePill(
              label: say('Xem $onMap nơi trên bản đồ', 'Show $onMap on the map'),
              selected: true,
              onTap: () {
                MapFocus.results.value = true;
                context.go('/map');
              },
            ),
          for (final kind in const [ServiceKind.stay, ServiceKind.eat, ServiceKind.bike, ServiceKind.tour])
            if (found.where((s) => s.category == kind.name).length case final n when n > 0)
              ChoicePill(
                label: '${kind.title} ($n)',
                selected: false,
                onTap: () => BookingScreen.open(context, kind.name, keepKeyword: true),
              ),
        ],
      ),
    );
  }

  Widget _buildSuggestions() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (SearchKeyword.last.isNotEmpty) ...[const SearchAgain(), const SizedBox(height: 20)],
          SectionTitle(say('Tìm kiếm phổ biến', 'Popular searches')),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: SearchScreen.suggestions.map((s) => Pressable(
              onTap: () => _controller.text = s,
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Center(widthFactor: 1, heightFactor: 1, child: Text(s, style: const TextStyle(fontSize: 13))),
              ),
            )).toList(),
          ),
          const SizedBox(height: 28),
          SectionTitle(say('Danh mục', 'Categories')),
          const SizedBox(height: 12),
          LinkCard([
            _category(ServiceKind.stay, say('cơ sở', 'places')),
            _category(ServiceKind.eat, say('quán', 'places')),
            _category(ServiceKind.bike, say('dịch vụ', 'services')),
            _category(ServiceKind.tour, say('tour', 'tours')),
            for (final kind in const [ServiceKind.fuel, ServiceKind.pharmacy])
              if (mapPoints.any((p) => p.category == kind.name)) _onMap(kind),
          ]),
          const SizedBox(height: 12),
          if (featureOn(AppFeature.assistant)) LinkCard([assistantRow(context)]),
        ],
      ),
    );
  }

  /// Cây xăng, tiệm thuốc không có danh sách ở tab Dịch vụ: mở thẳng bản đồ.
  LinkRow _onMap(ServiceKind kind) => LinkRow(
        kind.icon,
        kind.title,
        () {
          MapFocus.layer.value = kind.name;
          context.go('/map');
        },
        sub: say('Xem trên bản đồ', 'See on the map'),
        color: kind.color,
        background: kind.background,
      );

  LinkRow _category(ServiceKind kind, String unit) => LinkRow(
        kind.icon,
        kind.title,
        () => BookingScreen.open(context, kind.name),
        sub: '${allPlaces.where((p) => p.category == kind.name).length} $unit',
        color: kind.color,
        background: kind.background,
      );

  Widget _buildResultItem(Spot s, SpotSearch search) {
    final fact = search.factOf(s);
    final kind = ServiceKind.of(s.category);
    final icon = Icon(
      s.point != null ? pointIcon(s.point!) : kind?.icon ?? LucideIcons.mapPin,
      size: 24,
      color: kind?.color ?? AppColors.teal,
    );
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 6),
      leading: Container(
        width: 56, height: 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: kind?.background ?? AppColors.tealLight,
        ),
        clipBehavior: Clip.antiAlias,
        child: s.sight == null ? icon : SightThumb(s.sight!, empty: icon),
      ),
      title: Text(s.shownName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.shownArea == s.kindName ? s.kindName : '${s.kindName} · ${s.shownArea}',
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (fact.isNotEmpty)
            Text(fact, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.teal)),
        ],
      ),
      trailing: s.point == null
          ? null
          : Icon(LucideIcons.mapPin,
              size: 17, color: AppColors.teal, semanticLabel: say('Có trên bản đồ', 'On the map')),
      onTap: () => _open(s),
    );
  }
}
