import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../services/language.dart';

/// Nút đầu thanh tiêu đề khi trang mở thẳng từ đường dẫn, hoặc app vừa tải lại:
/// không có trang trước để quay lại nên phải có lối về [to].
/// Trả về null khi có trang trước, lúc đó Flutter tự hiện nút quay lại.
Widget? homeLeading(BuildContext context, {String to = '/home'}) {
  if (GoRouter.maybeOf(context) == null) return null;
  if (ModalRoute.of(context)?.impliesAppBarDismissal ?? true) return null;
  final home = to == '/home';
  return IconButton(
    tooltip: home ? say('Về Trang chủ', 'Go to Home') : say('Quay lại', 'Back'),
    icon: Icon(home ? LucideIcons.house : LucideIcons.arrowLeft),
    onPressed: () => context.go(to),
  );
}
