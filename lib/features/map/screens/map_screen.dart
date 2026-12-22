import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/location_service.dart';
import '../data/map_data.dart';
import '../data/map_focus.dart';
import '../../sights/data/sights.dart';
import '../data/osrm_router.dart';
import '../data/road_network.dart';
import '../data/tile_cache.dart';
import '../../../core/widgets/pressable.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with AutomaticKeepAliveClientMixin, TickerProviderStateMixin {
  final _mapController = MapController();
  String _filter = 'all';
  MapPoint? _selected;
  LatLng? _userLocation;
  MapPoint? _navigatingTo;
  List<LatLng>? _routePath;
  double? _routeDistance;
  bool _locating = false;
  AnimationController? _zoomAnim;
  bool _isOsrmRoute = false;

  @override
  bool get wantKeepAlive => true;

  List<MapPoint> get _filteredPoints {
    if (_filter == 'all') return mapPoints;
    return mapPoints.where((p) => p.category == _filter).toList();
  }

  Color _colorFor(String category) {
    final info = categoryInfo[category];
    return info != null ? Color(info.color) : AppColors.muted;
  }

  IconData _iconFor(String category) {
    switch (category) {
      case 'sight':
        return Icons.explore_outlined;
      case 'stay':
        return Icons.hotel_outlined;
      case 'eat':
        return Icons.restaurant_outlined;
      case 'tour':
        return Icons.sailing_outlined;
      case 'bike':
        return Icons.two_wheeler_outlined;
      case 'service':
        return Icons.place_outlined;
      default:
        return Icons.place_outlined;
    }
  }

  void _selectPoint(MapPoint point) {
    setState(() => _selected = point);
    _mapController.move(point.position, _mapController.camera.zoom);
  }

  static final _islandFit = CameraFit.bounds(
    bounds: MapConfig.islandBounds,
    padding: const EdgeInsets.fromLTRB(16, 110, 48, 180),
  );

  void _fitRoute(LatLng from, LatLng to) {
    final bounds = LatLngBounds.fromPoints(_routePath ?? [from, to]);
    _mapController.fitCamera(
      CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(80)),
    );
  }

  Future<void> _startNavigation(MapPoint point) async {
    setState(() {
      _locating = true;
      _navigatingTo = point;
      _selected = null;
      _routePath = null;
      _routeDistance = null;
      _isOsrmRoute = false;
    });

    try {
      final userPos = await LocationService.getCurrentPosition();
      if (userPos != null && mounted) {
        // Hiện ngay đường đi offline, không phải chờ mạng.
        final offlineRoute = OfflineRouter.findRoute(userPos, point.position);
        setState(() {
          _userLocation = userPos;
          _routePath = offlineRoute?.$1;
          _routeDistance = offlineRoute?.$2;
          _locating = false;
        });
        _fitRoute(userPos, point.position);

        // Có mạng thì thay bằng đường chính xác từ OSRM.
        final online = await OsrmRouter.findRoute(userPos, point.position);
        if (online != null && mounted && _navigatingTo?.id == point.id) {
          setState(() {
            _routePath = online.path;
            _routeDistance = online.distanceMeters;
            _isOsrmRoute = true;
          });
          _fitRoute(userPos, point.position);
        }
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _locating = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không lấy được vị trí. Vui lòng cho phép truy cập GPS.'),
          backgroundColor: AppColors.red,
        ),
      );
    }
  }

  void _stopNavigation() {
    setState(() {
      _navigatingTo = null;
      _userLocation = null;
      _routePath = null;
      _routeDistance = null;
      _isOsrmRoute = false;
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

  static String _formatDistance(double meters) {
    if (meters < 1000) return '${meters.round()} m';
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }

  static String _formatTime(double meters, double speedKmh) {
    final minutes = (meters / 1000 / speedKmh * 60).round();
    if (minutes < 1) return '< 1 phút';
    if (minutes < 60) return '$minutes phút';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return m > 0 ? '${h}h${m}p' : '$h giờ';
  }

  void _animatedZoom(double targetZoom) {
    _zoomAnim?.dispose();
    final cam = _mapController.camera;
    final startZoom = cam.zoom;
    targetZoom = targetZoom.clamp(MapConfig.minZoom, MapConfig.maxZoom);
    if (startZoom == targetZoom) return;

    _zoomAnim = AnimationController(vsync: this, duration: const Duration(milliseconds: 250));
    final tween = Tween<double>(begin: startZoom, end: targetZoom);
    final animation = tween.animate(CurvedAnimation(parent: _zoomAnim!, curve: Curves.easeOut));
    animation.addListener(() {
      _mapController.move(cam.center, animation.value);
    });
    _zoomAnim!.forward();
  }

  bool _mapReady = false;

  @override
  void initState() {
    super.initState();
    MapFocus.pointId.addListener(_applyFocus);
  }

  /// Mở sẵn điểm được yêu cầu từ màn hình khác (vd. trang chi tiết điểm đến).
  void _applyFocus() {
    final id = MapFocus.pointId.value;
    if (id == null || !_mapReady || !mounted) return;
    final point = mapPoints.where((p) => p.id == id).firstOrNull;
    MapFocus.pointId.value = null;
    if (point == null) return;
    setState(() {
      _filter = 'all';
      _navigatingTo = null;
      _routePath = null;
      _routeDistance = null;
      _isOsrmRoute = false;
      _selected = point;
    });
    _mapController.move(point.position, math.max(_mapController.camera.zoom, 15.5));
  }

  @override
  void dispose() {
    MapFocus.pointId.removeListener(_applyFocus);
    _zoomAnim?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      backgroundColor: AppColors.ground,
      body: SafeArea(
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
                onTap: (_, __) => setState(() {
                  _selected = null;
                  if (_navigatingTo == null) return;
                }),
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
                MarkerLayer(
                  markers: _filteredPoints.map((point) {
                    // Chùa Hang sát hai điểm khác: đặt tên bên trái để không đè nhau.
                    final labelLeft = point.id == 'sight_chuahang';
                    return Marker(
                      point: point.position,
                      width: _PlaceMarker.width,
                      height: _PlaceMarker.height,
                      alignment: Marker.computePixelAlignment(
                        width: _PlaceMarker.width,
                        height: _PlaceMarker.height,
                        left: labelLeft ? _PlaceMarker.width - _PlaceMarker.height / 2 : _PlaceMarker.height / 2,
                        top: _PlaceMarker.height / 2,
                      ),
                      child: _PlaceMarker(
                        name: point.name,
                        icon: _iconFor(point.category),
                        color: _colorFor(point.category),
                        selected: _selected?.id == point.id,
                        labelLeft: labelLeft,
                        onTap: () => _selectPoint(point),
                      ),
                    );
                  }).toList(),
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

            // Header
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Bản đồ đảo',
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.greenBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.offline_pin, size: 16, color: AppColors.greenDark),
                              SizedBox(width: 4),
                              Text(
                                'Có sẵn bản đồ',
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.greenDark),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _buildFilterChips(),
                  ],
                ),
              ),
            ),

            // OpenStreetMap yêu cầu luôn ghi nguồn bản đồ.
            Positioned(
              left: 0,
              bottom: 0,
              child: Pressable(
                onTap: () => launchUrl(Uri.parse('https://www.openstreetmap.org/copyright')),
                child: Container(
                  color: Colors.white.withValues(alpha: 0.85),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: const Text('© OpenStreetMap', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ),
              ),
            ),

            // Zoom + offline controls
            Positioned(
              right: 16,
              bottom: _selected != null ? 200 : (_navigatingTo != null ? 180 : 24),
              child: Column(
                children: [
                  _zoomButton(Icons.add, 'Phóng to', () {
                    _animatedZoom(_mapController.camera.zoom + 1);
                  }),
                  const SizedBox(height: 8),
                  _zoomButton(Icons.remove, 'Thu nhỏ', () {
                    _animatedZoom(_mapController.camera.zoom - 1);
                  }),
                  const SizedBox(height: 8),
                  _zoomButton(Icons.zoom_out_map_rounded, 'Xem cả đảo', () {
                    _mapController.fitCamera(_islandFit);
                  }),
                ],
              ),
            ),

            // Detail card
            if (_selected != null && _navigatingTo == null)
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: _buildDetailCard(_selected!),
              ),

            // Navigation panel
            if (_navigatingTo != null)
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: _buildNavigationPanel(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = [
      ('all', 'Tất cả', Icons.layers_outlined),
      ('sight', 'Tham quan', Icons.explore_outlined),
      ('eat', 'Ăn uống', Icons.restaurant_outlined),
      ('stay', 'Lưu trú', Icons.hotel_outlined),
      ('bike', 'Xe', Icons.two_wheeler_outlined),
      ('service', 'Dịch vụ', Icons.place_outlined),
    ];
    // Nhóm chưa có điểm nào thì không hiện nút lọc.
    final shown = filters.where((f) => f.$1 == 'all' || mapPoints.any((p) => p.category == f.$1));
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: shown.map((f) {
          final active = f.$1 == _filter;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Pressable(
              onTap: () => setState(() {
                _filter = f.$1;
                _selected = null;
              }),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: active ? AppColors.teal : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: active ? AppColors.teal : AppColors.border,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      f.$3,
                      size: 16,
                      color: active ? Colors.white : AppColors.muted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      f.$2,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: active ? Colors.white : AppColors.text,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _zoomButton(IconData icon, String label, VoidCallback onTap) {
    return Pressable(
      onTap: onTap,
      label: label,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: 22, color: AppColors.text),
      ),
    );
  }

  Widget _buildNavigationPanel() {
    final point = _navigatingTo!;
    final color = _colorFor(point.category);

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
              child: const Icon(Icons.close, size: 22, color: AppColors.muted),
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
                    icon: const Icon(Icons.map_outlined, size: 18),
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
    final isRoadRoute = _routePath != null && _routePath!.length > 2;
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
                child: Icon(_iconFor(point.category), color: color, size: 20),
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
                  child: const Icon(Icons.close, size: 18, color: AppColors.muted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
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
                      Icon(Icons.straighten, size: 20, color: AppColors.teal),
                      const SizedBox(height: 4),
                      Text(
                        _formatDistance(dist),
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.teal),
                      ),
                      Text(
                        _isOsrmRoute ? 'theo đường thực' : (isRoadRoute ? 'theo đường' : 'đường chim bay'),
                        style: TextStyle(fontSize: 11, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                Container(width: 1, height: 40, color: AppColors.border),
                Expanded(
                  child: Column(
                    children: [
                      const Icon(Icons.directions_walk, size: 20, color: AppColors.green),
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
                      const Icon(Icons.two_wheeler, size: 20, color: AppColors.teal),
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
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openGoogleMaps(point),
                  icon: const Icon(Icons.map_outlined, size: 18),
                  label: const Text('Google Maps'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _startNavigation(point),
                  icon: const Icon(Icons.my_location, size: 18),
                  label: const Text('Cập nhật'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailCard(MapPoint point) {
    final color = _colorFor(point.category);
    final catLabel = categoryInfo[point.category]?.label ?? '';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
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
                child: Icon(_iconFor(point.category), color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      point.name,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      catLabel,
                      style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              Pressable(
                onTap: () => setState(() => _selected = null),
                child: const Icon(Icons.close, size: 20, color: AppColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            point.description,
            style: const TextStyle(fontSize: 14, color: AppColors.muted, height: 1.5),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              if (point.placeId != null || sightById(point.id) != null) ...[
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => context.push(
                      point.placeId != null ? '/place/${point.placeId}' : '/sight/${point.id}',
                    ),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                    ),
                    child: const Text('Xem chi tiết', style: TextStyle(fontSize: 14)),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: OutlinedButton.icon(
                  // Đảo Bé phải đi tàu: chỉ đường tới cảng, không vẽ đường qua biển.
                  onPressed: () => _startNavigation(
                    point.needsBoat ? mapPoints.firstWhere((p) => p.id == 'sight_cang') : point,
                  ),
                  icon: const Icon(Icons.navigation_outlined, size: 18),
                  label: Text(point.needsBoat ? 'Ra cảng' : 'Chỉ đường'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Chấm tròn kèm tên địa điểm, tâm chấm nằm đúng toạ độ.
class _PlaceMarker extends StatelessWidget {
  static const width = 150.0;
  static const height = 40.0;

  final String name;
  final IconData icon;
  final Color color;
  final bool selected;
  final bool labelLeft;
  final VoidCallback onTap;

  const _PlaceMarker({
    required this.name,
    required this.icon,
    required this.color,
    required this.selected,
    required this.labelLeft,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dot = SizedBox(
      width: height,
      height: height,
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: selected ? 38 : 28,
          height: selected ? 38 : 28,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: AppShadows.card,
          ),
          child: Icon(icon, color: Colors.white, size: selected ? 20 : 15),
        ),
      ),
    );
    final label = Flexible(
      child: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: color,
          // Viền trắng để chữ đọc được trên mọi nền bản đồ.
          shadows: const [
            Shadow(color: Colors.white, blurRadius: 3),
            Shadow(color: Colors.white, blurRadius: 3),
            Shadow(color: Colors.white, blurRadius: 6),
          ],
        ),
      ),
    );
    return Align(
      alignment: labelLeft ? Alignment.centerRight : Alignment.centerLeft,
      child: Pressable(
        onTap: onTap,
        selected: selected,
        child: Row(mainAxisSize: MainAxisSize.min, children: labelLeft ? [label, dot] : [dot, label]),
      ),
    );
  }
}
