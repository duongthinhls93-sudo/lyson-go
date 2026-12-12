import 'dart:math' as math;
import 'package:latlong2/latlong.dart';
import 'package:lyson_go/features/map/data/road_network.dart';

double _haversineKm(LatLng a, LatLng b) {
  const r = 6371.0;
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

void main() {
  print('=== Test Offline Router - Lý Sơn ===\n');

  // Key positions from map_data.dart
  final cang = LatLng(15.3689, 109.1178);
  final hangcau = LatLng(15.3714, 109.1340);
  final thoiloi = LatLng(15.3756, 109.1194);
  final longHien = LatLng(15.3775, 109.1165);
  final voGia = LatLng(15.3760, 109.1140);
  final chuahangReal = LatLng(15.384139, 109.135396);

  final tests = <(String, LatLng, LatLng, double, double)>[
    ('Cảng → Hang Câu (bờ nam)', cang, hangcau, 1.5, 3.5),
    ('Cảng → Chùa Hang', cang, chuahangReal, 2.0, 6.0),
    ('Cảng → Thới Lới', cang, thoiloi, 0.5, 3.0),
    ('Cảng → Long Hiền', cang, longHien, 0.5, 2.5),
    ('Hang Câu → Chùa Hang', hangcau, chuahangReal, 0.5, 3.0),
    ('Long Hiền → Thới Lới', longHien, thoiloi, 0.2, 2.0),
    ('Võ Gia → Hang Câu', voGia, hangcau, 1.0, 5.5),
    ('Thới Lới → Hang Câu', thoiloi, hangcau, 1.0, 5.5),
  ];

  int passed = 0;
  int failed = 0;

  for (final (name, from, to, minKm, maxKm) in tests) {
    final result = OfflineRouter.findRoute(from, to);
    if (result == null) {
      print('FAIL [$name]: Không tìm được đường!');
      failed++;
      continue;
    }
    final (path, distance) = result;
    final km = distance / 1000;
    final straightLine = _haversineKm(from, to);
    final ratio = km / straightLine;

    final inRange = km >= minKm && km <= maxKm;
    final status = inRange ? 'PASS' : 'FAIL';
    if (inRange) {
      passed++;
    } else {
      failed++;
    }

    print('$status [$name]');
    print('  Khoảng cách: ${km.toStringAsFixed(2)} km '
        '(dự kiến: ${minKm.toStringAsFixed(1)}-${maxKm.toStringAsFixed(1)} km)');
    print('  Đường chim bay: ${straightLine.toStringAsFixed(2)} km, '
        'tỷ lệ đường/thẳng: ${ratio.toStringAsFixed(2)}x');
    print('  Waypoints: ${path.length}');
    print('');
  }

  // Test snap-to-road: a point near the road
  print('--- Test snap-to-road ---');
  final nearRoad = LatLng(15.3710, 109.1220);
  final snapResult = OfflineRouter.findRoute(nearRoad, nearRoad);
  if (snapResult != null) {
    print('PASS [Snap gần đường]: distance=${snapResult.$2.toStringAsFixed(0)}m');
    passed++;
  } else {
    print('FAIL [Snap gần đường]: Không tìm được route');
    failed++;
  }

  // Test self-route doesn't crash
  final selfRoute = OfflineRouter.findRoute(cang, cang);
  if (selfRoute != null && selfRoute.$2 < 200) {
    print('PASS [Cùng điểm]: distance=${selfRoute.$2.toStringAsFixed(0)}m (< 200m)');
    passed++;
  } else if (selfRoute == null) {
    print('FAIL [Cùng điểm]: null result');
    failed++;
  } else {
    print('FAIL [Cùng điểm]: distance=${selfRoute.$2.toStringAsFixed(0)}m (quá xa)');
    failed++;
  }

  // Test route has reasonable waypoints (not just straight line)
  print('\n--- Test chất lượng đường ---');
  final cangHangcau = OfflineRouter.findRoute(cang, hangcau);
  if (cangHangcau != null && cangHangcau.$1.length >= 10) {
    print('PASS [Waypoints đủ]: ${cangHangcau.$1.length} waypoints (>= 10)');
    passed++;
  } else {
    print('FAIL [Waypoints thiếu]: ${cangHangcau?.$1.length ?? 0} waypoints');
    failed++;
  }

  print('\n=== Kết quả: $passed passed, $failed failed ===');
  if (failed > 0) {
    print('⚠ Có lỗi cần kiểm tra!');
  } else {
    print('✓ Tất cả đều đạt!');
  }
}
