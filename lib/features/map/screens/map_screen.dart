import 'dart:html' as html;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';
import '../data/map_data.dart';
import '../data/osrm_router.dart';
import '../data/road_network.dart';
import '../data/tile_cache.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with AutomaticKeepAliveClientMixin, TickerProviderStateMixin {
  final _mapController = MapController();
  String _filter = 'all';
  MapPoint? _selected;
  bool _downloading = false;
  double _downloadProgress = 0;
  int _downloadedCount = 0;
  int _downloadTotal = 0;
  bool _mapLoaded = false;
  LatLng? _userLocation;
  MapPoint? _navigatingTo;
  List<LatLng>? _routePath;
  double? _routeDistance;
  bool _locating = false;
  AnimationController? _zoomAnim;
  double? _walkDuration;
  double? _bikeDuration;
  bool _isOsrmRoute = false;

  @override
  bool get wantKeepAlive => _mapLoaded;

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

  Future<void> _startDownload() async {
    if (_downloading) return;
    setState(() {
      _downloading = true;
      _downloadProgress = 0;
      _downloadedCount = 0;
      _downloadTotal = TileCacheService.countTilesToDownload();
    });
    await for (final (progress, downloaded, total) in TileCacheService.downloadRegion()) {
      if (!mounted) return;
      setState(() {
        _downloadProgress = progress;
        _downloadedCount = downloaded;
        _downloadTotal = total;
      });
    }
    if (mounted) {
      setState(() => _downloading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đã tải ${TileCacheService.cachedCount} tile (${TileCacheService.cachedSizeMB} MB)'),
          backgroundColor: AppColors.green,
        ),
      );
    }
  }

  Future<void> _startNavigation(MapPoint point) async {
    setState(() {
      _locating = true;
      _navigatingTo = point;
      _selected = null;
      _routePath = null;
      _routeDistance = null;
      _walkDuration = null;
      _bikeDuration = null;
      _isOsrmRoute = false;
    });

    try {
      final position = await html.window.navigator.geolocation
          .getCurrentPosition(enableHighAccuracy: true, timeout: const Duration(seconds: 10));
      final lat = position.coords?.latitude?.toDouble();
      final lng = position.coords?.longitude?.toDouble();
      if (lat != null && lng != null && mounted) {
        final userPos = LatLng(lat, lng);

        // OSRM routing (3 profiles song song)
        final results = await Future.wait([
          OsrmRouter.findRoute(userPos, point.position, profile: RouteProfile.driving),
          OsrmRouter.findRoute(userPos, point.position, profile: RouteProfile.walking),
          OsrmRouter.findRoute(userPos, point.position, profile: RouteProfile.cycling),
        ]);

        final driveRoute = results[0];
        final walkRoute = results[1];
        final bikeRoute = results[2];

        if (driveRoute != null && mounted) {
          setState(() {
            _userLocation = userPos;
            _routePath = driveRoute.path;
            _routeDistance = driveRoute.distanceMeters;
            _walkDuration = walkRoute?.durationSeconds;
            _bikeDuration = bikeRoute?.durationSeconds;
            _isOsrmRoute = true;
            _locating = false;
          });
        } else {
          // Fallback: offline Dijkstra
          final offlineRoute = OfflineRouter.findRoute(userPos, point.position);
          if (mounted) {
            setState(() {
              _userLocation = userPos;
              _routePath = offlineRoute?.$1;
              _routeDistance = offlineRoute?.$2;
              _isOsrmRoute = false;
              _locating = false;
            });
          }
        }

        if (mounted) {
          final allPoints = _routePath ?? [userPos, point.position];
          final bounds = LatLngBounds.fromPoints(allPoints);
          _mapController.fitCamera(
            CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(80)),
          );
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
      _walkDuration = null;
      _bikeDuration = null;
      _isOsrmRoute = false;
    });
    _mapController.move(MapConfig.center, MapConfig.defaultZoom);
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
    return m > 0 ? '${h}h${m}p' : '${h} giờ';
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

  @override
  void dispose() {
    _zoomAnim?.dispose();
    super.dispose();
  }

  void _activateMap() {
    if (_mapLoaded) return;
    setState(() => _mapLoaded = true);
    updateKeepAlive();
    TileCacheService.preloadInitialTiles();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (!_mapLoaded) {
      return _buildPlaceholder();
    }

    return Scaffold(
      backgroundColor: AppColors.ground,
      body: SafeArea(
        child: Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: MapConfig.center,
                initialZoom: MapConfig.defaultZoom,
                minZoom: MapConfig.minZoom,
                maxZoom: MapConfig.maxZoom,
                onTap: (_, __) => setState(() {
                  _selected = null;
                  if (_navigatingTo == null) return;
                }),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                  subdomains: const ['a', 'b', 'c'],
                  userAgentPackageName: 'com.lyson.go',
                  maxZoom: 19,
                  keepBuffer: 5,
                  panBuffer: 1,
                  tileProvider: TileCacheService.hasCache
                      ? CachedTileProvider()
                      : NetworkTileProvider(),
                ),
                MarkerLayer(
                  markers: _filteredPoints.map((point) {
                    final isSelected = _selected?.id == point.id;
                    final color = _colorFor(point.category);
                    return Marker(
                      point: point.position,
                      width: isSelected ? 48 : 40,
                      height: isSelected ? 48 : 40,
                      child: GestureDetector(
                        onTap: () => _selectPoint(point),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected ? color : color.withValues(alpha: 0.9),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: isSelected ? 3 : 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: color.withValues(alpha: 0.3),
                                blurRadius: isSelected ? 8 : 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            _iconFor(point.category),
                            color: Colors.white,
                            size: isSelected ? 22 : 18,
                          ),
                        ),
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
                        const Text(
                          'Bản đồ đảo',
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                        ),
                        const Spacer(),
                        if (TileCacheService.hasCache)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            margin: const EdgeInsets.only(right: 6),
                            decoration: BoxDecoration(
                              color: AppColors.greenBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.offline_pin, size: 14, color: AppColors.green),
                                SizedBox(width: 3),
                                Text(
                                  'Offline',
                                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.green),
                                ),
                              ],
                            ),
                          ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.greenBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${_filteredPoints.length} điểm',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.green),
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

            // Zoom + offline controls
            Positioned(
              right: 16,
              bottom: _selected != null ? 200 : (_navigatingTo != null ? 180 : 24),
              child: Column(
                children: [
                  _buildOfflineButton(),
                  const SizedBox(height: 8),
                  _zoomButton(Icons.add, () {
                    _animatedZoom(_mapController.camera.zoom + 1);
                  }),
                  const SizedBox(height: 8),
                  _zoomButton(Icons.remove, () {
                    _animatedZoom(_mapController.camera.zoom - 1);
                  }),
                  const SizedBox(height: 8),
                  _zoomButton(Icons.my_location, () {
                    _mapController.move(MapConfig.center, MapConfig.defaultZoom);
                  }),
                ],
              ),
            ),

            // Download progress banner
            if (_downloading)
              Positioned(
                left: 16,
                right: 72,
                bottom: _selected != null ? 200 : (_navigatingTo != null ? 180 : 24),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 8, offset: const Offset(0, 2)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          const SizedBox(
                            width: 16, height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.teal),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Đang tải: $_downloadedCount / $_downloadTotal',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: _downloadProgress,
                          backgroundColor: AppColors.border,
                          color: AppColors.teal,
                          minHeight: 6,
                        ),
                      ),
                    ],
                  ),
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

  Widget _buildPlaceholder() {
    return Scaffold(
      backgroundColor: AppColors.ground,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.teal.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Icon(Icons.map_outlined, size: 40, color: AppColors.teal),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Bản đồ đảo Lý Sơn',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  '14 địa điểm · Tham quan, ăn uống, lưu trú, tour',
                  style: TextStyle(fontSize: 14, color: AppColors.muted),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _activateMap,
                    icon: const Icon(Icons.explore, size: 20),
                    label: const Text('Mở bản đồ'),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Bản đồ sẽ tải tile từ OpenStreetMap',
                  style: TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ],
            ),
          ),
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
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((f) {
          final active = f.$1 == _filter;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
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

  Widget _buildOfflineButton() {
    if (_downloading) {
      return Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.teal,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
        ),
      );
    }
    if (TileCacheService.hasCache) {
      return GestureDetector(
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Offline: ${TileCacheService.cachedCount} tile (${TileCacheService.cachedSizeMB} MB)'),
              backgroundColor: AppColors.green,
            ),
          );
        },
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.green,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.offline_pin, size: 22, color: Colors.white),
        ),
      );
    }
    return GestureDetector(
      onTap: _startDownload,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 6, offset: const Offset(0, 2)),
          ],
        ),
        child: const Icon(Icons.cloud_download_outlined, size: 22, color: AppColors.teal),
      ),
    );
  }

  Widget _zoomButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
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
            GestureDetector(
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
    final walkTime = _walkDuration != null
        ? OsrmRouter.formatDuration(_walkDuration!)
        : _formatTime(dist, 4.5);
    final bikeTime = _bikeDuration != null
        ? OsrmRouter.formatDuration(_bikeDuration!)
        : _formatTime(dist, 20);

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
              GestureDetector(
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
                      const Icon(Icons.two_wheeler, size: 20, color: Color(0xFFE67E22)),
                      const SizedBox(height: 4),
                      Text(
                        bikeTime,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFFE67E22)),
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
              GestureDetector(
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
              if (point.placeId != null) ...[
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => context.push('/place/${point.placeId}'),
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
                  onPressed: () => _startNavigation(point),
                  icon: const Icon(Icons.navigation_outlined, size: 18),
                  label: const Text('Chỉ đường'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
