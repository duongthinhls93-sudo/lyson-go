import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Các đường sóng mảnh ở góc phải thẻ nền đậm.
class WaveLines extends StatelessWidget {
  final Color color;
  const WaveLines({super.key, this.color = const Color(0x2EBFE3DD)});

  @override
  Widget build(BuildContext context) =>
      ExcludeSemantics(child: CustomPaint(size: Size.infinite, painter: _LinesPainter(color)));
}

class _LinesPainter extends CustomPainter {
  final Color color;
  const _LinesPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    canvas.clipRect(Offset.zero & size);
    // Một dải sóng đi từ góc dưới lên góc phải, hai đầu xoè ra, giữa thắt lại.
    for (var i = 0; i < 12; i++) {
      final t = i / 11, spread = (t - 0.5) * h * 0.55;
      canvas.drawPath(
        Path()
          ..moveTo(w * 0.28 + i * w * 0.025, h * 1.05)
          ..cubicTo(w * 0.5, h * 0.98 - spread * 0.6, w * 0.6, h * 0.42 + spread * 0.7, w * 0.8,
              h * 0.55 + spread * 0.35)
          ..quadraticBezierTo(w * 0.93, h * (0.55 - 0.08 * math.sin(t * math.pi)), w * 1.02, h * 0.02 + spread + h * 0.2),
        line,
      );
    }
  }

  @override
  bool shouldRepaint(_LinesPainter old) => old.color != color;
}
