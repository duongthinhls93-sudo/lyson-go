import '../../../core/services/language.dart';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../sights/data/sights.dart';
import '../services/share_image.dart';
import 'passport.dart';

enum KeepsakeKind {
  photo('Ảnh kỷ niệm', 'Ảnh đảo hoặc ảnh của bạn, kèm con dấu', 1, LucideIcons.image),
  certificate('Chứng nhận khám phá', 'Tên bạn, danh hiệu và các nơi đã đến', 3, LucideIcons.award);

  final String label;
  final String _about;
  String get title => tr(label);
  String get about => tr(_about);

  /// Số con dấu cần có.
  final int need;
  final IconData icon;
  const KeepsakeKind(this.label, this._about, this.need, this.icon);
}

/// Khổ ảnh 4:5, hợp với bài đăng trên điện thoại.
const keepsakeSize = Size(1080, 1350);

/// Vẽ ảnh kỷ niệm ngay trên máy, không gửi gì đi đâu.
/// [photo] là ảnh nền của [KeepsakeKind.photo]; [credit] là nơi xem tác giả ảnh.
Future<Uint8List> drawKeepsake({
  required KeepsakeKind kind,
  required Map<String, DateTime> stamps,
  String name = '',
  String? title,
  Uint8List? photo,
  String? credit,
}) async {
  final logo = await _decode((await rootBundle.load('assets/brand/logo.webp')).buffer.asUint8List());
  final back = photo == null ? null : await _decode(photo);
  // Trình duyệt tự nhân ảnh theo độ nét màn hình, nên vẽ nhỏ đi bấy nhiêu lần
  // để điện thoại không phải xử lý ảnh gấp ba khổ cần dùng.
  final ratio = drawPixelRatio;
  final small = keepsakeSize / ratio;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder, Offset.zero & small)..scale(1 / ratio);
  final visited = [
    for (final s in sights)
      if (stamps[s.id] case final at?) (s, at),
  ]..sort((a, b) => a.$2.compareTo(b.$2));
  switch (kind) {
    case KeepsakeKind.photo:
      _paintPhoto(canvas, logo, back, visited, name.trim(), credit);
    case KeepsakeKind.certificate:
      _paintCertificate(canvas, logo, visited, name.trim(), title);
  }
  final image = await recorder.endRecording().toImage(small.width.ceil(), small.height.ceil());
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  return finishImage(bytes!.buffer.asUint8List(), keepsakeSize.width.toInt(), keepsakeSize.height.toInt());
}

Future<ui.Image> _decode(Uint8List bytes) async =>
    (await (await ui.instantiateImageCodec(bytes)).getNextFrame()).image;

/// "22/12/2026", hoặc "22/12 – 24/12/2026" khi đi nhiều ngày.
String visitDates(Iterable<DateTime> days) {
  final sorted = days.toList()..sort();
  final (a, b) = (sorted.first, sorted.last);
  if (stampDate(a) == stampDate(b)) return stampDate(a);
  return '${a.year == b.year ? dayMonth(a.day, a.month) : stampDate(a)} – ${stampDate(b)}';
}

void _paintPhoto(Canvas canvas, ui.Image logo, ui.Image? back, List<(Sight, DateTime)> visited, String name,
    String? credit) {
  final all = Offset.zero & keepsakeSize;
  canvas.drawRect(all, Paint()..color = AppColors.tealDark);
  if (back != null) _cover(canvas, back, all);
  // Nền tối dần để chữ trắng đọc được trên ảnh sáng.
  const shade = Rect.fromLTRB(0, 480, 1080, 1351);
  canvas.drawRect(
    shade,
    Paint()
      ..shader = ui.Gradient.linear(shade.topCenter, shade.bottomCenter, [
        for (final a in const [0.0, .66, .95]) AppColors.tealDark.withValues(alpha: a),
      ], const [
        0,
        .42,
        1,
      ]),
  );

  canvas.drawCircle(const Offset(146, 146), 90, Paint()..color = AppColors.surface);
  drawContained(canvas, logo, const Rect.fromLTWH(72, 72, 148, 148));

  // Dựng từ dưới lên để chữ luôn sát chân ảnh, dù tên dài hay ngắn.
  const left = 64.0, width = 952.0;
  var y = 1350.0 - 44;
  final foot = _text(credit == null ? 'Lý Sơn Go' : say('Lý Sơn Go · Nguồn ảnh: $credit',
      'Lý Sơn Go · Photo credits: $credit'), 22, const Color(0xCCFFFFFF), width);
  foot.paint(canvas, Offset(left, y -= foot.height));
  y -= 34 + 120;
  for (final (i, (s, _)) in visited.indexed) {
    _stamp(canvas, s.id, Offset(left + 60 + i * 146, y + 60), 60, _cream, const Color(0x33FFFFFF));
  }
  final days = _text(visitDates(visited.map((v) => v.$2)), 30, const Color(0xE6FFFFFF), width);
  days.paint(canvas, Offset(left, y -= days.height + 32));
  if (name.isNotEmpty) {
    final who = _text(name, 40, const Color(0xFFFFFFFF), width, weight: FontWeight.w600);
    who.paint(canvas, Offset(left, y -= who.height));
  }
  final heading = _text(
    visited.length == 1 ? say('Tôi đã đến\n${visited.single.$1.name}',
        'I visited\n${visited.single.$1.shownName}') : say('Tôi đã đến ${visited.length} điểm\ntrên đảo Lý Sơn',
        'I visited ${visited.length} places\non Lý Sơn island'),
    84,
    const Color(0xFFFFFFFF),
    width,
    lines: 2,
    serif: true,
  );
  heading.paint(canvas, Offset(left, y - heading.height - 14));
}

void _paintCertificate(Canvas canvas, ui.Image logo, List<(Sight, DateTime)> visited, String name, String? title) {
  final all = Offset.zero & keepsakeSize;
  Paint line(double w) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..color = AppColors.teal;
  canvas.drawRect(all, Paint()..color = AppColors.ground);
  canvas.drawRect(all.deflate(36), line(6));
  canvas.drawRect(all.deflate(52), line(2));

  double center(TextPainter t, double y) {
    t.paint(canvas, Offset((1080 - t.width) / 2, y));
    return y + t.height;
  }

  drawContained(canvas, logo, const Rect.fromLTWH(440, 76, 200, 200));
  var y = center(_text(say('Chứng nhận khám phá', 'Explorer Certificate'), 72, AppColors.teal, 900, serif: true), 288);
  y = center(_text(say('Trao cho', 'Presented to'), 28, AppColors.muted, 900), y + 14);
  y = center(
      _text(name.isEmpty ? say('Du khách Lý Sơn',
          'Lý Sơn guest') : name, 58, AppColors.text, 900, weight: FontWeight.w700), y + 4);
  if (title != null) {
    y = center(_text(title, 40, AppColors.peachText, 900, weight: FontWeight.w700), y + 14);
  }
  y = center(_text(say('Đã đến ${visited.length} điểm trên đảo Lý Sơn',
      'Visited ${visited.length} places on Lý Sơn island'), 30, AppColors.textSecondary, 900), y + 8);

  // Mỗi hàng ba con dấu (bốn dấu thì hai hàng đôi), hàng cuối canh giữa.
  final foot = _text(say('${visitDates(visited.map((v) => v.$2))}\nẢnh kỷ niệm do app Lý Sơn Go tạo, không phải giấy tờ hành chính.',
      '${visitDates(visited.map((v) => v.$2))}\nA souvenir made by the Lý Sơn Go app, not an official document.'),
      24, AppColors.muted, 900, lines: 3, align: TextAlign.center);
  final footTop = 1350 - 76 - foot.height;
  center(foot, footTop);
  const row = 236.0, column = 306.0;
  final perRow = visited.length == 4 ? 2 : 3;
  final rows = (visited.length / perRow).ceil();
  var top = y + max(16, (footTop - y - rows * row) / 2);
  for (var r = 0; r < rows; r++, top += row) {
    final items = visited.skip(r * perRow).take(perRow).toList();
    for (final (i, (s, at)) in items.indexed) {
      final x = 540 + (i - (items.length - 1) / 2) * column;
      _stamp(canvas, s.id, Offset(x, top + 64), 62, AppColors.peachText, AppColors.peach);
      final label = _text(s.shownName, 27, AppColors.text, column - 16, weight: FontWeight.w600);
      label.paint(canvas, Offset(x - label.width / 2, top + 138));
      final day = _text(stampDate(at), 24, AppColors.muted, column - 16);
      day.paint(canvas, Offset(x - day.width / 2, top + 138 + label.height));
    }
  }
}

/// Mực dấu trên nền ảnh tối.
const _cream = Color(0xFFFBE9DA);

void _stamp(Canvas canvas, String id, Offset at, double radius, Color color, Color fill) {
  Paint ring(double w) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..color = color;
  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.rotate(-0.14);
  canvas.drawCircle(Offset.zero, radius - 8, Paint()..color = fill);
  canvas.drawCircle(Offset.zero, radius - 2, ring(4));
  canvas.drawCircle(Offset.zero, radius - 9, ring(2));
  final icon = stampIcons[id] ?? LucideIcons.mapPin;
  final glyph = TextPainter(
    text: TextSpan(
      text: String.fromCharCode(icon.codePoint),
      style: TextStyle(fontFamily: icon.fontFamily, package: icon.fontPackage, fontSize: radius * .82, color: color),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  glyph.paint(canvas, Offset(-glyph.width / 2, -glyph.height / 2));
  canvas.restore();
}

/// Chữ quá dài thì thu nhỏ dần cho vừa số dòng, nhỏ nhất bằng nửa cỡ gốc.
TextPainter _text(String text, double size, Color color, double width,
    {int lines = 1, FontWeight weight = FontWeight.w400, bool serif = false, TextAlign align = TextAlign.start}) {
  for (var s = size;; s -= 2) {
    final last = s <= size / 2;
    final p = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: serif ? AppTheme.displayFamily : AppTheme.fontFamily,
          fontWeight: serif ? FontWeight.w700 : weight,
          fontSize: s,
          height: serif ? 1.18 : 1.35,
          color: color,
        ),
      ),
      textAlign: align,
      textDirection: TextDirection.ltr,
      maxLines: lines,
      ellipsis: last ? '…' : null,
    )..layout(maxWidth: width);
    if (last || !p.didExceedMaxLines) return p;
  }
}

void _cover(Canvas canvas, ui.Image image, Rect to) => _place(canvas, image, to, max);

void drawContained(Canvas canvas, ui.Image image, Rect to) => _place(canvas, image, to, min);

/// Co ảnh bằng khung vẽ rồi mới đặt ảnh vào. Đừng đổi sang drawImageRect: trên
/// bản web, lệnh đó làm mất cả tấm ảnh khi lưu (ra ảnh trắng).
void _place(Canvas canvas, ui.Image image, Rect to, double Function(double, double) pick) {
  final scale = pick(to.width / image.width, to.height / image.height);
  canvas.save();
  canvas.clipRect(to);
  canvas.translate(to.center.dx - image.width * scale / 2, to.center.dy - image.height * scale / 2);
  canvas.scale(scale);
  canvas.drawImage(image, Offset.zero, Paint()..filterQuality = FilterQuality.high);
  canvas.restore();
}
