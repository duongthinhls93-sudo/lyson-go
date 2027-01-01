import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/bar_space.dart';
import '../../../core/services/location_service.dart';
import '../../../core/data/spots.dart';
import '../../../core/services/here.dart';
import '../../../core/services/language.dart';
import '../../../core/services/search_keyword.dart';
import '../../../core/widgets/search_notes.dart';
import '../../../core/widgets/search_again.dart';
import '../../../core/widgets/tab_title.dart';
import '../../map/data/map_focus.dart';
import '../../../core/widgets/language_switch.dart';
import '../../../core/data/service_kinds.dart';
import '../../../core/theme/app_theme.dart';
import '../../ferry/widgets/ferry_alerts.dart';
import '../../ferry/widgets/ferry_section.dart';
import '../../home/widgets/link_rows.dart';
import '../data/places.dart';
import '../widgets/place_card.dart';
import '../widgets/place_facts.dart' show metersTo;
import '../data/sample_places.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/link_card.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  /// Mục cần mở khi vào tab Dịch vụ từ nơi khác: tau, stay, eat, tour, bike.
  static final requestedSegment = ValueNotifier<String?>(null);
  static bool? _requestedIsland;

  /// Mở mục khác thì bỏ từ khoá cũ, trừ khi đi từ kết quả tìm kiếm sang.
  /// [smallIsland] lọc sẵn theo đảo: true là Đảo Bé, false là Đảo Lớn.
  static void open(BuildContext context, String segment, {bool keepKeyword = false, bool? smallIsland}) {
    if (!keepKeyword) SearchKeyword.text.value = '';
    _requestedIsland = smallIsland;
    requestedSegment.value = segment;
    context.go('/booking');
  }

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  String _seg = 'tau';
  String _areaFilter = 'all';

  /// Null là để app tự xếp: theo tên, hoặc theo đúng ý khách vừa tìm.
  String? _sortBy;
  bool _locating = false;
  final _search = KeywordController();

  @override
  void initState() {
    super.initState();
    BookingScreen.requestedSegment.addListener(_applyRequestedSegment);
    _applyRequestedSegment();
    Here.instance.refresh();
  }

  void _applyRequestedSegment() {
    final seg = BookingScreen.requestedSegment.value;
    if (seg == null) return;
    BookingScreen.requestedSegment.value = null;
    final small = BookingScreen._requestedIsland;
    BookingScreen._requestedIsland = null;
    _selectSeg(seg, area: switch (small) { true => 'dao_be', false => 'dao_lon', null => 'all' });
  }

  void _selectSeg(String seg, {String area = 'all'}) {
    setState(() {
      _seg = seg;
      _areaFilter = area;
      _sortBy = null;
    });
  }

  @override
  void dispose() {
    BookingScreen.requestedSegment.removeListener(_applyRequestedSegment);
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ListenableBuilder(
        listenable: Listenable.merge([AppLanguage.changes, Places.instance, SearchKeyword.text, Here.instance]),
        builder: (context, _) => _page(context),
      );

  Widget _page(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(18, 16, 18, barSpace(context)),
        children: [
          TabTitle(say('Dịch vụ', 'Services'),
              actions: [const LanguageSwitch(), FerryBell(onFindStay: () => _selectSeg('stay'))]),
          const SizedBox(height: 12),
          _buildSegments(),
          const SizedBox(height: 18),
          if (_seg == 'tau') FerrySection(onFindStay: () => _selectSeg('stay')),
          if (_seg == 'stay') _buildPlaceSection('stay'),
          if (_seg == 'eat') ...[
            _buildPlaceSection('eat'),
            const SizedBox(height: 12),
            LinkCard([specialtyRow(context)]),
          ],
          if (_seg == 'tour') _buildPlaceSection('tour'),
          if (_seg == 'bike') _buildPlaceSection('bike'),
        ],
      ),
    );
  }

  Widget _buildSegments() {
    const segs = [
      ('tau', ServiceKind.ferry),
      ('stay', ServiceKind.stay),
      ('eat', ServiceKind.eat),
      ('tour', ServiceKind.tour),
      ('bike', ServiceKind.bike),
    ];
    // Chia đều năm mục để không mục nào bị khuất ở mép phải.
    return SizedBox(
      child: Row(
        children: [
          for (final (id, kind) in segs)
            Expanded(
              child: Pressable(
                onTap: () => _selectSeg(id),
                selected: id == _seg,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
                  decoration: BoxDecoration(
                    color: id == _seg ? AppColors.teal : Colors.transparent,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    children: [
                      Icon(kind.icon, size: 22, color: id == _seg ? Colors.white : AppColors.muted),
                      const SizedBox(height: 5),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          kind.title,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: id == _seg ? Colors.white : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  bool? get _smallIsland => switch (_areaFilter) { 'dao_be' => true, 'dao_lon' => false, _ => null };

  List<Place> _filteredPlaces(String category, SpotSearch? search) {
    var places = [
      if (search == null)
        ...allPlaces.where((p) => p.category == category)
      else
        for (final s in search.found)
          if (s.place case final p? when p.category == category) p,
    ];
    if (_smallIsland case final small?) {
      places = places.where((p) => Spot(place: p, point: pointOf(p.id)).isOn(smallIsland: small)).toList();
    }
    if ((_sortBy ?? _autoSort(search)) == 'name') {
      places.sort((a, b) => a.name.compareTo(b.name));
    } else if (_sortBy == 'price_low') {
      places.sort(comparePrice);
    } else if (_sortBy == 'near') {
      // Nơi chưa có vị trí xếp cuối, theo tên.
      final away = {for (final p in places) p.id: metersTo(p) ?? double.infinity};
      places.sort((a, b) {
        final byDistance = away[a.id]!.compareTo(away[b.id]!);
        return byDistance != 0 ? byDistance : a.name.compareTo(b.name);
      });
    }
    return places;
  }

  static String _autoSort(SpotSearch? search) => search != null && search.ordered ? '' : 'name';

  Widget _buildPlaceSection(String category) {
    final search = findSpots(_search.text);
    final places = _filteredPlaces(category, search);
    final onMap = places.where((p) => pointOf(p.id) != null).length;
    final kind = ServiceKind.of(category)?.title ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _search,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: say('Tìm trong $kind', 'Search in $kind'),
            prefixIcon: const Icon(LucideIcons.search, size: 20),
            suffixIcon: _search.text.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(LucideIcons.x, size: 20),
                    tooltip: say('Xoá chữ đã gõ', 'Clear search'),
                    onPressed: _search.clear,
                  ),
          ),
        ),
        if (SearchKeyword.isEmpty && SearchKeyword.last.isNotEmpty)
          const Padding(padding: EdgeInsets.only(top: 8), child: SearchAgain()),
        const SizedBox(height: 12),
        _buildAreaFilter(),
        const SizedBox(height: 4),
        SizedBox(
          width: double.infinity,
          // Máy hẹp thì nút bản đồ tự xuống hàng dưới.
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            children: [
              _buildSort(_sortBy ?? _autoSort(search), near: onMap > 0),
              if (onMap > 0)
                TextButton.icon(
                  onPressed: () {
                    MapFocus.picked.value = PickedPlaces(
                      category: category,
                      smallIsland: _smallIsland,
                      keyword: _search.text.trim(),
                      placeIds: [for (final p in places) p.id],
                    );
                    context.go('/map');
                  },
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(44, 44)),
                  icon: const Icon(LucideIcons.mapPinned, size: 18),
                  label: Text(say('Xem $onMap nơi trên bản đồ', 'Show $onMap on the map')),
                ),
            ],
          ),
        ),
        if (places.length - onMap case final left when left > 0 && onMap > 0)
          Text(
            say('$left nơi còn lại chưa có vị trí trên bản đồ.',
                left == 1 ? '1 other place has no map location yet.' : '$left other places have no map location yet.'),
            style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
          ),
        if (Here.instance.onIsland != null && onMap > 0)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(say('Khoảng cách tính theo đường thẳng, đường đi thật sẽ dài hơn.', 'Distances are in a straight line. The road is longer.'),
                style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
          ),
        const SizedBox(height: 10),
        if (search != null) SearchNotes(search),
        if (places.isEmpty)
          EmptyView(
            icon: LucideIcons.searchX,
            title: SearchKeyword.isEmpty
                ? say('Không có kết quả', 'No results')
                : say('Không có "${_search.text.trim()}" trong $kind', 'No "${_search.text.trim()}" in $kind'),
            action: SearchKeyword.isEmpty ? null : say('Tìm trong cả app', 'Search the whole app'),
            onAction: () => context.push('/search'),
          )
        else
          for (final p in places) Padding(padding: const EdgeInsets.only(bottom: 14), child: PlaceCard(p)),
      ],
    );
  }

  Widget _buildAreaFilter() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [_areaChip(say('Tất cả',
          'All'), 'all'), _areaChip(say('Đảo Lớn',
          'Main island'), 'dao_lon'), _areaChip(say('Đảo Bé',
          'Đảo Bé'), 'dao_be')],
    );
  }

  Widget _areaChip(String label, String value) => ChoicePill(
        label: label,
        selected: _areaFilter == value,
        onTap: () => setState(() => _areaFilter = value),
      );

  /// Bấm "Gần nhất" mới hỏi quyền xem vị trí.
  Future<void> _sortNear() async {
    final messenger = ScaffoldMessenger.of(context);
    if (Here.instance.onIsland == null) {
      setState(() => _locating = true);
      final found = await Here.instance.ask();
      if (!mounted) return;
      setState(() => _locating = false);
      if (Here.instance.onIsland == null) {
        messenger.showSnackBar(SnackBar(
          content: Text(found
              ? say('Bạn đang không ở Lý Sơn, nên app chưa tính khoảng cách.',
                  'You are not on Lý Sơn, so distances are not shown.')
              : LocationService.problem),
        ));
        return;
      }
    }
    setState(() => _sortBy = 'near');
  }

  /// Cách sắp xếp, gọn trong một nút ghi rõ đang xếp theo gì.
  Widget _buildSort(String current, {required bool near}) {
    final ways = {
      'name': say('Tên A–Z', 'Name A–Z'),
      'price_low': say('Giá thấp trước', 'Lowest price'),
      if (near) 'near': say('Gần nhất', 'Nearest'),
    };
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: PopupMenuButton<String>(
          enabled: !_locating,
          tooltip: say('Sắp xếp', 'Sort'),
          position: PopupMenuPosition.under,
          onSelected: (v) => v == 'near' ? _sortNear() : setState(() => _sortBy = v),
          itemBuilder: (_) => [
            for (final MapEntry(:key, :value) in ways.entries)
              PopupMenuItem(
                value: key,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(value,
                          style: TextStyle(fontSize: 15, fontWeight: key == current ? FontWeight.w700 : FontWeight.w500)),
                    ),
                    if (key == current) const Icon(LucideIcons.check, size: 18, color: AppColors.teal),
                  ],
                ),
              ),
          ],
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(LucideIcons.arrowUpDown, size: 17, color: AppColors.teal),
                const SizedBox(width: 7),
                Text(
                  _locating ? say('Đang tìm vị trí', 'Finding you') : ways[current] ?? say('Sắp xếp', 'Sort'),
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.teal),
                ),
                const SizedBox(width: 4),
                const Icon(LucideIcons.chevronDown, size: 15, color: AppColors.teal),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
