import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import '../../../core/widgets/fit_text.dart';
import '../../../core/widgets/language_switch.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/brand_mark.dart';
import '../../../core/widgets/pressable.dart';
import 'hero_photos.dart';
import 'weather_chip.dart';

/// Ảnh lớn đầu Trang chủ, tự đổi lần lượt; ô tìm kiếm nằm đè nửa dưới.
class HomeHero extends StatelessWidget {
  const HomeHero({super.key});

  static const _searchHalf = 26.0;

  /// Màn rộng: ảnh bìa trải hết, còn chữ và nội dung cả trang không rộng quá 1160.
  /// Trả về khoảng trống mỗi bên.
  static double sideRoom(BuildContext context) => max(0, (MediaQuery.sizeOf(context).width - 1160) / 2);

  /// Viền tối mờ quanh chữ nhỏ, để đọc được trên cả chỗ ảnh sáng.
  static const _glow = [Shadow(color: Color(0xCC073B3B), blurRadius: 4)];

  @override
  Widget build(BuildContext context) => HeroSlides(builder: _page);

  Widget _page(BuildContext context, HeroPhoto shown, Widget background, Widget control) {
    final sight = shown.sight, photo = shown.photo;
    final extra = sideRoom(context);
    final top = MediaQuery.paddingOf(context).top;
    // Chữ nằm trên ảnh có chỗ giới hạn: phóng to tối đa 1,3 lần.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Stack(
        children: [
          Positioned.fill(bottom: _searchHalf, child: background),
          Padding(
            padding: const EdgeInsets.only(bottom: _searchHalf),
            child: DecoratedBox(
              // Chỉ tối ở chỗ có chữ, để giữa ảnh còn rõ màu nước.
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xBF073B3B), Color(0x33073B3B), Color(0x33073B3B), Color(0xD9073B3B)],
                  stops: [0, 0.3, 0.36, 0.82],
                ),
              ),
              child: Container(
                // Tối thêm bên trái, sau dòng chữ nhỏ; bên phải ảnh vẫn sáng.
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                      colors: [Color(0xA6073B3B), Color(0xA6073B3B), Color(0x00073B3B)], stops: [0, 0.2, 0.8]),
                ),
                padding: EdgeInsets.fromLTRB(extra + 20, top + 10, extra + 20, _searchHalf + 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        BrandMark(),
                        SizedBox(width: 8),
                        Expanded(
                          // Máy hẹp: tên app thu nhỏ lại, hai nút bên phải giữ nguyên cỡ.
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Lý Sơn Go',
                              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600, color: Colors.white),
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        LanguageSwitch(onPhoto: true),
                        SizedBox(width: 6),
                        WeatherChip(),
                      ],
                    ),
                    const SizedBox(height: 44),
                    Pressable(
                      onTap: () => context.push('/sight/${sight.id}'),
                      label: say(
                          'Khám phá Lý Sơn. Ảnh ${sight.shownName}, chụp bởi ${photo.author}. Xem ${sight.shownName}',
                          'Explore Lý Sơn. Photo of ${sight.shownName} by ${photo.author}. See ${sight.shownName}'),
                      child: ExcludeSemantics(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              shown.place,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.3,
                                color: Colors.white,
                                shadows: _glow,
                              ),
                            ),
                            const SizedBox(height: 2),
                            // Máy hẹp: thu chữ lại cho vừa một dòng.
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                say('Khám phá Lý Sơn', 'Explore Lý Sơn'),
                                style: const TextStyle(
                                  fontFamily: AppTheme.displayFamily,
                                  fontSize: 33,
                                  fontWeight: FontWeight.w700,
                                  height: 1.25,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(height: 2),
                            // Luôn một dòng, để đổi ảnh thì trang bên dưới không nhảy. Bên phải chừa chỗ cho dấu chấm.
                            Container(
                              height: MediaQuery.textScalerOf(context).scale(11) * 1.4,
                              padding: const EdgeInsets.only(right: 84),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  '${say('Ảnh', 'Photo')}: ${photo.author} · ${photo.shownLicense}',
                                  style:
                                      const TextStyle(fontSize: 11, height: 1.35, color: Colors.white, shadows: _glow),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(right: extra + 20, bottom: _searchHalf * 2, child: control),
          Positioned(left: extra + 18, right: extra + 18, bottom: 0, child: const _SearchBar()),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: HomeHero._searchHalf * 2,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.cardHover,
      ),
      child: Row(
        children: [
          Expanded(
            child: Pressable(
              onTap: () => context.push('/search'),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                child: Row(
                  children: [
                    const Icon(LucideIcons.search, size: 22, color: AppColors.teal),
                    const SizedBox(width: 12),
                    Expanded(
                      // Thiếu chỗ thì đổi sang câu ngắn, hai nút hai bên giữ nguyên cỡ.
                      child: FitText(
                        say('Tìm điểm đến, quán ăn, chỗ ở', 'Find places, food and stays'),
                        say('Bạn muốn đi đâu?', 'Where to?'),
                        style: const TextStyle(fontSize: 15, color: AppColors.muted),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24, child: VerticalDivider(width: 1, color: AppColors.border)),
          Pressable(
            onTap: () => context.push('/scan'),
            label: say('Quét mã QR để nghe thuyết minh', 'Scan a QR code for the audio guide'),
            child: const SizedBox(
              width: 52,
              height: 52,
              child: Icon(LucideIcons.scanQrCode, size: 23, color: AppColors.teal),
            ),
          ),
        ],
      ),
    );
  }
}
