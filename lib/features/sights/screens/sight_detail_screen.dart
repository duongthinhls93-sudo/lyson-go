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
import '../data/sights.dart';
import '../../../core/widgets/not_found_view.dart';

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
      ValueListenableBuilder(valueListenable: AppLanguage.changes, builder: (context, _, __) => _page(context));

  Widget _page(BuildContext context) {
    final sight = sightById(widget.id);
    if (sight == null) {
      return NotFoundView(message: say('Điểm đến này không còn nữa', 'This place is no longer listed'));
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: AppColors.teal,
            foregroundColor: Colors.white,
            leading: Padding(
              padding: const EdgeInsets.all(8),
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
              background: sight.hasPhoto ? _PhotoPager(photos: sight.photos) : const _NoPhoto(),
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
                  if (sight.mapPointId != null) ...[
                    SizedBox(height: audioGuideFor(sight.id) == null ? 20 : 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          MapFocus.pointId.value = sight.mapPointId;
                          context.go('/map');
                        },
                        icon: const Icon(LucideIcons.map, size: 18),
                        label: Text(say('Xem trên bản đồ', 'Show on map')),
                        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                      ),
                    ),
                  ],
                  if (sight.id == 'sight_toi') ...[
                    const SizedBox(height: 20),
                    OutlinedButton.icon(
                      onPressed: () => context.push('/specialties'),
                      icon: const Icon(LucideIcons.shoppingBasket, size: 18),
                      label: Text(say('Cách chọn mua tỏi, đặc sản', 'How to buy garlic and specialties')),
                      style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
                    ),
                  ],
                  if (sight.facts.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _Section(title: say('Thông tin', 'Facts'), icon: LucideIcons.info, items: sight.shownFacts),
                  ],
                  if (sight.tips.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _Section(title: say('Lưu ý khi đến', 'Before you go'), icon: LucideIcons.lightbulb, items: sight.shownTips),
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

class _PhotoPager extends StatefulWidget {
  final List<SightPhoto> photos;
  const _PhotoPager({required this.photos});

  @override
  State<_PhotoPager> createState() => _PhotoPagerState();
}

class _PhotoPagerState extends State<_PhotoPager> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final photos = widget.photos;
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          itemCount: photos.length,
          onPageChanged: (i) => setState(() => _index = i),
          itemBuilder: (_, i) => Image.asset(
            photos[i].asset,
            fit: BoxFit.cover,
            semanticLabel: say('Ảnh ${i + 1} trên ${photos.length}', 'Photo ${i + 1} of ${photos.length}'),
            errorBuilder: (_, __, ___) => const _NoPhoto(),
          ),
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
          bottom: 12,
          child: IgnorePointer(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                say('Ảnh: ${photos[_index].author}', 'Photo: ${photos[_index].author}'),
                style: const TextStyle(fontSize: 11, color: Colors.white),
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
  const _NoPhoto();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.tealLight,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(LucideIcons.image, size: 44, color: AppColors.teal),
          const SizedBox(height: 8),
          Text(say('Chưa có ảnh', 'No photo yet'), style: const TextStyle(fontSize: 14, color: AppColors.tealDark)),
        ],
      ),
    );
  }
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
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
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
        for (var i = 0; i < sight.photos.length; i++)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('${say('Ảnh', 'Photo')} ${i + 1}: ${sight.photos[i].author} · ', style: muted),
                _LinkText(sight.photos[i].shownLicense, style: link, onTap: () => _open(sight.photos[i].licenseUrl)),
                const Text(' · ', style: muted),
                _LinkText('Wikimedia Commons', style: link, onTap: () => _open(sight.photos[i].sourceUrl)),
              ],
            ),
          ),
        for (final s in sight.sources)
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
