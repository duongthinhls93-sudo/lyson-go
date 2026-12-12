import 'dart:math' as math;
import 'package:latlong2/latlong.dart';

class RoadNode {
  final String id;
  final LatLng position;
  const RoadNode(this.id, this.position);
}

class RoadSegment {
  final String fromId;
  final String toId;
  final List<LatLng> waypoints;
  late final double distance;

  RoadSegment(this.fromId, this.toId, this.waypoints) {
    distance = _computeLength();
  }

  double _computeLength() {
    double total = 0;
    for (int i = 0; i < waypoints.length - 1; i++) {
      total += _haversine(waypoints[i], waypoints[i + 1]);
    }
    return total;
  }
}

double _haversine(LatLng a, LatLng b) {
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

// Mạng lưới đường Đảo Lớn - Lý Sơn
// Các nút chính (ngã ba, ngã tư, điểm du lịch)

final roadNodes = <RoadNode>[
  // === CẢNG & KHU TRUNG TÂM ===
  RoadNode('cang', LatLng(15.3689, 109.1178)),        // Cảng Bến Đình
  RoadNode('nga3_cang', LatLng(15.3705, 109.1170)),    // Ngã 3 từ cảng lên đường chính
  RoadNode('tt_nam', LatLng(15.3730, 109.1150)),       // Trung tâm phía nam
  RoadNode('tt_bac', LatLng(15.3770, 109.1155)),       // Trung tâm phía bắc (khu chợ)
  RoadNode('nga4_tt', LatLng(15.3780, 109.1140)),      // Ngã 4 trung tâm

  // === ĐƯỜNG VEN BIỂN PHÍA NAM (cảng → đông nam → đông) ===
  RoadNode('nam1', LatLng(15.3695, 109.1210)),         // Ven biển nam 1
  RoadNode('nam2', LatLng(15.3700, 109.1250)),         // Ven biển nam 2
  RoadNode('nam3', LatLng(15.3710, 109.1290)),         // Ven biển nam 3
  RoadNode('hangcau', LatLng(15.3714, 109.1340)),      // Hang Câu

  // === ĐƯỜNG VEN BIỂN PHÍA ĐÔNG (Hang Câu → Chùa Hang) ===
  RoadNode('dong1', LatLng(15.3750, 109.1360)),        // Ven biển đông 1
  RoadNode('dong2', LatLng(15.3790, 109.1370)),        // Ven biển đông 2
  RoadNode('chuahang', LatLng(15.3842, 109.1348)),     // Chùa Hang

  // === ĐƯỜNG VEN BIỂN PHÍA BẮC (Chùa Hang → tây bắc) ===
  RoadNode('bac1', LatLng(15.3860, 109.1300)),         // Ven biển bắc 1
  RoadNode('bac2', LatLng(15.3870, 109.1230)),         // Ven biển bắc 2
  RoadNode('bac3', LatLng(15.3875, 109.1150)),         // Ven biển bắc 3
  RoadNode('nga3_bac', LatLng(15.3860, 109.1100)),     // Ngã 3 phía bắc

  // === ĐƯỜNG VEN BIỂN PHÍA TÂY (tây bắc → Cổng Tò Vò → tây nam) ===
  RoadNode('tovo', LatLng(15.3832, 109.1067)),         // Cổng Tò Vò
  RoadNode('tay1', LatLng(15.3800, 109.1050)),         // Ven biển tây 1
  RoadNode('tay2', LatLng(15.3760, 109.1060)),         // Ven biển tây 2
  RoadNode('tay3', LatLng(15.3720, 109.1080)),         // Ven biển tây 3
  RoadNode('nga3_taynam', LatLng(15.3700, 109.1110)),  // Ngã 3 tây nam

  // === ĐƯỜNG NỘI ĐẢO ===
  RoadNode('thoiloi', LatLng(15.3756, 109.1194)),      // Đỉnh Thới Lới
  RoadNode('nga3_thoiloi', LatLng(15.3760, 109.1180)), // Ngã 3 đường lên Thới Lới
  RoadNode('noi1', LatLng(15.3800, 109.1100)),         // Đường giữa đảo 1
  RoadNode('noi2', LatLng(15.3830, 109.1100)),         // Đường giữa đảo 2
];

// Các đoạn đường kết nối
final roadSegments = <RoadSegment>[
  // === CẢNG → TRUNG TÂM ===
  RoadSegment('cang', 'nga3_cang', [
    LatLng(15.3689, 109.1178),
    LatLng(15.3705, 109.1170),
  ]),
  RoadSegment('nga3_cang', 'tt_nam', [
    LatLng(15.3705, 109.1170),
    LatLng(15.3715, 109.1160),
    LatLng(15.3730, 109.1150),
  ]),
  RoadSegment('tt_nam', 'tt_bac', [
    LatLng(15.3730, 109.1150),
    LatLng(15.3750, 109.1150),
    LatLng(15.3770, 109.1155),
  ]),
  RoadSegment('tt_bac', 'nga4_tt', [
    LatLng(15.3770, 109.1155),
    LatLng(15.3780, 109.1140),
  ]),

  // === ĐƯỜNG VEN BIỂN NAM (cảng → Hang Câu) ===
  RoadSegment('nga3_cang', 'nam1', [
    LatLng(15.3705, 109.1170),
    LatLng(15.3695, 109.1190),
    LatLng(15.3695, 109.1210),
  ]),
  RoadSegment('nam1', 'nam2', [
    LatLng(15.3695, 109.1210),
    LatLng(15.3700, 109.1250),
  ]),
  RoadSegment('nam2', 'nam3', [
    LatLng(15.3700, 109.1250),
    LatLng(15.3710, 109.1290),
  ]),
  RoadSegment('nam3', 'hangcau', [
    LatLng(15.3710, 109.1290),
    LatLng(15.3714, 109.1340),
  ]),

  // === ĐƯỜNG VEN BIỂN ĐÔNG (Hang Câu → Chùa Hang) ===
  RoadSegment('hangcau', 'dong1', [
    LatLng(15.3714, 109.1340),
    LatLng(15.3730, 109.1355),
    LatLng(15.3750, 109.1360),
  ]),
  RoadSegment('dong1', 'dong2', [
    LatLng(15.3750, 109.1360),
    LatLng(15.3770, 109.1365),
    LatLng(15.3790, 109.1370),
  ]),
  RoadSegment('dong2', 'chuahang', [
    LatLng(15.3790, 109.1370),
    LatLng(15.3820, 109.1360),
    LatLng(15.3842, 109.1348),
  ]),

  // === ĐƯỜNG VEN BIỂN BẮC (Chùa Hang → tây bắc) ===
  RoadSegment('chuahang', 'bac1', [
    LatLng(15.3842, 109.1348),
    LatLng(15.3855, 109.1320),
    LatLng(15.3860, 109.1300),
  ]),
  RoadSegment('bac1', 'bac2', [
    LatLng(15.3860, 109.1300),
    LatLng(15.3870, 109.1260),
    LatLng(15.3870, 109.1230),
  ]),
  RoadSegment('bac2', 'bac3', [
    LatLng(15.3870, 109.1230),
    LatLng(15.3878, 109.1190),
    LatLng(15.3875, 109.1150),
  ]),
  RoadSegment('bac3', 'nga3_bac', [
    LatLng(15.3875, 109.1150),
    LatLng(15.3868, 109.1120),
    LatLng(15.3860, 109.1100),
  ]),

  // === ĐƯỜNG VEN BIỂN TÂY (tây bắc → Cổng Tò Vò → cảng) ===
  RoadSegment('nga3_bac', 'tovo', [
    LatLng(15.3860, 109.1100),
    LatLng(15.3845, 109.1080),
    LatLng(15.3832, 109.1067),
  ]),
  RoadSegment('tovo', 'tay1', [
    LatLng(15.3832, 109.1067),
    LatLng(15.3815, 109.1055),
    LatLng(15.3800, 109.1050),
  ]),
  RoadSegment('tay1', 'tay2', [
    LatLng(15.3800, 109.1050),
    LatLng(15.3780, 109.1050),
    LatLng(15.3760, 109.1060),
  ]),
  RoadSegment('tay2', 'tay3', [
    LatLng(15.3760, 109.1060),
    LatLng(15.3740, 109.1070),
    LatLng(15.3720, 109.1080),
  ]),
  RoadSegment('tay3', 'nga3_taynam', [
    LatLng(15.3720, 109.1080),
    LatLng(15.3710, 109.1095),
    LatLng(15.3700, 109.1110),
  ]),
  RoadSegment('nga3_taynam', 'nga3_cang', [
    LatLng(15.3700, 109.1110),
    LatLng(15.3700, 109.1140),
    LatLng(15.3705, 109.1170),
  ]),

  // === ĐƯỜNG NỘI ĐẢO ===
  // Trung tâm → Thới Lới
  RoadSegment('tt_nam', 'nga3_thoiloi', [
    LatLng(15.3730, 109.1150),
    LatLng(15.3745, 109.1165),
    LatLng(15.3760, 109.1180),
  ]),
  RoadSegment('nga3_thoiloi', 'thoiloi', [
    LatLng(15.3760, 109.1180),
    LatLng(15.3758, 109.1190),
    LatLng(15.3756, 109.1194),
  ]),

  // Ngã 4 trung tâm → đường giữa đảo → bắc
  RoadSegment('nga4_tt', 'noi1', [
    LatLng(15.3780, 109.1140),
    LatLng(15.3790, 109.1120),
    LatLng(15.3800, 109.1100),
  ]),
  RoadSegment('noi1', 'noi2', [
    LatLng(15.3800, 109.1100),
    LatLng(15.3815, 109.1100),
    LatLng(15.3830, 109.1100),
  ]),
  RoadSegment('noi2', 'nga3_bac', [
    LatLng(15.3830, 109.1100),
    LatLng(15.3845, 109.1100),
    LatLng(15.3860, 109.1100),
  ]),

  // Nối đường giữa đảo → ven tây
  RoadSegment('noi1', 'tay1', [
    LatLng(15.3800, 109.1100),
    LatLng(15.3800, 109.1075),
    LatLng(15.3800, 109.1050),
  ]),

  // Nối Thới Lới → ven biển nam
  RoadSegment('nga3_thoiloi', 'nam1', [
    LatLng(15.3760, 109.1180),
    LatLng(15.3730, 109.1200),
    LatLng(15.3695, 109.1210),
  ]),
];

// Thuật toán Dijkstra tìm đường ngắn nhất
class OfflineRouter {
  static final _nodeMap = {for (final n in roadNodes) n.id: n};
  static final _adjacency = <String, List<(String, RoadSegment)>>{};
  static bool _built = false;

  static void _buildGraph() {
    if (_built) return;
    for (final seg in roadSegments) {
      _adjacency.putIfAbsent(seg.fromId, () => []).add((seg.toId, seg));
      // Đường hai chiều
      final reverse = RoadSegment(seg.toId, seg.fromId, seg.waypoints.reversed.toList());
      _adjacency.putIfAbsent(seg.toId, () => []).add((seg.fromId, reverse));
    }
    _built = true;
  }

  static String _nearestNode(LatLng pos) {
    String best = roadNodes.first.id;
    double bestDist = double.infinity;
    for (final node in roadNodes) {
      final d = _haversine(pos, node.position);
      if (d < bestDist) {
        bestDist = d;
        best = node.id;
      }
    }
    return best;
  }

  /// Tìm đường từ [from] đến [to], trả về danh sách LatLng theo đường thật
  /// và tổng khoảng cách (mét). Null nếu không tìm được.
  static (List<LatLng> path, double distance)? findRoute(LatLng from, LatLng to) {
    _buildGraph();

    final startNode = _nearestNode(from);
    final endNode = _nearestNode(to);

    if (startNode == endNode) {
      return ([from, _nodeMap[startNode]!.position, to], _haversine(from, to));
    }

    // Dijkstra
    final dist = <String, double>{};
    final prev = <String, (String, RoadSegment)?>{};
    final visited = <String>{};

    for (final node in roadNodes) {
      dist[node.id] = double.infinity;
      prev[node.id] = null;
    }
    dist[startNode] = 0;

    while (true) {
      String? current;
      double currentDist = double.infinity;
      for (final entry in dist.entries) {
        if (!visited.contains(entry.key) && entry.value < currentDist) {
          current = entry.key;
          currentDist = entry.value;
        }
      }

      if (current == null || current == endNode) break;
      visited.add(current);

      final neighbors = _adjacency[current] ?? [];
      for (final (neighborId, segment) in neighbors) {
        if (visited.contains(neighborId)) continue;
        final newDist = currentDist + segment.distance;
        if (newDist < dist[neighborId]!) {
          dist[neighborId] = newDist;
          prev[neighborId] = (current, segment);
        }
      }
    }

    if (dist[endNode] == double.infinity) return null;

    // Truy vết đường đi
    final segments = <RoadSegment>[];
    String? current = endNode;
    while (current != null && prev[current] != null) {
      final (prevNode, segment) = prev[current]!;
      segments.insert(0, segment);
      current = prevNode;
    }

    // Ghép waypoints thành đường liền
    final path = <LatLng>[from];
    for (final seg in segments) {
      for (int i = (path.length == 1 ? 0 : 1); i < seg.waypoints.length; i++) {
        path.add(seg.waypoints[i]);
      }
    }
    path.add(to);

    // Tính khoảng cách thực tế theo đường
    double totalDist = 0;
    for (int i = 0; i < path.length - 1; i++) {
      totalDist += _haversine(path[i], path[i + 1]);
    }

    return (path, totalDist);
  }
}
