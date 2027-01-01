import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/app_settings.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/island_chat.dart';
import '../../../core/widgets/link_card.dart';
import '../../listen/data/stories.dart';
import '../../sights/data/sights.dart';

// Các lối vào dùng chung ở nhiều trang, để cùng một mục luôn cùng tên và cùng hình.

/// Bài nghe của mọi điểm đến và các câu chuyện của đảo.
LinkRow storiesRow(BuildContext context) => LinkRow(
      LucideIcons.headphones,
      say('Nghe thuyết minh', 'Audio guide'),
      () => context.push('/listen'),
      sub: say('${sights.length} điểm đến, ${stories.length} câu chuyện của đảo',
          '${sights.length} sights, ${stories.length} island stories'),
    );

/// Trang Đặc sản.
LinkRow specialtyRow(BuildContext context) => LinkRow(
      LucideIcons.gift,
      say('Đặc sản & quà tặng', 'Local gifts'),
      () => context.push('/specialties'),
      sub: say('Tỏi, hành tím, rong biển, mẹo mua', 'Garlic, shallots, seaweed, buying tips'),
      color: AppColors.sandText,
      background: AppColors.sand,
    );

/// Trợ lý trả lời câu hỏi.
LinkRow assistantRow(BuildContext context) => LinkRow(
      null,
      say('Hỏi trợ lý', 'Ask Lý Sơn Go'),
      () => context.push('/chat'),
      art: const IslandChat(size: 22),
      sub: say('Lịch tàu, chỗ ở, ăn gì, đi đâu', 'Ferries, stays, food and things to do'),
    );

/// Ảnh xoay quanh được của điểm đến đầu tiên có ảnh 360°. Null khi chưa có ảnh nào.
LinkRow? panoramaRow(BuildContext context) {
  final sight = featureOn(AppFeature.panorama) ? sights.where((s) => s.panorama != null).firstOrNull : null;
  return sight == null
      ? null
      : LinkRow(
          LucideIcons.rotate3d,
          say('Ảnh toàn cảnh 360°', '360° photo'),
          () => context.push('/sight/${sight.id}/360'),
          sub: say('Nhìn quanh ${sight.shownName}', 'Look around ${sight.shownName}'),
          color: AppColors.skyText,
          background: AppColors.sky,
        );
}
