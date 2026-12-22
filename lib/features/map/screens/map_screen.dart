import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/location_service.dart';
import '../data/map_data.dart';
import '../data/map_focus.dart';
import '../data/map_points.dart';
import '../../sights/data/sights.dart';
import '../data/road_network.dart';
import '../data/tile_cache.dart';
import '../../../core/services/favorites.dart';
import '../../../core/utils/vi_text.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/pressable.dart';
import '../../listen/data/audio_guides.dart';
import '../../passport/data/passport.dart';
import '../widgets/place_marker.dart';
import '../widgets/place_sheet.dart';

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
  List<LatLng>? _routePath;
  double? _routeDistance;
  bool _locating = false;

  /// Sai số vị trí GPS, mét.
  double _accuracy = 0;

  @override
  bool get wantKeepAlive => true;

  List<MapPoint> get _filteredPoints {
    return switch (_filter) {
      'all' => mapPoints,
      'saved' => mapPoints.where((p) => Favorites.instance.contains(p.id)).toList(),
      'audio' => mapPoints.where((p) => audioGuideFor(p.id) != null).toList(),
      'open' => mapPoints.where((p) => p.isOpen() == true).toList(),
      _ => mapPoints.where((p) => p.category == _filter).toList(),
    };
  }

  /// Điểm đến hợp với bộ lọc nhưng chưa có vị trí xác nhận để ghim.
  List<Sight> get _unpinned => switch (_filter) {
        'all' || 'sight' => sights.where((s) => !_pinned(s.id)).toList(),
        'saved' => sights.where((s) => !_pinned(s.id) && Favorites.instance.contains(s.id)).toList(),
        'audio' => sights.where((s) => !_pinned(s.id) && audioGuideFor(s.id) != null).toList(),
        _ => const [],
      };

  static bool _pinned(String id) => mapPoints.any((p) => p.id == id);

  void _setFilter(String value) {
    setState(() {
      _filter = value;
      _selected = null;
    });
    // Nhóm đang chọn luôn nhìn thấy trên hàng nút.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chipKey.currentContext case final chip?) {
        Scrollable.ensureVisible(chip, alignment: 0.5, duration: const Duration(milliseconds: 200));
      }
    });
    // Đưa các điểm vừa lọc vào khung nhìn.
    final points = _filteredPoints;
    if (value == 'all' || points.isEmpty) {
      _mapController.fitCamera(_islandFit);
    } else {
      _mapController.fitCamera(CameraFit.coordinates(
        coordinates: [for (final p in points) p.position],
        padding: const EdgeInsets.fromLTRB(40, 170, 165, 110),
        maxZoom: 15.5,
      ));
    }
  }

  void _selectPoint(MapPoint point) {
    _searchFocus.unfocus();
    _search.clear();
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

  void _fitRoute(LatLng from, LatLng to) {
    final bounds = LatLngBounds.fromPoints(_routePath ?? [from, to]);
    _mapController.fitCamera(
      // Chừa chỗ cho ô tìm kiếm ở trên và bảng thông tin ở dưới.
      CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.fromLTRB(45, 150, 45, 330), maxZoom: 17),
    );
  }

  Future<void> _startNavigation(MapPoint point) async {
    setState(() {
      _locating = true;
      _navigatingTo = point;
      _selected = null;
      _routePath = null;
      _routeDistance = null;
    });

    try {
      final pos = await LocationService.getPosition();
      // Khách có thể đã đóng hoặc chọn điểm khác trong lúc chờ.
      if (!mounted || _navigatingTo?.id != point.id) return;
      if (pos == null) return _locationFailed();
      final here = LatLng(pos.latitude, pos.longitude);
      // Đường tính ngay trong máy nên có mạng hay không cũng như nhau.
      final route = OfflineRouter.findRoute(here, point.position);
      setState(() {
        _userLocation = here;
        _accuracy = pos.accuracy;
        _routePath = route?.$1;
        _routeDistance = route?.$2;
        _locating = false;
      });
      _fitRoute(here, point.position);
    } catch (e) {
      if (mounted) _locationFailed();
    }
  }

  void _locationFailed() {
    setState(() {
      _locating = false;
      _userLocation = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Chưa bắt được vị trí. Bạn bật định vị, cho phép app dùng vị trí, '
            'ra chỗ thoáng rồi thử lại.'),
        backgroundColor: AppColors.red,
      ),
    );
  }

  void _stopNavigation() {
    setState(() {
      _navigatingTo = null;
      _userLocation = null;
      _routePath = null;
      _routeDistance = null;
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

  static String _formatTime(double meters, double speedKmh) {
    final minutes = (meters / 1000 / speedKmh * 60).round();
    if (minutes < 1) return '< 1 phút';
    if (minutes < 60) return '$minutes phút';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return m > 0 ? '${h}h${m}p' : '$h giờ';
  }

  bool _mapReady = false;
  final _search = TextEditingController();
  final _searchFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    MapFocus.pointId.addListener(_applyFocus);
    MapFocus.layer.addListener(_applyFocus);
    Favorites.instance.addListener(_changed);
    MapPoints.instance.addListener(_pointsChanged);
    _search.addListener(_changed);
    _searchFocus.addListener(_changed);
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  /// Admin vừa thêm, sửa hoặc xoá điểm: cập nhật cả điểm đang chọn.
  void _pointsChanged() {
    if (!mounted) return;
    setState(() {
      _selected = mapPoints.where((p) => p.id == _selected?.id).firstOrNull;
      if (!_filters.followedBy(_moreFilters).any((f) => f.$1 == _filter)) _filter = 'all';
    });
  }

  /// Mở sẵn điểm được yêu cầu từ màn hình khác (vd. trang chi tiết điểm đến).
  void _applyFocus() {
    if (!_mapReady || !mounted) return;
    if (MapFocus.layer.value case final layer?) {
      MapFocus.layer.value = null;
      _navigatingTo = null;
      _routePath = null;
      _setFilter(mapLayers.containsKey(layer) ? layer : 'all');
    }
    final id = MapFocus.pointId.value;
    if (id == null) return;
    final point = mapPoints.where((p) => p.id == id).firstOrNull;
    MapFocus.pointId.value = null;
    if (point == null) return;
    setState(() {
      _filter = 'all';
      _navigatingTo = null;
      _routePath = null;
      _routeDistance = null;
      _selected = point;
    });
    _mapController.move(point.position, math.max(_mapController.camera.zoom, 15.5), offset: const Offset(0, -90));
  }

  @override
  void dispose() {
    MapFocus.pointId.removeListener(_applyFocus);
    MapFocus.layer.removeListener(_applyFocus);
    Favorites.instance.removeListener(_changed);
    MapPoints.instance.removeListener(_pointsChanged);
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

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
                initialCameraFit: _islandFit,
                onMapReady: () {
                  _mapReady = true;
                  WidgetsBinding.instance.addPostFrameCallback((_) => _applyFocus());
                },
                backgroundColor: const Color(0xFFAAD3DF),
                minZoom: MapConfig.minZoom,
                maxZoom: MapConfig.maxZoom,
                cameraConstraint: CameraConstraint.containCenter(
                  bounds: MapConfig.bounds,
                ),
                onTap: (_, __) {
                  _searchFocus.unfocus();
                  setState(() => _selected = null);
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.lyson.go',
                  maxNativeZoom: OfflineTiles.maxZoom,
                  keepBuffer: 3,
                  tileProvider: IslandTileProvider(),
                ),
                // Zoom sâu (17+) lấy tile nét từ mạng; mất mạng thì lớp dưới vẫn hiện.
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.lyson.go',
                  minZoom: OfflineTiles.maxZoom + 1,
                  tileProvider: NetworkTileProvider(silenceExceptions: true),
                ),
                PlaceMarkers(
                  points: _filteredPoints,
                  selectedId: _selected?.id,
                  keepAll: _filter != 'all',
                  onTap: _selectPoint,
                ),
                if (_routePath != null && _routePath!.length >= 2)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: _routePath!,
                        color: AppColors.teal,
                        strokeWidth: 5,
                        borderColor: AppColors.teal.withValues(alpha: 0.3),
                        borderStrokeWidth: 2,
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
                    Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: _buildResults())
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
                        if (_navigatingTo == null) _buildListButton(),
                        const Spacer(),
                        _roundButton(LucideIcons.locateFixed, 'Vị trí của tôi', _locate),
                      ],
                    ),
                  ),
                  // OpenStreetMap yêu cầu luôn ghi nguồn bản đồ.
                  Pressable(
                    onTap: () => launchUrl(Uri.parse('https://www.openstreetmap.org/copyright')),
                    child: const Padding(
                      padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: Text(
                        '© OpenStreetMap contributors',
                        style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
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
    ('Đảo Lớn', LatLng(15.3815, 109.1170), 14.2),
    ('Đảo Bé', LatLng(15.4285, 109.0805), 15.6),
  ];

  /// Chỉ hiện những lớp đang có điểm.
  List<(String, String)> get _filters => [
        ('all', 'Tất cả'),
        for (final e in mapLayers.entries)
          if (mapPoints.any((p) => p.category == e.key)) (e.key, e.value.label),
        ('saved', 'Đã lưu'),
      ];

  /// Bộ lọc ít dùng hơn, chỉ nằm trong bảng "Bộ lọc bản đồ".
  List<(String, String)> get _moreFilters => [
        ('audio', 'Có bài nghe'),
        if (mapPoints.any((p) => p.isOpen() != null)) ('open', 'Đang mở cửa'),
      ];

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        spacing: 8,
        children: [
          for (final (value, label) in [..._filters, ..._moreFilters.where((f) => f.$1 == _filter)])
            Pressable(
              key: value == _filter ? _chipKey : null,
              onTap: () => _setFilter(value),
              selected: value == _filter,
              child: Container(
                constraints: const BoxConstraints(minHeight: 40),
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
              onSubmitted: (_) {
                final found = _searchPoints();
                if (found.isNotEmpty) _selectPoint(found.first);
              },
              style: const TextStyle(fontSize: 14, color: AppColors.text),
              decoration: const InputDecoration(
                hintText: 'Tìm trên bản đồ Lý Sơn',
                hintStyle: TextStyle(fontSize: 14, color: AppColors.muted),
                filled: false,
                contentPadding: EdgeInsets.symmetric(horizontal: 12),
              ),
            ),
          ),
          if (_search.text.isNotEmpty)
            Pressable(
              onTap: _search.clear,
              label: 'Xoá chữ đã gõ',
              child: const SizedBox.square(dimension: 44, child: Icon(LucideIcons.x, size: 18, color: AppColors.muted)),
            ),
          const SizedBox(height: 24, child: VerticalDivider(width: 1, color: AppColors.border)),
          Pressable(
            onTap: _showOptions,
            label: 'Bộ lọc bản đồ',
            child: const SizedBox.square(
              dimension: 52,
              child: Icon(LucideIcons.slidersHorizontal, size: 19, color: AppColors.teal),
            ),
          ),
        ],
      ),
    );
  }

  List<MapPoint> _searchPoints() =>
      mapPoints
      .where((p) => matchesVi('${p.name} ${mapLayers[p.category]?.label} ${p.description}', _search.text))
      .toList();

  Widget _buildResults() {
    final query = _search.text;
    final found = _searchPoints();
    final unpinned = sights.where((s) => !_pinned(s.id) && matchesVi('${s.name} ${s.sub}', query)).toList();
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final p in found.take(5)) _pointTile(p, () => _selectPoint(p)),
          for (final s in unpinned) _unpinnedTile(s, () => _openSight(s)),
          if (found.isEmpty && unpinned.isEmpty)
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: Text('Không thấy trên bản đồ', style: TextStyle(fontSize: 14, color: AppColors.muted)),
            ),
          TextButton(
            onPressed: () {
              _searchFocus.unfocus();
              context.push('/search');
            },
            child: const Text('Tìm quán ăn, chỗ ở'),
          ),
        ],
      ),
    );
  }

  double? _away(MapPoint p) => _userLocation == null ? null : _distanceMeters(_userLocation!, p.position);

  Widget _pointTile(MapPoint p, VoidCallback onTap) => ListTile(
        onTap: onTap,
        leading: Icon(pointIcon(p), size: 20, color: mapLayers[p.category]?.color ?? AppColors.teal),
        title: Text(p.name, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600)),
        subtitle: Text(
          sightById(p.id)?.area ??
              '${mapLayers[p.category]?.label ?? ''}${MapConfig.onSmallIsland(p.position) ? ' · Đảo Bé' : ''}',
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

  Widget _unpinnedTile(Sight s, VoidCallback onTap) => ListTile(
        onTap: onTap,
        leading: const Icon(LucideIcons.mapPinOff, size: 20, color: AppColors.muted),
        title: Text(s.name, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600)),
        subtitle: const Text('Chưa có vị trí trên bản đồ', style: TextStyle(fontSize: 13, color: AppColors.muted)),
      );

  void _openSight(Sight s) {
    _searchFocus.unfocus();
    context.push('/sight/${s.id}');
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
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children(sheet)),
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
          _sheetTitle(near ? 'Địa điểm gần tôi' : 'Địa điểm'),
          if (near)
            const Padding(
              padding: EdgeInsets.fromLTRB(18, 0, 18, 6),
              child: Text(
                'Khoảng cách tính theo đường chim bay.',
                style: TextStyle(fontSize: 13, color: AppColors.muted),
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
                label: const Text('Xếp theo khoảng cách'),
              ),
            ),
          for (final p in points)
            _pointTile(p, () {
              Navigator.pop(sheet);
              _selectPoint(p);
            }),
          for (final s in unpinned)
            _unpinnedTile(s, () {
              Navigator.pop(sheet);
              _openSight(s);
            }),
          if (points.isEmpty && unpinned.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: Text(
                'Chưa có địa điểm nào trong mục này. Để lưu một điểm, bấm hình trái tim ở điểm đó.',
                style: TextStyle(fontSize: 14, height: 1.5, color: AppColors.muted),
              ),
            ),
        ]);
  }

  void _showOptions() {
    _sheet((sheet) => [
          _sheetTitle('Bộ lọc bản đồ'),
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
              label: const Text('Xem cả đảo'),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              spacing: 10,
              children: [
                for (final (label, center, zoom) in _islands)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(sheet);
                        setState(() => _selected = null);
                        _mapController.move(center, zoom);
                      },
                      child: Text(label),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                Icon(LucideIcons.circleCheck, size: 17, color: AppColors.greenDark),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Bản đồ đảo có sẵn trong app.',
                    style: TextStyle(fontSize: 13, color: AppColors.greenDark),
                  ),
                ),
              ],
            ),
          ),
        ]);
  }

  Widget _buildListButton() {
    final count = _filteredPoints.length + (_filter == 'saved' ? _unpinned.length : 0);
    return Pressable(
      onTap: _showList,
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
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
            Text('$count địa điểm', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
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
        const SnackBar(content: Text('Không lấy được vị trí. Hãy cho phép app dùng vị trí rồi thử lại.')),
      );
    } else if (!MapConfig.bounds.contains(pos)) {
      messenger.showSnackBar(const SnackBar(content: Text('Bạn đang ở ngoài khu vực đảo Lý Sơn.')));
    } else {
      setState(() => _userLocation = pos);
      _mapController.move(pos, math.max(_mapController.camera.zoom, 14.5));
    }
  }

  Widget _buildNavigationPanel() {
    final point = _navigatingTo!;
    const color = AppColors.teal;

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
                  const Text('Đang xác định vị trí...', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(point.name, style: TextStyle(fontSize: 13, color: AppColors.muted)),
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
            Text('Không lấy được vị trí GPS', style: TextStyle(fontSize: 14, color: AppColors.muted)),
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
                    child: const Text('Đóng'),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    final dist = _routeDistance ?? _distanceMeters(_userLocation!, point.position);
    final walkTime = _formatTime(dist, 4.5);
    final bikeTime = _formatTime(dist, 20);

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(pointIcon(point), color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  point.name,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
              Pressable(
                onTap: _stopNavigation,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(LucideIcons.x, size: 18, color: AppColors.muted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_routePath == null)
            Text(
              'Không có đường bộ từ chỗ bạn tới đây (cách ${_formatDistance(dist)} đường chim bay). '
              'Bạn cần đi tàu hoặc ca nô, tới đảo rồi bấm Cập nhật.',
              style: const TextStyle(fontSize: 14, height: 1.45, color: AppColors.textSecondary),
            )
          else
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.ground,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Icon(LucideIcons.ruler, size: 20, color: AppColors.teal),
                        const SizedBox(height: 4),
                        Text(
                          _formatDistance(dist),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.teal),
                        ),
                        Text(
                          'theo đường',
                          style: TextStyle(fontSize: 11, color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                  Container(width: 1, height: 40, color: AppColors.border),
                  Expanded(
                    child: Column(
                      children: [
                        const Icon(LucideIcons.footprints, size: 20, color: AppColors.green),
                        const SizedBox(height: 4),
                        Text(
                          walkTime,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.green),
                        ),
                        Text('đi bộ', style: TextStyle(fontSize: 11, color: AppColors.muted)),
                      ],
                    ),
                  ),
                  Container(width: 1, height: 40, color: AppColors.border),
                  Expanded(
                    child: Column(
                      children: [
                        const Icon(LucideIcons.motorbike, size: 20, color: AppColors.teal),
                        const SizedBox(height: 4),
                        Text(
                          bikeTime,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.teal),
                        ),
                        Text('xe máy', style: TextStyle(fontSize: 11, color: AppColors.muted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          if (_accuracy > 80) ...[
            const SizedBox(height: 10),
            Text(
              'Vị trí của bạn có thể lệch khoảng ${_formatDistance(_accuracy)}. '
              'Ra chỗ thoáng rồi bấm Cập nhật để đường đi đúng hơn.',
              style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.redText),
            ),
          ],
          const SizedBox(height: 12),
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
                child: ElevatedButton.icon(
                  onPressed: () => _startNavigation(point),
                  icon: const Icon(LucideIcons.locateFixed, size: 18),
                  label: const Text('Cập nhật'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
