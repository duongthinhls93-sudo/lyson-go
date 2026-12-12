import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:lyson_go/features/map/data/road_network.dart';

void main() {
  final cang = LatLng(15.3689, 109.1178);
  final hangcau = LatLng(15.3714, 109.1340);
  final thoiloi = LatLng(15.3756, 109.1194);
  final longHien = LatLng(15.3775, 109.1165);
  final voGia = LatLng(15.3760, 109.1140);
  final chuahangReal = LatLng(15.384139, 109.135396);

  final routes = <(String, LatLng, LatLng, double, double)>[
    ('Cảng → Hang Câu', cang, hangcau, 1.5, 3.5),
    ('Cảng → Chùa Hang', cang, chuahangReal, 2.0, 6.0),
    ('Cảng → Thới Lới', cang, thoiloi, 0.5, 3.0),
    ('Cảng → Long Hiền', cang, longHien, 0.5, 2.5),
    ('Hang Câu → Chùa Hang', hangcau, chuahangReal, 0.5, 3.0),
    ('Long Hiền → Thới Lới', longHien, thoiloi, 0.2, 2.0),
    ('Võ Gia → Hang Câu', voGia, hangcau, 1.0, 5.5),
    ('Thới Lới → Hang Câu', thoiloi, hangcau, 1.0, 5.5),
  ];

  group('Offline routing distances', () {
    for (final (name, from, to, minKm, maxKm) in routes) {
      test(name, () {
        final result = OfflineRouter.findRoute(from, to);
        expect(result, isNotNull, reason: 'Route not found');
        final km = result!.$2 / 1000;
        expect(km, greaterThanOrEqualTo(minKm));
        expect(km, lessThanOrEqualTo(maxKm));
      });
    }
  });

  test('Snap to nearest road', () {
    final nearRoad = LatLng(15.3710, 109.1220);
    final result = OfflineRouter.findRoute(nearRoad, nearRoad);
    expect(result, isNotNull);
  });

  test('Same point returns short distance', () {
    final result = OfflineRouter.findRoute(cang, cang);
    expect(result, isNotNull);
    expect(result!.$2, lessThan(200));
  });

  test('Route has sufficient waypoints', () {
    final result = OfflineRouter.findRoute(cang, hangcau);
    expect(result, isNotNull);
    expect(result!.$1.length, greaterThanOrEqualTo(10));
  });
}
