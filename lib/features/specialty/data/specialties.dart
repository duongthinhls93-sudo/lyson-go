import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../sights/data/sights.dart' show SightSource;

/// Một loại đặc sản. Chỉ ghi điều có nguồn trong [specialtySources]
/// hoặc lời khuyên mua hàng thông thường; không ghi giá, tên cửa hàng khi chưa xác minh.
class Specialty {
  final String id;
  final String name;
  final String sub;
  final IconData icon;

  /// Mùa thu hoạch, rỗng khi chưa có nguồn.
  final String season;
  final List<String> about;
  final List<String> buying;

  const Specialty({
    required this.id,
    required this.name,
    required this.sub,
    required this.icon,
    this.season = '',
    required this.about,
    required this.buying,
  });
}

const specialties = [
  Specialty(
    id: 'toi',
    name: 'Tỏi Lý Sơn',
    sub: 'Tỏi nhiều tép và tỏi cô đơn',
    icon: LucideIcons.sprout,
    season: 'Trồng từ khoảng tháng 9, thu hoạch khoảng tháng 2–3.',
    about: [
      'Được cấp chỉ dẫn địa lý số 00081 ngày 29/6/2020. Đây là giấy chứng nhận tỏi trồng tại Lý Sơn có đặc điểm riêng.',
      'Vị cay dịu, không nồng gắt.',
      'Tỏi cô đơn là củ chỉ có một tép.',
    ],
    buying: [
      'Nhìn bằng mắt rất khó biết tỏi thật. Tỏi Ninh Hiển (Khánh Hoà) có hình dáng gần giống.',
      'Chọn hàng ghi rõ tên và địa chỉ nơi bán, có mã tra nguồn gốc.',
      'Tem cũng từng bị làm giả. Hãy hỏi thêm người bán tỏi trồng ở đâu.',
      'Hỏi giá theo kg và cân trước mặt.',
    ],
  ),
  Specialty(
    id: 'toiden',
    name: 'Tỏi đen, rượu tỏi, cao tỏi',
    sub: 'Hàng chế biến, đóng gói sẵn',
    icon: LucideIcons.package,
    about: [
      'Các cơ sở trên đảo làm từ tỏi Lý Sơn.',
      'Tỏi Lý Sơn Phú Sinh được công nhận OCOP 5 sao vào tháng 6/2025.',
    ],
    buying: [
      'Xem hạn dùng, nơi sản xuất và số sao OCOP trên bao bì.',
      'Đây là thực phẩm, không thay thuốc chữa bệnh.',
      'Chai rượu, cao lỏng: hỏi hãng bay trước khi để vào hành lý xách tay.',
    ],
  ),
  Specialty(
    id: 'hanh',
    name: 'Hành tím',
    sub: 'Trồng xen với tỏi trên Đảo Lớn',
    icon: LucideIcons.leaf,
    season: 'Nhiều đợt trong năm. Báo chí ghi nhận thu hoạch vào tháng 8, tháng 10 và giáp Tết.',
    about: ['Đảo Lớn trồng xen tỏi và hành. Đảo Bé khô hạn nên chỉ trồng một vụ tỏi.'],
    buying: [
      'Chọn củ chắc, khô vỏ, chưa mọc mầm.',
      'Để nơi thoáng, đừng buộc kín trong túi ni lông.',
    ],
  ),
  Specialty(
    id: 'rongbien',
    name: 'Rong biển',
    sub: 'Rau câu, rau đông, rong mơ',
    icon: LucideIcons.waves,
    season: 'Người dân hái khi nước rút. Rong mơ khai thác từ khoảng tháng 5–6.',
    about: [
      'Dùng làm gỏi, nấu xu xoa.',
      'Rong câu chân vịt mọc tự nhiên đang bị khai thác quá mức.',
    ],
    buying: [
      'Hỏi rõ rong đã phơi khô hay còn tươi ướp muối.',
      'Mua của người dân, không tự hái hay nhổ gốc ở bãi đá.',
    ],
  ),
  Specialty(
    id: 'haisan',
    name: 'Hải sản khô, nước mắm',
    sub: 'Cá, mực khô và nước mắm của đảo',
    icon: LucideIcons.fish,
    about: ['Nước mắm, rong biển và hải sản nằm trong nhóm sản phẩm OCOP của Lý Sơn.'],
    buying: [
      'Hỏi ngày phơi. Hàng tốt khô đều, không ẩm mốc.',
      'Hỏi giá theo kg trước khi cân.',
      'Nước mắm và đồ nặng mùi: hỏi hãng tàu, hãng bay trước khi mang.',
    ],
  ),
];

/// Thứ không nên mua hay mang về.
const avoidBuying = [
  'San hô, nhất là san hô đen. Nhà nước cấm khai thác san hô đen từ năm 2006.',
  'Tự lấy san hô, dù đã chết, có thể bị phạt.',
];

const ocopNote = 'OCOP là chương trình xếp hạng đặc sản địa phương từ 3 đến 5 sao. '
    'Theo báo Nhân Dân năm 2026, Lý Sơn có 36 sản phẩm của 7 cơ sở: 1 sản phẩm 5 sao, 5 sản phẩm 4 sao và 30 sản phẩm 3 sao.';

const specialtySources = [
  SightSource('Đại biểu Nhân dân: Tỏi Lý Sơn được cấp chỉ dẫn địa lý',
      'https://daibieunhandan.vn/toi-ly-son-duoc-cap-chung-nhan-chi-dan-dia-ly-post247517.html'),
  SightSource('Báo Pháp luật: Tỏi giả đội lốt tỏi Lý Sơn',
      'https://baophapluat.vn/toi-gia-doi-lot-toi-ly-son-mang-ra-dao-lai-chuyen-ve-noi-gui-post273168.html'),
  SightSource('Nhân Dân: Lý Sơn mùa trồng tỏi', 'https://nhandan.vn/post-846959.html'),
  SightSource('Nhân Dân: số sản phẩm OCOP của Lý Sơn',
      'https://nhandan.vn/gin-giu-lan-toa-khong-gian-xanh-bien-dao-post991302.html'),
  SightSource('Tạp chí Du lịch TP.HCM: Tỏi Lý Sơn đạt OCOP 5 sao',
      'https://tcdulichtphcm.vn/chuyen-hay/hanh-trinh-dua-san-pham-toi-ly-son-dat-chuan-ocop-5-sao-c17a107156.html'),
  SightSource('VnExpress: Mùa ngọc tím ở Lý Sơn', 'https://vnexpress.net/mua-ngoc-tim-o-ly-son-3625852.html'),
  SightSource('Nông nghiệp Môi trường: Thu hoạch hành tím trước bão',
      'https://nongnghiepmoitruong.vn/nong-dan-ly-son-chay-dua-thu-hoach-hanh-tim-truoc-bao-d779915.html'),
  SightSource('Tuổi Trẻ: Nghề hái rau đông ở Lý Sơn', 'https://tuoitre.vn/xu-xoa.html'),
  SightSource('Znews: San hô đen ở Lý Sơn', 'https://znews.vn/mua-ban-cong-khai-san-ho-den-quy-o-dao-ly-son-post639622.html'),
  SightSource('Tiền Phong: Nhặt san hô chết có thể bị phạt',
      'https://tienphong.vn/di-bien-tien-tay-nhat-san-ho-chet-du-khach-co-the-bi-phat-hang-chuc-trieu-dong-post1860907.tpo'),
];
