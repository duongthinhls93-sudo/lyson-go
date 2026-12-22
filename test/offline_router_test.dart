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
      final (_, d) = OfflineRouter.findRoute(_pin(trip.$1), _pin(trip.$2))!;
      expect(d, closeTo(meters, meters * 0.05));
    });
  });

  test('mọi điểm trên Đảo Lớn đều có đường tới nhau, bám đường thật, liền mạch', () {
    final onRoad = {for (final e in OfflineRouter.edges) ...e.points};
    final pins = builtInPoints.where((p) => !p.needsBoat).toList();
    for (final a in pins) {
      for (final b in pins) {
        if (a == b) continue;
        final (path, _) = OfflineRouter.findRoute(a.position, b.position)!;
        expect(path.first, a.position);
        expect(path.last, b.position);
        // Trừ hai đầu và hai chỗ vào, ra đường.
        for (final p in path.skip(2).take(path.length - 4)) {
          expect(onRoad, contains(p), reason: '${a.id} → ${b.id}');
        }
      }
    }
  });

  test('đi được trên Đảo Bé', () {
    final (path, d) = OfflineRouter.findRoute(_pin('port_daobe'), _pin('stay_bungalow'))!;
    expect(path.length, greaterThan(4));
    expect(d, inInclusiveRange(600, 2000));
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
      final ahead = OfflineRouter.findRoute(a, b)!.$2, back = OfflineRouter.findRoute(b, a)!.$2;
      expect(back, greaterThanOrEqualTo(ahead - 1));
    }
  });

  test('đứng ngay tại điểm đến', () {
    expect(OfflineRouter.findRoute(cang, cang)!.$2, lessThan(200));
  });
}
