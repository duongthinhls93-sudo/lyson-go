import 'package:flutter/material.dart';

class AppColors {
  static const teal = Color(0xFF0B6E78);
  static const tealDark = Color(0xFF08525A);
  static const tealLight = Color(0xFFD7E9EA);
  static const ground = Color(0xFFF8F6F1);
  static const surface = Colors.white;
  static const text = Color(0xFF1A1F1E);
  static const textSecondary = Color(0xFF3D4543);
  static const muted = Color(0xFF5B6461);
  static const border = Color(0xFFE8E4DB);
  static const borderLight = Color(0xFFF0EDE6);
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
  static const mapBg = Color(0xFFCFE6EA);
  static const placeholder = Color(0xFFD7E9EA);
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
      color: const Color(0xFF0B6E78).withValues(alpha: 0.12),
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
