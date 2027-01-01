import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/data/contacts.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/open_hours.dart';
import '../../sights/data/sights.dart' show sightById;
import 'map_points.dart';

class MapPoint {
  final String id;
  final String name;

  /// Lớp bản đồ, là một khoá của [mapLayers].
  final String category;
  final LatLng position;
  final String description;

  /// Mã cơ sở trong danh sách Dịch vụ. Null mà thuộc nhóm lưu trú, ăn uống, thuê xe,
  /// tiệm thuốc, cây xăng thì chính điểm này là một cơ sở (xem placeIdOf).
  final String? placeId;

  /// Phải đi tàu mới tới được, không chỉ đường bộ thẳng tới đó.
  final bool needsBoat;

  final String phone;

  /// Giờ mở cửa dạng "07:00 – 21:00" hoặc "24/24". Rỗng nếu chưa biết.
  final String hours;

  /// Chỉ cơ sở chỉ có trên bản đồ mới dùng: khu vực, địa chỉ, điểm nổi bật do quản trị ghi.
  final String area, address, tags;

  /// Bản tiếng Anh, chỉ điểm có sẵn trong app mới có.
  final ({String name, String description})? english;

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
    this.area = '',
    this.address = '',
    this.tags = '',
    this.english,
  });

  /// Cùng vị trí, đổi phần quản trị sửa ở trang cơ sở.
  MapPoint withProfile({required String name, required String category, String? area, String? address, String? tags}) =>
      MapPoint(
        id: id, name: name, category: category, position: position, description: description, placeId: placeId,
        needsBoat: needsBoat, phone: phone, hours: hours, english: english,
        area: area ?? this.area, address: address ?? this.address, tags: tags ?? this.tags, //
      );

  /// Admin sửa điểm có sẵn thì chỉ dùng bản dịch cho phần chữ còn y nguyên.
  MapPoint? get _original => builtInPoints.where((p) => p.id == id).firstOrNull;

  String get shownName {
    final o = _original;
    // Tên cũ của trạm xăng có thể còn nằm trong bản quản trị đã lưu: hiện theo tên mới.
    if (o?.name == name || (o != null && o.id == 'util_fuel' && name == 'Cây xăng')) return say(o!.name, o.english?.name ?? name);
    // Điểm đến có sẵn bài viết mà admin mới ghim: mượn tên tiếng Anh của bài viết.
    final sight = sightById(id);
    return say(name, sight?.name == name ? sight!.english.name : name);
  }

  String get shownDescription {
    final o = _original;
    if (description.isEmpty) return '';
    return say(description,
        (o?.description == description ? o?.english?.description : null) ?? 'In Vietnamese: $description');
  }

  String get shownHours => say(hours, hours.replaceFirst(RegExp(r'^\s*24\s*/\s*24'), '24 hours'));

  /// Tên ngắn ghi cạnh chấm trên bản đồ, bỏ phần giải thích trong ngoặc của bản tiếng Anh.
  String get mapLabel => say(shownName, shownName.split(' (').first);

  String get layerName => layerTitle(category);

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
        if (area.isNotEmpty) 'area': area,
        if (address.isNotEmpty) 'address': address,
        if (tags.isNotEmpty) 'tags': tags,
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
      area: '${j['area'] ?? ''}',
      address: '${j['address'] ?? ''}',
      tags: '${j['tags'] ?? ''}',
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
const mapLayers = <String, ({String label, String english, IconData icon, Color color})>{
  'sight': (label: 'Điểm tham quan', english: 'Sights', icon: LucideIcons.camera, color: AppColors.teal),
  'service': (label: 'Bến tàu', english: 'Piers', icon: LucideIcons.anchor, color: AppColors.teal),
  'health': (label: 'Y tế', english: 'Medical care', icon: LucideIcons.briefcaseMedical, color: AppColors.red),
  'pharmacy': (label: 'Nhà thuốc', english: 'Pharmacies', icon: LucideIcons.pill, color: AppColors.red),
  'fuel': (label: 'Trạm xăng', english: 'Fuel stations', icon: LucideIcons.fuel, color: AppColors.sandText),
  'util': (label: 'Tiện ích', english: 'Useful places', icon: LucideIcons.mapPin, color: AppColors.skyText),
  'shop': (label: 'Mua sắm', english: 'Shopping', icon: LucideIcons.shoppingBasket, color: AppColors.sandText),
  'eat': (label: 'Ăn uống', english: 'Dining', icon: LucideIcons.utensils, color: AppColors.peachText),
  'stay': (label: 'Chỗ ở', english: 'Stays', icon: LucideIcons.bedDouble, color: AppColors.green),
  'bike': (label: 'Di chuyển', english: 'Transport', icon: LucideIcons.carFront, color: AppColors.skyText),
};

/// Tên lớp theo thứ tiếng khách chọn.
String layerTitle(String category) => say(mapLayers[category]?.label ?? '', mapLayers[category]?.english ?? '');

/// Mọi điểm đang hiện trên bản đồ: có sẵn trong app cộng với điểm admin thêm.
List<MapPoint> get mapPoints => MapPoints.instance.all;

const _askFirst = 'Vị trí theo OpenStreetMap. Nên hỏi lại trước khi đến.';
const _askFirstEn = 'Location from OpenStreetMap. Please check before you go.';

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
    english: (
      name: 'Đảo Bé (Small Island)',
      description: 'White sand beach and snorkelling over coral. Take a speedboat from the main island.',
    ),
  ),
  MapPoint(
    id: 'sight_chuahang',
    name: 'Chùa Hang',
    category: 'sight',
    position: LatLng(15.3907, 109.1246),
    description: 'Ngôi chùa nằm trong hang đá núi lửa sát biển.',
    english: (
      name: 'Chùa Hang (Cave Pagoda)',
      description: 'A pagoda inside a volcanic rock cave by the sea.',
    ),
  ),
  MapPoint(
    id: 'sight_thoiloi',
    name: 'Đỉnh Thới Lới',
    category: 'sight',
    position: LatLng(15.3842, 109.1263),
    description: 'Miệng núi lửa lớn nhất đảo, lòng núi có hồ Thới Lới.',
    english: (
      name: 'Thới Lới Peak',
      description: 'The largest volcanic crater on the island, with Thới Lới lake inside.',
    ),
  ),
  MapPoint(
    id: 'sight_tovo',
    name: 'Cổng Tò Vò',
    category: 'sight',
    // Nhãn nằm ở ngã ba sát bờ; vòm đá ở mép biển ngay cạnh.
    position: LatLng(15.3892, 109.0991),
    description: 'Vòm đá núi lửa sát mép biển. Ghim đặt ở ngã ba đường ngay cạnh bờ.',
    english: (
      name: 'Tò Vò Gate',
      description: 'A volcanic rock arch at the edge of the sea. The pin is on the road junction next to the shore.',
    ),
  ),
  MapPoint(
    id: 'sight_hangcau',
    name: 'Hang Câu',
    category: 'sight',
    position: LatLng(15.3888, 109.1340),
    description: 'Hang đá ven biển phía bắc, dưới chân núi Thới Lới.',
    english: (
      name: 'Hang Câu Cave',
      description: 'A seaside cave on the north coast, at the foot of Thới Lới.',
    ),
  ),
  MapPoint(
    id: 'sight_chuaduc',
    name: 'Chùa Đục',
    category: 'sight',
    position: LatLng(15.3892, 109.1019),
    description: 'Ngôi chùa ở sườn núi Giếng Tiền, gần Cổng Tò Vò.',
    english: (
      name: 'Chùa Đục (pagoda)',
      description: 'A pagoda on the side of Giếng Tiền mountain, near Tò Vò Gate.',
    ),
  ),

  MapPoint(
    id: 'sight_giengtien',
    name: 'Giếng Tiền',
    category: 'sight',
    position: LatLng(15.38456, 109.10344),
    description: 'Miệng núi lửa tròn như đồng tiền. Lối lên miệng núi đang tạm đóng vì nguy cơ đá lở, hãy ngắm từ dưới.',
    english: (
      name: 'Giếng Tiền Volcano',
      description: 'A round volcanic crater. The path up is closed because rocks may fall, so enjoy it from below.',
    ),
  ),
  // Ba núi lửa nhỏ: đỉnh núi trên OpenStreetMap. Độ cao ghi ở đó khớp Địa chí huyện Lý Sơn.
  MapPoint(
    id: 'sight_honsoi',
    name: 'Hòn Sỏi',
    category: 'sight',
    position: LatLng(15.38146, 109.11033),
    description: 'Núi lửa hình vành khuyên, giữa lòng núi là ruộng hành tỏi.',
    english: (
      name: 'Hòn Sỏi Volcano',
      description: 'A ring-shaped volcano with onion and garlic fields inside.',
    ),
  ),
  MapPoint(
    id: 'sight_hontai',
    name: 'Hòn Tai',
    category: 'sight',
    // OpenStreetMap ghi là "Núi Hòn Tươi".
    position: LatLng(15.3828, 109.10044),
    description: 'Núi lửa còn thấy dòng dung nham xưa, dưới chân núi có dinh Bà và dinh Ông.',
    english: (
      name: 'Hòn Tai Volcano',
      description: 'A volcano where old lava flows can still be seen, with old shrines at its foot.',
    ),
  ),
  MapPoint(
    id: 'sight_honvung',
    name: 'Hòn Vung',
    category: 'sight',
    position: LatLng(15.37362, 109.11766),
    description: 'Ngọn đồi núi lửa tròn như chiếc vung úp, ngay trên giếng Xó La.',
    english: (
      name: 'Hòn Vung Volcano',
      description: 'A round volcanic hill like a pot lid, just above the Xó La well.',
    ),
  ),
  MapPoint(
    id: 'sight_amlinhtu',
    name: 'Âm Linh Tự',
    category: 'sight',
    // Theo GPS trong ảnh chụp cổng trên Wikimedia Commons, sai số vài chục mét.
    position: LatLng(15.3803, 109.0963),
    description: 'Nơi thờ những người lính Hoàng Sa không trở về. Vị trí gần đúng, theo nơi chụp ảnh.',
    english: (
      name: 'Âm Linh Tự Shrine',
      description: 'A shrine for the Hoàng Sa sailors who never came home. The position is approximate.',
    ),
  ),
  MapPoint(
    id: 'sight_nhatrungbay',
    name: 'Nhà trưng bày Hoàng Sa',
    category: 'sight',
    position: LatLng(15.37090, 109.11767),
    description: 'Kể chuyện đội Hoàng Sa, những người lính vượt biển từ thế kỷ 17. Hỏi giờ mở cửa trước khi đến.',
    english: (
      name: 'Hoàng Sa Fleet Museum',
      description: 'The story of the Hoàng Sa sailors, who crossed the sea from the 17th century on. Ask about opening hours before you go.',
    ),
  ),
  MapPoint(
    id: 'sight_langtan',
    name: 'Bộ xương cá Ông',
    category: 'sight',
    position: LatLng(15.37409, 109.10611),
    description: 'Hai bộ xương cá voi rất lớn ở Lăng Tân. Hỏi xem có mở cửa không trước khi đến.',
    english: (
      name: 'Lăng Tân Whale Skeletons',
      description: 'Two very large whale skeletons at Lăng Tân. Ask if the hall is open before you go.',
    ),
  ),
  MapPoint(
    id: 'sight_haidang',
    name: 'Hải đăng Lý Sơn',
    category: 'sight',
    position: LatLng(15.38652, 109.14189),
    description: 'Tháp đèn cao 45 m ở phía đông đảo. Hỏi người trực xem có cho khách lên không.',
    english: (
      name: 'Lý Sơn Lighthouse',
      description: 'A tower 45 m tall on the east side of the island. Ask the staff whether visitors may go up.',
    ),
  ),
  MapPoint(
    id: 'sight_mucu',
    name: 'Hòn Mù Cu',
    category: 'sight',
    position: LatLng(15.37978, 109.14517),
    description: 'Hòn đảo đá nhỏ, nơi nhiều người đón bình minh. Đá ướt rất trơn.',
    english: (
      name: 'Hòn Mù Cu Islet',
      description: 'A small rocky islet where many people watch the sunrise. Wet rocks are very slippery.',
    ),
  ),

  // --- BẾN CẢNG ---
  MapPoint(
    id: 'sight_cang',
    name: 'Cảng Bến Đình',
    category: 'service',
    position: LatLng(15.3715, 109.1145),
    phone: PortInfo.benDinhPhoneLabel,
    description: 'Nơi tàu cao tốc từ cảng Sa Kỳ cập bến.',
    english: (
      name: 'Bến Đình Port',
      description: 'Speedboats from Sa Kỳ port arrive here.',
    ),
  ),
  MapPoint(
    id: 'port_daobe',
    name: 'Cầu tàu Đảo Bé',
    category: 'service',
    position: LatLng(15.4257, 109.0796),
    needsBoat: true,
    description: 'Cầu tàu ở phía nam Đảo Bé. Hỏi giờ cano về trước khi đi chơi xa cầu tàu.',
    english: (
      name: 'Đảo Bé Pier',
      description: 'The pier on the south side of Đảo Bé. Ask what time the boats go back before you walk far from it.',
    ),
  ),

  // --- Y TẾ, TIỆN ÍCH, MUA SẮM ---
  MapPoint(
    id: 'health_center',
    name: 'Trung tâm Y tế Quân dân y',
    category: 'health',
    position: LatLng(15.3740, 109.1140),
    phone: IslandNumbers.medical,
    description: 'Bệnh viện trên Đảo Lớn, gần cảng Bến Đình. Khi nguy cấp hãy gọi 115.',
    english: (
      name: 'Medical Center (military and civilian)',
      description: 'The hospital on the main island, near Bến Đình port. In an emergency, call 115.',
    ),
  ),
  MapPoint(
    id: 'util_fuel',
    name: 'Trạm xăng',
    category: 'fuel',
    position: LatLng(15.3754, 109.1196),
    description: 'Cạnh ngã ba phía đông bắc núi Hòn Vung. Nên đổ đủ xăng trước khi đi vòng đảo.',
    english: (
      name: 'Fuel station',
      description: 'By the junction northeast of Hòn Vung mountain. Fill up before you ride around the island.',
    ),
  ),
  MapPoint(
    id: 'util_post',
    name: 'Bưu điện Lý Sơn',
    category: 'util',
    position: LatLng(15.3741, 109.1118),
    description: 'Bưu điện (VNPost) trên đường chính An Vĩnh, gần chợ.',
    english: (
      name: 'Lý Sơn Post Office',
      description: 'Post office (VNPost) on the main road in An Vĩnh, near the market.',
    ),
  ),
  MapPoint(
    id: 'util_police',
    name: 'Công an Lý Sơn',
    category: 'util',
    position: LatLng(15.3727, 109.1199),
    phone: IslandNumbers.police,
    description: 'Gần khu hành chính. Khi cần gấp hãy gọi 113.',
    english: (
      name: 'Lý Sơn Police',
      description: 'Near the government offices. In an emergency, call 113.',
    ),
  ),
  MapPoint(
    id: 'util_parking_thoiloi',
    name: 'Bãi đỗ xe Thới Lới',
    category: 'util',
    position: LatLng(15.3895, 109.1276),
    description: 'Chỗ đỗ xe bên đường lên núi Thới Lới.',
    english: (
      name: 'Thới Lới Parking',
      description: 'Parking by the road up Thới Lới mountain.',
    ),
  ),
  MapPoint(
    id: 'shop_market',
    name: 'Chợ Huyện',
    category: 'shop',
    position: LatLng(15.3738, 109.1115),
    description: 'Chợ ở An Vĩnh, gần bưu điện. Tên ghi theo OpenStreetMap.',
    english: (
      name: 'Chợ Huyện (market)',
      description: 'A market in An Vĩnh, near the post office. The name is from OpenStreetMap.',
    ),
  ),

  // --- LƯU TRÚ --- (chưa có số điện thoại, giá)
  MapPoint(
    id: 'stay_muongthanh',
    name: 'Khách sạn Mường Thanh',
    category: 'stay',
    position: LatLng(15.3717, 109.1161),
    description: _askFirst,
    english: (
      name: 'Mường Thanh Hotel',
      description: _askFirstEn,
    ),
  ),
  MapPoint(
    id: 'stay_central',
    name: 'Khách sạn Central Lý Sơn',
    category: 'stay',
    position: LatLng(15.3792, 109.0963),
    // Chủ app xác nhận cùng là một khách sạn (23/12/2026).
    placeId: 'h3',
    description: _askFirst,
    english: (
      name: 'Central Lý Sơn Hotel',
      description: _askFirstEn,
    ),
  ),
  MapPoint(
    id: 'stay_daiduong',
    name: 'Đại Dương Hotel',
    category: 'stay',
    position: LatLng(15.3803, 109.0958),
    description: _askFirst,
    english: (
      name: 'Đại Dương Hotel',
      description: _askFirstEn,
    ),
  ),
  MapPoint(
    id: 'stay_lyson',
    name: 'Khách sạn Lý Sơn',
    category: 'stay',
    position: LatLng(15.3796, 109.0969),
    description: _askFirst,
    english: (
      name: 'Lý Sơn Hotel',
      description: _askFirstEn,
    ),
  ),
  MapPoint(
    id: 'stay_hiepsi',
    name: 'Khách sạn Hiệp Sĩ',
    category: 'stay',
    position: LatLng(15.3799, 109.0973),
    description: _askFirst,
    english: (
      name: 'Hiệp Sĩ Hotel',
      description: _askFirstEn,
    ),
  ),
  MapPoint(
    id: 'stay_bungalow',
    name: 'Ly Son Bungalow Hostel',
    category: 'stay',
    position: LatLng(15.4279, 109.0857),
    needsBoat: true,
    description: _askFirst,
    english: (
      name: 'Ly Son Bungalow Hostel',
      description: _askFirstEn,
    ),
  ),
];
