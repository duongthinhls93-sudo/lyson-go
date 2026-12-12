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
// Tọa độ trích xuất từ OSRM (dựa trên dữ liệu OpenStreetMap)
// Độ chính xác: ~3m, bám theo đường thực tế
// 20 node, 17 segment
final roadNodes = <RoadNode>[
  RoadNode('cang', LatLng(15.369603, 109.118188)),
  RoadNode('chuahang', LatLng(15.384139, 109.135396)),
  RoadNode('hangcau', LatLng(15.375756, 109.131760)),
  RoadNode('jn0', LatLng(15.385785, 109.126355)),
  RoadNode('jn1', LatLng(15.388764, 109.132541)),
  RoadNode('jn2', LatLng(15.379047, 109.121975)),
  RoadNode('jn3', LatLng(15.384483, 109.113118)),
  RoadNode('jn4', LatLng(15.379737, 109.103824)),
  RoadNode('jn5', LatLng(15.369760, 109.113619)),
  RoadNode('jn6', LatLng(15.376305, 109.112545)),
  RoadNode('jn7', LatLng(15.373992, 109.109637)),
  RoadNode('nam1', LatLng(15.369389, 109.121001)),
  RoadNode('nga3_cang', LatLng(15.370261, 109.117232)),
  RoadNode('nga3_thoiloi', LatLng(15.375359, 109.117479)),
  RoadNode('nga4_tt', LatLng(15.378008, 109.113992)),
  RoadNode('tay_nam', LatLng(15.373393, 109.107935)),
  RoadNode('taybac', LatLng(15.384792, 109.109572)),
  RoadNode('thoiloi', LatLng(15.375536, 109.119890)),
  RoadNode('tt_nam', LatLng(15.372675, 109.114814)),
  RoadNode('ubnd', LatLng(15.374713, 109.112798)),
];

final roadSegments = <RoadSegment>[
  // south_coast: cang -> hangcau
  RoadSegment('cang', 'hangcau', [
    LatLng(15.369603, 109.118188),
    LatLng(15.369136, 109.119402),
    LatLng(15.369374, 109.120383),
    LatLng(15.369409, 109.121826),
    LatLng(15.370481, 109.124937),
    LatLng(15.370609, 109.125177),
    LatLng(15.372285, 109.127510),
    LatLng(15.374173, 109.128748),
    LatLng(15.375209, 109.129558),
    LatLng(15.375442, 109.129892),
    LatLng(15.375899, 109.130958),
    LatLng(15.375737, 109.131477),
    LatLng(15.375756, 109.131760),
  ]),
  // east_coast: hangcau -> chuahang
  RoadSegment('hangcau', 'chuahang', [
    LatLng(15.375756, 109.131760),
    LatLng(15.377243, 109.133808),
    LatLng(15.377636, 109.134219),
    LatLng(15.377969, 109.134909),
    LatLng(15.378039, 109.135249),
    LatLng(15.377822, 109.136107),
    LatLng(15.377351, 109.136917),
    LatLng(15.377429, 109.138140),
    LatLng(15.377537, 109.139079),
    LatLng(15.377698, 109.139904),
    LatLng(15.378043, 109.139787),
    LatLng(15.378644, 109.139476),
    LatLng(15.378440, 109.139041),
    LatLng(15.378339, 109.138600),
    LatLng(15.378922, 109.135476),
    LatLng(15.378832, 109.135093),
    LatLng(15.378605, 109.134718),
    LatLng(15.384139, 109.135396),
  ]),
  // north_coast_0: chuahang -> jn0
  RoadSegment('chuahang', 'jn0', [
    LatLng(15.384139, 109.135396),
    LatLng(15.385311, 109.135534),
    LatLng(15.385404, 109.135447),
    LatLng(15.385488, 109.134974),
    LatLng(15.385590, 109.134791),
    LatLng(15.386744, 109.134202),
    LatLng(15.387405, 109.134057),
    LatLng(15.387964, 109.133787),
    LatLng(15.388420, 109.133410),
    LatLng(15.388718, 109.132792),
    LatLng(15.388764, 109.132541),
    LatLng(15.388466, 109.132271),
    LatLng(15.388438, 109.132107),
    LatLng(15.388625, 109.131682),
    LatLng(15.388671, 109.131441),
    LatLng(15.388680, 109.130572),
    LatLng(15.389453, 109.128931),
    LatLng(15.389388, 109.127821),
    LatLng(15.389276, 109.127492),
    LatLng(15.388885, 109.126981),
    LatLng(15.388169, 109.126469),
    LatLng(15.387470, 109.125784),
    LatLng(15.387061, 109.125629),
    LatLng(15.386121, 109.125568),
    LatLng(15.385785, 109.126355),
  ]),
  // north_coast_1: jn0 -> jn1
  RoadSegment('jn0', 'jn1', [
    LatLng(15.385785, 109.126355),
    LatLng(15.385594, 109.126532),
    LatLng(15.385335, 109.126591),
    LatLng(15.385035, 109.126554),
    LatLng(15.384508, 109.126275),
    LatLng(15.383530, 109.125974),
    LatLng(15.384508, 109.126275),
    LatLng(15.385035, 109.126554),
    LatLng(15.385335, 109.126591),
    LatLng(15.385594, 109.126532),
    LatLng(15.385785, 109.126355),
    LatLng(15.386121, 109.125568),
    LatLng(15.387061, 109.125629),
    LatLng(15.387470, 109.125784),
    LatLng(15.388169, 109.126469),
    LatLng(15.388885, 109.126981),
    LatLng(15.389276, 109.127492),
    LatLng(15.389388, 109.127821),
    LatLng(15.389453, 109.128931),
    LatLng(15.388680, 109.130572),
    LatLng(15.388671, 109.131441),
    LatLng(15.388625, 109.131682),
    LatLng(15.388438, 109.132107),
    LatLng(15.388466, 109.132271),
    LatLng(15.388764, 109.132541),
  ]),
  // north_coast_2: jn1 -> jn2
  RoadSegment('jn1', 'jn2', [
    LatLng(15.388764, 109.132541),
    LatLng(15.388718, 109.132792),
    LatLng(15.388420, 109.133410),
    LatLng(15.387964, 109.133787),
    LatLng(15.387405, 109.134057),
    LatLng(15.386744, 109.134202),
    LatLng(15.385590, 109.134791),
    LatLng(15.385488, 109.134974),
    LatLng(15.385404, 109.135447),
    LatLng(15.385311, 109.135534),
    LatLng(15.380674, 109.134987),
    LatLng(15.380145, 109.134393),
    LatLng(15.379100, 109.133603),
    LatLng(15.378730, 109.133265),
    LatLng(15.378172, 109.132580),
    LatLng(15.377725, 109.131769),
    LatLng(15.377100, 109.130465),
    LatLng(15.377073, 109.129249),
    LatLng(15.376632, 109.127699),
    LatLng(15.376987, 109.127142),
    LatLng(15.377067, 109.126823),
    LatLng(15.377362, 109.124751),
    LatLng(15.377724, 109.123952),
    LatLng(15.378112, 109.123159),
    LatLng(15.379047, 109.121975),
  ]),
  // north_coast_3: jn2 -> jn3
  RoadSegment('jn2', 'jn3', [
    LatLng(15.379047, 109.121975),
    LatLng(15.379419, 109.121594),
    LatLng(15.380144, 109.121042),
    LatLng(15.380266, 109.121114),
    LatLng(15.380359, 109.121089),
    LatLng(15.380431, 109.120978),
    LatLng(15.380422, 109.120887),
    LatLng(15.381837, 109.120736),
    LatLng(15.383192, 109.120521),
    LatLng(15.386557, 109.119496),
    LatLng(15.387018, 109.119365),
    LatLng(15.387582, 109.119305),
    LatLng(15.387632, 109.119256),
    LatLng(15.387321, 109.118600),
    LatLng(15.386476, 109.117407),
    LatLng(15.386023, 109.116417),
    LatLng(15.386080, 109.115972),
    LatLng(15.385379, 109.115895),
    LatLng(15.385302, 109.116111),
    LatLng(15.384712, 109.116079),
    LatLng(15.383393, 109.116216),
    LatLng(15.382731, 109.115987),
    LatLng(15.383430, 109.114513),
    LatLng(15.383850, 109.113733),
    LatLng(15.384483, 109.113118),
  ]),
  // north_coast_4: jn3 -> taybac
  RoadSegment('jn3', 'taybac', [
    LatLng(15.384483, 109.113118),
    LatLng(15.384557, 109.112944),
    LatLng(15.384383, 109.111476),
    LatLng(15.384423, 109.110881),
    LatLng(15.384574, 109.110087),
    LatLng(15.384792, 109.109572),
  ]),
  // west_coast_0: taybac -> jn4
  RoadSegment('taybac', 'jn4', [
    LatLng(15.384792, 109.109572),
    LatLng(15.384885, 109.109256),
    LatLng(15.384969, 109.107999),
    LatLng(15.385042, 109.107788),
    LatLng(15.382608, 109.106845),
    LatLng(15.382393, 109.106637),
    LatLng(15.382228, 109.106358),
    LatLng(15.382083, 109.106251),
    LatLng(15.381783, 109.106205),
    LatLng(15.381350, 109.106210),
    LatLng(15.381296, 109.106166),
    LatLng(15.381433, 109.105362),
    LatLng(15.381544, 109.104981),
    LatLng(15.382071, 109.103788),
    LatLng(15.381664, 109.103421),
    LatLng(15.381509, 109.103521),
    LatLng(15.381271, 109.103796),
    LatLng(15.381005, 109.103587),
    LatLng(15.380915, 109.103594),
    LatLng(15.380834, 109.103819),
    LatLng(15.380696, 109.103962),
    LatLng(15.380257, 109.103722),
    LatLng(15.380074, 109.103942),
    LatLng(15.379919, 109.103818),
    LatLng(15.379737, 109.103824),
  ]),
  // west_coast_1: jn4 -> jn5
  RoadSegment('jn4', 'jn5', [
    LatLng(15.379737, 109.103824),
    LatLng(15.379646, 109.103905),
    LatLng(15.379564, 109.103911),
    LatLng(15.379484, 109.104025),
    LatLng(15.379320, 109.104430),
    LatLng(15.379145, 109.104409),
    LatLng(15.378667, 109.104230),
    LatLng(15.378508, 109.104442),
    LatLng(15.377838, 109.104219),
    LatLng(15.377754, 109.104377),
    LatLng(15.376385, 109.103286),
    LatLng(15.375903, 109.102974),
    LatLng(15.375827, 109.102993),
    LatLng(15.375780, 109.103544),
    LatLng(15.375878, 109.104254),
    LatLng(15.375794, 109.105249),
    LatLng(15.375684, 109.105839),
    LatLng(15.375108, 109.107381),
    LatLng(15.374396, 109.107136),
    LatLng(15.373682, 109.106617),
    LatLng(15.373461, 109.107290),
    LatLng(15.373291, 109.108908),
    LatLng(15.372779, 109.111739),
    LatLng(15.372458, 109.113843),
    LatLng(15.369760, 109.113619),
  ]),
  // west_coast_2: jn5 -> cang
  RoadSegment('jn5', 'cang', [
    LatLng(15.369760, 109.113619),
    LatLng(15.369688, 109.114312),
    LatLng(15.369760, 109.113619),
    LatLng(15.372458, 109.113843),
    LatLng(15.372335, 109.114352),
    LatLng(15.371951, 109.115123),
    LatLng(15.371561, 109.115625),
    LatLng(15.370955, 109.116007),
    LatLng(15.370762, 109.116214),
    LatLng(15.370088, 109.117588),
    LatLng(15.369744, 109.117968),
    LatLng(15.369603, 109.118188),
  ]),
  // center_road_0: nga3_cang -> jn6
  RoadSegment('nga3_cang', 'jn6', [
    LatLng(15.370261, 109.117232),
    LatLng(15.370659, 109.116392),
    LatLng(15.370842, 109.116111),
    LatLng(15.371069, 109.115923),
    LatLng(15.371561, 109.115625),
    LatLng(15.371951, 109.115123),
    LatLng(15.372335, 109.114352),
    LatLng(15.372458, 109.113843),
    LatLng(15.372990, 109.113975),
    LatLng(15.372819, 109.114544),
    LatLng(15.372211, 109.115687),
    LatLng(15.372577, 109.115770),
    LatLng(15.374627, 109.116580),
    LatLng(15.374997, 109.116931),
    LatLng(15.375175, 109.117253),
    LatLng(15.375391, 109.117249),
    LatLng(15.375683, 109.113325),
    LatLng(15.376080, 109.110807),
    LatLng(15.376225, 109.110249),
    LatLng(15.376335, 109.111011),
    LatLng(15.376547, 109.111249),
    LatLng(15.375841, 109.111672),
    LatLng(15.376082, 109.111995),
    LatLng(15.375853, 109.112170),
    LatLng(15.376305, 109.112545),
  ]),
  // center_road_1: jn6 -> nga4_tt
  RoadSegment('jn6', 'nga4_tt', [
    LatLng(15.376305, 109.112545),
    LatLng(15.376940, 109.112917),
    LatLng(15.377088, 109.113106),
    LatLng(15.378008, 109.113992),
  ]),
  // thoiloi_road: tt_nam -> thoiloi
  RoadSegment('tt_nam', 'thoiloi', [
    LatLng(15.372675, 109.114814),
    LatLng(15.372211, 109.115687),
    LatLng(15.372577, 109.115770),
    LatLng(15.374627, 109.116580),
    LatLng(15.374997, 109.116931),
    LatLng(15.375175, 109.117253),
    LatLng(15.375391, 109.117249),
    LatLng(15.375030, 109.119819),
    LatLng(15.375536, 109.119890),
  ]),
  // cross_island: nga4_tt -> taybac
  RoadSegment('nga4_tt', 'taybac', [
    LatLng(15.378008, 109.113992),
    LatLng(15.378267, 109.114237),
    LatLng(15.379234, 109.113600),
    LatLng(15.378987, 109.113280),
    LatLng(15.379660, 109.112320),
    LatLng(15.380074, 109.111991),
    LatLng(15.379858, 109.111760),
    LatLng(15.379659, 109.111443),
    LatLng(15.379382, 109.110749),
    LatLng(15.379328, 109.110352),
    LatLng(15.379419, 109.109249),
    LatLng(15.379553, 109.108827),
    LatLng(15.380132, 109.107565),
    LatLng(15.380612, 109.106785),
    LatLng(15.381166, 109.106291),
    LatLng(15.381350, 109.106210),
    LatLng(15.381783, 109.106205),
    LatLng(15.382083, 109.106251),
    LatLng(15.382228, 109.106358),
    LatLng(15.382393, 109.106637),
    LatLng(15.382608, 109.106845),
    LatLng(15.385042, 109.107788),
    LatLng(15.384969, 109.107999),
    LatLng(15.384885, 109.109256),
    LatLng(15.384792, 109.109572),
  ]),
  // sw_internal_0: ubnd -> jn7
  RoadSegment('ubnd', 'jn7', [
    LatLng(15.374713, 109.112798),
    LatLng(15.375000, 109.113164),
    LatLng(15.375233, 109.113345),
    LatLng(15.375551, 109.112817),
    LatLng(15.375788, 109.113007),
    LatLng(15.376305, 109.112545),
    LatLng(15.375853, 109.112170),
    LatLng(15.376082, 109.111995),
    LatLng(15.375841, 109.111672),
    LatLng(15.376547, 109.111249),
    LatLng(15.376335, 109.111011),
    LatLng(15.376225, 109.110249),
    LatLng(15.376293, 109.109906),
    LatLng(15.375434, 109.109514),
    LatLng(15.374868, 109.109467),
    LatLng(15.374569, 109.109525),
    LatLng(15.374610, 109.109975),
    LatLng(15.374203, 109.110340),
    LatLng(15.373940, 109.110219),
    LatLng(15.373391, 109.110293),
    LatLng(15.373394, 109.110022),
    LatLng(15.373613, 109.110038),
    LatLng(15.373627, 109.109888),
    LatLng(15.373906, 109.109943),
    LatLng(15.373992, 109.109637),
  ]),
  // sw_internal_1: jn7 -> tay_nam
  RoadSegment('jn7', 'tay_nam', [
    LatLng(15.373992, 109.109637),
    LatLng(15.373906, 109.109943),
    LatLng(15.373627, 109.109888),
    LatLng(15.373613, 109.110038),
    LatLng(15.373394, 109.110022),
    LatLng(15.373391, 109.110293),
    LatLng(15.373047, 109.110309),
    LatLng(15.373291, 109.108908),
    LatLng(15.373393, 109.107935),
  ]),
  // center_east: nga3_thoiloi -> nam1
  RoadSegment('nga3_thoiloi', 'nam1', [
    LatLng(15.375359, 109.117479),
    LatLng(15.375030, 109.119819),
    LatLng(15.376652, 109.120047),
    LatLng(15.379914, 109.120848),
    LatLng(15.380120, 109.120911),
    LatLng(15.380144, 109.121042),
    LatLng(15.380219, 109.121103),
    LatLng(15.380314, 109.121109),
    LatLng(15.380393, 109.121059),
    LatLng(15.380422, 109.120887),
    LatLng(15.380330, 109.120795),
    LatLng(15.380224, 109.120793),
    LatLng(15.380120, 109.120911),
    LatLng(15.379382, 109.120698),
    LatLng(15.376652, 109.120047),
    LatLng(15.371742, 109.119338),
    LatLng(15.371123, 109.119788),
    LatLng(15.370937, 109.119776),
    LatLng(15.370226, 109.119312),
    LatLng(15.369461, 109.118530),
    LatLng(15.369237, 109.119077),
    LatLng(15.369134, 109.119458),
    LatLng(15.369349, 109.120213),
    LatLng(15.369389, 109.121001),
  ]),
  // --- Kết nối nội bộ (bổ sung từ OSRM) ---
  // cang -> nga3_cang (127m)
  RoadSegment('cang', 'nga3_cang', [
    LatLng(15.369603, 109.118188),
    LatLng(15.369744, 109.117968),
    LatLng(15.370019, 109.117691),
    LatLng(15.370261, 109.117232),
  ]),
  // nga3_cang -> nga3_thoiloi (1106m)
  RoadSegment('nga3_cang', 'nga3_thoiloi', [
    LatLng(15.370261, 109.117232),
    LatLng(15.370019, 109.117691),
    LatLng(15.369661, 109.118075),
    LatLng(15.369461, 109.118530),
    LatLng(15.370226, 109.119312),
    LatLng(15.370660, 109.119614),
    LatLng(15.371012, 109.119790),
    LatLng(15.371123, 109.119788),
    LatLng(15.371742, 109.119338),
    LatLng(15.375030, 109.119819),
    LatLng(15.375359, 109.117479),
  ]),
  // nga3_thoiloi -> tt_nam (536m)
  RoadSegment('nga3_thoiloi', 'tt_nam', [
    LatLng(15.375359, 109.117479),
    LatLng(15.375391, 109.117249),
    LatLng(15.375175, 109.117253),
    LatLng(15.374997, 109.116931),
    LatLng(15.374627, 109.116580),
    LatLng(15.372577, 109.115770),
    LatLng(15.372211, 109.115687),
    LatLng(15.372675, 109.114814),
  ]),
  // tt_nam -> ubnd (1471m)
  RoadSegment('tt_nam', 'ubnd', [
    LatLng(15.372675, 109.114814),
    LatLng(15.372819, 109.114544),
    LatLng(15.373348, 109.112789),
    LatLng(15.373712, 109.112121),
    LatLng(15.373747, 109.111824),
    LatLng(15.374249, 109.111190),
    LatLng(15.374578, 109.110605),
    LatLng(15.374662, 109.110354),
    LatLng(15.374569, 109.109525),
    LatLng(15.374868, 109.109467),
    LatLng(15.375434, 109.109514),
    LatLng(15.376293, 109.109906),
    LatLng(15.376225, 109.110249),
    LatLng(15.376335, 109.111011),
    LatLng(15.376547, 109.111249),
    LatLng(15.375841, 109.111672),
    LatLng(15.376082, 109.111995),
    LatLng(15.375853, 109.112170),
    LatLng(15.376305, 109.112545),
    LatLng(15.375788, 109.113007),
    LatLng(15.375551, 109.112817),
    LatLng(15.375233, 109.113345),
    LatLng(15.375000, 109.113164),
    LatLng(15.374713, 109.112798),
  ]),
  // ubnd -> jn6 (259m)
  RoadSegment('ubnd', 'jn6', [
    LatLng(15.374713, 109.112798),
    LatLng(15.375000, 109.113164),
    LatLng(15.375233, 109.113345),
    LatLng(15.375551, 109.112817),
    LatLng(15.375788, 109.113007),
    LatLng(15.376305, 109.112545),
  ]),
  // tay_nam -> jn5 (942m)
  RoadSegment('tay_nam', 'jn5', [
    LatLng(15.373393, 109.107935),
    LatLng(15.373253, 109.109149),
    LatLng(15.372779, 109.111739),
    LatLng(15.372458, 109.113843),
    LatLng(15.369760, 109.113619),
  ]),
  // nam1 -> cang (316m)
  RoadSegment('nam1', 'cang', [
    LatLng(15.369389, 109.121001),
    LatLng(15.369349, 109.120213),
    LatLng(15.369136, 109.119402),
    LatLng(15.369603, 109.118188),
  ]),
];

class OfflineRouter {
  static final _nodeMap = {for (final n in roadNodes) n.id: n};
  static final _adjacency = <String, List<(String, RoadSegment)>>{};
  static bool _built = false;

  static void _buildGraph() {
    if (_built) return;
    for (final seg in roadSegments) {
      _adjacency.putIfAbsent(seg.fromId, () => []).add((seg.toId, seg));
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
      if (d < bestDist) { bestDist = d; best = node.id; }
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
        if (d < bestDist) { bestDist = d; best = snapped; }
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
    return LatLng(a.latitude + t * dy, a.longitude + t * dx);
  }

  static (List<LatLng> path, double distance)? findRoute(LatLng from, LatLng to) {
    _buildGraph();
    final startNode = _nearestNode(from);
    final endNode = _nearestNode(to);
    final snappedFrom = _snapToRoad(from);
    final snappedTo = _snapToRoad(to);
    if (startNode == endNode) {
      final d = _haversine(from, snappedFrom) +
          _haversine(snappedFrom, _nodeMap[startNode]!.position) +
          _haversine(_nodeMap[startNode]!.position, snappedTo) +
          _haversine(snappedTo, to);
      return ([from, snappedFrom, _nodeMap[startNode]!.position, snappedTo, to], d);
    }
    final dist = <String, double>{};
    final prev = <String, (String, RoadSegment)?>{};
    final visited = <String>{};
    for (final node in roadNodes) { dist[node.id] = double.infinity; prev[node.id] = null; }
    dist[startNode] = 0;
    while (true) {
      String? current; double currentDist = double.infinity;
      for (final entry in dist.entries) {
        if (!visited.contains(entry.key) && entry.value < currentDist) {
          current = entry.key; currentDist = entry.value;
        }
      }
      if (current == null || current == endNode) break;
      visited.add(current);
      for (final (neighborId, segment) in _adjacency[current] ?? <(String, RoadSegment)>[]) {
        if (visited.contains(neighborId)) continue;
        final newDist = currentDist + segment.distance;
        if (newDist < dist[neighborId]!) {
          dist[neighborId] = newDist;
          prev[neighborId] = (current, segment);
        }
      }
    }
    if (dist[endNode] == double.infinity) return null;
    final segs = <RoadSegment>[];
    String? cur = endNode;
    while (cur != null && prev[cur] != null) {
      final (pn, seg) = prev[cur]!;
      segs.insert(0, seg); cur = pn;
    }
    final path = <LatLng>[from, snappedFrom];
    for (final seg in segs) {
      for (int i = 1; i < seg.waypoints.length; i++) {
        path.add(seg.waypoints[i]);
      }
    }
    path.add(snappedTo); path.add(to);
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
