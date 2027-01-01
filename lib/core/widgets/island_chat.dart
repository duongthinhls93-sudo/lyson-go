import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Hình của trợ lý: bong bóng thoại có sóng và mặt trời.
/// Nét đổi màu theo nền, chấm mặt trời luôn giữ màu cam. Nút nhắn Zalo dùng bong bóng trơn, không dùng hình này.
class IslandChat extends StatelessWidget {
  final double size;
  final Color color;
  const IslandChat({super.key, this.size = 24, this.color = AppColors.teal});

  @override
  Widget build(BuildContext context) =>
      ExcludeSemantics(child: CustomPaint(size: Size.square(size), painter: _Painter(color)));
}

class _Painter extends CustomPainter {
  final Color color;
  const _Painter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    // Vẽ trên khung 24 × 24 rồi phóng theo cỡ cần dùng.
    canvas.scale(size.width / 24, size.height / 24);
    const corner = Radius.circular(3.5);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.85
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      Path()
        ..moveTo(6, 3.5)
        ..lineTo(18, 3.5)
        ..arcToPoint(const Offset(21.5, 7), radius: corner)
        ..lineTo(21.5, 15)
        ..arcToPoint(const Offset(18, 18.5), radius: corner)
        ..lineTo(10, 18.5)
        ..lineTo(5, 22)
        ..lineTo(5, 18.35)
        ..arcToPoint(const Offset(2.5, 15), radius: corner)
        ..lineTo(2.5, 7)
        ..arcToPoint(const Offset(6, 3.5), radius: corner)
        ..close(),
      line,
    );
    canvas.drawCircle(const Offset(14.5, 8.4), 2.15, Paint()..color = AppColors.sunDot);
    canvas.drawPath(
      Path()
        ..moveTo(6.2, 13)
        ..relativeQuadraticBezierTo(2.9, -2.1, 5.8, 0)
        ..relativeQuadraticBezierTo(2.9, 2.1, 5.8, 0),
      line,
    );
  }

  @override
  bool shouldRepaint(_Painter old) => old.color != color;
}
