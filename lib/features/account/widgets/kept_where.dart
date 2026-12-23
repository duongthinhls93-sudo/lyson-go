import '../../../core/services/language.dart';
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
              ? say('$what chỉ lưu trên điện thoại này. Đăng nhập ở tab Cá nhân để không mất khi đổi máy.',
                  '$what: saved on this phone only. Sign in on the Profile tab so you keep them when you change phones.')
              : AccountSync.instance.state == SyncState.saved
                  ? say('$what đã có bản sao trong tài khoản của bạn.', '$what: backed up in your account.')
                  : say('$what đang lưu trên điện thoại này, chưa sao lưu vào tài khoản.',
                      '$what: saved on this phone, not backed up to your account yet.'),
          style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted),
        ),
      );
}
