import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import '../../../core/widgets/language_switch.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/brand_mark.dart';
import '../../../core/widgets/pressable.dart';
import '../../sights/data/sights.dart';
import 'weather_chip.dart';

/// Ảnh lớn đầu Trang chủ, ô tìm kiếm nằm đè nửa dưới.
class HomeHero extends StatelessWidget {
  const HomeHero({super.key});

  static const _searchHalf = 26.0;

  @override
  Widget build(BuildContext context) {
    final sight = sightById('sight_daobe')!;
    final photo = sight.photos.first;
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
                image: DecorationImage(image: AssetImage(photo.asset), fit: BoxFit.cover, alignment: const Alignment(0, 0.9)),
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
                        onTap: () => context.push('/sight/${sight.id}'),
                        label: say('Khám phá Lý Sơn. Ảnh Đảo Bé, chụp bởi ${photo.author}. Xem Đảo Bé',
                            'Explore Lý Sơn. Photo of Đảo Bé by ${photo.author}. See Đảo Bé'),
                        child: ExcludeSemantics(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    say('ĐẢO BÉ / AN BÌNH', 'ĐẢO BÉ ISLET'),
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
                              const SizedBox(height: 4),
                              // Máy hẹp: thu chữ lại cho vừa một dòng.
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  say('Khám phá Lý Sơn', 'Explore Lý Sơn'),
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
