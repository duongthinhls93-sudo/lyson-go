import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/favorite_button.dart';
import '../../../core/widgets/not_found_view.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/section_title.dart';
import '../../../core/widgets/wave_lines.dart';
import '../../passport/data/passport.dart';
import '../../sights/data/sight_photos.dart';
import '../../sights/data/sights.dart';
import '../../sights/widgets/sight_notice.dart';
import '../../sights/widgets/sight_thumb.dart';
import '../data/audio_guides.dart';
import '../data/stories.dart';
import '../services/guide_audio.dart';
import '../widgets/wave_seek.dart';

/// Trang nghe của một điểm tham quan hoặc một câu chuyện.
///
/// Chỉ phát khi mở từ trong app. Quét mã bằng Máy ảnh của điện thoại sẽ tới đây
/// với [fromApp] là false: hiện lời mời quét trong app, không có âm thanh.
class ListenScreen extends StatelessWidget {
  final String sightId;
  final bool fromApp;
  ListenScreen({required this.sightId, required this.fromApp}) : super(key: ValueKey(sightId));

  final _notice = GlobalKey();

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder(valueListenable: GuideVoice.chosen, builder: (context, _, __) => _page(context));

  Widget _page(BuildContext context) {
    final sight = sightById(sightId);
    final guide = audioGuideFor(sightId);
    final story = storyById(sightId);
    if (guide == null || (sight == null && story == null)) {
      return NotFoundView(message: say('Điểm này chưa có bài nghe', 'There is no audio guide here yet'));
    }
    final vietnamese = sight?.name ?? story!.title;
    final photo = sight?.photos.firstOrNull ?? story?.photo;
    final notice = sight?.shownNotice;
    return Scaffold(
      backgroundColor: AppColors.night.last,
      appBar: AppBar(
        backgroundColor: AppColors.night.first,
        foregroundColor: Colors.white,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        centerTitle: true,
        title: Text(say('Thuyết minh', 'Audio guide'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Colors.white)),
        // Vào thẳng từ mã QR thì không có trang trước để quay lại.
        leading: IconButton(
          tooltip: context.canPop() ? say('Quay lại', 'Back') : say('Về Trang chủ', 'Home'),
          icon: Icon(context.canPop() ? LucideIcons.chevronDown : LucideIcons.house, size: context.canPop() ? 28 : 24),
          onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
        ),
        actions: [
          IconButton(
            tooltip: say('Danh sách bài nghe', 'All audio guides'),
            icon: const Icon(LucideIcons.listMusic),
            onPressed: () => context.push('/listen'),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(
              // Chừa một dải để khách thấy bên dưới còn lời thuyết minh.
              constraints: BoxConstraints(minHeight: math.max(0, box.maxHeight - (fromApp ? 60 : 0))),
              decoration: const BoxDecoration(
                gradient:
                    LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: AppColors.night),
              ),
              padding: const EdgeInsets.fromLTRB(28, 10, 28, 20),
              child: _narrow(Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(child: _cover(context, sight, story, box, title: say(vietnamese, guide.english.title))),
                  if (photo != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      '${say('Ảnh', 'Photo')}: ${photo.author} · ${photo.shownLicense}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 11, color: AppColors.onDark),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Text(
                    'LÝ SƠN   /   ${_kind(sight).toUpperCase()}',
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1.3, color: AppColors.sunText),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(child: _title(say(vietnamese, guide.english.title))),
                      if (sight != null) FavoriteButton(id: sight.id, name: sight.shownName, onDark: true),
                    ],
                  ),
                  if (notice != null)
                    if (fromApp) _noticeLink() else ...[const SizedBox(height: 8), SightNotice(notice)],
                  if (fromApp) ...[
                    const SizedBox(height: 14),
                    _Player(key: ValueKey(sightId), guide: guide, title: vietnamese),
                  ] else
                    ..._invite(context),
                ],
              )),
            ),
            if (fromApp) _words(context, sight, story, guide),
          ]),
        ),
      ),
    );
  }

  /// Cảnh báo của điểm nằm ở phần dưới, nên trên này có một dòng để không ai bỏ sót.
  Widget _noticeLink() => Pressable(
        onTap: () => Scrollable.ensureVisible(_notice.currentContext!, duration: const Duration(milliseconds: 300)),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            children: [
              const Icon(LucideIcons.triangleAlert, size: 18, color: AppColors.scanWarning),
              const SizedBox(width: 8),
              Flexible(
                child: Text(say('Cần biết trước khi đến', 'Current notice'),
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.scanWarning)),
              ),
              const SizedBox(width: 6),
              const Icon(LucideIcons.chevronDown, size: 18, color: AppColors.scanWarning),
            ],
          ),
        ),
      );

  static Widget _narrow(Widget child) =>
      Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 480), child: child));

  /// Dòng nhỏ trên tên. Tên trang đã là Đảo Bé thì không lặp lại.
  static String _kind(Sight? sight) => sight == null
      ? say('Câu chuyện của đảo', 'Island stories')
      : sight.id == 'sight_daobe'
          ? say('Biển đảo', 'Sea and islands')
          : sight.group.title;

  /// Tên dài thì chữ nhỏ lại, để tên không chiếm hết chỗ của nút nghe.
  static Widget _title(String text) => Semantics(
        header: true,
        child: Text(text, style: AppTheme.display(text.length <= 16 ? 32 : text.length <= 30 ? 26 : 22, color: Colors.white)),
      );

  /// Ảnh vuông. Máy thấp, tên dài hoặc có lời báo thì ảnh thấp lại, để nút nghe còn nằm trong màn hình.
  Widget _cover(BuildContext context, Sight? sight, Story? story, BoxConstraints box, {required String title}) {
    final side = math.min(math.min(box.maxWidth, 480.0) - 76, box.maxHeight * 0.42).clamp(170.0, 360.0).toDouble();
    final text = MediaQuery.textScalerOf(context).scale(1);
    // Phần từ mép dưới ảnh tới hết nút nghe, hoặc tới hết nút quét khi mở từ mã QR.
    final below = 260 +
        90 * text +
        (title.length > 16 ? 34 * text : 0) +
        (sight?.notice == null ? 0 : fromApp ? 48 : 150 * text) +
        (fromApp ? 0 : 80);
    final height = (box.maxHeight - below).clamp(96.0, side).toDouble();
    final asset = story?.photo?.asset;
    final empty = Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppColors.passport),
        const WaveLines(),
        Center(child: Icon(sight?.group.icon ?? story?.icon, size: 64, color: AppColors.sunText)),
      ],
    );
    final shown = sight != null ? showsPhoto(sight) : asset != null;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        width: shown ? math.max(height, math.min(side, 220)) : side,
        // Chưa có ảnh thì khung thấp hơn, đỡ một mảng trống lớn.
        height: shown ? height : math.min(height, side * 0.6),
        child: sight != null
            ? SightThumb(sight, large: true, empty: empty)
            : asset == null
                ? empty
                : Image.asset(asset, fit: BoxFit.cover, excludeFromSemantics: true, errorBuilder: (_, __, ___) => empty),
      ),
    );
  }

  /// Lời thuyết minh, lối sang trang khác và nguồn, trên nền sáng bên dưới khung nghe.
  Widget _words(BuildContext context, Sight? sight, Story? story, AudioGuide guide) => Container(
          decoration: const BoxDecoration(
            color: AppColors.ground,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
          child: _narrow(Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (sight?.shownNotice case final notice?) ...[SightNotice(notice, key: _notice), const SizedBox(height: 18)],
              SectionTitle(story == null ? say('Lời thuyết minh', 'Transcript') : say('Lời kể', 'Transcript')),
              const SizedBox(height: 4),
              Text(say(sight?.area ?? story!.sub, guide.english.sub),
                  style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
              const SizedBox(height: 4),
              for (final p in GuideVoice.inEnglish ? guide.english.transcript : guide.transcript)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(p, style: const TextStyle(fontSize: 15, height: 1.6)),
                ),
              const SizedBox(height: 24),
              if (story == null)
                OutlinedButton(
                  onPressed: () => context.push('/sight/$sightId'),
                  child: Text(say('Xem ảnh, lưu ý và nguồn thông tin', 'Photos, tips and sources')),
                )
              else
                ..._aboutStory(context, story),
              const SizedBox(height: 10),
              TextButton(onPressed: () => context.push('/listen'), child: Text(say('Nghe bài khác', 'More guides'))),
              const SizedBox(height: 12),
              Text(
                say(
                  'Giọng đọc do máy tạo, không phải người thật: VieNeu-TTS của Phạm Nguyễn Ngọc Bảo (Apache 2.0). '
                      'Nội dung tổng hợp từ các nguồn ghi ${story == null ? 'ở trang điểm đến' : 'ở trên'} '
                      'và có thể chưa cập nhật.',
                  'This is a computer voice, not a real person: Kokoro-82M by hexgrad (Apache 2.0). '
                      'The text is translated from Vietnamese, based on the sources listed '
                      '${story == null ? 'on the sight page' : 'above'}, and may be out of date.',
                ),
                style: const TextStyle(fontSize: 12, height: 1.5, color: AppColors.muted),
              ),
            ],
          )),
      );

  List<Widget> _aboutStory(BuildContext context, Story story) => [
        for (final id in story.places)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: OutlinedButton.icon(
              onPressed: () => context.push('/sight/$id'),
              icon: const Icon(LucideIcons.mapPin, size: 18),
              label: Text(say('Xem ${sightById(id)!.shownName}', audioGuideFor(id)?.english.title ?? sightById(id)!.shownName)),
            ),
          ),
        const SizedBox(height: 8),
        Text(say('Nguồn', 'Sources'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        for (final s in story.sources.where((s) => s.isBook))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(s.shownTitle, style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted)),
          ),
        for (final s in story.sources.where((s) => !s.isBook))
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => launchUrl(Uri.parse(s.url), mode: LaunchMode.externalApplication),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(44, 44),
                alignment: Alignment.centerLeft,
              ),
              child: Text(s.shownTitle, style: const TextStyle(fontSize: 13, decoration: TextDecoration.underline)),
            ),
          ),
      ];

  List<Widget> _invite(BuildContext context) => [
        const SizedBox(height: 12),
        if (!AppLanguage.english) ...[
          const Text(
            'Bài thuyết minh nghe trong app Lý Sơn Go. Bạn bấm nút dưới đây, rồi đưa mã trên bảng vào khung quét.',
            style: TextStyle(fontSize: 15, height: 1.55, color: Colors.white),
          ),
          const SizedBox(height: 10),
        ],
        const Text(
          'English audio is available. Tap the button below and point your camera at the sign again.',
          style: TextStyle(fontSize: 15, height: 1.55, color: AppColors.onDark),
        ),
        const SizedBox(height: 18),
        ElevatedButton.icon(
          onPressed: () => context.push('/scan'),
          style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.cream, foregroundColor: AppColors.passport, iconColor: AppColors.passport),
          icon: const Icon(LucideIcons.scanQrCode, size: 20),
          label: Text(say('Quét mã để nghe (Scan)', 'Scan to listen')),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: () => context.push(sightById(sightId) == null ? '/listen' : '/sight/$sightId'),
          style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white, side: const BorderSide(color: AppColors.waveIdle)),
          child: Text(sightById(sightId) == null
              ? say('Xem danh sách bài nghe', 'See all audio guides')
              : say('Xem ảnh và thông tin', 'See photos and details')),
        ),
      ];
}

class _Player extends StatefulWidget {
  final AudioGuide guide;
  final String title;
  const _Player({super.key, required this.guide, required this.title});

  @override
  State<_Player> createState() => _PlayerState();
}

class _PlayerState extends State<_Player> {
  /// Bài đang phát. Trang nghe mở trước vẫn nằm bên dưới, nên phải dừng bài cũ
  /// trước khi phát bài mới, nếu không hai giọng nói chồng lên nhau.
  static GuideAudio? _current;

  GuideVoice _voice = GuideVoice.chosen.value;
  late GuideAudio _audio = _open();
  double _speed = 1;

  GuideAudio _open() {
    // Tên bài hiện trên màn hình khoá.
    final title = _voice == GuideVoice.english ? widget.guide.english.title : widget.title;
    final audio = GuideAudio.create(widget.guide.assetFor(_voice), title);
    audio.state.addListener(() {
      if (audio.state.value.status == GuideStatus.ended) _finished();
    });
    return audio;
  }

  void _play() {
    if (_current case final other? when other != _audio) other.pause();
    _current = _audio;
    _audio.play();
  }

  /// Nghe trọn câu chuyện thì tính vào danh hiệu trong Hộ chiếu.
  void _finished() {
    final title = Passport.instance.titleGainedBy(() => Passport.instance.hear(widget.guide.sightId));
    if (title == null || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(say('Bạn vừa đạt danh hiệu "$title".', 'You just earned the title "$title".')),
        action: SnackBarAction(label: say('Xem', 'See'), onPressed: () => context.push('/passport')),
      ),
    );
  }

  /// Đổi giọng: đang nghe thì đọc lại từ đầu bằng giọng mới, đang dừng thì chờ bấm.
  void _changeVoice(GuideVoice voice) {
    if (voice == _voice) return;
    final status = _audio.state.value.status;
    final old = _audio;
    setState(() {
      _voice = voice;
      _drag = null;
      _audio = _open();
    });
    voice.choose();
    if (_speed != 1) _audio.setSpeed(_speed);
    // Khung hình này còn đang nghe trạng thái cũ, dựng xong mới bỏ.
    old.pause();
    if (_current == old) _current = null;
    if (status == GuideStatus.playing || status == GuideStatus.loading) _play();
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  /// Vị trí đang kéo trên thanh trượt; null khi không kéo.
  double? _drag;

  @override
  void initState() {
    super.initState();
    _audio; // tạo ngay để trình duyệt tải trước phần đầu
  }

  @override
  void dispose() {
    if (_current == _audio) _current = null;
    _audio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: _audio.state,
        builder: (context, s, _) {
          final total = s.duration ?? widget.guide.durationFor(_voice);
          final max = total.inMilliseconds.toDouble();
          final value = (_drag ?? s.position.inMilliseconds.toDouble()).clamp(0.0, max);
          final busy = s.status == GuideStatus.loading;
          final playing = s.status == GuideStatus.playing || busy;
          void jump(int seconds) {
            final to = (s.position.inMilliseconds + seconds * 1000).clamp(0, total.inMilliseconds);
            _audio.seek(Duration(milliseconds: to));
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              WaveSeek(
                asset: widget.guide.assetFor(_voice),
                value: value,
                max: max,
                format: (v) => '${formatTime(Duration(milliseconds: v.round()))} ${say('trên', 'of')} ${formatTime(total)}',
                onChanged: (v) => setState(() => _drag = v),
                onChangeEnd: (v) {
                  _audio.seek(Duration(milliseconds: v.round()));
                  setState(() => _drag = null);
                },
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(formatTime(Duration(milliseconds: value.round())), style: _time.copyWith(color: Colors.white)),
                  Text(formatTime(total), style: _time),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _jumpButton(-10, () => jump(-10)),
                  IconButton.filled(
                    tooltip: playing ? say('Tạm dừng', 'Pause') : say('Nghe', 'Play'),
                    iconSize: 32,
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.cream,
                      foregroundColor: AppColors.passport,
                      fixedSize: const Size(68, 68),
                    ),
                    onPressed: playing ? _audio.pause : _play,
                    icon: busy
                        ? const SizedBox(
                            width: 28,
                            height: 28,
                            child: CircularProgressIndicator(strokeWidth: 3, color: AppColors.passport),
                          )
                        : Icon(switch (s.status) {
                            GuideStatus.playing => LucideIcons.pause,
                            GuideStatus.ended => LucideIcons.rotateCcw,
                            _ => LucideIcons.play,
                          }),
                  ),
                  _jumpButton(10, () => jump(10)),
                ],
              ),
              if (s.status == GuideStatus.error) ...[
                const SizedBox(height: 12),
                Text(
                  say(
                    'Chưa phát được bài này. Bạn kiểm tra mạng rồi bấm nghe lại, hoặc đọc lời bên dưới. '
                        'Lần sau, bạn tải sẵn bài về máy ở trang Nghe thuyết minh.',
                    'This audio could not be played. Check your connection and try again, or read the text below. '
                        'Next time, download the guides first on the Audio guide page.',
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14, height: 1.45, color: AppColors.scanWarning),
                ),
              ],
              const SizedBox(height: 20),
              const Divider(height: 1, color: AppColors.nightLine),
              const SizedBox(height: 6),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                children: [
                  _menu(
                    icon: LucideIcons.audioLines,
                    label: _voiceName(_voice),
                    tooltip: say('Đổi giọng đọc', 'Change the voice'),
                    arrow: true,
                    value: _voice,
                    options: [for (final v in GuideVoice.values) (v, _voiceName(v))],
                    onPicked: _changeVoice,
                  ),
                  _menu(
                    icon: LucideIcons.gauge,
                    label: _times(_speed),
                    tooltip: say('Đổi tốc độ đọc', 'Change the speed'),
                    value: _speed,
                    options: [
                      for (final (v, name) in [
                        (0.8, say('Chậm', 'Slow')),
                        (1.0, say('Vừa', 'Normal')),
                        (1.25, say('Nhanh', 'Fast')),
                      ])
                        (v, '${_times(v)} · $name'),
                    ],
                    onPicked: (v) {
                      setState(() => _speed = v);
                      _audio.setSpeed(v);
                    },
                  ),
                ],
              ),
            ],
          );
        },
      );

  static String _voiceName(GuideVoice v) => say(
      v.label,
      switch (v) {
        GuideVoice.female => 'Vietnamese (female)',
        GuideVoice.male => 'Vietnamese (male)',
        GuideVoice.english => 'English',
      });

  /// "1,0×" theo cách ghi số của tiếng Việt.
  static String _times(double speed) => '${speed.toString().replaceAll('.', say(',', '.'))}×';

  static Widget _jumpButton(int seconds, VoidCallback onPressed) => IconButton(
        tooltip: seconds < 0 ? say('Lùi 10 giây', 'Back 10 seconds') : say('Tới 10 giây', 'Forward 10 seconds'),
        style: IconButton.styleFrom(fixedSize: const Size(52, 52)),
        onPressed: onPressed,
        icon: Stack(
          alignment: Alignment.center,
          children: [
            Icon(seconds < 0 ? LucideIcons.rotateCcw : LucideIcons.rotateCw, size: 32, color: Colors.white),
            const Padding(
              padding: EdgeInsets.only(top: 1),
              child: Text('10',
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white)),
            ),
          ],
        ),
      );

  /// Nút nhỏ dưới cùng, chạm vào thì mở danh sách để chọn.
  static Widget _menu<T>({
    required IconData icon,
    required String label,
    required String tooltip,
    required T value,
    required List<(T, String)> options,
    required ValueChanged<T> onPicked,
    bool arrow = false,
  }) =>
      PopupMenuButton<T>(
        tooltip: tooltip,
        initialValue: value,
        onSelected: onPicked,
        itemBuilder: (_) => [
          for (final (v, name) in options)
            CheckedPopupMenuItem(value: v, checked: v == value, child: Text(name, style: const TextStyle(fontSize: 15))),
        ],
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: AppColors.waveIdle),
              const SizedBox(width: 10),
              Flexible(
                child: Text(label,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
              ),
              if (arrow) ...[
                const SizedBox(width: 10),
                const Icon(LucideIcons.chevronDown, size: 18, color: AppColors.onDark),
              ],
            ],
          ),
        ),
      );

  static const _time = TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.onDark);
}
