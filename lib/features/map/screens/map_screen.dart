import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/theme/app_theme.dart';
import '../data/map_data.dart';
import '../data/tile_cache.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with AutomaticKeepAliveClientMixin {
  final _mapController = MapController();
  String _filter = 'all';
  MapPoint? _selected;
  bool _downloading = false;
  double _downloadProgress = 0;
  int _downloadedCount = 0;
  int _downloadTotal = 0;
  bool _mapLoaded = false;
  bool _preloading = false;
  double _preloadProgress = 0;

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

  Future<void> _activateMap() async {
    if (_mapLoaded || _preloading) return;
    setState(() => _preloading = true);

    await for (final (progress, _, _) in TileCacheService.preloadViewport()) {
      if (!mounted) return;
      setState(() => _preloadProgress = progress);
    }

    if (!mounted) return;
    setState(() {
      _preloading = false;
      _mapLoaded = true;
    });
    updateKeepAlive();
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
                onTap: (_, __) => setState(() => _selected = null),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}@2x.png',
                  subdomains: const ['a', 'b', 'c', 'd'],
                  userAgentPackageName: 'com.lyson.go',
                  maxZoom: 19,
                  tileProvider: CachedTileProvider(),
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
              bottom: _selected != null ? 200 : 24,
              child: Column(
                children: [
                  _buildOfflineButton(),
                  const SizedBox(height: 8),
                  _zoomButton(Icons.add, () {
                    final cam = _mapController.camera;
                    _mapController.move(cam.center, cam.zoom + 1);
                  }),
                  const SizedBox(height: 8),
                  _zoomButton(Icons.remove, () {
                    final cam = _mapController.camera;
                    _mapController.move(cam.center, cam.zoom - 1);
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
                bottom: _selected != null ? 200 : 24,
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
            if (_selected != null)
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: _buildDetailCard(_selected!),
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
                if (_preloading) ...[
                  SizedBox(
                    width: double.infinity,
                    child: Column(
                      children: [
                        const SizedBox(
                          width: 32,
                          height: 32,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            color: AppColors.teal,
                          ),
                        ),
                        const SizedBox(height: 14),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: _preloadProgress,
                            backgroundColor: AppColors.border,
                            color: AppColors.teal,
                            minHeight: 6,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Đang tải bản đồ... ${(_preloadProgress * 100).toInt()}%',
                          style: TextStyle(fontSize: 13, color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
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
                child: OutlinedButton(
                  onPressed: () {},
                  child: const Text('Chỉ đường'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
