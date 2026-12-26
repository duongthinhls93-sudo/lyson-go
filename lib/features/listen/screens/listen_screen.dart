import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/not_found_view.dart';
import '../../../core/widgets/section_title.dart';
import '../../passport/data/passport.dart';
import '../../sights/data/sights.dart';
import '../../sights/widgets/sight_notice.dart';
import '../data/audio_guides.dart';
import '../data/stories.dart';
import '../services/guide_audio.dart';

/// Trang nghe của một điểm tham quan hoặc một câu chuyện.
///
/// Chỉ phát khi mở từ trong app. Quét mã bằng Máy ảnh của điện thoại sẽ tới đây
/// với [fromApp] là false: hiện lời mời quét trong app, không có âm thanh.
class ListenScreen extends StatelessWidget {
  final String sightId;
  final bool fromApp;
  const ListenScreen({super.key, required this.sightId, required this.fromApp});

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
    final title = say(vietnamese, guide.english.title);
    final photo = sight?.photos.firstOrNull ?? story?.photo;
    return Scaffold(
      appBar: AppBar(
        title: Text(story == null ? say('Nghe thuyết minh', 'Audio guide') : say('Câu chuyện của đảo', 'Island stories')),
        // Vào thẳng từ mã QR thì không có trang trước để quay lại.
        leading: IconButton(
          tooltip: context.canPop() ? say('Quay lại', 'Back') : say('Về Trang chủ', 'Home'),
          icon: Icon(context.canPop() ? LucideIcons.arrowLeft : LucideIcons.house),
          onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          if (photo != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.asset(photo.asset, fit: BoxFit.cover, excludeFromSemantics: true),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${say('Ảnh', 'Photo')}: ${photo.author} · ${photo.shownLicense}',
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
            const SizedBox(height: 12),
          ],
          Text(
            title,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: -0.4),
          ),
          const SizedBox(height: 4),
          Text(say(sight?.area ?? story!.sub, guide.english.sub), style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
          const SizedBox(height: 16),
          if (sight?.shownNotice case final notice?) ...[SightNotice(notice), const SizedBox(height: 16)],
          if (!fromApp)
            ..._invite(context)
          else ...[
            _Player(key: ValueKey(sightId), guide: guide, title: vietnamese),
            const SizedBox(height: 24),
            SectionTitle(story == null ? say('Lời thuyết minh', 'Transcript') : say('Lời kể', 'Transcript')),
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
        ],
      ),
    );
  }

  List<Widget> _aboutStory(BuildContext context, Story story) => [
        if (story.note != null) ...[
          Text(say(story.note!, story.noteEn!), style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.textSecondary)),
          const SizedBox(height: 16),
        ],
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
        if (!AppLanguage.english) ...[
          const Text(
            'Bài thuyết minh nghe trong app Lý Sơn Go. Bạn bấm nút dưới đây, rồi đưa mã trên bảng vào khung quét.',
            style: TextStyle(fontSize: 15, height: 1.55),
          ),
          const SizedBox(height: 10),
        ],
        const Text(
          'English audio is available. Tap the button below and point your camera at the sign again.',
          style: TextStyle(fontSize: 15, height: 1.55, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: () => context.push('/scan'),
          icon: const Icon(LucideIcons.scanQrCode, size: 20),
          label: Text(say('Quét mã để nghe (Scan)', 'Scan to listen')),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: () => context.push(sightById(sightId) == null ? '/listen' : '/sight/$sightId'),
          child: Text(sightById(sightId) == null ? say('Xem danh sách bài nghe',
              'See all audio guides') : say('Xem ảnh và thông tin',
              'See photos and details')),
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
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppCard.box,
      child: ValueListenableBuilder(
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
            children: [
              Slider(
                value: value,
                max: max,
                label: formatTime(Duration(milliseconds: value.round())),
                semanticFormatterCallback: (v) =>
                    '${formatTime(Duration(milliseconds: v.round()))} ${say('trên', 'of')} ${formatTime(total)}',
                onChanged: (v) => setState(() => _drag = v),
                onChangeEnd: (v) {
                  _audio.seek(Duration(milliseconds: v.round()));
                  setState(() => _drag = null);
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(formatTime(Duration(milliseconds: value.round())), style: _time),
                    Text(formatTime(total), style: _time),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: say('Lùi 10 giây', 'Back 10 seconds'),
                    iconSize: 32,
                    color: AppColors.teal,
                    onPressed: () => jump(-10),
                    icon: const Icon(Icons.replay_10_rounded),
                  ),
                  const SizedBox(width: 20),
                  IconButton.filled(
                    tooltip: playing ? say('Tạm dừng', 'Pause') : say('Nghe', 'Play'),
                    iconSize: 40,
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.teal,
                      foregroundColor: Colors.white,
                      fixedSize: const Size(72, 72),
                    ),
                    onPressed: playing ? _audio.pause : _play,
                    icon: busy
                        ? const SizedBox(
                            width: 28,
                            height: 28,
                            child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white),
                          )
                        : Icon(switch (s.status) {
                            GuideStatus.playing => Icons.pause_rounded,
                            GuideStatus.ended => LucideIcons.rotateCcw,
                            _ => Icons.play_arrow_rounded,
                          }),
                  ),
                  const SizedBox(width: 20),
                  IconButton(
                    tooltip: say('Tới 10 giây', 'Forward 10 seconds'),
                    iconSize: 32,
                    color: AppColors.teal,
                    onPressed: () => jump(10),
                    icon: const Icon(Icons.forward_10_rounded),
                  ),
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
                  style: const TextStyle(fontSize: 14, height: 1.45, color: AppColors.redText),
                ),
              ],
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (final v in GuideVoice.values)
                    ChoicePill(label: say(v.label, switch (v) { GuideVoice.female => 'Vietnamese (female)', GuideVoice.male => 'Vietnamese (male)', GuideVoice.english => 'English' }), selected: _voice == v, onTap: () => _changeVoice(v)),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(say('Tốc độ', 'Speed'), style: _time),
                  for (final (v, label) in [
                    (0.8, say('Chậm', 'Slow')),
                    (1.0, say('Vừa', 'Normal')),
                    (1.25, say('Nhanh', 'Fast')),
                  ])
                    ChoicePill(
                      label: label,
                      selected: _speed == v,
                      onTap: () {
                        setState(() => _speed = v);
                        _audio.setSpeed(v);
                      },
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  static const _time = TextStyle(fontSize: 13, color: AppColors.muted);
}
