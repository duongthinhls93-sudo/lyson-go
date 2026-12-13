import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;

class TileCacheService {
  static final Map<String, Uint8List> _cache = {};
  static bool _isDownloading = false;
  static const _subdomains = ['a', 'b', 'c'];
  static const userAgent = 'LySonGo/1.0 (lyson-go tourism app; github.com/duongthinhls93-sudo/lyson-go)';

  static String _tileUrl(int z, int x, int y) {
    final s = _subdomains[(x + y) % _subdomains.length];
    return 'https://$s.tile.openstreetmap.org/$z/$x/$y.png';
  }

  static bool get isDownloading => _isDownloading;
  static int get cachedCount => _cache.length;
  static bool get hasCache => _cache.isNotEmpty;

  static String get cachedSizeMB {
    final bytes = _cache.values.fold<int>(0, (sum, v) => sum + v.length);
    return (bytes / (1024 * 1024)).toStringAsFixed(1);
  }

  static Uint8List? getTile(int x, int y, int z) => _cache['$z/$x/$y'];

  static bool hasTile(int x, int y, int z) => _cache.containsKey('$z/$x/$y');

  static int _lngToTileX(double lng, int zoom) {
    return ((lng + 180.0) / 360.0 * pow(2, zoom)).floor();
  }

  static int _latToTileY(double lat, int zoom) {
    final latRad = lat * pi / 180.0;
    return ((1.0 - log(tan(latRad) + 1.0 / cos(latRad)) / pi) / 2.0 * pow(2, zoom)).floor();
  }

  static List<(int x, int y, int z)> _tilesForBounds(
    double south, double west, double north, double east, int zoom,
  ) {
    final xMin = _lngToTileX(west, zoom);
    final xMax = _lngToTileX(east, zoom);
    final yMin = _latToTileY(north, zoom);
    final yMax = _latToTileY(south, zoom);
    final tiles = <(int, int, int)>[];
    for (int x = xMin; x <= xMax; x++) {
      for (int y = yMin; y <= yMax; y++) {
        tiles.add((x, y, zoom));
      }
    }
    return tiles;
  }

  static int countTilesToDownload({int minZoom = 12, int maxZoom = 16}) {
    int count = 0;
    for (int z = minZoom; z <= maxZoom; z++) {
      final tiles = _tilesForBounds(15.355, 109.065, 15.410, 109.145, z);
      count += tiles.where((t) => !hasTile(t.$1, t.$2, t.$3)).length;
    }
    return count;
  }

  static Stream<(double progress, int downloaded, int total)> downloadRegion({
    int minZoom = 12,
    int maxZoom = 16,
  }) async* {
    if (_isDownloading) return;
    _isDownloading = true;

    final allTiles = <(int, int, int)>[];
    for (int z = minZoom; z <= maxZoom; z++) {
      allTiles.addAll(_tilesForBounds(15.355, 109.065, 15.410, 109.145, z));
    }

    final toDownload = allTiles.where((t) => !hasTile(t.$1, t.$2, t.$3)).toList();
    final total = toDownload.length;
    if (total == 0) {
      yield (1.0, 0, 0);
      _isDownloading = false;
      return;
    }

    int downloaded = 0;
    final client = http.Client();
    final headers = {'User-Agent': userAgent};

    try {
      for (int i = 0; i < toDownload.length; i += 2) {
        if (!_isDownloading) break;
        final batch = toDownload.sublist(i, min(i + 2, toDownload.length));
        await Future.wait(batch.map((tile) async {
          final url = _tileUrl(tile.$3, tile.$1, tile.$2);
          try {
            final resp = await client.get(
              Uri.parse(url),
              headers: headers,
            ).timeout(const Duration(seconds: 15));
            if (resp.statusCode == 200 && resp.bodyBytes.isNotEmpty) {
              _cache['${tile.$3}/${tile.$1}/${tile.$2}'] = resp.bodyBytes;
            }
          } catch (e) {
            debugPrint('Tile failed: $url');
          }
          downloaded++;
        }));
        yield (downloaded / total, downloaded, total);
        if (i + 2 < toDownload.length) {
          await Future.delayed(const Duration(milliseconds: 500));
        }
      }
    } finally {
      client.close();
      _isDownloading = false;
    }
  }

  static void cancelDownload() {
    _isDownloading = false;
  }

  static Future<void> preloadInitialTiles() async {
    final tiles = <(int, int, int)>[];
    for (int z = 12; z <= 14; z++) {
      tiles.addAll(_tilesForBounds(15.355, 109.065, 15.410, 109.145, z));
    }
    final toDownload = tiles.where((t) => !hasTile(t.$1, t.$2, t.$3)).toList();
    if (toDownload.isEmpty) return;
    final client = http.Client();
    final headers = {'User-Agent': userAgent};
    try {
      for (int i = 0; i < toDownload.length; i += 2) {
        final batch = toDownload.sublist(i, min(i + 2, toDownload.length));
        await Future.wait(batch.map((t) async {
          final url = _tileUrl(t.$3, t.$1, t.$2);
          try {
            final resp = await client.get(
              Uri.parse(url),
              headers: headers,
            ).timeout(const Duration(seconds: 10));
            if (resp.statusCode == 200 && resp.bodyBytes.isNotEmpty) {
              _cache['${t.$3}/${t.$1}/${t.$2}'] = resp.bodyBytes;
            }
          } catch (_) {}
        }));
        if (i + 2 < toDownload.length) {
          await Future.delayed(const Duration(milliseconds: 500));
        }
      }
    } finally {
      client.close();
    }
  }

  static Stream<(double, int, int)> preloadViewport() async* {
    final tiles = <(int, int, int)>[];
    for (int z = 13; z <= 15; z++) {
      tiles.addAll(_tilesForBounds(15.355, 109.065, 15.410, 109.145, z));
    }
    final toDownload = tiles.where((t) => !hasTile(t.$1, t.$2, t.$3)).toList();
    if (toDownload.isEmpty) {
      yield (1.0, 0, 0);
      return;
    }
    final total = toDownload.length;
    int done = 0;
    final client = http.Client();
    final headers = {'User-Agent': userAgent};
    try {
      for (int i = 0; i < toDownload.length; i += 2) {
        final batch = toDownload.sublist(i, min(i + 2, toDownload.length));
        await Future.wait(batch.map((t) async {
          final url = _tileUrl(t.$3, t.$1, t.$2);
          try {
            final resp = await client.get(
              Uri.parse(url),
              headers: headers,
            ).timeout(const Duration(seconds: 10));
            if (resp.statusCode == 200 && resp.bodyBytes.isNotEmpty) {
              _cache['${t.$3}/${t.$1}/${t.$2}'] = resp.bodyBytes;
            }
          } catch (_) {}
          done++;
        }));
        yield (done / total, done, total);
        if (i + 2 < toDownload.length) {
          await Future.delayed(const Duration(milliseconds: 500));
        }
      }
    } finally {
      client.close();
    }
  }
}

class CachedTileProvider extends TileProvider {
  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) {
    final cached = TileCacheService.getTile(coordinates.x, coordinates.y, coordinates.z);
    if (cached != null) {
      return MemoryImage(cached);
    }
    final url = TileCacheService._tileUrl(coordinates.z, coordinates.x, coordinates.y);
    _fetchAndCache(coordinates.x, coordinates.y, coordinates.z, url);
    return NetworkImage(url);
  }

  void _fetchAndCache(int x, int y, int z, String url) async {
    try {
      final resp = await http.get(
        Uri.parse(url),
        headers: {'User-Agent': TileCacheService.userAgent},
      ).timeout(const Duration(seconds: 10));
      if (resp.statusCode == 200 && resp.bodyBytes.isNotEmpty) {
        TileCacheService._cache['$z/$x/$y'] = resp.bodyBytes;
      }
    } catch (_) {}
  }
}
