import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/data/service_kinds.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/link_card.dart';

// Các lối vào dùng chung ở nhiều trang, để cùng một mục luôn cùng tên và cùng hình.

/// Các câu chuyện của đảo.
LinkRow storiesRow(BuildContext context) => LinkRow(
      LucideIcons.headphones,
      say('Nghe chuyện đảo', 'Island stories, audio guide'),
      () => context.push('/listen'),
      sub: say('Núi lửa, hành tỏi, lính Hoàng Sa', 'Volcanoes, garlic, Hoàng Sa sailors'),
    );

/// Trang Đặc sản.
LinkRow specialtyRow(BuildContext context) => LinkRow(
      LucideIcons.shoppingBasket,
      say('Đặc sản, quà mang về', 'Local food and gifts'),
      () => context.push('/specialties'),
      sub: say('Tỏi, hành tím, rong biển, mẹo mua', 'Garlic, shallots, seaweed, buying tips'),
      color: AppColors.sandText,
      background: AppColors.sand,
    );

/// Trợ lý trả lời câu hỏi.
LinkRow assistantRow(BuildContext context) => LinkRow(
      ServiceKind.assistant.icon,
      say('Hỏi trợ lý Lý Sơn', 'Ask the Lý Sơn assistant'),
      () => context.push('/chat'),
      sub: say('Lịch tàu, chỗ ở, ăn gì, đi đâu', 'Ferries, stays, food and things to do'),
    );
