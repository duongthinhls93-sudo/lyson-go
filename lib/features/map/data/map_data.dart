import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapPoint {
  final String id;
  final String name;
  final String category; // 'sight', 'stay', 'eat', 'tour', 'bike', 'service'
  final LatLng position;
  final String description;
  final String? placeId; // links to sample_places id if applicable

  /// Phải đi tàu mới tới được, không chỉ đường bộ thẳng tới đó.
  final bool needsBoat;

  const MapPoint({
    required this.id,
    required this.name,
    required this.category,
    required this.position,
    required this.description,
    this.placeId,
    this.needsBoat = false,
  });
}

class MapConfig {
  static final center = LatLng(15.3830, 109.1050);
  static const defaultZoom = 13.8;
  static const minZoom = 12.0;
  static const maxZoom = 18.0;

  // Khung nhìn ban đầu: đủ cả Đảo Lớn và Đảo Bé (đường bờ đo từ tile OSM).
  static final islandBounds = LatLngBounds(
    LatLng(15.369, 109.074),
    LatLng(15.434, 109.148),
  );

  static final bounds = LatLngBounds(
    LatLng(15.355, 109.065),
    LatLng(15.440, 109.145),
  );
}

final mapPoints = <MapPoint>[
  // --- ĐIỂM THAM QUAN ---
  MapPoint(
    id: 'sight_daobe',
    name: 'Đảo Bé',
    category: 'sight',
    // Khu dân cư Bắc An Bình theo OpenStreetMap.
    position: LatLng(15.4272, 109.0802),
    needsBoat: true,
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
  // Cổng Tò Vò: chưa có vị trí đã xác nhận nên chưa ghim.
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
    // Nhãn "Cảng Bến Đình" trên OpenStreetMap.
    position: LatLng(15.3715, 109.1145),
    description: 'Nơi tàu cao tốc từ cảng Sa Kỳ cập bến.',
  ),

  // Lưu trú, ăn uống, tour, xe: chỉ ghim khi có vị trí thật do cơ sở cung cấp.
];

const categoryInfo = {
  'sight': (label: 'Tham quan', icon: 0xe532, color: 0xFF006E6F),  // explore
  'stay': (label: 'Lưu trú', icon: 0xe54a, color: 0xFF006E6F),     // hotel
  'eat': (label: 'Ăn uống', icon: 0xe56c, color: 0xFF006E6F),      // restaurant
  'tour': (label: 'Tour', icon: 0xe56d, color: 0xFF006E6F),         // sailing
  'bike': (label: 'Di chuyển', icon: 0xf008c, color: 0xFF006E6F),     // two_wheeler
  'service': (label: 'Bến cảng', icon: 0xef48, color: 0xFF3D4543),  // local_shipping → place
};
