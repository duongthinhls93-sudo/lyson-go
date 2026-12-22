import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/not_found_view.dart';
import '../../../core/widgets/section_title.dart';
import '../../sights/data/sights.dart';
import '../data/audio_guides.dart';
import '../services/guide_audio.dart';

/// Trang nghe thuyết minh của một điểm.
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
    if (sight == null || guide == null) {
      return const NotFoundView(message: 'Điểm này chưa có bài nghe');
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nghe thuyết minh'),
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
          if (sight.hasPhoto) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.asset(sight.photos.first.asset, fit: BoxFit.cover, excludeFromSemantics: true),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Ảnh: ${sight.photos.first.author} · ${sight.photos.first.license}',
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
            const SizedBox(height: 12),
          ],
          Text(
            sight.name,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: -0.4),
          ),
          const SizedBox(height: 4),
          Text(sight.area, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
          const SizedBox(height: 16),
          if (!fromApp)
            ..._invite(context)
          else ...[
            _Player(key: ValueKey(sightId), guide: guide, title: sight.name),
            const SizedBox(height: 24),
            const SectionTitle('Lời thuyết minh'),
            const SizedBox(height: 4),
            for (final p in guide.transcript)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(p, style: const TextStyle(fontSize: 15, height: 1.6)),
              ),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: () => context.push('/sight/$sightId'),
              child: const Text('Xem ảnh, lưu ý và nguồn thông tin'),
            ),
            const SizedBox(height: 10),
            TextButton(onPressed: () => context.push('/listen'), child: const Text('Nghe điểm khác')),
            const SizedBox(height: 12),
            const Text(
              'Giọng đọc do máy tạo, không phải người thật: VieNeu-TTS của Phạm Nguyễn Ngọc Bảo (Apache 2.0). '
              'Nội dung tổng hợp từ các nguồn ghi ở trang điểm đến và có thể chưa cập nhật.',
              style: TextStyle(fontSize: 12, height: 1.5, color: AppColors.muted),
            ),
          ],
        ],
      ),
    );
  }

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
          onPressed: () => context.push('/sight/$sightId'),
          child: const Text('Xem ảnh và thông tin'),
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

  GuideAudio _open() => GuideAudio.create(widget.guide.assetFor(_voice), widget.title);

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
