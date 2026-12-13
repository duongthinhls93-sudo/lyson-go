import 'dart:math';
import 'package:flutter/painting.dart';
import 'package:flutter_map/flutter_map.dart';

/// Tile OSM của đảo (zoom 12–16) được đóng gói sẵn trong assets/tiles,
/// tải một lần lúc build nên app dùng được không cần mạng.
class OfflineTiles {
  static const south = 15.355;
  static const west = 109.065;
  static const north = 15.410;
  static const east = 109.145;
  static const minZoom = 12;
  static const maxZoom = 16;

  static int _x(double lng, int z) => ((lng + 180.0) / 360.0 * pow(2, z)).floor();

  static int _y(double lat, int z) {
    final r = lat * pi / 180.0;
    return ((1.0 - log(tan(r) + 1.0 / cos(r)) / pi) / 2.0 * pow(2, z)).floor();
  }

  static bool contains(int z, int x, int y) {
    if (z < minZoom || z > maxZoom) return false;
    return x >= _x(west, z) &&
        x <= _x(east, z) &&
        y >= _y(north, z) &&
        y <= _y(south, z);
  }

  static String assetPath(int z, int x, int y) => 'assets/tiles/$z/$x/$y.png';
}

/// Lấy tile từ assets nếu có, còn lại tải từ mạng (mỗi tile chỉ tải 1 lần).
class IslandTileProvider extends NetworkTileProvider {
  IslandTileProvider() : super(silenceExceptions: true);

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) {
    final c = coordinates;
    if (OfflineTiles.contains(c.z, c.x, c.y)) {
      return AssetImage(OfflineTiles.assetPath(c.z, c.x, c.y));
    }
    return super.getImage(coordinates, options);
  }
}
