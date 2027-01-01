import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Hình mặt trời trên hai con sóng, đứng cạnh chữ "Lý Sơn Go".
class BrandMark extends StatelessWidget {
  final double height;
  final Color wave;
  const BrandMark({super.key, this.height = 24, this.wave = Colors.white});

  @override
  Widget build(BuildContext context) =>
      ExcludeSemantics(child: CustomPaint(size: Size(height * 1.45, height), painter: _MarkPainter(wave)));
}

class _MarkPainter extends CustomPainter {
  final Color wave;
  const _MarkPainter(this.wave);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawCircle(Offset(w * 0.64, h * 0.26), h * 0.25, Paint()..color = AppColors.sunDot);
    final line = Paint()
      ..color = wave
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = h * 0.13;
    for (final y in [0.55, 0.84]) {
      canvas.drawPath(
        Path()
          ..moveTo(w * 0.05, h * y)
          ..cubicTo(w * 0.32, h * (y - 0.26), w * 0.45, h * (y - 0.02), w * 0.58, h * (y + 0.04))
          ..cubicTo(w * 0.72, h * (y + 0.12), w * 0.86, h * (y + 0.04), w * 0.95, h * (y - 0.06)),
        line,
      );
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.wave != wave;
}
