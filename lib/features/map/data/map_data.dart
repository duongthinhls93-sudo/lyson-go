import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapPoint {
  final String id;
  final String name;
  final String category; // 'sight', 'stay', 'eat', 'tour', 'bike', 'service'
  final LatLng position;
  final String description;
  final String? placeId; // links to sample_places id if applicable

  const MapPoint({
    required this.id,
    required this.name,
    required this.category,
    required this.position,
    required this.description,
    this.placeId,
  });
}

class MapConfig {
  static final center = LatLng(15.3830, 109.1050);
  static const defaultZoom = 13.8;
  static const minZoom = 12.0;
  static const maxZoom = 18.0;

  // Đường bờ đảo Lý Sơn đo từ tile OSM.
  static final islandBounds = LatLngBounds(
    LatLng(15.369, 109.092),
    LatLng(15.393, 109.148),
  );

  static final bounds = LatLngBounds(
    LatLng(15.355, 109.065),
    LatLng(15.410, 109.145),
  );
}

final mapPoints = <MapPoint>[
  // --- ĐIỂM THAM QUAN ---
  MapPoint(
    id: 'sight_daobe',
    name: 'Đảo Bé',
    category: 'sight',
    position: LatLng(15.3977, 109.0770),
    description: 'Bãi cát trắng, lặn ngắm san hô. Đi cano từ Đảo Lớn.',
  ),
  MapPoint(
    id: 'sight_chuahang',
    name: 'Chùa Hang',
    category: 'sight',
    // Toạ độ GPS trong ảnh chụp tại chùa (Wikimedia Commons), khớp OpenStreetMap.
    position: LatLng(15.3907, 109.1246),
    description: 'Ngôi chùa nằm trong hang đá núi lửa sát biển.',
  ),
  MapPoint(
    id: 'sight_thoiloi',
    name: 'Đỉnh Thới Lới',
    category: 'sight',
    // Đỉnh 169 m theo OpenStreetMap.
    position: LatLng(15.3842, 109.1263),
    description: 'Miệng núi lửa lớn nhất đảo, lòng núi có hồ Thới Lới.',
  ),
  MapPoint(
    id: 'sight_tovo',
    name: 'Cổng Tò Vò',
    category: 'sight',
    position: LatLng(15.3832, 109.1067),
    description: 'Vòm đá tự nhiên, điểm ngắm hoàng hôn đẹp nhất đảo.',
  ),
  MapPoint(
    id: 'sight_hangcau',
    name: 'Hang Câu',
    category: 'sight',
    // Theo OpenStreetMap: bờ biển phía bắc, chân núi Thới Lới.
    position: LatLng(15.3888, 109.1340),
    description: 'Hang đá ven biển phía bắc, dưới chân núi Thới Lới.',
  ),
  MapPoint(
    id: 'sight_cang',
    name: 'Cảng Bến Đình',
    category: 'service',
    position: LatLng(15.3689, 109.1178),
    description: 'Nơi tàu cao tốc từ cảng Sa Kỳ cập bến.',
  ),

  // --- LƯU TRÚ ---
  MapPoint(
    id: 'stay_h1',
    name: 'Homestay Cô Thuần',
    category: 'stay',
    position: LatLng(15.3765, 109.1150),
    description: 'Homestay bình dân, đón cảng, bữa sáng. 250.000đ/đêm',
    placeId: 'h1',
  ),
  MapPoint(
    id: 'stay_h2',
    name: 'BeEcolodge',
    category: 'stay',
    position: LatLng(15.3980, 109.0775),
    description: 'Bungalow sinh thái Đảo Bé, sát biển. 400–600k/đêm',
    placeId: 'h2',
  ),

  // --- ĂN UỐNG ---
  MapPoint(
    id: 'eat_e1',
    name: 'Nhà hàng Long Hiền',
    category: 'eat',
    position: LatLng(15.3775, 109.1165),
    description: 'Hải sản tươi sống, gỏi tỏi non. 55–120k/món',
    placeId: 'e1',
  ),
  MapPoint(
    id: 'eat_e2',
    name: 'Quán Xuân Truyền',
    category: 'eat',
    position: LatLng(15.3730, 109.1250),
    description: 'Gỏi tỏi Lý Sơn, view biển. 30–150k/món',
    placeId: 'e2',
  ),

  // --- TOUR ---
  MapPoint(
    id: 'tour_t1',
    name: 'Tour Đảo Bé nửa ngày',
    category: 'tour',
    position: LatLng(15.3692, 109.1175),
    description: 'Xuất phát cảng Bến Đình. 60–300k/người',
    placeId: 't1',
  ),

  // --- CHO THUÊ XE ---
  MapPoint(
    id: 'bike_v1',
    name: 'Cho thuê xe Võ Gia',
    category: 'bike',
    position: LatLng(15.3760, 109.1140),
    description: 'Giao tận cảng, xe đời mới. 100–150k/ngày',
    placeId: 'v1',
  ),
  MapPoint(
    id: 'bike_v2',
    name: 'Cho thuê xe Thanh Châu',
    category: 'bike',
    position: LatLng(15.3770, 109.1155),
    description: 'Gần cảng, giá rẻ. 80–150k/ngày',
    placeId: 'v2',
  ),
  MapPoint(
    id: 'bike_v3',
    name: 'Xe điện tham quan đảo',
    category: 'bike',
    position: LatLng(15.3690, 109.1180),
    description: 'Có tài xế, vòng quanh đảo. 50–80k/người',
    placeId: 'v3',
  ),
];

const categoryInfo = {
  'sight': (label: 'Tham quan', icon: 0xe532, color: 0xFF0B6E78),  // explore
  'stay': (label: 'Lưu trú', icon: 0xe54a, color: 0xFF7B1FA2),     // hotel
  'eat': (label: 'Ăn uống', icon: 0xe56c, color: 0xFFE65100),      // restaurant
  'tour': (label: 'Tour', icon: 0xe56d, color: 0xFF2F7D4F),         // sailing
  'bike': (label: 'Xe máy', icon: 0xf008c, color: 0xFF1565C0),     // two_wheeler
  'service': (label: 'Dịch vụ', icon: 0xef48, color: 0xFF5B6461),  // local_shipping → place
};
