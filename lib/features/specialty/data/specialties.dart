import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../sights/data/sights.dart' show SightSource;

/// Một loại đặc sản. Phần giới thiệu viết gọn từ sách Địa chí huyện Lý Sơn, còn lại là
/// lời khuyên mua hàng thông thường; không ghi giá, tên cửa hàng khi chưa xác minh.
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
    season: 'Trồng từ tháng 9 âm lịch, thu hoạch khoảng tháng Giêng.',
    about: [
      'Vị cay dịu, không gắt. Củ nhỏ vừa, vỏ mỏng và trắng, thơm nhẹ.',
      'Tỏi cô đơn, còn gọi là tỏi một, chỉ có một tép trong mỗi củ.',
      'Được bảo hộ nhãn hiệu tập thể năm 2009 và chỉ dẫn địa lý năm 2020.',
    ],
    buying: [
      'Chọn hàng ghi rõ tên và địa chỉ nơi bán, có mã tra nguồn gốc.',
      'Hỏi người bán tỏi trồng ở đâu.',
      'Hỏi giá theo kg và cân trước mặt.',
    ],
  ),
  Specialty(
    id: 'toiden',
    name: 'Tỏi chế biến sẵn',
    sub: 'Hàng đóng gói, làm từ tỏi của đảo',
    icon: LucideIcons.package,
    about: ['Người dân trên đảo chế biến tỏi thành hàng đóng gói. Nhiều loại đạt chuẩn OCOP.'],
    buying: [
      'Xem hạn dùng, nơi sản xuất và số sao OCOP trên bao bì.',
      'Đây là thực phẩm, không thay thuốc chữa bệnh.',
      'Chai rượu, cao lỏng: hỏi hãng bay trước khi để vào hành lý xách tay.',
    ],
  ),
  Specialty(
    id: 'hanh',
    name: 'Hành tím',
    sub: 'Loại hành có tiếng trong cả nước',
    icon: LucideIcons.leaf,
    about: [
      'Hành tím Lý Sơn có tiếng trong cả nước. Năm 2018, đảo thu hoạch 10.371 tấn.',
      'Cũng như tỏi, hành được trồng trên lớp cát biển rải mặt ruộng.',
    ],
    buying: ['Chọn củ chắc, khô vỏ, chưa mọc mầm.', 'Để nơi thoáng, đừng buộc kín trong túi ni lông.'],
  ),
  Specialty(
    id: 'banhit',
    name: 'Bánh ít lá gai',
    sub: 'Món bánh ngày lễ, ngày Tết',
    icon: LucideIcons.cookie,
    about: [
      'Vỏ bánh bằng bột nếp và lá gai. Nhân bằng dừa và đậu phộng, hoặc đậu xanh, thơm mùi gừng.',
      'Người Lý Sơn gói bánh bằng lá chuối khô, một nét riêng của đảo.',
    ],
    buying: ['Hỏi ngày làm và giữ được mấy ngày. Bánh tươi nên ăn sớm.'],
  ),
  Specialty(
    id: 'rongbien',
    name: 'Rong biển',
    sub: 'Món ăn từ biển của người đảo',
    icon: LucideIcons.waves,
    about: [
      'Vùng biển Lý Sơn có 133 loài rong biển.',
      'Có loại để ăn tươi, có loại phơi khô. Rau câu dùng nấu sương sa, một món thạch mát.',
    ],
    buying: ['Hỏi rõ rong đã phơi khô hay còn tươi ướp muối.', 'Mua của người dân, không tự hái hay nhổ gốc ở bãi đá.'],
  ),
  Specialty(
    id: 'haisan',
    name: 'Nước mắm, hải sản khô',
    sub: 'Vị biển trong bếp của người đảo',
    icon: LucideIcons.fish,
    about: [
      'Hầu như nhà nào trên đảo cũng biết làm nước mắm: cứ 3 kg cá thì 1 kg muối, ủ 6 tháng.',
      'Ngày xưa, mắm cá Lý Sơn là đặc sản phải nộp về triều đình hằng năm.',
    ],
    buying: [
      'Hỏi ngày phơi. Hàng tốt khô đều, không ẩm mốc.',
      'Hỏi giá theo kg trước khi cân.',
      'Nước mắm và đồ nặng mùi: hỏi hãng tàu, hãng bay trước khi mang.',
    ],
  ),
];

/// Thứ không nên mua hay mang về.
const avoidBuying = [
  'San hô, dù còn sống hay đã chết. Tự lấy san hô có thể bị phạt.',
];

const ocopNote = 'OCOP là chương trình xếp hạng đặc sản địa phương từ 3 đến 5 sao.';

const specialtySources = [
  SightSource.book('37, 54–55, 126, 257–262, 416–419'),
  SightSource('Tiền Phong: Nhặt san hô chết có thể bị phạt',
      'https://tienphong.vn/di-bien-tien-tay-nhat-san-ho-chet-du-khach-co-the-bi-phat-hang-chuc-trieu-dong-post1860907.tpo'),
];
