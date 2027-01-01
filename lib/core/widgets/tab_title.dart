import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Tên trang ở đầu một tab, các nút nhỏ nằm bên phải.
class TabTitle extends StatelessWidget {
  final String text;
  final List<Widget> actions;
  const TabTitle(this.text, {super.key, this.actions = const []});

  @override
  Widget build(BuildContext context) {
    // Máy hẹp thì tên trang thu nhỏ lại, không bị cắt.
    final title = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Semantics(
        header: true,
        child: Text(text, style: AppTheme.display(29)),
      ),
    );
    // Khách để cỡ chữ rất to thì các nút xuống hàng dưới.
    if (actions.isNotEmpty && MediaQuery.textScalerOf(context).scale(1) > 1.5) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [title, Wrap(spacing: 8, runSpacing: 6, children: actions)],
      );
    }
    return Row(spacing: 8, children: [Expanded(child: title), ...actions]);
  }
}
