import '../services/app_settings.dart';
import 'package:flutter/material.dart';
import '../services/language.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Số điện thoại dùng trong app. Chỉ thêm số khi đã có nguồn chính thức.
class PhoneContact {
  final String name;

  final String phone;
  final String description;

  final IconData icon;

  const PhoneContact({
    required this.name,
    required this.phone,
    required this.description,
    required this.icon,
  });

  String get shownName => tr(name);
  String get shownDescription => tr(description);

  /// Số chỉ gồm chữ số, dùng để gọi.
  String get dial => phone.replaceAll(RegExp(r'[^0-9+]'), '');
}

/// Người làm app, hiện ở trang "Quyền riêng tư và điều khoản". Cả app và kho mã đều công khai:
/// chỉ điền tên và địa chỉ mà chủ app đã đồng ý cho mọi người thấy.
class AppOwner {
  static String get name => AppSettings.instance.get('owner_name');
  static String get contact => AppSettings.instance.get('owner_contact');
}

/// Số khẩn cấp toàn quốc.
/// 112 là số tìm kiếm cứu nạn (Thông tư 22/2014/TT-BTTTT).
const nationalEmergency = <PhoneContact>[
  PhoneContact(
    name: 'Tìm kiếm cứu nạn',
    phone: '112',
    description: 'Tai nạn trên biển, mất tích, thiên tai',
    icon: LucideIcons.lifeBuoy,
  ),
  PhoneContact(
    name: 'Công an',
    phone: '113',
    description: 'An ninh, trật tự',
    icon: LucideIcons.shield,
  ),
  PhoneContact(
    name: 'Chữa cháy, cứu hộ',
    phone: '114',
    description: 'Cháy nổ, cứu người mắc kẹt',
    icon: LucideIcons.flame,
  ),
  PhoneContact(
    name: 'Cấp cứu y tế',
    phone: '115',
    description: 'Tai nạn, bệnh nặng',
    icon: LucideIcons.briefcaseMedical,
  ),
];

/// Số và Zalo của cảng, lấy từ mục "Thông tin liên hệ" trên cangsaky.com.vn
/// (xem ngày 22/12/2026).
class PortInfo {
  static const saKyPhone = '02553626431';
  static const saKyPhoneLabel = '0255 3626 431';
  static const saKyAddress = 'Thôn Định Tân, xã Đông Sơn, tỉnh Quảng Ngãi';

  static const benDinhPhone = '02553879999';
  static const benDinhPhoneLabel = '0255 3879 999';
  static const benDinhAddress =
      'Thôn Đông An Vĩnh, đặc khu Lý Sơn, tỉnh Quảng Ngãi';

  static const zaloUrl = 'https://zalo.me/1265323030191355489';
}

const portContacts = <PhoneContact>[
  PhoneContact(
    name: 'Cảng Sa Kỳ',
    phone: PortInfo.saKyPhoneLabel,
    description: 'Lịch tàu, vé tàu từ đất liền',
    icon: LucideIcons.anchor,
  ),
  PhoneContact(
    name: 'Cảng Bến Đình (Lý Sơn)',
    phone: PortInfo.benDinhPhoneLabel,
    description: 'Lịch tàu, vé tàu từ đảo',
    icon: LucideIcons.anchor,
  ),
];

/// Số trên đảo do chủ app, người sống ở Lý Sơn, cung cấp ngày 23/12/2026.
/// Số tổng đài 113, 115 vẫn đứng trước trong mọi danh sách.
class IslandNumbers {
  static const medical = '0255 3867 211';
  static const police = '0255 3867 231';
  static const borderGuard = '0255 3867 233';
}

const islandEmergency = <PhoneContact>[
  PhoneContact(
    name: 'Trung tâm Y tế Quân dân y',
    phone: IslandNumbers.medical,
    description: 'Bệnh viện trên đảo',
    icon: LucideIcons.briefcaseMedical,
  ),
  PhoneContact(
    name: 'Công an Lý Sơn',
    phone: IslandNumbers.police,
    description: 'Mất giấy tờ, mất cắp, an ninh trật tự',
    icon: LucideIcons.shield,
  ),
  PhoneContact(
    name: 'Đồn Biên phòng Lý Sơn',
    phone: IslandNumbers.borderGuard,
    description: 'Sự cố ở cảng, trên biển quanh đảo',
    icon: LucideIcons.lifeBuoy,
  ),
];
