import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../features/listen/data/audio_guides.dart';
import '../../theme/app_theme.dart';
import 'offline_pack.dart';

/// Thẻ "Dùng khi mất mạng": tải thuyết minh, ảnh và bản đồ về máy.
class OfflineCard extends StatefulWidget {
  final OfflinePack? pack;
  const OfflineCard({super.key, this.pack});

  @override
  State<OfflineCard> createState() => _OfflineCardState();
}

class _OfflineCardState extends State<OfflineCard> {
  late final OfflinePack _pack = widget.pack ?? OfflinePack.instance;

  @override
  void initState() {
    super.initState();
    _pack.check();
    GuideVoice.chosen.addListener(_pack.check);
  }

  @override
  void dispose() {
    GuideVoice.chosen.removeListener(_pack.check);
    super.dispose();
  }

  static String _mb(int bytes) {
    final mb = bytes / 1e6;
    return mb < 0.1 ? say('0,1', '0.1') : mb.toStringAsFixed(1).replaceAll('.', say(',', '.'));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([_pack, GuideVoice.chosen]),
        builder: (_, __) => _card(),
      );

  Widget _card() {
    final state = _pack.state;
    if (state == OfflineState.unsupported) return const SizedBox.shrink();
    final ready = state == OfflineState.ready;
    final downloading = state == OfflineState.downloading;
    final size = _mb(_pack.total);
    // Bài tiếng Anh chỉ có một giọng nên không cần nói rõ.
    final voice = GuideVoice.chosen.value.label.toLowerCase();
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(16, 13, 16, 14),
      decoration: AppCard.box,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(ready ? LucideIcons.circleCheck : LucideIcons.download, color: AppColors.teal, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ready ? say('Đã sẵn sàng khi mất mạng', 'Ready to use offline') : say('Dùng khi mất mạng', 'Use offline'),
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                const SizedBox(height: 2),
                Text(
                  switch (state) {
                    OfflineState.ready => say(
                        'Bài thuyết minh $voice, ảnh và bản đồ đảo đã có trên máy. '
                            'Lịch tàu và thời tiết vẫn cần mạng để cập nhật.',
                        'Audio guides, photos and the island map are on your phone. '
                            'Ferry times and weather still need a connection.'),
                    OfflineState.downloading =>
                      say('Bạn giữ app mở cho tới khi tải xong.', 'Keep the app open until the download ends.'),
                    OfflineState.interrupted => say('Mạng bị ngắt giữa chừng. Phần đã tải vẫn giữ, còn $size MB.',
                        'The connection was lost. What you have is kept, $size MB left.'),
                    OfflineState.missing => say(
                        'Tải bài thuyết minh $voice, ảnh và bản đồ đảo về máy, khoảng $size MB. '
                            'Bạn nên tải trước khi ra đảo, lúc mạng khoẻ.',
                        'Download audio guides, photos and the island map, about $size MB. '
                            'Best done before you sail, on a good connection.'),
                    _ => say(
                        'Tải bài thuyết minh $voice, ảnh và bản đồ đảo về máy. '
                            'Bạn nên tải trước khi ra đảo, lúc mạng khoẻ.',
                        'Download audio guides, photos and the island map. '
                            'Best done before you sail, on a good connection.'),
                  },
                  style: const TextStyle(fontSize: 13, height: 1.45, color: AppColors.textSecondary),
                ),
                if (downloading) ...[
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: _pack.total > 0 ? (_pack.done / _pack.total).clamp(0, 1) : null,
                      minHeight: 6,
                      color: AppColors.teal,
                      backgroundColor: AppColors.border,
                      semanticsLabel: say('Đang tải về máy', 'Downloading'),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text('${say('Đã tải', 'Downloaded')} ${_pack.done == 0 ? '0' : _mb(_pack.done)}/$size MB',
                      style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                ] else if (!ready) ...[
                  const SizedBox(height: 10),
                  OutlinedButton(
                    onPressed: state == OfflineState.checking ? null : _pack.download,
                    child: Text(switch (state) {
                      OfflineState.checking => say('Đang chuẩn bị…', 'Preparing…'),
                      OfflineState.interrupted => say('Tải tiếp', 'Continue'),
                      _ => say('Tải về máy', 'Download'),
                    }),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
