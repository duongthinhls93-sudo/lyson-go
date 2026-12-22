import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/data/contacts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/open_hours.dart';
import 'map_points.dart';

class MapPoint {
  final String id;
  final String name;

  /// Lớp bản đồ, là một khoá của [mapLayers].
  final String category;
  final LatLng position;
  final String description;

  /// Mã cơ sở trong sample_places, nếu điểm này là một cơ sở có trong app.
  final String? placeId;

  /// Phải đi tàu mới tới được, không chỉ đường bộ thẳng tới đó.
  final bool needsBoat;

  final String phone;

  /// Giờ mở cửa dạng "07:00 – 21:00" hoặc "24/24". Rỗng nếu chưa biết.
  final String hours;

  const MapPoint({
    required this.id,
    required this.name,
    required this.category,
    required this.position,
    required this.description,
    this.placeId,
    this.needsBoat = false,
    this.phone = '',
    this.hours = '',
  });

  /// Đang mở cửa không. Null nếu chưa có giờ mở cửa.
  bool? isOpen([DateTime? now]) => isOpenAt(hours, now);

  Map<String, dynamic> toJson() => {
        'name': name,
        'category': category,
        'lat': position.latitude,
        'lng': position.longitude,
        'description': description,
        'phone': phone,
        'hours': hours,
        'place_id': placeId ?? '',
        'needs_boat': needsBoat,
      };

  /// Null nếu dữ liệu thiếu tên, sai nhóm hoặc nằm ngoài khu vực đảo.
  static MapPoint? fromJson(String id, Map<String, dynamic> j) {
    final lat = j['lat'], lng = j['lng'];
    final name = '${j['name'] ?? ''}'.trim();
    if (lat is! num || lng is! num || name.isEmpty || !mapLayers.containsKey(j['category'])) return null;
    final position = LatLng(lat.toDouble(), lng.toDouble());
    if (!MapConfig.contains(position)) return null;
    final placeId = '${j['place_id'] ?? ''}';
    return MapPoint(
      id: id,
      name: name,
      category: j['category'] as String,
      position: position,
      description: '${j['description'] ?? ''}',
      placeId: placeId.isEmpty ? null : placeId,
      needsBoat: j['needs_boat'] == true,
      phone: '${j['phone'] ?? ''}',
      hours: '${j['hours'] ?? ''}',
    );
  }
}

class MapConfig {
  static const minZoom = 12.0;
  static const maxZoom = 18.0;

  // Khung nhìn ban đầu: đủ cả Đảo Lớn và Đảo Bé (đường bờ đo từ tile OSM).
  static final islandBounds = LatLngBounds(
    const LatLng(15.369, 109.074),
    const LatLng(15.434, 109.148),
  );

  static final bounds = LatLngBounds(
    const LatLng(15.355, 109.065),
    const LatLng(15.440, 109.145),
  );

  /// Điểm nằm trên đảo hoặc sát bờ.
  static bool contains(LatLng p) => bounds.contains(p) || islandBounds.contains(p);

  /// Từ vĩ độ này trở lên là Đảo Bé.
  static bool onSmallIsland(LatLng p) => p.latitude > 15.41;
}

/// Các lớp trên bản đồ, xếp theo thứ tự hiện trong bộ lọc.
const mapLayers = <String, ({String label, IconData icon, Color color})>{
  'sight': (label: 'Tham quan', icon: LucideIcons.camera, color: AppColors.teal),
  'service': (label: 'Bến cảng', icon: LucideIcons.anchor, color: AppColors.teal),
  'health': (label: 'Y tế', icon: LucideIcons.briefcaseMedical, color: AppColors.red),
  'util': (label: 'Tiện ích', icon: LucideIcons.mapPin, color: AppColors.skyText),
  'shop': (label: 'Mua sắm', icon: LucideIcons.shoppingBasket, color: AppColors.sandText),
  'eat': (label: 'Ăn uống', icon: LucideIcons.utensils, color: AppColors.peachText),
  'stay': (label: 'Lưu trú', icon: LucideIcons.bedDouble, color: AppColors.green),
  'bike': (label: 'Thuê xe', icon: LucideIcons.carFront, color: AppColors.skyText),
};

/// Mọi điểm đang hiện trên bản đồ: có sẵn trong app cộng với điểm admin thêm.
List<MapPoint> get mapPoints => MapPoints.instance.all;

const _askFirst = 'Vị trí theo OpenStreetMap. Nên gọi hỏi trước khi đến.';

/// Điểm có sẵn trong app. Chỉ ghim khi có vị trí thật: toạ độ lấy từ
/// OpenStreetMap ngày 22/12/2026, riêng Chùa Hang đối chiếu thêm GPS trong ảnh.
const builtInPoints = <MapPoint>[
  // --- THAM QUAN ---
  MapPoint(
    id: 'sight_daobe',
    name: 'Đảo Bé',
    category: 'sight',
    // Khu dân cư Bắc An Bình.
    position: LatLng(15.4272, 109.0802),
    needsBoat: true,
    description: 'Bãi cát trắng, lặn ngắm san hô. Đi cano từ Đảo Lớn.',
  ),
  MapPoint(
    id: 'sight_chuahang',
    name: 'Chùa Hang',
    category: 'sight',
    position: LatLng(15.3907, 109.1246),
    description: 'Ngôi chùa nằm trong hang đá núi lửa sát biển.',
  ),
  MapPoint(
    id: 'sight_thoiloi',
    name: 'Đỉnh Thới Lới',
    category: 'sight',
    position: LatLng(15.3842, 109.1263),
    description: 'Miệng núi lửa lớn nhất đảo, lòng núi có hồ Thới Lới.',
  ),
  MapPoint(
    id: 'sight_tovo',
    name: 'Cổng Tò Vò',
    category: 'sight',
    // Nhãn nằm ở ngã ba sát bờ; vòm đá ở mép biển ngay cạnh.
    position: LatLng(15.3892, 109.0991),
    description: 'Vòm đá núi lửa sát mép biển. Ghim đặt ở ngã ba đường ngay cạnh bờ.',
  ),
  MapPoint(
    id: 'sight_hangcau',
    name: 'Hang Câu',
    category: 'sight',
    position: LatLng(15.3888, 109.1340),
    description: 'Hang đá ven biển phía bắc, dưới chân núi Thới Lới.',
  ),
  MapPoint(
    id: 'sight_chuaduc',
    name: 'Chùa Đục',
    category: 'sight',
    position: LatLng(15.3892, 109.1019),
    description: 'Ngôi chùa ở sườn núi Giếng Tiền, gần Cổng Tò Vò.',
  ),

  // --- BẾN CẢNG ---
  MapPoint(
    id: 'sight_cang',
    name: 'Cảng Bến Đình',
    category: 'service',
    position: LatLng(15.3715, 109.1145),
    phone: PortInfo.benDinhPhoneLabel,
    description: 'Nơi tàu cao tốc từ cảng Sa Kỳ cập bến.',
  ),
  MapPoint(
    id: 'port_daobe',
    name: 'Cầu tàu Đảo Bé',
    category: 'service',
    position: LatLng(15.4257, 109.0796),
    needsBoat: true,
    description: 'Cầu tàu ở phía nam Đảo Bé. Hỏi giờ cano về trước khi đi chơi xa cầu tàu.',
  ),

  // --- Y TẾ, TIỆN ÍCH, MUA SẮM ---
  MapPoint(
    id: 'health_center',
    name: 'Trung tâm Y tế Quân dân y',
    category: 'health',
    position: LatLng(15.3740, 109.1140),
    description: 'Cơ sở y tế trên Đảo Lớn, gần cảng Bến Đình. Khi nguy cấp hãy gọi 115.',
  ),
  MapPoint(
    id: 'util_fuel',
    name: 'Cây xăng',
    category: 'util',
    position: LatLng(15.3754, 109.1196),
    description: 'Cạnh ngã ba phía đông bắc núi Hòn Vung. Nên đổ đủ xăng trước khi đi vòng đảo.',
  ),
  MapPoint(
    id: 'util_post',
    name: 'Bưu điện Lý Sơn',
    category: 'util',
    position: LatLng(15.3741, 109.1118),
    description: 'Bưu điện (VNPost) trên đường chính An Vĩnh, gần chợ.',
  ),
  MapPoint(
    id: 'util_police',
    name: 'Công an Lý Sơn',
    category: 'util',
    position: LatLng(15.3727, 109.1199),
    description: 'Gần khu hành chính. Khi cần gấp hãy gọi 113.',
  ),
  MapPoint(
    id: 'util_parking_thoiloi',
    name: 'Bãi đỗ xe Thới Lới',
    category: 'util',
    position: LatLng(15.3895, 109.1276),
    description: 'Chỗ đỗ xe bên đường lên núi Thới Lới.',
  ),
  MapPoint(
    id: 'shop_market',
    name: 'Chợ Huyện',
    category: 'shop',
    position: LatLng(15.3738, 109.1115),
    description: 'Chợ ở An Vĩnh, gần bưu điện. Tên ghi theo OpenStreetMap.',
  ),

  // --- LƯU TRÚ --- (chưa có số điện thoại, giá)
  MapPoint(
    id: 'stay_muongthanh',
    name: 'Khách sạn Mường Thanh',
    category: 'stay',
    position: LatLng(15.3717, 109.1161),
    description: _askFirst,
  ),
  MapPoint(
    id: 'stay_central',
    name: 'Central Hotel',
    category: 'stay',
    position: LatLng(15.3792, 109.0963),
    description: _askFirst,
  ),
  MapPoint(
    id: 'stay_daiduong',
    name: 'Đại Dương Hotel',
    category: 'stay',
    position: LatLng(15.3803, 109.0958),
    description: _askFirst,
  ),
  MapPoint(
    id: 'stay_lyson',
    name: 'Khách sạn Lý Sơn',
    category: 'stay',
    position: LatLng(15.3796, 109.0969),
    description: _askFirst,
  ),
  MapPoint(
    id: 'stay_hiepsi',
    name: 'Khách sạn Hiệp Sĩ',
    category: 'stay',
    position: LatLng(15.3799, 109.0973),
    description: _askFirst,
  ),
  MapPoint(
    id: 'stay_bungalow',
    name: 'Ly Son Bungalow Hostel',
    category: 'stay',
    position: LatLng(15.4279, 109.0857),
    needsBoat: true,
    description: _askFirst,
  ),
];
