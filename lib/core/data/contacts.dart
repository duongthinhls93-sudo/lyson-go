import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Số điện thoại dùng trong app. Chỉ thêm số khi đã có nguồn chính thức.
class PhoneContact {
  final String name;

  /// Tên tiếng Anh, có ở các số khẩn cấp toàn quốc.
  final String? english;
  final String phone;
  final String description;

  final IconData icon;

  const PhoneContact({
    required this.name,
    this.english,
    required this.phone,
    required this.description,
    required this.icon,
  });

  /// Số chỉ gồm chữ số, dùng để gọi.
  String get dial => phone.replaceAll(RegExp(r'[^0-9+]'), '');
}

/// Số khẩn cấp toàn quốc.
/// 112 là số tìm kiếm cứu nạn (Thông tư 22/2014/TT-BTTTT).
const nationalEmergency = <PhoneContact>[
  PhoneContact(
    name: 'Tìm kiếm cứu nạn',
    english: 'Search and rescue',
    phone: '112',
    description: 'Tai nạn trên biển, mất tích, thiên tai',
    icon: LucideIcons.lifeBuoy,
  ),
  PhoneContact(
    name: 'Công an',
    english: 'Police',
    phone: '113',
    description: 'An ninh, trật tự',
    icon: LucideIcons.shield,
  ),
  PhoneContact(
    name: 'Chữa cháy, cứu hộ',
    english: 'Fire and rescue',
    phone: '114',
    description: 'Cháy nổ, cứu người mắc kẹt',
    icon: LucideIcons.flame,
  ),
  PhoneContact(
    name: 'Cấp cứu y tế',
    english: 'Ambulance',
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

/// Hiện dưới danh sách khẩn cấp cho tới khi có số được xác nhận.
const localEmergencyNote =
    'Số riêng của Trung tâm Y tế và Đồn Biên phòng Lý Sơn đang chờ xác nhận.';
