import 'package:flutter/material.dart';
import '../../../core/services/account.dart';
import '../../../core/theme/app_theme.dart';
import '../data/account_sync.dart';

/// Nói thật cho khách biết dữ liệu đang nằm ở đâu.
class KeptWhere extends StatelessWidget {
  final String what;
  const KeptWhere(this.what, {super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([Account.instance, AccountSync.instance]),
        builder: (_, __) => Text(
          !Account.instance.isSignedIn
              ? '$what chỉ lưu trên điện thoại này. Đăng nhập ở tab Cá nhân để không mất khi đổi máy.'
              : AccountSync.instance.state == SyncState.saved
                  ? '$what đã có bản sao trong tài khoản của bạn.'
                  : '$what đang lưu trên điện thoại này, chưa sao lưu vào tài khoản.',
          style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted),
        ),
      );
}
