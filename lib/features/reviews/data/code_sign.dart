import 'dart:ui' as ui;
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../core/theme/app_theme.dart';
import '../../passport/data/keepsake.dart' show drawContained;
import '../../passport/services/share_image.dart';

/// Khổ 4:5, in ra giấy A5 hoặc A6 đặt ở quầy đều vừa.
const codeSignSize = Size(1080, 1350);

/// Bảng mã đánh giá để in, vẽ ngay trên máy. Có tiếng Anh cho khách nước ngoài.
Future<Uint8List> drawCodeSign(String placeName, String url) async {
  final logo = (await (await ui.instantiateImageCodec(
              (await rootBundle.load('assets/brand/logo.webp')).buffer.asUint8List()))
          .getNextFrame())
      .image;
  final small = codeSignSize / drawPixelRatio;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder, Offset.zero & small)..scale(1 / drawPixelRatio);
  canvas.drawRect(Offset.zero & codeSignSize, Paint()..color = AppColors.surface);
  canvas.drawRect(const Rect.fromLTWH(0, 0, 1080, 24), Paint()..color = AppColors.teal);

  var y = 74.0;
  void line(String text, double size, Color color, {FontWeight weight = FontWeight.w500, int lines = 1, double gap = 0}) {
    final p = TextPainter(
      text: TextSpan(
          text: text,
          style: TextStyle(fontFamily: AppTheme.fontFamily, fontSize: size, height: 1.25, fontWeight: weight, color: color)),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      maxLines: lines,
      ellipsis: '…',
    )..layout(minWidth: 960, maxWidth: 960);
    p.paint(canvas, Offset(60, y));
    y += p.height + gap;
  }

  line(placeName, 58, AppColors.text, weight: FontWeight.w700, lines: 2, gap: 12);
  line('Quét mã để viết đánh giá', 42, AppColors.teal, weight: FontWeight.w700);
  line('Scan to write a review', 32, AppColors.muted, gap: 34);

  // Phần còn lại chia cho mã và dòng tên app ở chân bảng.
  final side = (1350 - 170 - y).clamp(560.0, 760.0);
  canvas.save();
  canvas.translate((1080 - side) / 2, y);
  QrPainter(
    data: url,
    version: QrVersions.auto,
    errorCorrectionLevel: QrErrorCorrectLevel.M,
    gapless: true,
    eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: AppColors.text),
    dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: AppColors.text),
  ).paint(canvas, Size.square(side));
  canvas.restore();

  drawContained(canvas, logo, const Rect.fromLTWH(396, 1350 - 124, 84, 84));
  TextPainter(
    text: const TextSpan(
        text: 'Lý Sơn Go',
        style: TextStyle(fontFamily: AppTheme.fontFamily, fontSize: 38, fontWeight: FontWeight.w700, color: AppColors.tealDark)),
    textDirection: TextDirection.ltr,
  )
    ..layout()
    ..paint(canvas, const Offset(500, 1350 - 106));

  final image = await recorder.endRecording().toImage(small.width.ceil(), small.height.ceil());
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  return finishImage(bytes!.buffer.asUint8List(), codeSignSize.width.toInt(), codeSignSize.height.toInt());
}
