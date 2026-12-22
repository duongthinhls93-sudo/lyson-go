import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

/// Khung ngắm trên hình máy ảnh: tối xung quanh, bốn góc sáng, vạch quét chạy.
class ScanFrame extends StatefulWidget {
  /// Vừa gặp mã lạ: bốn góc chuyển màu cảnh báo.
  final bool wrongCode;
  const ScanFrame({super.key, this.wrongCode = false});

  static double sizeFor(Size area) => math.min(math.min(area.width - 64, area.height - 48), 300.0).clamp(120.0, 300.0);

  @override
  State<ScanFrame> createState() => _ScanFrameState();
}

class _ScanFrameState extends State<ScanFrame> with SingleTickerProviderStateMixin {
  late final _line = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Người tắt hiệu ứng chuyển động: vạch đứng yên giữa khung.
    if (MediaQuery.disableAnimationsOf(context)) {
      _line
        ..stop()
        ..value = 0.5;
    } else if (!_line.isAnimating) {
      _line.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _line.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _FramePainter(_line, widget.wrongCode ? AppColors.scanWarning : Colors.white),
        ),
      ),
    );
  }
}

class _FramePainter extends CustomPainter {
  final Animation<double> line;
  final Color color;
  _FramePainter(this.line, this.color) : super(repaint: line);

  static const _radius = Radius.circular(24);

  @override
  void paint(Canvas canvas, Size size) {
    final box = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: ScanFrame.sizeFor(size),
      height: ScanFrame.sizeFor(size),
    );
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(Offset.zero & size)
        ..addRRect(RRect.fromRectAndRadius(box, _radius)),
      Paint()..color = AppColors.dark.withValues(alpha: 0.6),
    );

    const arm = 28.0;
    final r = _radius.x;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    for (final (corner, dx, dy) in [
      (box.topLeft, 1.0, 1.0),
      (box.topRight, -1.0, 1.0),
      (box.bottomRight, -1.0, -1.0),
      (box.bottomLeft, 1.0, -1.0),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(corner.dx, corner.dy + dy * (r + arm))
          ..lineTo(corner.dx, corner.dy + dy * r)
          ..quadraticBezierTo(corner.dx, corner.dy, corner.dx + dx * r, corner.dy)
          ..lineTo(corner.dx + dx * (r + arm), corner.dy),
        stroke,
      );
    }

    final y = box.top + 24 + (box.height - 48) * Curves.easeInOut.transform(line.value);
    canvas.drawLine(
      Offset(box.left + 20, y),
      Offset(box.right - 20, y),
      Paint()
        ..color = color.withValues(alpha: 0.9)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.color != color;
}
