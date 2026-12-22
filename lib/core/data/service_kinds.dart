import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/app_theme.dart';

/// Tên, biểu tượng và màu của từng mục chức năng.
/// Mọi màn hình lấy từ đây, để cùng một mục luôn cùng tên và cùng hình.
enum ServiceKind {
  ferry('Lịch tàu', LucideIcons.ship, AppColors.tealLight, AppColors.teal),
  stay('Lưu trú', LucideIcons.bedDouble, AppColors.tealLight, AppColors.teal),
  eat('Ăn uống', LucideIcons.utensils, AppColors.peach, AppColors.peachText),
  bike('Di chuyển', LucideIcons.carFront, AppColors.sky, AppColors.skyText),
  tour('Tour', LucideIcons.sailboat, AppColors.tealLight, AppColors.teal),
  handbook('Cẩm nang', LucideIcons.bookOpen, AppColors.sand, AppColors.sandText),
  // Không dùng bong bóng chat: hình đó dành cho nút nhắn Zalo.
  assistant('Hỏi trợ lý', LucideIcons.circleQuestionMark, AppColors.tealLight, AppColors.teal);

  const ServiceKind(this.label, this.icon, this.background, this.color);
  final String label;
  final IconData icon;
  final Color background;
  final Color color;

  /// Tra theo mã nhóm trong dữ liệu cơ sở (stay, eat, bike, tour).
  static ServiceKind? of(String category) => values.asNameMap()[category];
}
