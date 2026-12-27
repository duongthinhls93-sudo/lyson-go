import 'dart:convert';

import 'package:flutter/painting.dart';
import 'package:flutter_map/flutter_map.dart';

import 'map_tiles.g.dart';

/// Bản đồ đảo có sẵn trong app, dùng được khi mất mạng.
///
/// Hình do app tự vẽ từ dữ liệu mở (tools/map). Không gọi máy chủ tile.openstreetmap.org:
/// chính sách của họ cấm đóng gói sẵn và dùng khi mất mạng.
class IslandMap {
  static const minZoom = 12;
  static const maxZoom = 17;

  /// Màu biển, trùng màu `sea` trong tools/map/draw_map.js.
  static const sea = Color(0xFFB9DFE3);

  static bool contains(int z, int x, int y) => mapTiles[z]?[x]?.contains(y) ?? false;

  static String assetPath(int z, int x, int y) => 'assets/map/$z/${x}_$y.webp';
}

/// Lấy mảnh bản đồ trong app. Chỗ không có mảnh là biển: để trong suốt cho thấy màu nền.
class IslandTileProvider extends TileProvider {
  static final _empty = MemoryImage(base64Decode('R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7'));

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) {
    final TileCoordinates(:x, :y, :z) = coordinates;
    return IslandMap.contains(z, x, y) ? AssetImage(IslandMap.assetPath(z, x, y)) : _empty;
  }
}
