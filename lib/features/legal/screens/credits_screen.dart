import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/home_leading.dart';
import '../../../core/widgets/link_card.dart';
import '../../../core/widgets/section_title.dart';
import '../../listen/data/audio_guides.dart' show audioGuideFor;
import '../../listen/data/stories.dart';
import '../../sights/data/sights.dart';

/// Nơi duy nhất ghi tác giả, giấy phép ảnh và nguồn dữ liệu, để cạnh từng ảnh không phải có chữ.
/// Giấy phép CC BY và CC BY-SA bắt buộc ghi đủ, nên thêm ảnh hay nguồn mới thì phải hiện ở đây.
class CreditsScreen extends StatelessWidget {
  /// Mở từ trang một điểm đến hoặc một bài nghe: phần của nơi đó đứng đầu. Để trống thì chỉ có danh sách chung.
  final String? of;
  const CreditsScreen({super.key, this.of});

  @override
  Widget build(BuildContext context) {
    final sight = of == null ? null : sightById(of!), story = of == null ? null : storyById(of!);
    final sources = sight?.sources ?? story?.sources;
    return Scaffold(
      appBar: AppBar(
        leading: homeLeading(context, to: '/account'),
        title: Text(say('Nguồn ảnh và bản quyền', 'Photo and data credits')),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 40),
              children: [
                if (sources != null) ...[
                  SectionTitle(sight?.shownName ?? _titleOf(story!)),
                  const SizedBox(height: 10),
                  _Card([
                    if (sight != null) ..._photosOf(sight),
                    for (final s in sources) _Credit(s.shownTitle, links: [if (!s.isBook) (_openSource, s.url)]),
                  ]),
                  const SizedBox(height: 8),
                  Text(
                    say('Bài viết dựa theo các nguồn trên và có thể chưa cập nhật.',
                        'The article is based on the sources above and may be out of date.'),
                    style: _muted,
                  ),
                  const SizedBox(height: 24),
                ],
                SectionTitle(say('Ảnh điểm đến', 'Sight photos')),
                const SizedBox(height: 6),
                Text(
                  say('Cảm ơn những người đã chụp và cho dùng ảnh. Ảnh trong app đã thu nhỏ và có thể bị cắt bớt khi hiện.',
                      'Thank you to everyone who took and shared these photos. In the app they are made smaller and may be cropped.'),
                  style: _muted,
                ),
                const SizedBox(height: 10),
                _Card([for (final s in sights) ..._photosOf(s)]),
                const SizedBox(height: 10),
                Text(
                  say('Ảnh của nhà nghỉ, quán ăn và dịch vụ do chủ cơ sở gửi. Ảnh điểm đến không có trong danh sách này là của Lý Sơn Go.',
                      'Photos of stays, restaurants and services come from their owners. Sight photos not listed here belong to Lý Sơn Go.'),
                  style: _muted,
                ),
                const SizedBox(height: 24),
                SectionTitle(say('Bản đồ và thời tiết', 'Map and weather')),
                const SizedBox(height: 10),
                _Card([
                  _Credit(
                    '© OpenStreetMap contributors',
                    text:
                        say('Đường đi, bờ biển và địa điểm. Giấy phép ODbL.', 'Roads, coast and places. ODbL license.'),
                    links: [(_openLicense, 'https://www.openstreetmap.org/copyright')],
                  ),
                  _Credit(
                    'Overture Maps Foundation',
                    text: say('Dữ liệu đường và nhà.', 'Road and building data.'),
                    links: [(_openSource, 'https://docs.overturemaps.org/attribution/')],
                  ),
                  _Credit(
                    'Google Open Buildings',
                    text: say('Hình nhà trên bản đồ. Giấy phép CC BY 4.0.', 'Building shapes. CC BY 4.0 license.'),
                    links: [(_openSource, 'https://sites.research.google/gr/open-buildings/')],
                  ),
                  _Credit(
                    'Open-Meteo',
                    text: say('Dự báo thời tiết và sóng, số liệu của ECMWF, DWD và NOAA. Giấy phép CC BY 4.0.',
                        'Weather and wave forecast, with data from ECMWF, DWD and NOAA. CC BY 4.0 license.'),
                    links: [(_openSource, 'https://open-meteo.com/')],
                  ),
                ]),
                const SizedBox(height: 24),
                SectionTitle(say('Giọng đọc, chữ và phần mềm', 'Voices, fonts and software')),
                const SizedBox(height: 10),
                _Card([
                  _Credit(
                    'VieNeu-TTS',
                    text: say('Giọng đọc tiếng Việt do máy tạo. Tác giả: Phạm Nguyễn Ngọc Bảo. Giấy phép Apache 2.0.',
                        'Vietnamese computer voice by Phạm Nguyễn Ngọc Bảo. Apache 2.0 license.'),
                    links: [(_openLicense, _apache)],
                  ),
                  _Credit(
                    'Kokoro-82M',
                    text: say('Giọng đọc tiếng Anh do máy tạo. Tác giả: hexgrad. Giấy phép Apache 2.0.',
                        'English computer voice by hexgrad. Apache 2.0 license.'),
                    links: [(_openLicense, _apache)],
                  ),
                  _Credit(
                    'Be Vietnam Pro, LySonSerif',
                    text: say('LySonSerif làm từ phông Lora. Giấy phép SIL OFL 1.1.',
                        'LySonSerif is based on Lora. SIL OFL 1.1 license.'),
                    links: [(_openLicense, 'https://openfontlicense.org/')],
                  ),
                  _Credit(
                    'Lucide',
                    text: say('Các biểu tượng. Giấy phép ISC.', 'Icons. ISC license.'),
                    links: [(_openLicense, 'https://lucide.dev/license')],
                  ),
                ]),
                const SizedBox(height: 10),
                LinkCard(plain: true, [
                  LinkRow(
                    LucideIcons.fileCode,
                    say('Giấy phép phần mềm', 'Software licenses'),
                    () => showLicensePage(context: context, applicationName: 'Lý Sơn Go'),
                    sub: say('Các phần mềm mở app đang dùng', 'Open source software in this app'),
                  ),
                ]),
                const SizedBox(height: 24),
                SectionTitle(say('Nguồn bài viết', 'Article sources')),
                const SizedBox(height: 10),
                _Articles([
                  for (final s in sights)
                    if (s.sources.isNotEmpty) (s.shownName, s.sources),
                  for (final s in stories) (_titleOf(s), s.sources),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

const _apache = 'https://www.apache.org/licenses/LICENSE-2.0';
const _muted = TextStyle(fontSize: 13, height: 1.5, color: AppColors.textSecondary);

String _titleOf(Story s) => say(s.title, audioGuideFor(s.id)?.english.title ?? s.title);

String get _openLicense => say('Xem giấy phép', 'See the license');
String get _openSource => say('Xem nguồn', 'See the source');

Iterable<Widget> _photosOf(Sight s) => [
      for (final p in s.photos)
        _Credit(
          s.shownName,
          asset: p.asset,
          text: [if (p.shownCaption case final c?) c, '${say('Tác giả', 'By')}: ${p.author}'].join('\n'),
          links: [
            (p.shownLicense, p.licenseUrl),
            (say('Ảnh gốc', 'Original'), p.sourceUrl),
          ],
        ),
      if (s.panorama case final p?)
        _Credit(
          say('${s.shownName}, ảnh 360°', '${s.shownName}, 360° photo'),
          text: '${p.shownFrom}\n${say('Tác giả', 'By')}: ${p.author}',
        ),
    ];

/// Các mục xếp trong một thẻ, cách nhau bằng đường kẻ mảnh.
class _Card extends StatelessWidget {
  final List<Widget> children;
  const _Card(this.children);

  @override
  Widget build(BuildContext context) => Container(
        decoration: AppCard.box,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, c) in children.indexed) ...[
              if (i > 0) const Divider(height: 1, indent: 14, endIndent: 14, color: AppColors.borderLight),
              c,
            ],
          ],
        ),
      );
}

/// Một ảnh hoặc một nguồn: tên, người làm ra và đường dẫn.
class _Credit extends StatelessWidget {
  final String title;
  final String? text, asset;
  final List<(String, String)> links;
  const _Credit(this.title, {this.text, this.asset, this.links = const []});

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(14, 12, 14, links.isEmpty ? 12 : 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (asset case final a?) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(a,
                    width: 64, height: 64, cacheWidth: 192, fit: BoxFit.cover, excludeFromSemantics: true),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 15, height: 1.4, fontWeight: FontWeight.w600)),
                  if (text case final t?) Text(t, style: _muted),
                  if (links.isNotEmpty)
                    Wrap(spacing: 18, children: [for (final (name, url) in links) _Link(name, url)]),
                ],
              ),
            ),
          ],
        ),
      );
}

class _Link extends StatelessWidget {
  final String text, url;
  const _Link(this.text, this.url);

  @override
  Widget build(BuildContext context) => Semantics(
        link: true,
        child: InkWell(
          onTap: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Align(
              alignment: Alignment.centerLeft,
              widthFactor: 1,
              heightFactor: 1,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  text,
                  style: const TextStyle(fontSize: 14, height: 1.4, fontWeight: FontWeight.w600, color: AppColors.teal),
                ),
              ),
            ),
          ),
        ),
      );
}

/// Hơn 50 bài nên mỗi bài gập lại, chạm vào mới hiện nguồn.
class _Articles extends StatelessWidget {
  final List<(String, List<SightSource>)> items;
  const _Articles(this.items);

  @override
  Widget build(BuildContext context) => Material(
        color: AppColors.surface,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(side: AppCard.line, borderRadius: AppCard.radius),
        child: Column(
          children: [
            for (final (i, (name, sources)) in items.indexed) ...[
              if (i > 0) const Divider(height: 1, color: AppColors.borderLight),
              ExpansionTile(
                shape: const Border(),
                collapsedShape: const Border(),
                tilePadding: const EdgeInsets.symmetric(horizontal: 14),
                expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                iconColor: AppColors.teal,
                collapsedIconColor: AppColors.muted,
                // Trình đọc màn hình cần biết dòng này bấm được.
                title: Semantics(
                  button: true,
                  child: Text(name, style: const TextStyle(fontSize: 15, height: 1.35, color: AppColors.text)),
                ),
                children: [
                  for (final s in sources) _Credit(s.shownTitle, links: [if (!s.isBook) (_openSource, s.url)]),
                ],
              ),
            ],
          ],
        ),
      );
}
