import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../services/language.dart';
import '../theme/app_theme.dart';

/// Tên, biểu tượng và màu của từng mục chức năng.
/// Mọi màn hình lấy từ đây, để cùng một mục luôn cùng tên và cùng hình.
enum ServiceKind {
  ferry('Lịch tàu', 'Ferries', LucideIcons.ship, AppColors.tealLight, AppColors.teal),
  stay('Chỗ ở', 'Stays', LucideIcons.bedDouble, AppColors.tealLight, AppColors.teal),
  eat('Ăn uống', 'Dining', LucideIcons.utensils, AppColors.peach, AppColors.peachText),
  bike('Di chuyển', 'Transport', LucideIcons.carFront, AppColors.sky, AppColors.skyText),
  tour('Tour', 'Tours', LucideIcons.compass, AppColors.tealLight, AppColors.teal),
  pharmacy('Nhà thuốc', 'Pharmacies', LucideIcons.pill, AppColors.redBg, AppColors.red),
  fuel('Trạm xăng', 'Fuel stations', LucideIcons.fuel, AppColors.sand, AppColors.sandText),
  handbook('Cẩm nang', 'Guidebook', LucideIcons.bookOpen, AppColors.sand, AppColors.sandText);

  const ServiceKind(this.label, this.english, this.icon, this.background, this.color);
  final String label;
  final String english;

  /// Tên theo thứ tiếng khách chọn.
  String get title => say(label, english);
  final IconData icon;
  final Color background;
  final Color color;

  /// Tên dùng trước đây. Khách quen gõ từ cũ vào ô tìm vẫn ra đúng nhóm.
  String get formerNames => switch (this) {
        stay => 'Lưu trú',
        eat => 'Food',
        pharmacy => 'Tiệm thuốc tây',
        fuel => 'Cây xăng | Gas stations',
        handbook => 'Handbook',
        _ => '',
      };

  /// Tra theo mã nhóm trong dữ liệu cơ sở (stay, eat, bike, tour, pharmacy, fuel).
  static ServiceKind? of(String category) => values.asNameMap()[category];
}
