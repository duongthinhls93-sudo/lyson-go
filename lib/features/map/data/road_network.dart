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

// Mạng lưới đường Đảo Lớn - Lý Sơn (chi tiết hơn, bám theo đường thực tế)
final roadNodes = <RoadNode>[
  // === CẢNG & KHU TRUNG TÂM ===
  RoadNode('cang', LatLng(15.3689, 109.1178)),
  RoadNode('nga3_cang', LatLng(15.3702, 109.1172)),
  RoadNode('tt_nam', LatLng(15.3730, 109.1150)),
  RoadNode('cho', LatLng(15.3755, 109.1148)),
  RoadNode('tt_bac', LatLng(15.3770, 109.1155)),
  RoadNode('nga4_tt', LatLng(15.3780, 109.1140)),
  RoadNode('ubnd', LatLng(15.3745, 109.1130)),

  // === ĐƯỜNG VEN BIỂN PHÍA NAM ===
  RoadNode('nam1', LatLng(15.3695, 109.1210)),
  RoadNode('nam2', LatLng(15.3698, 109.1240)),
  RoadNode('nam3', LatLng(15.3702, 109.1270)),
  RoadNode('nam4', LatLng(15.3708, 109.1300)),
  RoadNode('hangcau', LatLng(15.3714, 109.1340)),

  // === ĐƯỜNG VEN BIỂN PHÍA ĐÔNG ===
  RoadNode('dong1', LatLng(15.3730, 109.1358)),
  RoadNode('dong2', LatLng(15.3755, 109.1368)),
  RoadNode('dong3', LatLng(15.3780, 109.1372)),
  RoadNode('dong4', LatLng(15.3808, 109.1365)),
  RoadNode('chuahang', LatLng(15.3842, 109.1348)),

  // === ĐƯỜNG VEN BIỂN PHÍA BẮC ===
  RoadNode('bac1', LatLng(15.3855, 109.1310)),
  RoadNode('bac2', LatLng(15.3862, 109.1270)),
  RoadNode('bac3', LatLng(15.3868, 109.1230)),
  RoadNode('bac4', LatLng(15.3872, 109.1190)),
  RoadNode('bac5', LatLng(15.3875, 109.1150)),
  RoadNode('nga3_bac', LatLng(15.3860, 109.1100)),

  // === ĐƯỜNG VEN BIỂN PHÍA TÂY ===
  RoadNode('tovo', LatLng(15.3832, 109.1067)),
  RoadNode('tay1', LatLng(15.3812, 109.1055)),
  RoadNode('tay2', LatLng(15.3790, 109.1048)),
  RoadNode('tay3', LatLng(15.3768, 109.1052)),
  RoadNode('tay4', LatLng(15.3745, 109.1062)),
  RoadNode('tay5', LatLng(15.3722, 109.1078)),
  RoadNode('nga3_taynam', LatLng(15.3700, 109.1110)),

  // === ĐƯỜNG NỘI ĐẢO ===
  RoadNode('thoiloi', LatLng(15.3756, 109.1194)),
  RoadNode('nga3_thoiloi', LatLng(15.3755, 109.1175)),
  RoadNode('noi1', LatLng(15.3800, 109.1100)),
  RoadNode('noi2', LatLng(15.3830, 109.1100)),

  // === ĐƯỜNG NỘI BỘ PHỤ ===
  RoadNode('noi_nam', LatLng(15.3735, 109.1100)),
  RoadNode('noi_dong', LatLng(15.3760, 109.1200)),
];

final roadSegments = <RoadSegment>[
  // === CẢNG → TRUNG TÂM ===
  RoadSegment('cang', 'nga3_cang', [
    LatLng(15.3689, 109.1178),
    LatLng(15.3694, 109.1176),
    LatLng(15.3698, 109.1174),
    LatLng(15.3702, 109.1172),
  ]),
  RoadSegment('nga3_cang', 'tt_nam', [
    LatLng(15.3702, 109.1172),
    LatLng(15.3708, 109.1168),
    LatLng(15.3715, 109.1162),
    LatLng(15.3722, 109.1156),
    LatLng(15.3730, 109.1150),
  ]),
  RoadSegment('tt_nam', 'ubnd', [
    LatLng(15.3730, 109.1150),
    LatLng(15.3738, 109.1140),
    LatLng(15.3745, 109.1130),
  ]),
  RoadSegment('tt_nam', 'cho', [
    LatLng(15.3730, 109.1150),
    LatLng(15.3742, 109.1148),
    LatLng(15.3755, 109.1148),
  ]),
  RoadSegment('cho', 'tt_bac', [
    LatLng(15.3755, 109.1148),
    LatLng(15.3762, 109.1150),
    LatLng(15.3770, 109.1155),
  ]),
  RoadSegment('tt_bac', 'nga4_tt', [
    LatLng(15.3770, 109.1155),
    LatLng(15.3775, 109.1148),
    LatLng(15.3780, 109.1140),
  ]),

  // === VEN BIỂN NAM (cảng → Hang Câu) - chi tiết hơn ===
  RoadSegment('nga3_cang', 'nam1', [
    LatLng(15.3702, 109.1172),
    LatLng(15.3700, 109.1180),
    LatLng(15.3697, 109.1192),
    LatLng(15.3695, 109.1202),
    LatLng(15.3695, 109.1210),
  ]),
  RoadSegment('nam1', 'nam2', [
    LatLng(15.3695, 109.1210),
    LatLng(15.3695, 109.1220),
    LatLng(15.3696, 109.1230),
    LatLng(15.3698, 109.1240),
  ]),
  RoadSegment('nam2', 'nam3', [
    LatLng(15.3698, 109.1240),
    LatLng(15.3699, 109.1250),
    LatLng(15.3700, 109.1260),
    LatLng(15.3702, 109.1270),
  ]),
  RoadSegment('nam3', 'nam4', [
    LatLng(15.3702, 109.1270),
    LatLng(15.3704, 109.1280),
    LatLng(15.3706, 109.1290),
    LatLng(15.3708, 109.1300),
  ]),
  RoadSegment('nam4', 'hangcau', [
    LatLng(15.3708, 109.1300),
    LatLng(15.3710, 109.1312),
    LatLng(15.3712, 109.1325),
    LatLng(15.3714, 109.1340),
  ]),

  // === VEN BIỂN ĐÔNG (Hang Câu → Chùa Hang) - bám theo bờ đông ===
  RoadSegment('hangcau', 'dong1', [
    LatLng(15.3714, 109.1340),
    LatLng(15.3718, 109.1346),
    LatLng(15.3724, 109.1352),
    LatLng(15.3730, 109.1358),
  ]),
  RoadSegment('dong1', 'dong2', [
    LatLng(15.3730, 109.1358),
    LatLng(15.3738, 109.1362),
    LatLng(15.3746, 109.1366),
    LatLng(15.3755, 109.1368),
  ]),
  RoadSegment('dong2', 'dong3', [
    LatLng(15.3755, 109.1368),
    LatLng(15.3762, 109.1370),
    LatLng(15.3770, 109.1372),
    LatLng(15.3780, 109.1372),
  ]),
  RoadSegment('dong3', 'dong4', [
    LatLng(15.3780, 109.1372),
    LatLng(15.3790, 109.1370),
    LatLng(15.3800, 109.1368),
    LatLng(15.3808, 109.1365),
  ]),
  RoadSegment('dong4', 'chuahang', [
    LatLng(15.3808, 109.1365),
    LatLng(15.3818, 109.1360),
    LatLng(15.3828, 109.1355),
    LatLng(15.3836, 109.1352),
    LatLng(15.3842, 109.1348),
  ]),

  // === VEN BIỂN BẮC (Chùa Hang → tây bắc) ===
  RoadSegment('chuahang', 'bac1', [
    LatLng(15.3842, 109.1348),
    LatLng(15.3848, 109.1335),
    LatLng(15.3852, 109.1322),
    LatLng(15.3855, 109.1310),
  ]),
  RoadSegment('bac1', 'bac2', [
    LatLng(15.3855, 109.1310),
    LatLng(15.3858, 109.1295),
    LatLng(15.3860, 109.1282),
    LatLng(15.3862, 109.1270),
  ]),
  RoadSegment('bac2', 'bac3', [
    LatLng(15.3862, 109.1270),
    LatLng(15.3864, 109.1255),
    LatLng(15.3866, 109.1242),
    LatLng(15.3868, 109.1230),
  ]),
  RoadSegment('bac3', 'bac4', [
    LatLng(15.3868, 109.1230),
    LatLng(15.3870, 109.1215),
    LatLng(15.3871, 109.1202),
    LatLng(15.3872, 109.1190),
  ]),
  RoadSegment('bac4', 'bac5', [
    LatLng(15.3872, 109.1190),
    LatLng(15.3873, 109.1175),
    LatLng(15.3874, 109.1162),
    LatLng(15.3875, 109.1150),
  ]),
  RoadSegment('bac5', 'nga3_bac', [
    LatLng(15.3875, 109.1150),
    LatLng(15.3872, 109.1135),
    LatLng(15.3868, 109.1118),
    LatLng(15.3864, 109.1108),
    LatLng(15.3860, 109.1100),
  ]),

  // === VEN BIỂN TÂY (tây bắc → Cổng Tò Vò → cảng) ===
  RoadSegment('nga3_bac', 'tovo', [
    LatLng(15.3860, 109.1100),
    LatLng(15.3852, 109.1088),
    LatLng(15.3845, 109.1078),
    LatLng(15.3838, 109.1072),
    LatLng(15.3832, 109.1067),
  ]),
  RoadSegment('tovo', 'tay1', [
    LatLng(15.3832, 109.1067),
    LatLng(15.3825, 109.1062),
    LatLng(15.3818, 109.1058),
    LatLng(15.3812, 109.1055),
  ]),
  RoadSegment('tay1', 'tay2', [
    LatLng(15.3812, 109.1055),
    LatLng(15.3804, 109.1052),
    LatLng(15.3796, 109.1049),
    LatLng(15.3790, 109.1048),
  ]),
  RoadSegment('tay2', 'tay3', [
    LatLng(15.3790, 109.1048),
    LatLng(15.3782, 109.1048),
    LatLng(15.3775, 109.1050),
    LatLng(15.3768, 109.1052),
  ]),
  RoadSegment('tay3', 'tay4', [
    LatLng(15.3768, 109.1052),
    LatLng(15.3760, 109.1055),
    LatLng(15.3752, 109.1058),
    LatLng(15.3745, 109.1062),
  ]),
  RoadSegment('tay4', 'tay5', [
    LatLng(15.3745, 109.1062),
    LatLng(15.3738, 109.1066),
    LatLng(15.3730, 109.1072),
    LatLng(15.3722, 109.1078),
  ]),
  RoadSegment('tay5', 'nga3_taynam', [
    LatLng(15.3722, 109.1078),
    LatLng(15.3715, 109.1088),
    LatLng(15.3708, 109.1098),
    LatLng(15.3700, 109.1110),
  ]),
  RoadSegment('nga3_taynam', 'nga3_cang', [
    LatLng(15.3700, 109.1110),
    LatLng(15.3700, 109.1125),
    LatLng(15.3700, 109.1140),
    LatLng(15.3700, 109.1155),
    LatLng(15.3702, 109.1165),
    LatLng(15.3702, 109.1172),
  ]),

  // === ĐƯỜNG NỘI ĐẢO ===
  RoadSegment('tt_nam', 'nga3_thoiloi', [
    LatLng(15.3730, 109.1150),
    LatLng(15.3738, 109.1158),
    LatLng(15.3745, 109.1165),
    LatLng(15.3750, 109.1170),
    LatLng(15.3755, 109.1175),
  ]),
  RoadSegment('nga3_thoiloi', 'thoiloi', [
    LatLng(15.3755, 109.1175),
    LatLng(15.3756, 109.1182),
    LatLng(15.3756, 109.1188),
    LatLng(15.3756, 109.1194),
  ]),
  RoadSegment('nga3_thoiloi', 'noi_dong', [
    LatLng(15.3755, 109.1175),
    LatLng(15.3758, 109.1185),
    LatLng(15.3760, 109.1192),
    LatLng(15.3760, 109.1200),
  ]),
  RoadSegment('noi_dong', 'nam1', [
    LatLng(15.3760, 109.1200),
    LatLng(15.3745, 109.1205),
    LatLng(15.3725, 109.1208),
    LatLng(15.3710, 109.1210),
    LatLng(15.3695, 109.1210),
  ]),

  // Ngã 4 trung tâm → đường giữa đảo → bắc
  RoadSegment('nga4_tt', 'noi1', [
    LatLng(15.3780, 109.1140),
    LatLng(15.3785, 109.1128),
    LatLng(15.3790, 109.1115),
    LatLng(15.3795, 109.1108),
    LatLng(15.3800, 109.1100),
  ]),
  RoadSegment('noi1', 'noi2', [
    LatLng(15.3800, 109.1100),
    LatLng(15.3808, 109.1100),
    LatLng(15.3818, 109.1100),
    LatLng(15.3830, 109.1100),
  ]),
  RoadSegment('noi2', 'nga3_bac', [
    LatLng(15.3830, 109.1100),
    LatLng(15.3840, 109.1100),
    LatLng(15.3850, 109.1100),
    LatLng(15.3860, 109.1100),
  ]),

  // Nối đường giữa đảo → ven tây
  RoadSegment('noi1', 'tay2', [
    LatLng(15.3800, 109.1100),
    LatLng(15.3800, 109.1088),
    LatLng(15.3798, 109.1075),
    LatLng(15.3795, 109.1062),
    LatLng(15.3790, 109.1048),
  ]),

  // Đường tây nam nội bộ
  RoadSegment('ubnd', 'noi_nam', [
    LatLng(15.3745, 109.1130),
    LatLng(15.3742, 109.1118),
    LatLng(15.3738, 109.1108),
    LatLng(15.3735, 109.1100),
  ]),
  RoadSegment('noi_nam', 'tay5', [
    LatLng(15.3735, 109.1100),
    LatLng(15.3730, 109.1092),
    LatLng(15.3726, 109.1085),
    LatLng(15.3722, 109.1078),
  ]),
  RoadSegment('noi_nam', 'nga3_taynam', [
    LatLng(15.3735, 109.1100),
    LatLng(15.3722, 109.1105),
    LatLng(15.3710, 109.1108),
    LatLng(15.3700, 109.1110),
  ]),
];

class OfflineRouter {
  static final _nodeMap = {for (final n in roadNodes) n.id: n};
  static final _adjacency = <String, List<(String, RoadSegment)>>{};
  static bool _built = false;
  static List<LatLng>? _allRoadPoints;

  static void _buildGraph() {
    if (_built) return;
    for (final seg in roadSegments) {
      _adjacency.putIfAbsent(seg.fromId, () => []).add((seg.toId, seg));
      final reverse = RoadSegment(seg.toId, seg.fromId, seg.waypoints.reversed.toList());
      _adjacency.putIfAbsent(seg.toId, () => []).add((seg.fromId, reverse));
    }
    _allRoadPoints = [];
    for (final seg in roadSegments) {
      _allRoadPoints!.addAll(seg.waypoints);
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

  static LatLng _snapToRoad(LatLng pos) {
    _buildGraph();
    LatLng best = pos;
    double bestDist = double.infinity;

    for (final seg in roadSegments) {
      for (int i = 0; i < seg.waypoints.length - 1; i++) {
        final snapped = _projectToSegment(pos, seg.waypoints[i], seg.waypoints[i + 1]);
        final d = _haversine(pos, snapped);
        if (d < bestDist) {
          bestDist = d;
          best = snapped;
        }
      }
    }
    return best;
  }

  static LatLng _projectToSegment(LatLng p, LatLng a, LatLng b) {
    final dx = b.longitude - a.longitude;
    final dy = b.latitude - a.latitude;
    if (dx == 0 && dy == 0) return a;

    var t = ((p.longitude - a.longitude) * dx + (p.latitude - a.latitude) * dy) /
        (dx * dx + dy * dy);
    t = t.clamp(0.0, 1.0);

    return LatLng(
      a.latitude + t * dy,
      a.longitude + t * dx,
    );
  }

  static (List<LatLng> path, double distance)? findRoute(LatLng from, LatLng to) {
    _buildGraph();

    final startNode = _nearestNode(from);
    final endNode = _nearestNode(to);

    final snappedFrom = _snapToRoad(from);
    final snappedTo = _snapToRoad(to);

    if (startNode == endNode) {
      return ([from, snappedFrom, _nodeMap[startNode]!.position, snappedTo, to],
          _haversine(from, snappedFrom) + _haversine(snappedFrom, _nodeMap[startNode]!.position) +
          _haversine(_nodeMap[startNode]!.position, snappedTo) + _haversine(snappedTo, to));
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

    final segments = <RoadSegment>[];
    String? current = endNode;
    while (current != null && prev[current] != null) {
      final (prevNode, segment) = prev[current]!;
      segments.insert(0, segment);
      current = prevNode;
    }

    final path = <LatLng>[from, snappedFrom];
    for (final seg in segments) {
      for (int i = 1; i < seg.waypoints.length; i++) {
        path.add(seg.waypoints[i]);
      }
    }
    path.add(snappedTo);
    path.add(to);

    // Loại bỏ điểm trùng liên tiếp
    final cleaned = <LatLng>[path.first];
    for (int i = 1; i < path.length; i++) {
      if (_haversine(path[i], cleaned.last) > 1) {
        cleaned.add(path[i]);
      }
    }

    double totalDist = 0;
    for (int i = 0; i < cleaned.length - 1; i++) {
      totalDist += _haversine(cleaned[i], cleaned[i + 1]);
    }

    return (cleaned, totalDist);
  }
}
