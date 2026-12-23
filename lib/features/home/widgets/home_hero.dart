import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import '../../../core/widgets/language_switch.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/brand_mark.dart';
import '../../../core/widgets/pressable.dart';
import '../../listen/data/audio_guides.dart' show audioGuideFor, listenFromApp;
import '../../sights/data/sights.dart';
import '../data/home_stage.dart';
import 'weather_chip.dart';

/// Ảnh lớn đầu Trang chủ, ô tìm kiếm nằm đè nửa dưới. Ảnh và tiêu đề đổi theo chặng của khách.
class HomeHero extends StatelessWidget {
  final HomeStage stage;

  /// Trống thì dùng câu chung của chặng.
  final String? title;
  const HomeHero({super.key, this.stage = HomeStage.explore, this.title});

  /// Ảnh thật có ghi nguồn: điểm đến, ảnh thứ mấy, phần ảnh cần giữ lại.
  static (String, int, double) _photo(HomeStage s) => switch (s) {
        HomeStage.explore => ('sight_daobe', 0, 0.9),
        HomeStage.planned => ('sight_chuahang', 2, 0.2),
        HomeStage.onIsland => ('sight_thoiloi', 0, 0),
        HomeStage.leaving => ('sight_toi', 1, 0.5),
        HomeStage.done => ('sight_tovo', 0, 0.3),
      };

  static String _title(HomeStage s) => switch (s) {
        HomeStage.explore => say('Khám phá Lý Sơn', 'Explore Lý Sơn'),
        HomeStage.planned => say('Chuẩn bị ra đảo', 'Get ready to go'),
        HomeStage.onIsland => say('Đang ở Lý Sơn', 'On Lý Sơn'),
        HomeStage.leaving => say('Sắp rời đảo', 'Leaving soon'),
        HomeStage.done => say('Hẹn gặp lại Lý Sơn', 'See you again'),
      };

  static const _searchHalf = 26.0;

  @override
  Widget build(BuildContext context) {
    final (id, index, focus) = _photo(stage);
    final sight = sightById(id)!;
    final photo = sight.photos[index];
    final place = id == 'sight_daobe' ? say('Đảo Bé / An Bình', 'Đảo Bé islet') : sight.shownName.split(' (').first;
    final top = MediaQuery.paddingOf(context).top;
    // Chữ nằm trên ảnh có chỗ giới hạn: phóng to tối đa 1,3 lần.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: _searchHalf),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.tealDark,
                image: DecorationImage(image: AssetImage(photo.asset), fit: BoxFit.cover, alignment: Alignment(0, focus)),
              ),
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xB3073D42), Color(0x59073D42), Color(0xB3073D42)],
                    stops: [0, 0.45, 1],
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, top + 14, 20, _searchHalf + 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          BrandMark(),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Lý Sơn Go',
                              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600, color: Colors.white),
                            ),
                          ),
                          SizedBox(width: 8),
                          WeatherChip(),
                        ],
                      ),
                      const SizedBox(height: 2),
                      const Align(alignment: Alignment.centerRight, child: LanguageSwitch(onPhoto: true)),
                      const SizedBox(height: 6),
                      Pressable(
                        onTap: () => AppLanguage.english && audioGuideFor(id) != null
                            ? context.push('/listen/${sight.id}', extra: listenFromApp)
                            : context.push('/sight/${sight.id}'),
                        label: say('Ảnh ${sight.name}, chụp bởi ${photo.author}. Xem ${sight.name}',
                            'Photo of ${sight.shownName} by ${photo.author}. See ${sight.shownName}'),
                        child: ExcludeSemantics(
                          child: Row(
                            children: [
                              Text(
                                place.toUpperCase(),
                                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, letterSpacing: 1.3, color: Colors.white),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  '${say('Ảnh', 'Photo')}: ${photo.author} · ${photo.shownLicense}',
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.white,
                                    shadows: [Shadow(color: Color(0xCC073D42), blurRadius: 4)],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      // Máy hẹp: thu chữ lại cho vừa một dòng.
                      FittedBox(
                        fit: BoxFit.scaleDown,
                      child: Text(
                        title ?? _title(stage),
                        style: const TextStyle(
                          fontFamily: AppTheme.displayFamily,
                          fontSize: 34,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                          color: Colors.white,
                        ),
                      ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const Positioned(left: 18, right: 18, bottom: 0, child: _SearchBar()),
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
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    const Icon(LucideIcons.search, size: 20, color: AppColors.teal),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        say('Tìm điểm đến, quán ăn, chỗ ở', 'Search places, food, stays'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 14, color: AppColors.muted),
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
            label: say('Quét mã QR để nghe thuyết minh', 'Scan a QR code to listen'),
            child: const SizedBox(
              width: 52,
              height: 52,
              child: Icon(LucideIcons.scanQrCode, size: 21, color: AppColors.teal),
            ),
          ),
        ],
      ),
    );
  }
}
