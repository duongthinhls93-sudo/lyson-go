import 'package:flutter/material.dart';

class AppColors {
  static const teal = Color(0xFF006E6F);
  static const tealDark = Color(0xFF073D42);
  static const tealLight = Color(0xFFDDF1EC);
  static const ground = Color(0xFFF7F8F3);
  static const surface = Colors.white;
  static const text = Color(0xFF1A1F1E);
  static const textSecondary = Color(0xFF3D4543);
  static const muted = Color(0xFF5B6461);
  static const border = Color(0xFFDFE7E2);
  static const borderLight = Color(0xFFEAF0EC);
  static const green = Color(0xFF2F7D4F);
  static const greenBg = Color(0xFFE6F2EA);
  static const greenText = Color(0xFF3E5246);
  static const greenDark = Color(0xFF1F5C38);
  static const red = Color(0xFFB23A0C);
  static const redBg = Color(0xFFFCE9E0);
  static const redText = Color(0xFF8A2C08);
  static const redBody = Color(0xFF6B3A26);
  static const amber = Color(0xFF9A3D00);
  static const amberBg = Color(0xFFFFF3E0);
  static const amberBody = Color(0xFF6D4C00);
  static const gold = Color(0xFF5E4E1E);
  static const goldBg = Color(0xFFF1E7C8);
  static const dark = Color(0xFF161B19);

  /// Cảnh báo trên nền hình máy ảnh tối.
  static const scanWarning = Color(0xFFFFB38A);
  // Nền nhạt cho từng mục ở Trang chủ, mỗi mục một màu để nhận ra nhanh.
  static const peach = Color(0xFFFBE9DA);
  static const peachText = Color(0xFFA9481A);
  static const sky = Color(0xFFE0ECF8);
  static const skyText = Color(0xFF285C9E);
  static const sand = Color(0xFFF4EFD5);
  static const sandText = Color(0xFF7A5700);

  /// Thẻ báo tàu ngừng chạy và nhãn "Hết chỗ".
  static const alertBg = Color(0xFFFFF0E1);
  static const alertBorder = Color(0xFFF4DBCB);

  /// Điểm đang chọn trên bản đồ, chấm báo trên chuông.
  static const coral = Color(0xFFD0592F);
  static const mapBg = Color(0xFFCFE6EA);
  static const placeholder = Color(0xFFDDF1EC);
}

class AppShadows {
  static final card = [
    BoxShadow(
      color: const Color(0xFF1C2321).withValues(alpha: 0.04),
      blurRadius: 12,
      offset: const Offset(0, 2),
    ),
    BoxShadow(
      color: const Color(0xFF1C2321).withValues(alpha: 0.02),
      blurRadius: 4,
      offset: const Offset(0, 1),
    ),
  ];
  static final cardHover = [
    BoxShadow(
      color: const Color(0xFF1C2321).withValues(alpha: 0.08),
      blurRadius: 20,
      offset: const Offset(0, 4),
    ),
    BoxShadow(
      color: const Color(0xFF1C2321).withValues(alpha: 0.03),
      blurRadius: 6,
      offset: const Offset(0, 2),
    ),
  ];
  static final soft = [
    BoxShadow(
      color: const Color(0xFF1C2321).withValues(alpha: 0.03),
      blurRadius: 8,
      offset: const Offset(0, 1),
    ),
  ];
  static final elevated = [
    BoxShadow(
      color: const Color(0xFF006E6F).withValues(alpha: 0.12),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
    BoxShadow(
      color: const Color(0xFF1C2321).withValues(alpha: 0.04),
      blurRadius: 4,
      offset: const Offset(0, 1),
    ),
  ];
  static final nav = [
    BoxShadow(
      color: const Color(0xFF1C2321).withValues(alpha: 0.06),
      blurRadius: 20,
      offset: const Offset(0, -4),
    ),
  ];
}

class AppTheme {
  static const fontFamily = 'BeVietnamPro';

  /// Phông có chân, chỉ dùng cho tên lớn trên ảnh ở Trang chủ.
  static const displayFamily = 'LySonSerif';

  static ThemeData get light {
    final base = ThemeData(useMaterial3: true, brightness: Brightness.light, fontFamily: fontFamily);
    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.teal,
        primary: AppColors.teal,
        error: AppColors.red,
        brightness: Brightness.light,
        surface: AppColors.ground,
      ),
      scaffoldBackgroundColor: AppColors.ground,
      textTheme: base.textTheme.apply(
        fontFamily: fontFamily,
        bodyColor: AppColors.text,
        displayColor: AppColors.text,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.ground,
        foregroundColor: AppColors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.text,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.teal,
          foregroundColor: Colors.white,
          iconColor: Colors.white,
          minimumSize: const Size(double.infinity, 52),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.teal,
          minimumSize: const Size(double.infinity, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          side: const BorderSide(color: AppColors.teal, width: 1.5),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.teal,
          textStyle: const TextStyle(fontFamily: fontFamily, fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      tabBarTheme: const TabBarThemeData(
        labelStyle: TextStyle(fontFamily: fontFamily, fontSize: 14, fontWeight: FontWeight.w600),
        unselectedLabelStyle: TextStyle(fontFamily: fontFamily, fontSize: 14, fontWeight: FontWeight.w500),
      ),
      dividerColor: AppColors.borderLight,
    );
  }
}
