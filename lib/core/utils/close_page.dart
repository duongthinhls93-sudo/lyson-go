import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Trang chứa [context] có đang ở trên cùng không. Khách đã rời đi thì không, kể cả lúc trang còn đang trượt ra.
bool isOpenPage(BuildContext context) => context.mounted && (ModalRoute.of(context)?.isCurrent ?? true);

/// Đóng trang sau khi lưu xong, chỉ khi khách còn ở trang này. Khách đã tự rời đi mà vẫn đóng
/// thì mất luôn trang phía trước. [home] là nơi tới khi không có trang trước. Trả lời có đóng hay không.
bool closePage(BuildContext context, {String? home}) {
  if (!isOpenPage(context)) return false;
  if (home != null && !context.canPop()) {
    context.go(home);
  } else {
    Navigator.of(context).pop();
  }
  return true;
}
