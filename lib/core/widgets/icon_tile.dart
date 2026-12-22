import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Biểu tượng trên nền xanh nhạt, một kiểu cho cả app.
class IconTile extends StatelessWidget {
  final IconData icon;
  final double size;
  final Color color;
  final Color background;

  const IconTile(
    this.icon, {
    super.key,
    this.size = 44,
    this.color = AppColors.teal,
    this.background = AppColors.tealLight,
  });

  const IconTile.danger(this.icon, {super.key, this.size = 44})
      : color = AppColors.red,
        background = AppColors.redBg;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Icon(icon, size: size * 0.5, color: color),
    );
  }
}
