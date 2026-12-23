import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/offline/offline_card.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/section_title.dart';
import '../../sights/data/sights.dart';
import '../data/audio_guides.dart';
import '../data/stories.dart';
import '../../../core/widgets/home_leading.dart';

/// Danh sách bài thuyết minh, kèm nút quét mã QR.
class ListenListScreen extends StatelessWidget {
  const ListenListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(valueListenable: GuideVoice.chosen, builder: (context, _, __) => _page(context));
  }

  Widget _page(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: homeLeading(context), title: Text(say('Nghe thuyết minh', 'Audio guide'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoicePill(
                label: 'Tiếng Việt',
                selected: !GuideVoice.inEnglish,
                onTap: () => AppLanguage.useEnglish(false),
              ),
              ChoicePill(label: 'English', selected: GuideVoice.inEnglish, onTap: () => AppLanguage.useEnglish(true)),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            say(
              'Đến điểm tham quan có bảng Lý Sơn Go, bạn bấm nút dưới đây và quét mã để nghe. '
                  'Bạn cũng có thể chọn bài trong danh sách.',
              'At a sight with a Lý Sơn Go sign, tap the button below and scan the code to listen. '
                  'You can also pick a guide from the list.',
            ),
            style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => context.push('/scan'),
            icon: const Icon(LucideIcons.scanQrCode, size: 20),
            label: Text(say('Quét mã QR', 'Scan QR code')),
          ),
          const OfflineCard(),
          const SizedBox(height: 20),
          SectionTitle(say('Điểm tham quan', 'Sights')),
          const SizedBox(height: 12),
          for (final g in audioGuides)
            if (sightById(g.sightId) case final sight?)
              _GuideRow(guide: g, title: sight.name, sub: sight.sub, thumb: sight.thumb),
          const SizedBox(height: 12),
          SectionTitle(say('Câu chuyện của đảo', 'Island stories')),
          const SizedBox(height: 4),
          Text(
            say('Nghe ở đâu cũng được, hợp lúc ngồi tàu hoặc buổi tối.',
                'Listen anywhere, for example on the ferry or in the evening.'),
            style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted),
          ),
          const SizedBox(height: 12),
          for (final s in stories)
            if (audioGuideFor(s.id) case final g?) _GuideRow(guide: g, title: s.title, sub: s.sub, icon: s.icon),
        ],
      ),
    );
  }
}

class _GuideRow extends StatelessWidget {
  final AudioGuide guide;
  final String title;
  final String sub;
  final String? thumb;
  final IconData icon;
  const _GuideRow({
    required this.guide,
    required this.title,
    required this.sub,
    this.thumb,
    this.icon = LucideIcons.headphones,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Pressable(
        onTap: () => context.push('/listen/${guide.sightId}', extra: listenFromApp),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: AppShadows.soft,
          ),
          child: Row(
            children: [
              if (thumb == null)
                IconTile(icon, size: 64)
              else
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child:
                      Image.asset(thumb!, width: 64, height: 64, fit: BoxFit.cover, excludeFromSemantics: true),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(GuideVoice.inEnglish ? guide.english.title : title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(
                      '${GuideVoice.inEnglish ? guide.english.sub : sub} · ${guide.length}',
                      style: const TextStyle(fontSize: 13, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(LucideIcons.circlePlay, color: AppColors.teal, size: 30),
            ],
          ),
        ),
      ),
    );
  }
}
