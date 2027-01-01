import 'package:flutter/material.dart';

/// [text] có vừa một dòng trong [width] không, tính cả cỡ chữ khách đặt trên máy.
bool fitsOneLine(BuildContext context, String text, TextStyle style, double width) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: DefaultTextStyle.of(context).style.merge(style)),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final fits = painter.width <= width;
  painter.dispose();
  return fits;
}

/// Một dòng chữ. Không đủ chỗ thì đổi sang câu ngắn hơn, không thu nhỏ chữ.
class FitText extends StatelessWidget {
  final String long, short;
  final TextStyle style;
  const FitText(this.long, this.short, {super.key, required this.style});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) => Text(
          fitsOneLine(context, long, style, box.maxWidth) ? long : short,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          semanticsLabel: long,
          style: style,
        ),
      );
}
