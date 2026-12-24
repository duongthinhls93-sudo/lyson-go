import 'package:flutter/material.dart';

/// Tên trang ở đầu một tab, các nút nhỏ nằm bên phải.
class TabTitle extends StatelessWidget {
  final String text;
  final List<Widget> actions;
  const TabTitle(this.text, {super.key, this.actions = const []});

  @override
  Widget build(BuildContext context) => Row(
        spacing: 8,
        children: [
          Expanded(
            // Máy hẹp thì tên trang thu nhỏ lại, không bị cắt.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Semantics(
                header: true,
                child: Text(text,
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: -0.5)),
              ),
            ),
          ),
          ...actions,
        ],
      );
}
