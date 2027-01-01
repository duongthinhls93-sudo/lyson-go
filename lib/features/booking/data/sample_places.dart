import '../../../core/services/language.dart';
import '../../../core/utils/money.dart' as money;
import '../../map/data/map_data.dart' show MapPoint;

/// Tình trạng do cơ sở tự báo.
enum Availability { open, full, closed }

/// Giờ Việt Nam, dù máy khách để múi giờ nào.
DateTime vnTime(DateTime t) => t.toUtc().add(const Duration(hours: 7));

/// Ngày theo giờ Việt Nam, dạng 2026-12-23.
String _vnDay(DateTime t) => vnTime(t).toIso8601String().substring(0, 10);

/// Các loại cơ sở có trong app.
const placeCategories = ['stay', 'eat', 'tour', 'bike', ...utilityCategories];

/// Nơi khách ghé khi cần chứ không đặt trước: không có giá, không xếp vào chuyến đi, không chấm sao.
const utilityCategories = ['pharmacy', 'fuel'];

/// Khu vực để chọn khi thêm cơ sở.
const placeAreas = ['An Vĩnh, Đảo Lớn', 'An Hải, Đảo Lớn', 'An Bình, Đảo Bé'];

class Place {
  final String id;
  final String name;

  /// Một trong [placeCategories].
  final String category;
  final String area;
  final String address;
  final String phone;
  final String description;
  final String tags;
  final String priceRange;
  final String hours;

  /// Tình trạng cơ sở báo, và lúc báo.
  final Availability? status;
  final DateTime? statusAt;

  /// Lúc cơ sở cập nhật thông tin. Null nếu chưa lần nào.
  final DateTime? updatedAt;

  /// Lần gần nhất Lý Sơn Go gọi hoặc đến kiểm tra. Null nếu chưa kiểm tra.
  final DateTime? verifiedAt;

  /// Giờ đổi ảnh gần nhất, dùng để biết ảnh giữ trên máy còn mới không. Null nếu chưa có ảnh.
  final String? photoAt;

  const Place({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.address,
    required this.phone,
    required this.description,
    required this.tags,
    required this.priceRange,
    required this.hours,
    this.status,
    this.statusAt,
    this.updatedAt,
    this.verifiedAt,
    this.photoAt,
  });

  static const missing = '[cần cập nhật]';

  /// Tiệm thuốc tây, cây xăng.
  bool get isUtility => utilityCategories.contains(category);

  /// Cơ sở mới do chủ app duyệt. Null nếu dữ liệu thiếu tên hoặc sai loại.
  static Place? added(String id, Map<String, dynamic> j) {
    final name = '${j['name'] ?? ''}'.trim(), category = '${j['category'] ?? ''}', area = '${j['area'] ?? ''}';
    if (name.isEmpty || !placeCategories.contains(category)) return null;
    return Place(
      id: id, name: name, category: category, area: area, address: area,
      phone: '', description: '', tags: '', priceRange: missing, hours: '', //
    ).edited(j);
  }

  /// Đè phần chủ app sửa: tên, loại, khu vực, địa chỉ, điểm nổi bật.
  /// Tên, loại, khu vực trống hoặc sai thì giữ cái cũ.
  Place edited(Map<String, dynamic>? j) {
    if (j == null) return this;
    String pick(String key, String old) => switch ('${j[key] ?? ''}'.trim()) { '' => old, final v => v };
    final kind = pick('category', category), where = pick('area', area);
    return Place(
      id: id, name: pick('name', name), category: placeCategories.contains(kind) ? kind : category, area: where,
      address: j['address'] == null ? address : pick('address', where),
      tags: j['tags'] == null ? tags : '${j['tags']}'.trim(),
      phone: phone, description: description, hours: hours, priceRange: priceRange,
      status: status, statusAt: statusAt, updatedAt: updatedAt, verifiedAt: verifiedAt, photoAt: photoAt, //
    );
  }

  /// Cơ sở mới chỉ có trên bản đồ, chưa có giá và giới thiệu.
  static Place onMap(MapPoint p) {
    final area = p.area.isNotEmpty ? p.area : (p.needsBoat ? 'Đảo Bé' : 'Đảo Lớn');
    return Place(
      id: p.id, name: p.name, category: p.category, area: area, address: p.address.isEmpty ? area : p.address,
      phone: p.phone, description: p.description, tags: p.tags, priceRange: missing, hours: p.hours, //
    );
  }

  /// Số điện thoại, giờ mở cửa còn thiếu thì lấy ở điểm trên bản đồ.
  Place filledFrom(MapPoint p) => withInfo({
        if (!hasPhone && p.phone.isNotEmpty) 'phone': p.phone,
        if (!hasHours && p.hours.isNotEmpty) 'hours': p.hours,
      });

  /// Đè phần cơ sở tự cập nhật. Ô cơ sở để trống là không có, không lấy lại thông tin cũ.
  Place withInfo(Map<String, dynamic> j) {
    String pick(String key, String old) => j[key] == null ? old : '${j[key]}'.trim();

    return Place(
      id: id, name: name, category: category, area: area, address: address, tags: tags,
      phone: pick('phone', phone),
      description: pick('description', description),
      hours: pick('hours', hours),
      priceRange: pick('price', priceRange),
      status: Availability.values.asNameMap()[j['status']],
      statusAt: DateTime.tryParse('${j['status_at'] ?? ''}'),
      updatedAt: DateTime.tryParse('${j['updated_at'] ?? ''}'),
      verifiedAt: verifiedAt, photoAt: photoAt, //
    );
  }

  Place withCheck({DateTime? verifiedAt, String? photoAt}) => Place(
        id: id, name: name, category: category, area: area, address: address, tags: tags,
        phone: phone, description: description, hours: hours,
        priceRange: priceRange, status: status, statusAt: statusAt, updatedAt: updatedAt,
        verifiedAt: verifiedAt, photoAt: photoAt, //
      );

  /// Ngày thông tin được cập nhật hoặc kiểm tra gần nhất.
  DateTime? get freshAt {
    final a = updatedAt, b = verifiedAt;
    return a == null || (b != null && b.isAfter(a)) ? b : a;
  }

  /// Tình trạng còn dùng được để báo khách. "Còn chỗ", "hết chỗ" chỉ đúng trong ngày báo;
  /// "tạm nghỉ" giữ tới khi cơ sở mở lại.
  Availability? availabilityOn(DateTime now) {
    if (status == Availability.closed) return status;
    final at = statusAt;
    return at != null && _vnDay(at) == _vnDay(now) ? status : null;
  }

  Availability? get availability => availabilityOn(DateTime.now());

  /// Đơn vị tính giá: đêm, ngày, người...
  String get priceUnit =>
      RegExp(r'/ (.+)$').firstMatch(priceRange)?[1] ?? unitOf(category);

  static String unitOf(String category) =>
      switch (category) { 'stay' => 'đêm', 'bike' => 'ngày', 'eat' => 'món', _ => 'người' };

  // Chữ hiện cho khách theo thứ tiếng đang chọn.
  String get shownName => tr(name);
  String get shownArea => tr(area);
  String get shownAddress => tr(address);
  String get shownDescription => _shown(description);
  String get shownTags => tr(tags);
  String get shownHours => _shown(hours.replaceFirstMapped(
      RegExp(r'^Nhận phòng từ (\d.*)$'), (m) => say(m[0]!, 'Check-in from ${m[1]}')));

  /// Chữ cơ sở tự gõ thì app không có bản dịch: nói rõ là tiếng Việt.
  String _shown(String text) {
    final translated = tr(text);
    return AppLanguage.english && translated == text && RegExp('[à-ỹđ]', caseSensitive: false).hasMatch(text)
        ? 'In Vietnamese: $text'
        : translated;
  }

  String get shownPrice => hasPrice ? money.shownPrice(priceRange) : say('Chưa có thông tin giá', 'Price unavailable');

  /// Thông tin còn thiếu được ghi dạng "[cần cập nhật]".
  bool get hasPhone => phone.isNotEmpty && !phone.startsWith('[');
  bool get hasHours => hours.isNotEmpty && !hours.startsWith('[');
  bool get hasPrice => priceRange.isNotEmpty && !priceRange.startsWith('[');

  /// Giá thấp nhất trong khoảng giá, tính bằng đồng. Null nếu chưa có giá.
  int? get minPrice {
    if (!hasPrice) return null;
    final m = RegExp(r'\d[\d.]*').firstMatch(priceRange);
    return m == null ? null : int.tryParse(m[0]!.replaceAll('.', ''));
  }
}

/// Xếp giá thấp trước; nơi chưa có giá nằm cuối.
int comparePrice(Place a, Place b) {
  final x = a.minPrice, y = b.minPrice;
  if (x == null || y == null) return (x == null ? 1 : 0) - (y == null ? 1 : 0);
  return x.compareTo(y);
}

const samplePlaces = [
  // --- LƯU TRÚ ---
  Place(
    id: 'h1',
    name: 'Homestay Cô Thuần',
    category: 'stay',
    area: 'An Vĩnh, Đảo Lớn',
    address: 'Thôn Tây, An Vĩnh, Lý Sơn, Quảng Ngãi',
    phone: '0379 647 871',
    description:
        'Homestay bình dân trên Đảo Lớn. Chủ nhà nhiệt tình, '
        'hỗ trợ đón cảng, mua vé tàu khứ hồi, cho thuê xe máy. '
        'Vị trí gần cảng và chợ, tiện đi lại. Có bữa sáng.',
    tags: 'Thân thiện · Đón cảng · Bữa sáng',
    priceRange: '250.000đ / đêm',
    hours: 'Nhận phòng từ 13:00',
  ),
  Place(
    id: 'h2',
    name: 'BeEcolodge',
    category: 'stay',
    area: 'An Bình, Đảo Bé',
    address: 'Đảo Bé, An Bình, Lý Sơn, Quảng Ngãi',
    phone: '0782 277 540',
    description:
        'Khu bungalow sinh thái nằm ngay sát biển Đảo Bé. '
        'Các căn tách biệt, thoáng mát, có wifi và điều hòa. '
        'Bếp phục vụ hải sản tươi. Thuận tiện đi lặn san hô, '
        'thuyền thúng ngay trước nhà.',
    tags: 'Bungalow sát biển · Lặn san hô',
    priceRange: '400.000 – 600.000đ / đêm',
    hours: 'Nhận phòng từ 14:00',
  ),
  Place(
    id: 'h3',
    name: 'Khách sạn Central Lý Sơn',
    category: 'stay',
    area: 'An Vĩnh, Đảo Lớn',
    address: 'Thôn Tây, An Vĩnh, Lý Sơn, Quảng Ngãi',
    phone: '[cần cập nhật]',
    description:
        'Khách sạn tiêu chuẩn trên Đảo Lớn. '
        'Phòng có điều hòa, wifi, nước nóng, TV. '
        'Phù hợp gia đình.',
    tags: 'Tiện nghi · Gia đình',
    priceRange: '[cần cập nhật]',
    hours: 'Nhận phòng từ 14:00',
  ),
  Place(
    id: 'h4',
    name: 'Lý Sơn Pearl Hotel',
    category: 'stay',
    area: 'An Hải, Đảo Lớn',
    address: 'An Hải, Lý Sơn, Quảng Ngãi',
    phone: '[cần cập nhật]',
    description:
        'Khách sạn mới xây với view biển đẹp phía Nam đảo. '
        'Phòng rộng, có ban công hướng biển, bể bơi. '
        'Nhà hàng phục vụ hải sản và bữa sáng.',
    tags: 'View biển · Bể bơi · Mới xây',
    priceRange: '[cần cập nhật]',
    hours: 'Nhận phòng từ 14:00',
  ),
  Place(
    id: 'h5',
    name: 'Homestay Đảo Bé - Nhà Lâm',
    category: 'stay',
    area: 'An Bình, Đảo Bé',
    address: 'Đảo Bé, An Bình, Lý Sơn, Quảng Ngãi',
    phone: '[cần cập nhật]',
    description:
        'Nhà dân cải tạo thành homestay trên Đảo Bé. '
        'Phòng sạch sẽ, bữa tối hải sản do chủ nhà nấu. '
        'Thích hợp trải nghiệm cuộc sống đảo nhỏ, yên tĩnh.',
    tags: 'Đảo Bé · Hải sản nhà làm · Yên tĩnh',
    priceRange: '[cần cập nhật]',
    hours: 'Nhận phòng từ 13:00',
  ),

  // --- ĂN UỐNG ---
  Place(
    id: 'e1',
    name: 'Nhà hàng Long Hiền',
    category: 'eat',
    area: 'An Vĩnh, Đảo Lớn',
    address: 'Thôn Tây, An Vĩnh, Lý Sơn, Quảng Ngãi',
    phone: '0393 917 145',
    description:
        'Quán hải sản bình dân. '
        'Hải sản tươi sống chọn tại chỗ, có gỏi tỏi non, '
        'cháo nhum, tôm sú biển, sò điệp nướng mỡ hành. '
        'Không gian rộng, nên đặt bàn trước vì đông khách buổi tối.',
    tags: 'Hải sản tươi · Gỏi tỏi non · Món nướng',
    priceRange: '55.000 – 120.000đ / món',
    hours: '14:00 – 23:00',
  ),
  Place(
    id: 'e2',
    name: 'Quán Xuân Truyền',
    category: 'eat',
    area: 'An Hải, Đảo Lớn',
    address: 'Thôn Tây, An Hải, Lý Sơn, Quảng Ngãi',
    phone: '0961 292 148',
    description:
        'Quán có gỏi tỏi Lý Sơn, '
        'hải sản tươi, có view biển đẹp. Nhân viên phục vụ nhiệt tình, '
        'giá cả phải chăng. Nên thử thêm gỏi rong biển và chả cuốn rau câu.',
    tags: 'Gỏi tỏi Lý Sơn · View biển · Giá tốt',
    priceRange: '30.000 – 150.000đ / món',
    hours: '08:00 – 22:00',
  ),
  Place(
    id: 'e3',
    name: 'Quán ốc Chị Tư',
    category: 'eat',
    area: 'An Vĩnh, Đảo Lớn',
    address: 'Gần chợ Lý Sơn, An Vĩnh, Lý Sơn',
    phone: '[cần cập nhật]',
    description:
        'Quán ốc bình dân ngay gần chợ. Có ốc hương nướng, '
        'ốc nhảy xào sả ớt, nghêu hấp. Giá rẻ, phần lượng nhiều. '
        'Đông khách buổi chiều tối.',
    tags: 'Ốc hương · Bình dân · Gần chợ',
    priceRange: '30.000 – 80.000đ / món',
    hours: '15:00 – 22:00',
  ),
  Place(
    id: 'e4',
    name: 'Quán cơm Bà Hai',
    category: 'eat',
    area: 'An Vĩnh, Đảo Lớn',
    address: 'Thôn Đông, An Vĩnh, Lý Sơn, Quảng Ngãi',
    phone: '[cần cập nhật]',
    description:
        'Quán cơm bình dân cho bữa trưa nhanh gọn. '
        'Nhiều món chọn sẵn: cá kho, canh chua, rau luộc, trứng chiên. '
        'Giá bình dân, phù hợp khách du lịch tiết kiệm.',
    tags: 'Cơm bình dân · Giá rẻ · Nhanh gọn',
    priceRange: '25.000 – 40.000đ / suất',
    hours: '10:00 – 14:00',
  ),
  Place(
    id: 'e5',
    name: 'Trà sữa & Sinh tố Đảo',
    category: 'eat',
    area: 'An Vĩnh, Đảo Lớn',
    address: 'Gần UBND xã An Vĩnh, Lý Sơn',
    phone: '[cần cập nhật]',
    description:
        'Quán nước giải khát phong cách trẻ trên đảo. '
        'Sinh tố trái cây tươi, trà sữa, nước ép. '
        'Nước mía tỏi Lý Sơn là đặc sản nên thử. Có wifi.',
    tags: 'Sinh tố · Nước mía tỏi · Wifi',
    priceRange: '15.000 – 35.000đ',
    hours: '08:00 – 22:00',
  ),

  // --- TOUR ---
  Place(
    id: 't1',
    name: 'Tour Đảo Bé nửa ngày',
    category: 'tour',
    area: 'Đảo Bé, An Bình',
    address: 'Xuất phát từ cảng Bến Đình, Đảo Lớn',
    phone: '',
    description:
        'Đi cano ra Đảo Bé '
        '(30 phút), ngồi thuyền thúng ngắm san hô với nước trong vắt. '
        'Có thể lặn tự do hoặc lặn bình hơi có hướng dẫn viên. '
        'Mùa đẹp nhất: tháng 4 – 8, biển lặng, nước trong.',
    tags: 'Cano khứ hồi · Thuyền thúng · Lặn san hô',
    priceRange: '60.000 – 300.000đ / người',
    hours: 'Khởi hành 06:30 hoặc 07:00',
  ),
  Place(
    id: 't2',
    name: 'Lặn bình hơi ngắm san hô',
    category: 'tour',
    area: 'Đảo Bé, An Bình',
    address: 'Đảo Bé, có hướng dẫn viên',
    phone: '[cần cập nhật]',
    description:
        'Lặn bình hơi (scuba diving) với hướng dẫn viên chuyên nghiệp. '
        'Không cần biết bơi, được trang bị đầy đủ. '
        'Ngắm san hô, cá Nemo, nhum biển ở độ sâu 3-8m. '
        'Chụp ảnh dưới nước có phụ thu.',
    tags: 'Lặn bình hơi · Có hướng dẫn · Chụp ảnh',
    priceRange: '250.000 – 400.000đ / người',
    hours: 'Theo lịch cano ra Đảo Bé',
  ),
  Place(
    id: 't3',
    name: 'Tour vòng quanh Đảo Lớn',
    category: 'tour',
    area: 'An Vĩnh, Đảo Lớn',
    address: 'Xuất phát từ cảng hoặc homestay',
    phone: '[cần cập nhật]',
    description:
        'Tour tham quan các điểm nổi bật trên Đảo Lớn bằng xe điện '
        'hoặc xe máy. Các điểm: Chùa Hang, Hang Câu, Đỉnh Thới Lới, '
        'Cổng Tò Vò, Nhà trưng bày Hải đội Hoàng Sa, '
        'ruộng tỏi (mùa tỏi tháng 10-3).',
    tags: 'Vòng đảo · Xe điện · Nửa ngày',
    priceRange: '50.000 – 150.000đ / người',
    hours: '07:00 – 11:00 hoặc 14:00 – 17:00',
  ),
  Place(
    id: 't4',
    name: 'Câu cá & Ngắm hoàng hôn',
    category: 'tour',
    area: 'An Vĩnh, Đảo Lớn',
    address: 'Xuất phát từ cảng Bến Đình',
    phone: '[cần cập nhật]',
    description:
        'Lên thuyền câu cá quanh đảo vào buổi chiều. '
        'Dụng cụ câu có sẵn, hướng dẫn viên chỉ cách câu. '
        'Cá câu được có thể mang về nhờ nhà hàng chế biến. '
        'Ngắm hoàng hôn trên biển cực đẹp.',
    tags: 'Câu cá · Hoàng hôn · Trải nghiệm',
    priceRange: '[cần cập nhật]',
    hours: '15:00 – 18:00',
  ),

  // --- CHO THUÊ XE MÁY ---
  Place(
    id: 'v1',
    name: 'Cho thuê xe Võ Gia',
    category: 'bike',
    area: 'An Vĩnh, Đảo Lớn',
    address: 'Thôn Tân An, An Vĩnh, Lý Sơn, Quảng Ngãi',
    phone: '0914 244 269',
    description:
        'Cho thuê xe máy. Xe số và xe ga đời mới, '
        'bảo dưỡng thường xuyên. Giao xe tận cảng Bến Đình miễn phí. '
        'Có nón bảo hiểm, bản đồ đảo đi kèm.',
    tags: 'Giao tận cảng · Xe đời mới · Có nón bảo hiểm',
    priceRange: '100.000 – 150.000đ / ngày',
    hours: '05:30 – 22:00',
  ),
  Place(
    id: 'v2',
    name: 'Cho thuê xe Thanh Châu',
    category: 'bike',
    area: 'An Vĩnh, Đảo Lớn',
    address: 'Thôn Tây, An Vĩnh, Lý Sơn, Quảng Ngãi',
    phone: '0901 164 377',
    description:
        'Cho thuê xe máy giá rẻ gần cảng. Xe số Honda Wave, xe ga Vision, '
        'Air Blade đầy đủ. Nhận xe và trả xe linh hoạt. '
        'Hỗ trợ sửa xe miễn phí nếu hỏng trên đường.',
    tags: 'Giá rẻ · Gần cảng · Sửa xe miễn phí',
    priceRange: '80.000 – 150.000đ / ngày',
    hours: '06:00 – 21:00',
  ),
  Place(
    id: 'v3',
    name: 'Xe điện tham quan đảo',
    category: 'bike',
    area: 'Cảng Bến Đình, Đảo Lớn',
    address: 'Cảng Bến Đình, An Vĩnh, Lý Sơn, Quảng Ngãi',
    phone: '0987 119 499',
    description:
        'Dịch vụ xe điện chở khách tham quan vòng quanh Đảo Lớn. '
        'Phù hợp gia đình có trẻ nhỏ, người lớn tuổi hoặc nhóm bạn. '
        'Tài xế kiêm hướng dẫn viên, dừng chụp ảnh tại các điểm đẹp. '
        'Lộ trình: Cảng, Chùa Hang, Hang Câu, Đỉnh Thới Lới, Cổng Tò Vò.',
    tags: 'Có tài xế · Vòng quanh đảo · Gia đình',
    priceRange: '50.000 – 80.000đ / người',
    hours: '07:00 – 17:00',
  ),
];
