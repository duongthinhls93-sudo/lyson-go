import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class AppColors {
  static const teal = Color(0xFF00635D);
  static const tealDark = Color(0xFF073B3B);
  static const tealLight = Color(0xFFE3F2EC);
  static const ground = Color(0xFFFAF9F5);
  static const surface = Colors.white;
  static const text = Color(0xFF1A1F1E);

  /// Tên trang và tên lớn bằng phông có chân.
  static const ink = Color(0xFF0B272B);
  static const textSecondary = Color(0xFF3D4543);
  static const muted = Color(0xFF5B6461);
  static const border = Color(0xFFDFE7E2);
  static const borderLight = Color(0xFFEAF0EC);

  /// Viền của nút phụ, đậm hơn viền thẻ để nhận ra là bấm được.
  static const outline = Color(0xFF5B9993);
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

  /// Sao đánh giá: 3,7:1 trên nền trắng, đủ rõ cho hình.
  static const star = Color(0xFFB7791F);
  static const dark = Color(0xFF161B19);

  /// Cảnh báo trên nền hình máy ảnh tối.
  static const scanWarning = Color(0xFFFFB38A);
  // Nền nhạt cho từng mục ở Trang chủ, mỗi mục một màu để nhận ra nhanh.
  static const peach = Color(0xFFFBE9DA);
  static const peachText = Color(0xFFA9481A);
  static const sky = Color(0xFFE0ECF8);
  static const skyText = Color(0xFF285C9E);
  static const sand = Color(0xFFF8E6C9);
  static const sandText = Color(0xFF7A5700);

  /// Thẻ báo tàu ngừng chạy và nhãn "Hết chỗ".
  static const alertBg = Color(0xFFFFF0E1);
  static const alertBorder = Color(0xFFF4DBCB);

  /// Điểm đang chọn trên bản đồ, chấm báo trên chuông.
  static const coral = Color(0xFFD0592F);
  static const mapBg = Color(0xFFCFE6EA);
  static const placeholder = tealLight;

  /// Nền các nút nhỏ nằm trên ảnh.
  static const onPhoto = Color(0xB3073B3B);

  /// Chữ phụ trên nền xanh đậm.
  static const onDark = Color(0xFFC9DEDB);

  // Trang Thuyết minh, thẻ Hộ chiếu: nền xanh đêm, điểm nhấn vàng nắng.
  static const night = [Color(0xFF133C40), Color(0xFF0D363A), Color(0xFF072F31)];
  static const nightLine = Color(0xFF2A4D4F);
  static const passport = Color(0xFF033F3F);
  static const sun = Color(0xFFFFCA7A);
  static const sunText = Color(0xFFF5D198);
  static const cream = sand;
  static const creamChip = Color(0xFFFEF3DA);

  /// Mặt trời trong logo và biểu tượng trợ lý.
  static const sunDot = Color(0xFFEC9846);

  /// Phần sóng âm chưa nghe tới.
  static const waveIdle = Color(0xFF7FA8A3);
  static const peachTitle = Color(0xFF7F2C0E);
  static const peachBody = Color(0xFF7A4A33);
}

/// Khung thẻ dùng chung cho cả app: nền trắng, viền mảnh, góc bo 16.
/// Bóng đổ chỉ dành cho thứ nổi trên nội dung khác, như ô tìm kiếm trên ảnh hay nút trên bản đồ.
class AppCard {
  static const radius = BorderRadius.all(Radius.circular(16));
  static const line = BorderSide(color: AppColors.border);
  static const box = BoxDecoration(
    color: AppColors.surface,
    border: Border.fromBorderSide(line),
    borderRadius: radius,
  );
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
      color: AppColors.teal.withValues(alpha: 0.12),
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

  /// Phông có chân, dùng cho tên trang, tên lớn trên ảnh và trên nền đậm.
  static const displayFamily = 'LySonSerif';

  static TextStyle display(double size, {Color color = AppColors.ink}) =>
      TextStyle(fontFamily: displayFamily, fontSize: size, fontWeight: FontWeight.w700, height: 1.25, color: color);

  static ThemeData get light {
    final base = ThemeData(useMaterial3: true, brightness: Brightness.light, fontFamily: fontFamily);
    return base.copyWith(
      colorScheme: appColorScheme,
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
        // Chữ sát nút quay lại, để mọi trang có tiêu đề thẳng hàng nhau.
        titleSpacing: 4,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.text,
          letterSpacing: -0.3,
        ),
      ),
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) => const Icon(LucideIcons.arrowLeft),
        closeButtonIconBuilder: (_) => const Icon(LucideIcons.x),
      ),
      cardTheme: const CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(side: AppCard.line, borderRadius: AppCard.radius),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.text,
        ),
      ),
      popupMenuTheme: const PopupMenuThemeData(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(side: AppCard.line, borderRadius: AppCard.radius),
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
          minimumSize: const Size(double.infinity, 46),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          side: const BorderSide(color: AppColors.outline),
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
        border: const OutlineInputBorder(borderRadius: AppCard.radius, borderSide: AppCard.line),
        enabledBorder: const OutlineInputBorder(borderRadius: AppCard.radius, borderSide: AppCard.line),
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

/// Bảng màu đầy đủ cho các thành phần có sẵn của Flutter.
/// Là kết quả của ColorScheme.fromSeed(seedColor và primary: AppColors.teal, error: AppColors.red, surface: AppColors.ground),
/// ghi sẵn để app khỏi mang theo phần tính màu. Đổi màu chính thì bài thử later_pages_test.dart báo phải ghi lại.
const appColorScheme = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF00635D),
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFF9DF2E9),
  onPrimaryContainer: Color(0xFF00201E),
  primaryFixed: Color(0xFF9DF2E9),
  primaryFixedDim: Color(0xFF81D5CD),
  onPrimaryFixed: Color(0xFF00201E),
  onPrimaryFixedVariant: Color(0xFF00504B),
  secondary: Color(0xFF4A6360),
  onSecondary: Color(0xFFFFFFFF),
  secondaryContainer: Color(0xFFCCE8E4),
  onSecondaryContainer: Color(0xFF051F1D),
  secondaryFixed: Color(0xFFCCE8E4),
  secondaryFixedDim: Color(0xFFB0CCC8),
  onSecondaryFixed: Color(0xFF051F1D),
  onSecondaryFixedVariant: Color(0xFF324B49),
  tertiary: Color(0xFF47617A),
  onTertiary: Color(0xFFFFFFFF),
  tertiaryContainer: Color(0xFFCFE5FF),
  onTertiaryContainer: Color(0xFF001D33),
  tertiaryFixed: Color(0xFFCFE5FF),
  tertiaryFixedDim: Color(0xFFAFC9E7),
  onTertiaryFixed: Color(0xFF001D33),
  onTertiaryFixedVariant: Color(0xFF2F4962),
  error: Color(0xFFB23A0C),
  onError: Color(0xFFFFFFFF),
  errorContainer: Color(0xFFFFDAD6),
  onErrorContainer: Color(0xFF410002),
  surface: Color(0xFFFAF9F5),
  onSurface: Color(0xFF161D1C),
  surfaceDim: Color(0xFFD5DBD9),
  surfaceBright: Color(0xFFF4FBF9),
  surfaceContainerLowest: Color(0xFFFFFFFF),
  surfaceContainerLow: Color(0xFFEFF5F3),
  surfaceContainer: Color(0xFFE9EFED),
  surfaceContainerHigh: Color(0xFFE3E9E8),
  surfaceContainerHighest: Color(0xFFDDE4E2),
  onSurfaceVariant: Color(0xFF3F4947),
  outline: Color(0xFF6F7977),
  outlineVariant: Color(0xFFBEC9C6),
  shadow: Color(0xFF000000),
  scrim: Color(0xFF000000),
  inverseSurface: Color(0xFF2B3231),
  onInverseSurface: Color(0xFFECF2F0),
  inversePrimary: Color(0xFF81D5CD),
  surfaceTint: Color(0xFF006A64),
  // Hai màu Flutter sắp bỏ, ghi để giống hệt bản tính sẵn.
  // ignore: deprecated_member_use
  surfaceVariant: Color(0xFFDAE5E2),
  // ignore: deprecated_member_use
  background: Color(0xFFF4FBF9),
);
