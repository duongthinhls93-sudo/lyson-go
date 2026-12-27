import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart' show Position;
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/location_service.dart';
import '../data/map_data.dart';
import '../data/map_focus.dart';
import '../data/road_network.dart';
import '../../booking/data/places.dart';
import '../../sights/data/sights.dart' show sightById;
import '../data/tile_cache.dart';
import '../../../core/services/favorites.dart';
import '../../../core/data/spots.dart';
import '../../../core/services/language.dart';
import '../../../core/services/search_keyword.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/language_switch.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/search_notes.dart';
import '../../passport/data/passport.dart';
import '../widgets/place_marker.dart';
import '../widgets/place_sheet.dart';
import '../widgets/route_panel.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with AutomaticKeepAliveClientMixin {
  final _mapController = MapController();
  String _filter = 'all';
  MapPoint? _selected;
  LatLng? _userLocation;
  MapPoint? _navigatingTo;
  IslandRoute? _route;
  TravelMode _mode = TravelMode.bike;
  bool _locating = false;

  /// Sai số vị trí GPS, mét.
  double _accuracy = 0;

  /// Theo dõi vị trí trong lúc chỉ đường; [_routedFrom] là chỗ tính đường lần gần nhất.
  StreamSubscription<Position>? _tracking;
  LatLng? _routedFrom;

  /// Bản đồ chạy theo khách. Khách tự kéo bản đồ thì thôi.
  bool _following = false;

  @override
  bool get wantKeepAlive => true;

  /// Nơi khớp với từ khoá đang gõ, có hoặc chưa có vị trí.
  SpotSearch? _results;
  List<Spot> get _found => _results?.found ?? const [];

  /// Danh sách gửi từ tab Dịch vụ, đang hiện khi [_filter] là 'picked'.
  PickedPlaces? _picked;

  /// Đang tìm và có nơi khớp thì bản đồ chỉ hiện những nơi đó.
  bool get _searching => _filter != 'picked' && _found.any((s) => s.point != null);

  List<MapPoint> get _filteredPoints {
    if (_searching) return [for (final s in _found) if (s.point case final p?) p];
    return switch (_filter) {
      'all' => mapPoints,
      'picked' => [for (final id in _picked?.placeIds ?? const <String>[]) if (pointOf(id) case final p?) p],
      'saved' => mapPoints.where((p) => Favorites.instance.contains(p.id) || Favorites.instance.contains(placeOf(p)?.id ?? '')).toList(),
      'open' => mapPoints.where((p) => p.isOpen() == true).toList(),
      _ => mapPoints.where((p) => p.category == _filter).toList(),
    };
  }

  /// Nơi hợp với bộ lọc nhưng chưa có vị trí xác nhận để ghim.
  /// Tour không có một chỗ cố định nên không tính.
  List<Spot> get _unpinned {
    if (_searching) return _found.where((s) => s.point == null).toList();
    if (_filter == 'picked') {
      return [
        for (final id in _picked?.placeIds ?? const <String>[])
          if (placeById(id) case final p? when pointOf(id) == null) Spot(place: p),
      ];
    }
    return allSpots
        .where((s) => s.point == null && s.category != 'tour')
        .where((s) => switch (_filter) {
              'all' => true,
              'saved' => Favorites.instance.contains(s.id),
              _ => s.category == _filter,
            })
        .toList();
  }

  void _setFilter(String value) {
    SearchKeyword.text.value = '';
    setState(() {
      _filter = value;
      _selected = null;
    });
    _revealChip();
    // Đưa các điểm vừa lọc vào khung nhìn.
    final points = _filteredPoints;
    if (value == 'all' || points.isEmpty) {
      _mapController.fitCamera(_islandFit);
    } else {
      _fitPoints(points);
    }
  }

  /// Hiện đúng danh sách khách vừa lọc ở tab Dịch vụ. Một nơi thì mở luôn nơi đó.
  void _showPicked(PickedPlaces picked) {
    _searchFocus.unfocus();
    setState(() {
      _picked = picked;
      _filter = 'picked';
      final points = _filteredPoints;
      _selected = points.length == 1 ? points.single : null;
    });
    _revealChip();
    if (_selected case final p?) {
      _mapController.move(p.position, 15.5, offset: const Offset(0, -90));
    } else if (_filteredPoints case final points when points.isNotEmpty) {
      _fitPoints(points);
    }
  }

  /// Nhóm đang chọn luôn nhìn thấy trên hàng nút.
  void _revealChip() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chipKey.currentContext case final chip?) {
        Scrollable.ensureVisible(chip, alignment: 0.5, duration: const Duration(milliseconds: 200));
      }
    });
  }

  void _fitPoints(List<MapPoint> points) => _mapController.fitCamera(CameraFit.coordinates(
        coordinates: [for (final p in points) p.position],
        padding: const EdgeInsets.fromLTRB(40, 170, 165, 110),
        maxZoom: 15.5,
      ));

  /// Khách bấm tìm: một nơi thì mở luôn, nhiều nơi thì đưa hết vào khung nhìn.
  void _showResults() {
    _searchFocus.unfocus();
    if (!_searching) return;
    final points = _filteredPoints;
    if (points.length == 1) return _selectPoint(points.single);
    setState(() => _selected = null);
    _fitPoints(points);
  }

  /// Bấm vào cụm: phóng to vừa đủ để các điểm tách ra. Các điểm gần như trùng chỗ
  /// thì phóng to mấy cũng dính nhau, nên mở danh sách để chọn.
  void _openGroup(List<MapPoint> group) {
    _searchFocus.unfocus();
    final before = _mapController.camera.zoom;
    final spread = [
      for (final a in group) for (final b in group) _distanceMeters(a.position, b.position),
    ].reduce(math.max);
    if (spread > inseparableMeters) {
      setState(() {
        _following = false;
        _selected = null;
      });
      _mapController.fitCamera(CameraFit.coordinates(
        coordinates: [for (final p in group) p.position],
        padding: const EdgeInsets.fromLTRB(50, 180, 90, 120),
        maxZoom: MapConfig.maxZoom,
      ));
      if (_mapController.camera.zoom > before + 0.3) return;
    }
    _sheet((sheet) => [
          _sheetTitle(say('${group.length} địa điểm ở đây', '${group.length} places here')),
          for (final p in group)
            _pointTile(p, () {
              Navigator.pop(sheet);
              _selectPoint(p);
            }),
        ]);
  }

  void _selectPoint(MapPoint point) {
    _searchFocus.unfocus();
    SearchKeyword.clear();
    setState(() {
      _selected = point;
      if (!_filteredPoints.contains(point)) _filter = 'all';
    });
    // Chỉ dời bản đồ khi điểm sắp bị ô tìm kiếm hoặc bảng thông tin che.
    final camera = _mapController.camera;
    final at = camera.latLngToScreenPoint(point.position);
    final size = camera.nonRotatedSize;
    final visible = at.x > 30 && at.x < size.x - 60 && at.y > 150 && at.y < size.y - 330;
    if (!visible) _mapController.move(point.position, camera.zoom, offset: const Offset(0, -90));
  }

  static final _islandFit = CameraFit.bounds(
    bounds: MapConfig.islandBounds,
    padding: const EdgeInsets.fromLTRB(12, 130, 52, 100),
  );

  void _fitRoute() {
    final from = _userLocation, to = _navigatingTo;
    if (from == null || to == null) return;
    setState(() => _following = false);
    final bounds = LatLngBounds.fromPoints(_route?.path ?? [from, to.position]);
    _mapController.fitCamera(
      // Chừa chỗ cho ô tìm kiếm ở trên và bảng thông tin ở dưới.
      CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.fromLTRB(45, 150, 45, 330), maxZoom: 17),
    );
  }

  /// Đưa chấm vị trí vào khoảng trống phía trên bảng chỉ đường.
  void _centerOnUser() {
    if (_userLocation case final here?) {
      _mapController.move(here, math.max(_mapController.camera.zoom, 16.5), offset: const Offset(0, -90));
    }
  }

  void _toggleFollow() {
    if (_following) return _fitRoute();
    setState(() => _following = true);
    _centerOnUser();
  }

  void _findRoute() {
    final here = _userLocation, to = _navigatingTo;
    if (here == null || to == null) return;
    _routedFrom = here;
    // Tính ngay trong máy nên có mạng hay không cũng như nhau.
    _route = OfflineRouter.findRoute(here, to.position, mode: _mode);
  }

  void _setMode(TravelMode mode) {
    setState(() {
      _mode = mode;
      _findRoute();
    });
    _fitRoute();
  }

  Future<void> _startNavigation(MapPoint point) async {
    _clearRoute();
    setState(() {
      _locating = true;
      _navigatingTo = point;
      _selected = null;
    });

    try {
      final pos = await LocationService.getPosition();
      // Khách có thể đã đóng hoặc chọn điểm khác trong lúc chờ.
      if (!mounted || _navigatingTo?.id != point.id) return;
      if (pos == null) return _locationFailed();
      setState(() {
        _locating = false;
        _userLocation = LatLng(pos.latitude, pos.longitude);
        _accuracy = pos.accuracy;
        _findRoute();
      });
      _fitRoute();
      _tracking?.cancel();
      // Mất tín hiệu giữa chừng thì giữ vị trí cuối cùng.
      _tracking = LocationService.watch().listen(_moved, onError: (_) {});
    } catch (e) {
      if (mounted) _locationFailed();
    }
  }

  void _moved(Position pos) {
    if (!mounted || _navigatingTo == null) return;
    // Bỏ lần đo kém hơn hẳn lần trước, để chấm vị trí không nhảy lung tung.
    if (pos.accuracy > 80 && pos.accuracy > _accuracy) return;
    final here = LatLng(pos.latitude, pos.longitude);
    setState(() {
      _userLocation = here;
      _accuracy = pos.accuracy;
      if (_routedFrom == null || _distanceMeters(_routedFrom!, here) >= 8) _findRoute();
    });
    if (_following) _centerOnUser();
  }

  void _locationFailed() {
    setState(() {
      _locating = false;
      _userLocation = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(say(
            'Chưa bắt được vị trí. Bạn bật định vị, cho phép app dùng vị trí, ra chỗ thoáng rồi thử lại.',
            'Could not find your location. Turn on location, allow the app to use it, move to an open area and try again.')),
        backgroundColor: AppColors.red,
      ),
    );
  }

  /// Bỏ đường đang chỉ và ngừng theo dõi vị trí.
  void _clearRoute() {
    _tracking?.cancel();
    _tracking = null;
    _navigatingTo = null;
    _route = null;
    _routedFrom = null;
    _following = false;
    _locating = false;
  }

  void _stopNavigation() {
    setState(() {
      _clearRoute();
      _userLocation = null;
    });
    _mapController.fitCamera(_islandFit);
  }

  Future<void> _openGoogleMaps(MapPoint point) async {
    final lat = point.position.latitude;
    final lng = point.position.longitude;
    final url = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving',
    );
    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  static double _distanceMeters(LatLng a, LatLng b) {
    const r = 6371000.0;
    final dLat = (b.latitude - a.latitude) * math.pi / 180;
    final dLng = (b.longitude - a.longitude) * math.pi / 180;
    final sinLat = math.sin(dLat / 2);
    final sinLng = math.sin(dLng / 2);
    final h = sinLat * sinLat +
        math.cos(a.latitude * math.pi / 180) *
            math.cos(b.latitude * math.pi / 180) *
            sinLng * sinLng;
    return 2 * r * math.asin(math.sqrt(h));
  }

  static String _formatDistance(double meters) => formatMeters(meters);

  bool _mapReady = false;
  final _search = KeywordController();
  late String _keyword = _search.text;
  final _searchFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    MapFocus.pointId.addListener(_applyFocus);
    MapFocus.layer.addListener(_applyFocus);
    MapFocus.picked.addListener(_applyFocus);
    MapFocus.results.addListener(_applyFocus);
    Favorites.instance.addListener(_changed);
    // Báo cả khi điểm trên bản đồ đổi, vì cơ sở và điểm dùng chung dữ liệu.
    Places.instance.addListener(_pointsChanged);
    _results = findSpots(_search.text);
    _search.addListener(_keywordChanged);
    _searchFocus.addListener(_changed);
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  void _keywordChanged() {
    if (!mounted) return;
    setState(() {
      // Gõ câu mới thì thôi hiện danh sách cũ. Chỉ chạm vào ô, hoặc từ khoá tự xoá khi mở một nơi, thì giữ.
      if (_filter == 'picked' && _search.text != _keyword && _search.text.trim().isNotEmpty) _filter = 'all';
      _keyword = _search.text;
      _results = findSpots(_search.text);
      if (_searching) {
        _filter = 'all';
        if (!_filteredPoints.contains(_selected)) _selected = null;
      }
    });
  }

  /// Admin vừa thêm, sửa hoặc xoá điểm: cập nhật cả điểm đang chọn.
  void _pointsChanged() {
    if (!mounted) return;
    setState(() {
      _results = findSpots(_search.text);
      _selected = mapPoints.where((p) => p.id == _selected?.id).firstOrNull;
      if (_filter != 'picked' && !_filters.followedBy(_moreFilters).any((f) => f.$1 == _filter)) _filter = 'all';
    });
  }

  /// Mở sẵn điểm được yêu cầu từ màn hình khác (vd. trang chi tiết điểm đến).
  void _applyFocus() {
    if (!_mapReady || !mounted) return;
    if (MapFocus.layer.value case final layer?) {
      MapFocus.layer.value = null;
      _clearRoute();
      _setFilter(mapLayers.containsKey(layer) ? layer : 'all');
    }
    if (MapFocus.picked.value case final picked?) {
      MapFocus.picked.value = null;
      _clearRoute();
      _showPicked(picked);
    }
    if (MapFocus.results.value) {
      MapFocus.results.value = false;
      _clearRoute();
      _showResults();
    }
    final id = MapFocus.pointId.value;
    if (id == null) return;
    final directions = MapFocus.directions;
    MapFocus.directions = false;
    final point = mapPoints.where((p) => p.id == id).firstOrNull;
    MapFocus.pointId.value = null;
    if (point == null) return;
    SearchKeyword.clear();
    setState(() {
      _filter = 'all';
      _clearRoute();
      _selected = point;
    });
    _mapController.move(point.position, math.max(_mapController.camera.zoom, 15.5), offset: const Offset(0, -90));
    // Đảo Bé phải đi tàu: chỉ mở bảng có nút xem bến.
    if (directions && !point.needsBoat) _startNavigation(point);
  }

  @override
  void dispose() {
    _tracking?.cancel();
    MapFocus.pointId.removeListener(_applyFocus);
    MapFocus.layer.removeListener(_applyFocus);
    MapFocus.picked.removeListener(_applyFocus);
    MapFocus.results.removeListener(_applyFocus);
    Favorites.instance.removeListener(_changed);
    Places.instance.removeListener(_pointsChanged);
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ValueListenableBuilder(
        valueListenable: AppLanguage.changes, builder: (context, _, __) => _page(context));
  }

  Widget _page(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ground,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: MapConfig.islandBounds.center,
                initialCameraFit: _islandFit,
                onMapReady: () {
                  _mapReady = true;
                  WidgetsBinding.instance.addPostFrameCallback((_) => _applyFocus());
                },
                backgroundColor: IslandMap.sea,
                minZoom: MapConfig.minZoom,
                maxZoom: MapConfig.maxZoom,
                cameraConstraint: CameraConstraint.containCenter(
                  bounds: MapConfig.bounds,
                ),
                onPositionChanged: (_, byHand) {
                  if (byHand && _following) setState(() => _following = false);
                },
                onTap: (_, __) {
                  _searchFocus.unfocus();
                  setState(() => _selected = null);
                },
              ),
              children: [
                TileLayer(
                  minNativeZoom: IslandMap.minZoom,
                  maxNativeZoom: IslandMap.maxZoom,
                  keepBuffer: 3,
                  tileProvider: IslandTileProvider(),
                  // Mỗi mảnh rộng thêm chưa tới 1 điểm ảnh để không hở vệt mảnh khi phóng to lẻ nấc.
                  tileBuilder: (_, tile, __) => FractionallySizedBox(
                    alignment: Alignment.topLeft,
                    widthFactor: 1.003,
                    heightFactor: 1.003,
                    child: tile,
                  ),
                ),
                PlaceMarkers(
                  points: _filteredPoints,
                  selectedId: _navigatingTo?.id ?? _selected?.id,
                  onTap: _selectPoint,
                  onTapGroup: _openGroup,
                ),
                if (_route case final route?)
                  PolylineLayer(
                    polylines: [
                      for (final leg in route.legs)
                        Polyline(
                          points: leg.points,
                          color: AppColors.teal,
                          strokeWidth: 5,
                          // Nét đứt: xe không vào được, phải đi bộ.
                          pattern:
                              leg.offRoad ? StrokePattern.dashed(segments: const [9, 8]) : const StrokePattern.solid(),
                          borderColor: AppColors.teal.withValues(alpha: 0.3),
                          borderStrokeWidth: leg.offRoad ? 0 : 2,
                        ),
                    ],
                  ),
                if (_userLocation != null)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: _userLocation!,
                        width: 28,
                        height: 28,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.blue.withValues(alpha: 0.4),
                                blurRadius: 10,
                                spreadRadius: 3,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),

            Positioned(
              top: MediaQuery.paddingOf(context).top + 12,
              left: 0,
              right: 0,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: _buildSearch()),
                  const SizedBox(height: 10),
                  if (_searchFocus.hasFocus && _search.text.trim().isNotEmpty)
                    // Coi khung kết quả là một phần của ô tìm. Thiếu dòng này thì trên trình duyệt điện thoại,
                    // ngón tay vừa chạm là bàn phím đóng, khung biến mất trước khi kịp nhấc tay để mở địa điểm.
                    TextFieldTapRegion(
                      child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: _buildResults()),
                    )
                  else
                    _buildFilterChips(),
                ],
              ),
            ),

            // Nút, ghi nguồn và bảng thông tin xếp chồng từ đáy lên nên không che nhau.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: _navigatingTo == null
                              ? Align(alignment: Alignment.centerLeft, child: _buildListButton())
                              : const SizedBox.shrink(),
                        ),
                        const SizedBox(width: 8),
                        _roundButton(LucideIcons.locateFixed, say('Vị trí của tôi', 'My location'), _locate),
                      ],
                    ),
                  ),
                  // Giấy phép dữ liệu bản đồ yêu cầu luôn ghi nguồn.
                  Pressable(
                    onTap: () => launchUrl(Uri.parse('https://www.openstreetmap.org/copyright')),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                      child: DecoratedBox(
                        // Nền mờ để đọc được khi bản đồ hoặc tên ghim nằm ngay dưới.
                        decoration: BoxDecoration(
                          color: AppColors.ground.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          child: Text(
                            '© OpenStreetMap contributors, Overture Maps',
                            style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (_navigatingTo != null)
                    Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), child: _buildNavigationPanel())
                  else if (_selected case final p?)
                    PlaceSheet(
                      point: p,
                      onClose: () => setState(() => _selected = null),
                      onDirections: () => _startNavigation(p),
                      onShowPort: () => _selectPoint(builtInPoints.firstWhere((p) => p.id == 'sight_cang')),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  final _chipKey = GlobalKey();

  static const _islands = [
    ('Đảo Lớn', 'Main island', LatLng(15.3815, 109.1170), 14.2),
    ('Đảo Bé', 'Đảo Bé', LatLng(15.4285, 109.0805), 15.6),
  ];

  /// Chỉ hiện những lớp đang có điểm.
  List<(String, String)> get _filters => [
        ('all', say('Tất cả', 'All')),
        for (final e in mapLayers.entries)
          if (mapPoints.any((p) => p.category == e.key)) (e.key, layerTitle(e.key)),
        ('saved', say('Đã lưu', 'Saved')),
      ];

  /// Bộ lọc ít dùng hơn, chỉ nằm trong bảng "Bộ lọc bản đồ".
  List<(String, String)> get _moreFilters => [
        if (mapPoints.any((p) => p.isOpen() != null)) ('open', say('Đang mở cửa', 'Open now')),
      ];

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        spacing: 8,
        children: [
          if (_filter == 'picked') _pickedChip(),
          for (final (value, label) in [..._filters, ..._moreFilters.where((f) => f.$1 == _filter)])
            Pressable(
              key: value == _filter ? _chipKey : null,
              onTap: () => _setFilter(value),
              selected: value == _filter,
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 15),
                decoration: BoxDecoration(
                  color: value == _filter ? AppColors.teal : AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: AppShadows.card,
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: value == _filter ? Colors.white : AppColors.text,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Đang chỉ xem danh sách từ tab Dịch vụ. Bấm để bỏ và xem lại tất cả.
  Widget _pickedChip() {
    final label = _picked?.label ?? '';
    return Pressable(
      key: _chipKey,
      onTap: () => _setFilter('all'),
      selected: true,
      label: say('Đang lọc: $label. Bấm để bỏ lọc', 'Filter: $label. Tap to remove'),
      child: ExcludeSemantics(
        child: Container(
          constraints: BoxConstraints(minHeight: 44, maxWidth: MediaQuery.sizeOf(context).width - 72),
          padding: const EdgeInsets.fromLTRB(15, 0, 11, 0),
          decoration: BoxDecoration(
            color: AppColors.teal,
            borderRadius: BorderRadius.circular(20),
            boxShadow: AppShadows.card,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
              ),
              const SizedBox(width: 6),
              const Icon(LucideIcons.x, size: 16, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearch() {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.cardHover,
      ),
      child: Row(
        children: [
          const SizedBox(width: 16),
          const Icon(LucideIcons.search, size: 20, color: AppColors.teal),
          Expanded(
            child: TextField(
              controller: _search,
              focusNode: _searchFocus,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _showResults(),
              style: const TextStyle(fontSize: 14, color: AppColors.text),
              decoration: InputDecoration(
                hintText: say('Tìm trên bản đồ Lý Sơn', 'Search the Lý Sơn map'),
                hintStyle: const TextStyle(fontSize: 14, color: AppColors.muted),
                // Cả thanh đã là một khung trắng, ô chữ không vẽ thêm khung nữa.
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              ),
            ),
          ),
          if (_search.text.isNotEmpty)
            Pressable(
              onTap: () {
                _search.clear();
                if (_filter == 'picked') _setFilter('all');
              },
              label: say('Xoá chữ đã gõ', 'Clear search'),
              child: const SizedBox.square(dimension: 44, child: Icon(LucideIcons.x, size: 18, color: AppColors.muted)),
            ),
          const SizedBox(height: 24, child: VerticalDivider(width: 1, color: AppColors.border)),
          Pressable(
            onTap: _showOptions,
            label: say('Bộ lọc bản đồ', 'Map filters'),
            child: const SizedBox.square(
              dimension: 52,
              child: Icon(LucideIcons.slidersHorizontal, size: 19, color: AppColors.teal),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResults() {
    final pinned = [for (final s in _found) if (s.point case final p?) p];
    final unpinned = _found.where((s) => s.point == null).toList();
    final similar = _results?.similar ?? const <Spot>[];
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 340),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_results case final r? when r.query.detailed || r.noPrice > 0)
                Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 0), child: SearchNotes(r)),
              if (pinned.length > 1)
                TextButton.icon(
                  onPressed: _showResults,
                  icon: const Icon(LucideIcons.map, size: 17),
                  label: Text(say('Xem ${pinned.length} nơi trên bản đồ', 'Show ${pinned.length} places on the map')),
                ),
              for (final s in _found.where((s) => s.point != null).take(5))
                _pointTile(s.point!, () => _selectPoint(s.point!), fact: _results!.factOf(s)),
              for (final s in unpinned.take(3)) _unpinnedTile(s, () => _openDetail(s), fact: _results!.factOf(s)),
              if (_found.isEmpty && similar.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 2),
                  child: Text(similarTitle(),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.muted)),
                ),
                for (final s in similar.take(3))
                  s.point == null
                      ? _unpinnedTile(s, () => _openDetail(s), fact: _results!.factOf(s))
                      : _pointTile(s.point!, () => _selectPoint(s.point!), fact: _results!.factOf(s)),
              ],
              if (_found.isEmpty && similar.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(say('Không tìm thấy kết quả', 'Nothing found'),
                      style: const TextStyle(fontSize: 14, color: AppColors.muted)),
                )
              else if (pinned.length > 5 || unpinned.length > 3)
                TextButton(
                  onPressed: () {
                    _searchFocus.unfocus();
                    context.push('/search');
                  },
                  child: Text(say('Xem cả ${_found.length} kết quả', 'See all ${_found.length} results')),
                ),
            ],
          ),
        ),
      ),
    );
  }

  double? _away(MapPoint p) => _userLocation == null ? null : _distanceMeters(_userLocation!, p.position);

  /// [fact] là điều khách vừa hỏi tới: cách cảng bao xa, giá bao nhiêu.
  Widget _pointTile(MapPoint p, VoidCallback onTap, {String fact = ''}) => ListTile(
        onTap: onTap,
        leading: Icon(pointIcon(p), size: 20, color: mapLayers[p.category]?.color ?? AppColors.teal),
        title: Text(p.shownName, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600)),
        subtitle: Text(
          (sightById(p.id)?.shownArea ??
                  '${p.layerName}${MapConfig.onSmallIsland(p.position) ? ' · Đảo Bé' : ''}') +
              (fact.isEmpty ? '' : '\n$fact'),
          style: const TextStyle(fontSize: 13, color: AppColors.muted),
        ),
        trailing: switch (_away(p)) {
          null => null,
          final m => Text(
              _formatDistance(m),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.teal),
            ),
        },
      );

  Widget _unpinnedTile(Spot s, VoidCallback onTap, {String fact = ''}) => ListTile(
        onTap: onTap,
        leading: const Icon(LucideIcons.mapPinOff, size: 20, color: AppColors.muted),
        title: Text(s.shownName, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600)),
        subtitle: Text('${s.kindName} · ${say('Chưa có vị trí trên bản đồ', 'No map location yet')}${fact.isEmpty ? '' : '\n$fact'}',
            style: const TextStyle(fontSize: 13, color: AppColors.muted)),
      );

  void _openDetail(Spot s) {
    _searchFocus.unfocus();
    if (s.route case final route?) context.push(route);
  }

  Future<void> _sheet(List<Widget> Function(BuildContext sheet) children) => showModalBottomSheet<void>(
        context: context,
        backgroundColor: AppColors.surface,
        showDragHandle: true,
        isScrollControlled: true,
        useRootNavigator: true,
        builder: (sheet) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 16),
            // Nút đổi thứ tiếng nằm ngay trong bảng nên bảng cũng phải đổi theo.
            child: ValueListenableBuilder(
              valueListenable: AppLanguage.changes,
              builder: (_, __, ___) =>
                  Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children(sheet)),
            ),
          ),
        ),
      );

  static Widget _sheetTitle(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
        child: Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      );

  void _showList() {
    final near = _userLocation != null;
    final points = [..._filteredPoints];
    if (near) points.sort((a, b) => _away(a)!.compareTo(_away(b)!));
    final unpinned = _unpinned;
    _sheet((sheet) => [
          _sheetTitle(near ? say('Địa điểm gần tôi', 'Places near me') : say('Địa điểm', 'Places')),
          if (near)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 6),
              child: Text(
                say('Khoảng cách tính theo đường chim bay.', 'Distances are in a straight line.'),
                style: const TextStyle(fontSize: 13, color: AppColors.muted),
              ),
            )
          else if (points.length > 1)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 6),
              child: OutlinedButton.icon(
                onPressed: () async {
                  Navigator.pop(sheet);
                  await _locate();
                  if (mounted && _userLocation != null) _showList();
                },
                icon: const Icon(LucideIcons.locateFixed, size: 17),
                label: Text(say('Xếp theo khoảng cách', 'Sort by distance')),
              ),
            ),
          for (final p in points)
            _pointTile(p, () {
              Navigator.pop(sheet);
              _selectPoint(p);
            }),
          if (points.isNotEmpty && unpinned.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 4),
              child: Text(say('Chưa có vị trí (${unpinned.length})', 'No map location yet (${unpinned.length})'),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            ),
          for (final s in unpinned)
            _unpinnedTile(s, () {
              Navigator.pop(sheet);
              _openDetail(s);
            }),
          if (points.isEmpty && unpinned.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: Text(
                say('Chưa có địa điểm nào trong mục này. Để lưu một điểm, bấm hình trái tim ở điểm đó.',
                    'Nothing here yet. To save a place, tap the heart on it.'),
                style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.muted),
              ),
            ),
        ]);
  }

  void _showOptions() {
    _sheet((sheet) => [
          _sheetTitle(say('Bộ lọc bản đồ', 'Map filters')),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (value, label) in [..._filters, ..._moreFilters])
                  ChoicePill(
                    label: label,
                    selected: value == _filter,
                    onTap: () {
                      Navigator.pop(sheet);
                      _setFilter(value);
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(sheet);
                setState(() => _selected = null);
                _mapController.fitCamera(_islandFit);
              },
              icon: const Icon(LucideIcons.maximize, size: 17),
              label: Text(say('Xem cả đảo', 'Show whole island')),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              spacing: 10,
              children: [
                for (final (label, english, center, zoom) in _islands)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(sheet);
                        setState(() => _selected = null);
                        _mapController.move(center, zoom);
                      },
                      child: Text(say(label, english)),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                const Icon(LucideIcons.circleCheck, size: 17, color: AppColors.greenDark),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    say('Bản đồ đảo có sẵn trong app.', 'The island map works offline.'),
                    style: const TextStyle(fontSize: 13, color: AppColors.greenDark),
                  ),
                ),
                const LanguageSwitch(),
              ],
            ),
          ),
        ]);
  }

  Widget _buildListButton() {
    final pinned = _filteredPoints.length;
    final count = pinned + (_filter == 'saved' || _filter == 'picked' ? _unpinned.length : 0);
    // Từ Dịch vụ sang: nói rõ mấy nơi đã ghim, để khớp với số cơ sở khách vừa thấy.
    final text = _filter == 'picked' && pinned < count
        ? say('$pinned/$count nơi có vị trí', '$pinned of $count on the map')
        : say('$count địa điểm', count == 1 ? '1 place' : '$count places');
    return Pressable(
      onTap: _showList,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 13),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppShadows.card,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(LucideIcons.list, size: 17, color: AppColors.teal),
            const SizedBox(width: 8),
            Flexible(
              child: Text(text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 10),
            const Icon(LucideIcons.chevronUp, size: 16, color: AppColors.teal),
          ],
        ),
      ),
    );
  }

  Widget _roundButton(IconData icon, String label, VoidCallback onTap) => Pressable(
        onTap: _locating ? null : onTap,
        label: label,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: AppColors.surface, shape: BoxShape.circle, boxShadow: AppShadows.card),
          child: _locating
              ? const Padding(padding: EdgeInsets.all(13), child: CircularProgressIndicator(strokeWidth: 2))
              : Icon(icon, size: 21, color: AppColors.teal),
        ),
      );

  Future<void> _locate() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _locating = true);
    LatLng? pos;
    try {
      pos = await LocationService.getCurrentPosition();
    } catch (_) {
      // Báo chung bên dưới: chưa cho phép hoặc máy không bắt được vị trí.
    }
    if (!mounted) return;
    setState(() => _locating = false);
    if (pos == null) {
      messenger.showSnackBar(
        SnackBar(
            content: Text(LocationService.problem)),
      );
    } else if (!MapConfig.bounds.contains(pos)) {
      messenger.showSnackBar(SnackBar(
          content: Text(say('Bạn đang ở ngoài khu vực đảo Lý Sơn.', 'You are outside the Lý Sơn area.'))));
    } else {
      setState(() => _userLocation = pos);
      _mapController.move(pos, math.max(_mapController.camera.zoom, 14.5));
    }
  }

  Widget _buildNavigationPanel() {
    final point = _navigatingTo!;

    if (_locating) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 12, offset: const Offset(0, -2)),
          ],
        ),
        child: Row(
          children: [
            const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.teal)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(say('Đang xác định vị trí...', 'Finding your location...'),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(point.shownName, style: TextStyle(fontSize: 13, color: AppColors.muted)),
                ],
              ),
            ),
            Pressable(
              onTap: _stopNavigation,
              child: const Icon(LucideIcons.x, size: 22, color: AppColors.muted),
            ),
          ],
        ),
      );
    }

    if (_userLocation == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 12, offset: const Offset(0, -2)),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(say('Không lấy được vị trí GPS', 'No GPS location'), style: TextStyle(fontSize: 14, color: AppColors.muted)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _openGoogleMaps(point),
                    icon: const Icon(LucideIcons.map, size: 18),
                    label: const Text('Google Maps'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _stopNavigation,
                    child: Text(say('Đóng', 'Close')),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return RoutePanel(
      point: point,
      route: _route,
      straight: _distanceMeters(_userLocation!, point.position),
      accuracy: _accuracy,
      mode: _mode,
      following: _following,
      onMode: _setMode,
      onClose: _stopNavigation,
      onGoogleMaps: () => _openGoogleMaps(point),
      onFollow: _toggleFollow,
      onRetry: () => _startNavigation(point),
    );
  }
}
