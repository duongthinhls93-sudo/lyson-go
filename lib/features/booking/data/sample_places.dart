class Place {
  final String id;
  final String name;
  final String category; // 'stay', 'eat', 'tour', 'bike'
  final String area;
  final String address;
  final String phone;
  final String description;
  final String tags;
  final String priceRange;
  final String hours;
  final double rating;
  final int reviewCount;
  final String imageUrl;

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
    required this.rating,
    required this.reviewCount,
    required this.imageUrl,
  });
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
        'Homestay bình dân nổi tiếng nhất Lý Sơn. Chủ nhà nhiệt tình, '
        'hỗ trợ đón cảng, mua vé tàu khứ hồi, cho thuê xe máy. '
        'Vị trí gần cảng và chợ, tiện đi lại. Có bữa sáng.',
    tags: 'Thân thiện · Đón cảng · Bữa sáng',
    priceRange: '250.000đ / đêm',
    hours: 'Nhận phòng từ 13:00',
    rating: 4.9,
    reviewCount: 25,
    imageUrl: 'assets/images/h1.png',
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
    rating: 4.5,
    reviewCount: 104,
    imageUrl: 'assets/images/h2.png',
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
        'Quán hải sản bình dân được du khách đánh giá cao nhất Lý Sơn. '
        'Hải sản tươi sống chọn tại chỗ, nổi tiếng với gỏi tỏi non, '
        'cháo nhum, tôm sú biển, sò điệp nướng mỡ hành. '
        'Không gian rộng, nên đặt bàn trước vì đông khách buổi tối.',
    tags: 'Hải sản tươi · Gỏi tỏi non · Đánh giá cao',
    priceRange: '55.000 – 120.000đ / món',
    hours: '14:00 – 23:00',
    rating: 4.3,
    reviewCount: 87,
    imageUrl: 'assets/images/e1.png',
  ),
  Place(
    id: 'e2',
    name: 'Quán Xuân Truyền',
    category: 'eat',
    area: 'An Hải, Đảo Lớn',
    address: 'Thôn Tây, An Hải, Lý Sơn, Quảng Ngãi',
    phone: '0961 292 148',
    description:
        'Quán nổi tiếng với gỏi tỏi Lý Sơn chính gốc. Nước chấm đặc biệt, '
        'hải sản tươi, có view biển đẹp. Nhân viên phục vụ nhiệt tình, '
        'giá cả phải chăng. Nên thử thêm gỏi rong biển và chả cuốn rau câu.',
    tags: 'Gỏi tỏi Lý Sơn · View biển · Giá tốt',
    priceRange: '30.000 – 150.000đ / món',
    hours: '08:00 – 22:00',
    rating: 4.4,
    reviewCount: 62,
    imageUrl: 'assets/images/e2.png',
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
        'Trải nghiệm không thể bỏ lỡ khi đến Lý Sơn. Đi cano ra Đảo Bé '
        '(30 phút), ngồi thuyền thúng ngắm san hô với nước trong vắt. '
        'Có thể lặn tự do hoặc lặn bình hơi có hướng dẫn viên. '
        'Mùa đẹp nhất: tháng 4 – 8, biển lặng, nước trong.',
    tags: 'Cano khứ hồi · Thuyền thúng · Lặn san hô',
    priceRange: '60.000 – 300.000đ / người',
    hours: 'Khởi hành 06:30 hoặc 07:00',
    rating: 4.7,
    reviewCount: 230,
    imageUrl: 'assets/images/t1.png',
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
        'Dịch vụ cho thuê xe máy uy tín nhất Lý Sơn. Xe số và xe ga đời mới, '
        'bảo dưỡng thường xuyên. Giao xe tận cảng Bến Đình miễn phí. '
        'Có nón bảo hiểm, bản đồ đảo đi kèm.',
    tags: 'Giao tận cảng · Xe đời mới · Uy tín',
    priceRange: '100.000 – 150.000đ / ngày',
    hours: '05:30 – 22:00',
    rating: 4.8,
    reviewCount: 156,
    imageUrl: 'assets/images/v1.png',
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
    rating: 4.6,
    reviewCount: 89,
    imageUrl: 'assets/images/v2.png',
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
        'Lộ trình: Cảng → Chùa Hang → Hang Câu → Đỉnh Thới Lới → Cổng Tò Vò.',
    tags: 'Có tài xế · Vòng quanh đảo · Gia đình',
    priceRange: '50.000 – 80.000đ / người',
    hours: '07:00 – 17:00',
    rating: 4.5,
    reviewCount: 72,
    imageUrl: 'assets/images/v3.png',
  ),
];
