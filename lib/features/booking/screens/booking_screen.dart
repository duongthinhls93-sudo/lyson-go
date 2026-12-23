import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data/spots.dart';
import '../../../core/services/here.dart';
import '../../../core/services/language.dart';
import '../../../core/services/search_keyword.dart';
import '../../../core/widgets/search_notes.dart';
import '../../../core/widgets/search_again.dart';
import '../../map/data/map_focus.dart';
import '../../../core/widgets/language_switch.dart';
import '../../../core/data/service_kinds.dart';
import '../../../core/theme/app_theme.dart';
import '../../ferry/widgets/ferry_alerts.dart';
import '../../ferry/widgets/ferry_section.dart';
import '../../specialty/widgets/specialty_link.dart';
import '../data/places.dart';
import '../widgets/place_card.dart';
import '../widgets/place_facts.dart' show metersTo;
import '../data/sample_places.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/choice_pill.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  /// Mục cần mở khi vào tab Dịch vụ từ nơi khác: tau, stay, eat, tour, bike.
  static final requestedSegment = ValueNotifier<String?>(null);

  /// Mở mục khác thì bỏ từ khoá cũ, trừ khi đi từ kết quả tìm kiếm sang.
  static void open(BuildContext context, String segment, {bool keepKeyword = false}) {
    if (!keepKeyword) SearchKeyword.text.value = '';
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
    _selectSeg(seg);
  }

  void _selectSeg(String seg) {
    setState(() {
      _seg = seg;
      _areaFilter = 'all';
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
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 100),
        children: [
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(say('Dịch vụ', 'Services'),
                      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: -0.5)),
                ),
              ),
              const SizedBox(width: 8),
              const LanguageSwitch(),
              const SizedBox(width: 8),
              FerryBell(onFindStay: () => _selectSeg('stay')),
            ],
          ),
          const SizedBox(height: 12),
          _buildSegments(),
          const SizedBox(height: 18),
          if (_seg == 'tau') FerrySection(onFindStay: () => _selectSeg('stay')),
          if (_seg == 'stay') _buildPlaceSection('stay'),
          if (_seg == 'eat') ...[
            _buildPlaceSection('eat'),
            const SizedBox(height: 12),
            const SpecialtyLink(),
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
        const SizedBox(height: 8),
        _buildSortChips(_sortBy ?? _autoSort(search), near: onMap > 0),
        if (Here.instance.onIsland != null && onMap > 0)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(say('Khoảng cách tính theo đường thẳng, đường đi thật sẽ dài hơn.', 'Distances are in a straight line. The road is longer.'),
                style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
          ),
        const SizedBox(height: 12),
        if (search != null) SearchNotes(search),
        if (onMap > 0) ...[
          OutlinedButton.icon(
            onPressed: () {
              MapFocus.picked.value = PickedPlaces(
                category: category,
                smallIsland: _smallIsland,
                keyword: _search.text.trim(),
                placeIds: [for (final p in places) p.id],
              );
              context.go('/map');
            },
            icon: const Icon(LucideIcons.map, size: 18),
            label: Text(say('Xem $onMap nơi trên bản đồ', 'Show $onMap on the map')),
          ),
          if (places.length - onMap case final left when left > 0)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                say('$left nơi còn lại chưa có vị trí trên bản đồ.',
                    left == 1 ? '1 other place has no map location yet.' : '$left other places have no map location yet.'),
                style: const TextStyle(fontSize: 13, color: AppColors.muted),
              ),
            ),
          const SizedBox(height: 12),
        ],
        if (places.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  SearchKeyword.isEmpty
                      ? say('Không có kết quả', 'No results')
                      : say('Không có "${_search.text.trim()}" trong $kind', 'No "${_search.text.trim()}" in $kind'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14, color: AppColors.muted),
                ),
                if (!SearchKeyword.isEmpty) ...[
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => context.push('/search'),
                    child: Text(say('Tìm trong cả app', 'Search the whole app')),
                  ),
                ],
              ],
            ),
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
              : say('Chưa lấy được vị trí. Bạn bật định vị và cho phép app dùng vị trí rồi thử lại.',
                  'Could not find your location. Turn on location and allow the app to use it, then try again.')),
        ));
        return;
      }
    }
    setState(() => _sortBy = 'near');
  }

  Widget _buildSortChips(String current, {required bool near}) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(say('Sắp xếp', 'Sort'), style: TextStyle(fontSize: 13, color: AppColors.muted)),
        _sortChip(say('Tên A–Z', 'Name A–Z'), 'name', current),
        _sortChip(say('Giá thấp trước', 'Lowest price'), 'price_low', current),
        if (near)
          ChoicePill(
            label: _locating ? say('Đang tìm vị trí', 'Finding you') : say('Gần nhất', 'Nearest'),
            selected: current == 'near',
            onTap: () {
              if (!_locating) _sortNear();
            },
          ),
      ],
    );
  }

  Widget _sortChip(String label, String value, String current) => ChoicePill(
        label: label,
        selected: current == value,
        onTap: () => setState(() => _sortBy = value),
      );
}
