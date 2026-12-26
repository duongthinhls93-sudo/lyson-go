import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:lyson_go/features/map/data/map_data.dart';
import 'package:lyson_go/features/map/data/road_network.dart';

LatLng _pin(String id) => builtInPoints.firstWhere((p) => p.id == id).position;

void main() {
  final cang = _pin('sight_cang');

  // Quãng đường xe chạy do máy chủ OSRM (dữ liệu OpenStreetMap) trả về ngày 23/12/2026.
  const osrm = {
    ('health_center', 'sight_tovo'): 3693,
    ('sight_cang', 'sight_thoiloi'): 5338,
    ('util_police', 'stay_daiduong'): 3062,
    ('util_fuel', 'sight_chuahang'): 2327,
    ('stay_lyson', 'stay_muongthanh'): 2484,
    ('sight_thoiloi', 'sight_tovo'): 8612,
    ('sight_hangcau', 'util_post'): 4038,
    ('sight_chuaduc', 'sight_cang'): 4060,
  };
  osrm.forEach((trip, meters) {
    test('quãng đường khớp chỉ đường có mạng: ${trip.$1} → ${trip.$2}', () {
      final route = OfflineRouter.findRoute(_pin(trip.$1), _pin(trip.$2))!;
      expect(route.meters, closeTo(meters, meters * 0.05));
    });
  });

  test('mọi điểm trên Đảo Lớn đều tới được, bám đường thật, xe máy không vào lối đi bộ giữa chừng', () {
    final onRoad = {for (final e in OfflineRouter.edges) ...e.points};
    final footOnly = {for (final e in OfflineRouter.edges.where((e) => e.footOnly)) ...e.points.skip(1).take(e.points.length - 2)};
    final pins = builtInPoints.where((p) => !p.needsBoat).toList();
    for (final a in pins) {
      for (final b in pins) {
        if (a == b) continue;
        final trip = '${a.id} → ${b.id}';
        for (final mode in TravelMode.values) {
          final route = OfflineRouter.findRoute(a.position, b.position, mode: mode)!;
          final path = route.path;
          expect(path.first, a.position);
          expect(path.last, b.position);
          for (var i = 1; i < route.legs.length; i++) {
            expect(route.legs[i].points.first, route.legs[i - 1].points.last, reason: '$trip bị đứt');
          }
          // Các điểm ở giữa đều là điểm của đường thật; trừ hai đầu và chỗ vào, ra đường.
          expect(path.where((p) => !onRoad.contains(p)).toSet().length, lessThanOrEqualTo(4), reason: trip);
          if (mode == TravelMode.walk) continue;
          expect([for (final l in route.legs) l.offRoad], anyOf(equals([true, false, true]), equals([true])), reason: trip);
          for (final l in route.legs.where((l) => !l.offRoad)) {
            expect(l.points.where(footOnly.contains), isEmpty, reason: trip);
          }
        }
      }
    }
  });

  test('xe máy không bị dẫn vào đường đất khi có đường lớn', () {
    final dirt = {for (final e in OfflineRouter.edges.where((e) => e.kind == 't')) ...e.points.skip(1).take(e.points.length - 2)};
    for (final (a, b) in [
      ('health_center', 'sight_chuahang'),
      ('sight_cang', 'sight_chuahang'),
      ('stay_central', 'sight_hangcau'),
      ('sight_cang', 'sight_tovo'),
    ]) {
      final route = OfflineRouter.findRoute(_pin(a), _pin(b))!;
      expect(route.path.where(dirt.contains), isEmpty, reason: '$a → $b');
    }
  });

  test('đi bộ không xa hơn đi xe máy, và chậm hơn', () {
    for (final (a, b) in [('sight_cang', 'health_center'), ('sight_tovo', 'sight_chuahang')]) {
      final bike = OfflineRouter.findRoute(_pin(a), _pin(b))!;
      final walk = OfflineRouter.findRoute(_pin(a), _pin(b), mode: TravelMode.walk)!;
      expect(walk.meters, lessThan(bike.meters * 1.05));
      expect(walk.time, greaterThan(bike.time));
      expect(walk.walkAtEnd, 0);
    }
  });

  test('đi được trên Đảo Bé', () {
    final route = OfflineRouter.findRoute(_pin('port_daobe'), _pin('stay_bungalow'))!;
    expect(route.path.length, greaterThan(4));
    expect(route.meters, inInclusiveRange(600, 2000));
  });

  test('phải đi tàu hoặc đang ở ngoài đảo thì không vẽ đường bộ', () {
    expect(OfflineRouter.findRoute(cang, _pin('port_daobe')), isNull);
    expect(OfflineRouter.findRoute(const LatLng(15.2120, 108.9180), cang), isNull, reason: 'cảng Sa Kỳ');
  });

  test('đường một chiều không đi ngược', () {
    final oneWay = OfflineRouter.edges.where((e) => e.oneWay && e.length > 30).toList();
    expect(oneWay, isNotEmpty);
    for (final e in oneWay) {
      final a = e.pointAt(e.length * 0.4), b = e.pointAt(e.length * 0.6);
      final ahead = OfflineRouter.findRoute(a, b)!.meters, back = OfflineRouter.findRoute(b, a)!.meters;
      expect(back, greaterThanOrEqualTo(ahead - 1));
    }
  });

  test('đứng ngay tại điểm đến', () {
    expect(OfflineRouter.findRoute(cang, cang)!.meters, lessThan(200));
  });
}
