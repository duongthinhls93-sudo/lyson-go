import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/not_found_view.dart';
import '../../../core/widgets/section_title.dart';
import '../../passport/data/passport.dart';
import '../../sights/data/sights.dart';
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
  Widget build(BuildContext context) {
    final sight = sightById(sightId);
    final guide = audioGuideFor(sightId);
    final story = storyById(sightId);
    if (guide == null || (sight == null && story == null)) {
      return const NotFoundView(message: 'Điểm này chưa có bài nghe');
    }
    final title = sight?.name ?? story!.title;
    final photo = sight?.photos.firstOrNull ?? story?.photo;
    return Scaffold(
      appBar: AppBar(
        title: Text(story == null ? 'Nghe thuyết minh' : 'Câu chuyện của đảo'),
        // Vào thẳng từ mã QR thì không có trang trước để quay lại.
        leading: IconButton(
          tooltip: context.canPop() ? 'Quay lại' : 'Về Trang chủ',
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
              'Ảnh: ${photo.author} · ${photo.license}',
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
            const SizedBox(height: 12),
          ],
          Text(
            title,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: -0.4),
          ),
          const SizedBox(height: 4),
          Text(sight?.area ?? story!.sub, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
          const SizedBox(height: 16),
          if (!fromApp)
            ..._invite(context)
          else ...[
            _Player(key: ValueKey(sightId), guide: guide, title: title),
            const SizedBox(height: 24),
            SectionTitle(story == null ? 'Lời thuyết minh' : 'Lời kể'),
            const SizedBox(height: 4),
            for (final p in guide.transcript)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(p, style: const TextStyle(fontSize: 15, height: 1.6)),
              ),
            const SizedBox(height: 24),
            if (story == null)
              OutlinedButton(
                onPressed: () => context.push('/sight/$sightId'),
                child: const Text('Xem ảnh, lưu ý và nguồn thông tin'),
              )
            else
              ..._aboutStory(context, story),
            const SizedBox(height: 10),
            TextButton(onPressed: () => context.push('/listen'), child: const Text('Nghe bài khác')),
            const SizedBox(height: 12),
            Text(
              'Giọng đọc do máy tạo, không phải người thật: VieNeu-TTS của Phạm Nguyễn Ngọc Bảo (Apache 2.0). '
              'Nội dung tổng hợp từ các nguồn ghi ${story == null ? 'ở trang điểm đến' : 'ở trên'} và có thể chưa cập nhật.',
              style: const TextStyle(fontSize: 12, height: 1.5, color: AppColors.muted),
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _aboutStory(BuildContext context, Story story) => [
        if (story.note != null) ...[
          Text(story.note!, style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.textSecondary)),
          const SizedBox(height: 16),
        ],
        for (final id in story.places)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: OutlinedButton.icon(
              onPressed: () => context.push('/sight/$id'),
              icon: const Icon(LucideIcons.mapPin, size: 18),
              label: Text('Xem ${sightById(id)!.name}'),
            ),
          ),
        const SizedBox(height: 8),
        const Text('Nguồn', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        for (final s in story.sources)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => launchUrl(Uri.parse(s.url), mode: LaunchMode.externalApplication),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(44, 44),
                alignment: Alignment.centerLeft,
              ),
              child: Text(s.title, style: const TextStyle(fontSize: 13, decoration: TextDecoration.underline)),
            ),
          ),
      ];

  List<Widget> _invite(BuildContext context) => [
        const Text(
          'Bài thuyết minh nghe trong app Lý Sơn Go. Bạn bấm nút dưới đây, rồi đưa mã trên bảng vào khung quét.',
          style: TextStyle(fontSize: 15, height: 1.55),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: () => context.push('/scan'),
          icon: const Icon(LucideIcons.scanQrCode, size: 20),
          label: const Text('Quét mã để nghe'),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: () => context.push(sightById(sightId) == null ? '/listen' : '/sight/$sightId'),
          child: Text(sightById(sightId) == null ? 'Xem danh sách bài nghe' : 'Xem ảnh và thông tin'),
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
  GuideVoice _voice = GuideVoice.chosen.value;
  late GuideAudio _audio = _open();
  double _speed = 1;

  GuideAudio _open() {
    final audio = GuideAudio.create(widget.guide.assetFor(_voice), widget.title);
    audio.state.addListener(() {
      if (audio.state.value.status == GuideStatus.ended) _finished();
    });
    return audio;
  }

  /// Nghe trọn câu chuyện thì tính vào danh hiệu trong Hộ chiếu.
  void _finished() {
    final title = Passport.instance.titleGainedBy(() => Passport.instance.hear(widget.guide.sightId));
    if (title == null || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Bạn vừa đạt danh hiệu "$title".'),
        action: SnackBarAction(label: 'Xem', onPressed: () => context.push('/passport')),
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
    if (status == GuideStatus.playing || status == GuideStatus.loading) _audio.play();
    // Khung hình này còn đang nghe trạng thái cũ, dựng xong mới bỏ.
    old.pause();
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
    _audio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.card,
      ),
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
                    '${formatTime(Duration(milliseconds: v.round()))} trên ${formatTime(total)}',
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
                    tooltip: 'Lùi 10 giây',
                    iconSize: 32,
                    color: AppColors.teal,
                    onPressed: () => jump(-10),
                    icon: const Icon(Icons.replay_10_rounded),
                  ),
                  const SizedBox(width: 20),
                  IconButton.filled(
                    tooltip: playing ? 'Tạm dừng' : 'Nghe',
                    iconSize: 40,
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.teal,
                      foregroundColor: Colors.white,
                      fixedSize: const Size(72, 72),
                    ),
                    onPressed: playing ? _audio.pause : _audio.play,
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
                    tooltip: 'Tới 10 giây',
                    iconSize: 32,
                    color: AppColors.teal,
                    onPressed: () => jump(10),
                    icon: const Icon(Icons.forward_10_rounded),
                  ),
                ],
              ),
              if (s.status == GuideStatus.error) ...[
                const SizedBox(height: 12),
                const Text(
                  'Chưa phát được bài này. Bạn kiểm tra mạng rồi bấm nghe lại, hoặc đọc lời bên dưới. '
                  'Lần sau, bạn tải sẵn bài về máy ở trang Nghe thuyết minh.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, height: 1.45, color: AppColors.redText),
                ),
              ],
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (final v in GuideVoice.values)
                    ChoicePill(label: v.label, selected: _voice == v, onTap: () => _changeVoice(v)),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text('Tốc độ', style: _time),
                  for (final (v, label) in const [(0.8, 'Chậm'), (1.0, 'Vừa'), (1.25, 'Nhanh')])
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
