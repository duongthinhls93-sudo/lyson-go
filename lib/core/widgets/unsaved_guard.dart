import 'package:flutter/material.dart';
import '../services/language.dart';
import '../theme/app_theme.dart';

/// Trang có ô nhập: bấm quay lại khi còn chỗ chưa lưu thì hỏi trước, khỏi mất chữ đã gõ.
class UnsavedGuard extends StatelessWidget {
  /// Các ô nhập của trang, để biết lúc nào khách gõ.
  final Listenable? fields;
  final bool Function() changed;
  final Widget child;
  const UnsavedGuard({super.key, this.fields, required this.changed, required this.child});

  static Future<bool> ask(BuildContext context) async =>
      await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: Text(say('Bạn chưa bấm Lưu', 'You have not saved')),
          content: Text(say('Những chỗ vừa sửa sẽ mất.', 'Your changes will be lost.')),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(say('Ở lại', 'Stay'))),
            TextButton(
              onPressed: () => Navigator.pop(dialog, true),
              style: TextButton.styleFrom(foregroundColor: AppColors.red),
              child: Text(say('Bỏ thay đổi', 'Discard')),
            ),
          ],
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: fields ?? const AlwaysStoppedAnimation(0),
        builder: (context, child) => PopScope(
          canPop: !changed(),
          onPopInvokedWithResult: (popped, _) async {
            if (popped) return;
            final navigator = Navigator.of(context);
            if (await ask(context) && context.mounted) navigator.pop();
          },
          child: child!,
        ),
        child: child,
      );
}
