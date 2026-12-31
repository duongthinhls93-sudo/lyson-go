import '../../../core/services/language.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/account.dart';
import '../../../core/services/google/google_login.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/close_page.dart';
import '../widgets/login_form.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _google = GoogleLogin.takeReturn();

  @override
  Widget build(BuildContext context) {
    void leave() => context.canPop() ? context.pop() : context.go('/account');
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(LucideIcons.arrowLeft), tooltip: say('Quay lại',
            'Back'), onPressed: leave),
        title: Text(say('Tài khoản', 'Account')),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Image.asset('assets/brand/logo.webp', width: 72, height: 72, semanticLabel: 'Logo Lý Sơn Go'),
            ),
            const SizedBox(height: 16),
            Text(say('Giữ dữ liệu khi đổi máy',
                'Keep your data when you change phones'), style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(
              say('Địa điểm đã lưu, con dấu và chuyến đi sẽ theo tài khoản của bạn. Không có tài khoản vẫn dùng được app.',
                  'Your saved places, stamps and trip will follow your account. You can use the app without one.'),
              style: TextStyle(fontSize: 14, height: 1.5, color: AppColors.muted),
            ),
            const SizedBox(height: 24),
            LoginForm(
              google: _google,
              back: _google?.back,
              onDone: (created) {
                final messenger = ScaffoldMessenger.of(context);
                // Khách bỏ đi trong lúc chờ đăng nhập thì để yên trang đang xem.
                if (isOpenPage(context)) _google?.back == null ? leave() : context.go(_google!.back!);
                messenger.showSnackBar(SnackBar(
                  content: Text(created && !Account.instance.isVerified
                      ? say('Đã tạo tài khoản. Mở email để xác minh, nhớ xem cả mục Thư rác.',
                          'Account created. Open the email we sent to verify it, and check your spam folder too.')
                      : say('Xin chào ${Account.instance.displayName}', 'Hello ${Account.instance.displayName}')),
                ));
              },
            ),
          ],
        ),
      ),
    );
  }
}
