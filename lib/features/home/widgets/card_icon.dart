import 'package:flutter/material.dart';

/// Ô hình vuông bo góc ở đầu các thẻ trên Trang chủ.
class CardIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color background;
  const CardIcon(this.icon, {super.key, required this.color, required this.background});

  @override
  Widget build(BuildContext context) => Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(13)),
        child: Icon(icon, size: 21, color: color),
      );
}
