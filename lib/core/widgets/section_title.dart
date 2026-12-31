import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SectionTitle extends StatelessWidget {
  final String text;

  /// Chữ có chân như tên trang, dùng ở tab Chuyến đi và Cá nhân.
  final bool serif;
  const SectionTitle(this.text, {super.key, this.serif = false});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(text,
          style: serif
              ? AppTheme.display(21)
              : const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.3)),
    );
  }
}
