import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../data/guide_waves.g.dart';

/// Thanh tua vẽ bằng độ to nhỏ thật của bài đang nghe. Kéo hoặc chạm để tua.
///
/// Bên trong là [Slider] thường, nên phím mũi tên và trình đọc màn hình vẫn dùng được.
class WaveSeek extends StatelessWidget {
  /// Tên file âm thanh, để lấy đúng hình sóng.
  final String asset;
  final double value;
  final double max;
  final String Function(double) format;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onChangeEnd;
  const WaveSeek({
    super.key,
    required this.asset,
    required this.value,
    required this.max,
    required this.format,
    required this.onChanged,
    required this.onChangeEnd,
  });

  static const height = 52.0;

  /// Độ cao từng vạch, từ 0 tới 1. Bài mới chưa có số đo thì vạch thấp đều nhau.
  static List<double> barsOf(String asset) {
    final wave = guideWaves[asset.split('/').last.split('.').first];
    return wave == null
        ? List.filled(70, 0.3)
        : [for (final c in wave.split('')) int.parse(c, radix: 16) / 15];
  }

  @override
  Widget build(BuildContext context) => SliderTheme(
        data: SliderThemeData(
          trackHeight: height,
          trackShape: _WaveTrack(barsOf(asset)),
          thumbShape: SliderComponentShape.noThumb,
          overlayShape: SliderComponentShape.noOverlay,
          activeTrackColor: AppColors.sun,
          inactiveTrackColor: AppColors.waveIdle,
          showValueIndicator: ShowValueIndicator.never,
        ),
        child: SizedBox(
          height: height,
          child: Slider(
            value: value,
            max: max,
            semanticFormatterCallback: format,
            onChanged: onChanged,
            onChangeEnd: onChangeEnd,
          ),
        ),
      );
}

class _WaveTrack extends SliderTrackShape {
  final List<double> bars;
  const _WaveTrack(this.bars);

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) =>
      offset & parentBox.size;

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isEnabled = false,
    bool isDiscrete = false,
    required TextDirection textDirection,
  }) {
    final size = parentBox.size, step = size.width / bars.length, w = (step * 0.56).clamp(1.5, 4.0);
    final played = Paint()..color = sliderTheme.activeTrackColor!;
    final rest = Paint()..color = sliderTheme.inactiveTrackColor!;
    for (final (i, level) in bars.indexed) {
      final x = offset.dx + step * (i + 0.5), h = 6 + (size.height - 8) * level;
      context.canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x, offset.dy + size.height / 2), width: w, height: h), Radius.circular(w / 2)),
        x <= thumbCenter.dx ? played : rest,
      );
    }
  }
}
