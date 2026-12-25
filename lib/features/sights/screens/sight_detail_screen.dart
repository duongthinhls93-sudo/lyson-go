import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/services/language.dart';
import '../../../core/services/search_keyword.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/language_switch.dart';
import '../../map/data/map_focus.dart';
import '../../listen/data/audio_guides.dart' show audioGuideFor, listenFromApp;
import '../../listen/data/stories.dart' show storyAbout;
import '../../passport/data/passport.dart' show formatMeters;
import '../../admin/widgets/sight_admin_box.dart';
import '../../booking/data/places.dart';
import '../../booking/widgets/place_facts.dart' show StoredPhoto;
import '../data/nearby_sights.dart';
import '../data/sight_photos.dart';
import '../data/sight_sections.dart';
import '../data/sights.dart';
import '../../../core/widgets/link_card.dart';
import '../../../core/widgets/not_found_view.dart';
import '../../../core/widgets/section_title.dart';

/// Trang chi tiết một điểm đến: ảnh, giới thiệu, thông tin, lưu ý, nguồn.
class SightDetailScreen extends StatefulWidget {
  final String id;
  const SightDetailScreen({super.key, required this.id});

  @override
  State<SightDetailScreen> createState() => _SightDetailScreenState();
}

class _SightDetailScreenState extends State<SightDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => SearchKeyword.clear());
  }

  @override
  Widget build(BuildContext context) =>
      ListenableBuilder(
        listenable: Listenable.merge([AppLanguage.changes, Places.instance]),
        builder: (context, _) => _page(context),
      );

  Widget _page(BuildContext context) {
    final sight = sightById(widget.id);
    if (sight == null) {
      return NotFoundView(message: say('Điểm đến này không còn nữa', 'This place is no longer listed'));
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            // Chưa có ảnh thì để khung thấp, nội dung lên gần hơn.
            expandedHeight: showsPhoto(sight) ? 300 : 170,
            pinned: true,
            backgroundColor: AppColors.teal,
            foregroundColor: Colors.white,
            leading: Padding(
              padding: const EdgeInsets.all(6),
              child: Material(
                color: Colors.white.withValues(alpha: 0.92),
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: say('Quay lại', 'Back'),
                  icon: const Icon(LucideIcons.arrowLeft, color: AppColors.text, size: 20),
                  onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
                ),
              ),
            ),
            actions: const [
              Padding(padding: EdgeInsets.only(right: 14), child: LanguageSwitch(onPhoto: true)),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: showsPhoto(sight)
                  ? _PhotoPager(sight, key: ValueKey(ownPhotoAt(sight)))
                  : _NoPhoto(sight.group.icon, say('Chưa có ảnh', 'No photo yet')),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    sight.shownName,
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: -0.4),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(LucideIcons.mapPin, size: 18, color: AppColors.teal),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          sight.shownArea,
                          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                  if (needsPosition(sight)) ...[
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(LucideIcons.mapPinOff, size: 18, color: AppColors.muted),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            say('Vị trí chính xác đang được xác minh. Hãy hỏi người dân trong thôn.',
                                'The exact position is still being checked. Please ask people in the village.'),
                            style: const TextStyle(fontSize: 13.5, height: 1.4, color: AppColors.muted),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (sight.heritage != null || sight.bestTime != null) ...[
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (sight.shownHeritage case final h?)
                          _Tag(LucideIcons.award, h, color: AppColors.gold, background: AppColors.goldBg),
                        if (sight.shownBestTime case final t?) _Tag(LucideIcons.clock, say('Nên đến: $t', 'Best time: $t')),
                      ],
                    ),
                  ],
                  if (sight.shownNotice case final n?) ...[
                    const SizedBox(height: 14),
                    _Notice(n),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    sight.shownIntro,
                    style: const TextStyle(fontSize: 15, height: 1.6, color: AppColors.text),
                  ),
                  if (audioGuideFor(sight.id) case final guide?) ...[
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () => context.push('/listen/${sight.id}', extra: listenFromApp),
                      icon: const Icon(LucideIcons.headphones, size: 20),
                      label: Text(say('Nghe thuyết minh (${guide.length})', 'Audio guide (${guide.length})')),
                      style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
                    ),
                  ],
                  if (sightPoint(sight) != null) ...[
                    SizedBox(height: audioGuideFor(sight.id) == null ? 20 : 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          MapFocus.pointId.value = sight.id;
                          context.go('/map');
                        },
                        icon: const Icon(LucideIcons.map, size: 18),
                        label: Text(say('Xem trên bản đồ', 'Show on map')),
                        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                      ),
                    ),
                  ],
                  SightAdminBox(sight),
                  if (_links(context, sight) case final rows when rows.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    LinkCard(rows),
                  ],
                  if (sight.facts.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _Section(title: say('Thông tin nhanh', 'Quick facts'), icon: LucideIcons.info, items: sight.shownFacts),
                  ],
                  for (final s in sight.sections) _Reading(s),
                  if (sight.tips.isNotEmpty) ...[
                    const SizedBox(height: 26),
                    _Section(title: say('Lưu ý khi đến', 'Before you go'), icon: LucideIcons.lightbulb, items: sight.shownTips),
                  ],
                  if (nearbySights(sight) case final near when near.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    SectionTitle(near.first.$2 == null
                        ? say('Các điểm cùng nhóm', 'More like this')
                        : say('Điểm gần đây', 'Nearby places')),
                    if (near.first.$2 != null)
                      Text(say('Khoảng cách tính theo đường chim bay', 'Straight-line distance'),
                          style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted)),
                    const SizedBox(height: 10),
                    LinkCard([
                      for (final (s, meters) in near)
                        LinkRow(
                          s.group.icon,
                          s.shownName,
                          () => context.push('/sight/${s.id}'),
                          sub: [if (meters != null) formatMeters(meters), s.shownSub].join(' · '),
                        ),
                    ]),
                  ],
                  const SizedBox(height: 24),
                  _Credits(sight: sight),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Lối sang phần khác của app có liên quan tới điểm này.
List<LinkRow> _links(BuildContext context, Sight sight) => [
      if (storyAbout(sight.id) case final story?)
        LinkRow(
          LucideIcons.bookOpen,
          say(story.title, audioGuideFor(story.id)?.english.title ?? story.title),
          () => context.push('/listen/${story.id}', extra: listenFromApp),
          sub: say('Nghe câu chuyện của đảo', 'Listen to an island story'),
        ),
      if (sight.id == 'sight_toi')
        LinkRow(
          LucideIcons.shoppingBasket,
          say('Cách chọn mua tỏi, đặc sản', 'How to buy garlic and specialties'),
          () => context.push('/specialties'),
        ),
    ];

class _Tag extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color, background;
  const _Tag(this.icon, this.text, {this.color = AppColors.tealDark, this.background = AppColors.tealLight});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(12)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(text,
                  style: TextStyle(fontSize: 13, height: 1.35, fontWeight: FontWeight.w600, color: color)),
            ),
          ],
        ),
      );
}

/// Cảnh báo an toàn hoặc tạm đóng, đặt trước phần giới thiệu để khách không bỏ sót.
class _Notice extends StatelessWidget {
  final String text;
  const _Notice(this.text);

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.alertBg,
          border: Border.all(color: AppColors.alertBorder),
          borderRadius: AppCard.radius,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(LucideIcons.triangleAlert, size: 20, color: AppColors.red),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(say('Cần biết trước khi đến', 'Current notice'),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.redText)),
                  const SizedBox(height: 3),
                  Text(text, style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.text)),
                ],
              ),
            ),
          ],
        ),
      );
}

/// Ảnh do quản trị đưa lên thì ghi tên app, không ghi tên người.
const _ownCredit = 'Lý Sơn Go';

class _PhotoPager extends StatefulWidget {
  final Sight sight;
  const _PhotoPager(this.sight, {super.key});

  @override
  State<_PhotoPager> createState() => _PhotoPagerState();
}

class _PhotoPagerState extends State<_PhotoPager> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final sight = widget.sight;
    // Ảnh chủ app tự chụp (null trong danh sách) đứng trước ảnh lấy trên mạng.
    final photos = <SightPhoto?>[if (ownPhotoAt(sight) != null) null, ...sight.photos];
    final shown = photos[_index];
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          itemCount: photos.length,
          onPageChanged: (i) => setState(() => _index = i),
          itemBuilder: (_, i) => switch (photos[i]) {
            null => StoredPhoto(sight.id, sight.shownName, empty: _NoPhoto(sight.group.icon)),
            final p => Image.asset(
                p.asset,
                fit: BoxFit.cover,
                semanticLabel: [
                  say('Ảnh ${i + 1} trên ${photos.length}', 'Photo ${i + 1} of ${photos.length}'),
                  if (p.shownCaption case final c?) c,
                ].join('. '),
                errorBuilder: (_, __, ___) => _NoPhoto(sight.group.icon),
              ),
          },
        ),
        // Làm tối nhẹ phía trên để nút quay lại luôn rõ.
        const IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.center,
                colors: [Color(0x55000000), Color(0x00000000)],
              ),
            ),
          ),
        ),
        Positioned(
          left: 12,
          right: photos.length > 1 ? 24 + photos.length * 12 : 12,
          bottom: 12,
          child: IgnorePointer(
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  [
                    if (shown?.shownCaption case final c?) c,
                    say('Ảnh: ${shown?.author ?? _ownCredit}', 'Photo: ${shown?.author ?? _ownCredit}'),
                  ].join('\n'),
                  style: const TextStyle(fontSize: 11.5, height: 1.4, color: Colors.white),
                ),
              ),
            ),
          ),
        ),
        if (photos.length > 1)
          Positioned(
            right: 12,
            bottom: 14,
            child: IgnorePointer(
              child: Row(
                children: [
                  for (var i = 0; i < photos.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(left: 5),
                      width: i == _index ? 18 : 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: i == _index ? 1 : 0.6),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _NoPhoto extends StatelessWidget {
  final IconData icon;

  /// Bỏ trống khi ảnh đang tải.
  final String text;
  const _NoPhoto(this.icon, [this.text = '']);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.tealLight,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 44, color: AppColors.teal),
          if (text.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(text, style: const TextStyle(fontSize: 14, color: AppColors.tealDark)),
          ],
        ],
      ),
    );
  }
}

/// Một mục đọc thêm: tiêu đề và vài đoạn ngắn, không đóng khung để đọc liền mạch.
class _Reading extends StatelessWidget {
  final SightSection section;
  const _Reading(this.section);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(color: AppColors.tealLight, borderRadius: BorderRadius.circular(11)),
                    child: Icon(section.topic.icon, size: 18, color: AppColors.teal),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(section.topic.title,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.2)),
                  ),
                ],
              ),
            ),
            for (final p in section.shownParagraphs)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(p, style: const TextStyle(fontSize: 15, height: 1.6, color: AppColors.text)),
              ),
          ],
        ),
      );
}

class _Section extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<String> items;
  const _Section({required this.title, required this.icon, required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: AppCard.box,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: AppColors.teal),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 10),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 8, right: 10),
                    child: SizedBox(
                      width: 5,
                      height: 5,
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: AppColors.teal, shape: BoxShape.circle),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(item, style: const TextStyle(fontSize: 14, height: 1.55, color: AppColors.text)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Tên tác giả, giấy phép ảnh và nguồn thông tin (bắt buộc với ảnh CC BY / CC BY-SA).
class _Credits extends StatelessWidget {
  final Sight sight;
  const _Credits({required this.sight});

  Future<void> _open(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final own = ownPhotoAt(sight) == null ? 0 : 1;
    const muted = TextStyle(fontSize: 13, height: 1.5, color: AppColors.textSecondary);
    const link = TextStyle(
      fontSize: 13,
      height: 1.5,
      color: AppColors.teal,
      decoration: TextDecoration.underline,
      decorationColor: AppColors.teal,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(say('Nguồn ảnh và thông tin', 'Photo and information sources'),
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        if (own == 1)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text('${say('Ảnh', 'Photo')} 1: $_ownCredit', style: muted),
          ),
        for (var i = 0; i < sight.photos.length; i++)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('${say('Ảnh', 'Photo')} ${i + 1 + own}: ${sight.photos[i].author} · ', style: muted),
                _LinkText(sight.photos[i].shownLicense, style: link, onTap: () => _open(sight.photos[i].licenseUrl)),
                const Text(' · ', style: muted),
                _LinkText('Wikimedia Commons', style: link, onTap: () => _open(sight.photos[i].sourceUrl)),
              ],
            ),
          ),
        for (final s in sight.allSources)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: _LinkText(s.shownTitle, style: link, onTap: () => _open(s.url)),
          ),
        const SizedBox(height: 8),
        Text(
          say('Nội dung được tổng hợp từ các nguồn trên và có thể chưa cập nhật.',
              'This page is based on the sources above and may be out of date.'),
          style: const TextStyle(fontSize: 12, height: 1.5, color: AppColors.muted),
        ),
      ],
    );
  }
}

class _LinkText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final VoidCallback onTap;
  const _LinkText(this.text, {required this.style, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      link: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(text, style: style),
        ),
      ),
    );
  }
}
