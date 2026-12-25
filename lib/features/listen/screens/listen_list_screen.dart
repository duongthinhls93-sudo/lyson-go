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
import '../../passport/data/passport.dart';
import '../../sights/data/sight_photos.dart';
import '../../sights/data/sights.dart';
import '../../sights/widgets/sight_thumb.dart';
import '../data/audio_guides.dart';
import '../data/stories.dart';
import '../../../core/widgets/home_leading.dart';

/// Danh sách bài thuyết minh theo nhóm điểm đến, kèm nút quét mã QR.
class ListenListScreen extends StatefulWidget {
  const ListenListScreen({super.key});

  @override
  State<ListenListScreen> createState() => _ListenListScreenState();
}

class _ListenListScreenState extends State<ListenListScreen> {
  /// Đang xem: null là tất cả, một [SightGroup], hoặc [_stories].
  Object? _shown;
  static const _stories = 'stories';

  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: Listenable.merge([GuideVoice.chosen, Passport.instance]), builder: (context, _) => _page(context));

  Widget _page(BuildContext context) {
    const side = EdgeInsets.symmetric(horizontal: 20);
    final storiesTitle = say('Câu chuyện của đảo', 'Island stories');
    final filters = [
      (null, say('Tất cả (${audioGuides.length})', 'All (${audioGuides.length})')),
      for (final g in SightGroup.values) (g, '${g.title} (${_in(g).length})'),
      (_stories, '$storiesTitle (${stories.length})'),
    ];
    return Scaffold(
      appBar: AppBar(leading: homeLeading(context), title: Text(say('Nghe thuyết minh', 'Audio guide'))),
      body: ListView(
        padding: const EdgeInsets.only(top: 8, bottom: 32),
        children: [
          Padding(
            padding: side,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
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
                    ChoicePill(
                        label: 'English', selected: GuideVoice.inEnglish, onTap: () => AppLanguage.useEnglish(true)),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  say(
                    'Mỗi điểm đến trên đảo có một bài nghe khoảng một phút. Bạn chọn bài bên dưới. '
                        'Nếu tại điểm có bảng Lý Sơn Go, bạn quét mã trên bảng để nghe ngay.',
                    'Every sight on the island has an audio guide of about a minute and a half. Pick one below. '
                        'If you see a Lý Sơn Go sign at the sight, scan its code to listen at once.',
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
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: side,
            child: Row(
              spacing: 8,
              children: [
                for (final (value, label) in filters)
                  ChoicePill(label: label, selected: _shown == value, onTap: () => setState(() => _shown = value)),
              ],
            ),
          ),
          for (final g in SightGroup.values)
            if (_shown == null || _shown == g)
              Padding(
                padding: side,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _header(g.icon, g.title),
                    for (final (sight, guide) in _in(g))
                      _GuideRow(
                        guide: guide,
                        title: sight.name,
                        sub: sight.sub,
                        icon: g.icon,
                        photo: showsPhoto(sight) ? SightThumb(sight) : null,
                      ),
                  ],
                ),
              ),
          if (_shown == null || _shown == _stories)
            Padding(
              padding: side,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _header(LucideIcons.bookOpen, storiesTitle),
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
            ),
        ],
      ),
    );
  }

  static Widget _header(IconData icon, String title) => Padding(
        padding: const EdgeInsets.only(top: 22, bottom: 12),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.teal),
            const SizedBox(width: 8),
            Expanded(child: SectionTitle(title)),
          ],
        ),
      );

  static List<(Sight, AudioGuide)> _in(SightGroup group) => [
        for (final s in sights)
          if (s.group == group)
            if (audioGuideFor(s.id) case final guide?) (s, guide),
      ];
}

class _GuideRow extends StatelessWidget {
  final AudioGuide guide;
  final String title;
  final String sub;
  final IconData icon;

  /// Ảnh đại diện, không có thì hiện [icon].
  final Widget? photo;
  const _GuideRow({required this.guide, required this.title, required this.sub, required this.icon, this.photo});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Pressable(
        onTap: () => context.push('/listen/${guide.sightId}', extra: listenFromApp),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: AppCard.box,
          child: Row(
            children: [
              if (photo case final photo?)
                ClipRRect(borderRadius: BorderRadius.circular(14), child: SizedBox.square(dimension: 64, child: photo))
              else
                IconTile(icon, size: 64),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(say(title, guide.english.title),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(
                      [
                        say(sub, guide.english.sub),
                        guide.length,
                        if (Passport.instance.heard.contains(guide.sightId)) say('đã nghe', 'played'),
                      ].join(' · '),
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
