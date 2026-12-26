import '../../../core/services/language.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/account.dart';
import '../../../core/services/firebase_rest.dart';
import '../../../core/services/google/google_login.dart';
import '../../../core/theme/app_theme.dart';

bool looksLikeEmail(String s) => RegExp(r'^[^@\s/]+@[^@\s/]+\.[^@\s/]+$').hasMatch(s.trim());

/// Ô đăng nhập và tạo tài khoản, dùng chung cho khách và người quản trị.
class LoginForm extends StatefulWidget {
  final bool allowSignUp;

  /// Gọi sau khi vào được tài khoản. [created] là true nếu vừa tạo mới.
  final void Function(bool created)? onDone;

  /// Khách vừa từ trang Google về, cần làm nốt.
  final GoogleReturn? google;

  /// Trang mở lại sau khi đăng nhập bằng Google.
  final String? back;
  const LoginForm({super.key, this.allowSignUp = true, this.onDone, this.google, this.back});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _signUp = false;
  bool _busy = false;
  bool _hide = true;
  String? _error;
  String? _info;

  GoogleLogin? _google;

  @override
  void initState() {
    super.initState();
    if (widget.google case final google?) {
      _run(() async {
        final created = await google.finish();
        if (mounted) widget.onDone?.call(created);
      });
    }
    if (!GoogleLogin.blockedHere) _prepareGoogle();
  }

  Future<void> _prepareGoogle() async {
    final google = await GoogleLogin.prepare();
    if (mounted) setState(() => _google = google);
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = _info = null;
    });
    try {
      await action();
    } on FirebaseRestException catch (e) {
      if (mounted) setState(() => _error = e.messageVi);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _submit() {
    if (_busy) return;
    final problem = _signUp && _name.text.trim().isEmpty
        ? say('Nhập tên của bạn.', 'Enter your name.')
        : !looksLikeEmail(_email.text)
            ? say('Nhập đúng địa chỉ email.', 'Enter a valid email address.')
            : _password.text.isEmpty
                ? say('Nhập mật khẩu.', 'Enter your password.')
                : _signUp && _password.text.length < Account.minPassword
                    ? say('Mật khẩu cần ít nhất ${Account.minPassword} ký tự.',
                        'The password needs at least ${Account.minPassword} characters.')
                    : null;
    if (problem != null) {
      setState(() {
        _error = problem;
        _info = null;
      });
      return;
    }
    final created = _signUp;
    _run(() async {
      if (created) {
        await Account.instance.signUp(name: _name.text, email: _email.text, password: _password.text);
      } else {
        await Account.instance.signIn(_email.text, _password.text);
      }
      TextInput.finishAutofillContext();
      if (mounted) widget.onDone?.call(created);
    });
  }

  void _forgot() {
    if (!looksLikeEmail(_email.text)) {
      setState(() {
        _error = say('Nhập email ở ô trên rồi bấm lại Quên mật khẩu.',
            'Enter your email above, then tap Forgot password again.');
        _info = null;
      });
      return;
    }
    _run(() async {
      await Account.sendPasswordReset(_email.text);
      if (mounted) {
        setState(() =>
            _info = say('Nếu email này có tài khoản, thư đặt lại mật khẩu đã được gửi. Không thấy thì xem mục Thư rác.',
                'If this email has an account, we have sent a password reset email. If you do not see it, check your spam folder.'));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_signUp) ...[
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              maxLength: 40,
              autofillHints: const [AutofillHints.name],
              decoration: InputDecoration(labelText: say('Tên của bạn', 'Your name'), counterText: ''),
            ),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autocorrect: false,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(labelText: 'Email'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _password,
            obscureText: _hide,
            autofillHints: [_signUp ? AutofillHints.newPassword : AutofillHints.password],
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: say('Mật khẩu', 'Password'),
              helperText: _signUp ? say('Ít nhất ${Account.minPassword} ký tự',
                  'At least ${Account.minPassword} characters') : null,
              suffixIcon: IconButton(
                tooltip: _hide ? say('Hiện mật khẩu', 'Show password') : say('Ẩn mật khẩu', 'Hide password'),
                icon: Icon(_hide ? LucideIcons.eye : LucideIcons.eyeOff, size: 20),
                onPressed: () => setState(() => _hide = !_hide),
              ),
            ),
          ),
          if (!_signUp)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: _busy ? null : _forgot, child: Text(say('Quên mật khẩu?',
                  'Forgot password?'))),
            ),
          if (_error ?? _info case final message?) ...[
            const SizedBox(height: 8),
            Semantics(
              liveRegion: true,
              child: Text(
                message,
                style:
                    TextStyle(fontSize: 14, height: 1.4, color: _error != null ? AppColors.red : AppColors.greenDark),
              ),
            ),
          ],
          if (_signUp) ...[
            const SizedBox(height: 16),
            _Consent(say('Khi tạo tài khoản, bạn', 'By creating an account, you')),
          ],
          const SizedBox(height: 16),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: _busy ? null : _submit,
              child: _busy
                  ? const SizedBox(
                      width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(_signUp ? say('Tạo tài khoản', 'Create account') : say('Đăng nhập', 'Sign in')),
            ),
          ),
          if (widget.allowSignUp) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: _busy
                  ? null
                  : () => setState(() {
                        _signUp = !_signUp;
                        _error = _info = null;
                      }),
              child: Text(_signUp ? say('Đã có tài khoản? Đăng nhập',
                  'Already have an account? Sign in') : say('Chưa có tài khoản? Tạo tài khoản',
                  'No account yet? Create one')),
            ),
          ],
          if (GoogleLogin.blockedHere) ...[
            const SizedBox(height: 16),
            Text(
              say('Muốn đăng nhập bằng Google, hãy mở app bằng Safari hoặc Chrome. '
              'Google không cho đăng nhập trong trình duyệt của Zalo, Facebook.', 'To sign in with Google, open the app in Safari or Chrome. Google does not allow sign-in inside the Zalo or Facebook browser.'),
              style: TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted),
            ),
          ],
          if (_google case final google?) ...[
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: Divider(color: AppColors.border)),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text(say('hoặc', 'or'), style: TextStyle(fontSize: 13, color: AppColors.muted)),
              ),
              Expanded(child: Divider(color: AppColors.border)),
            ]),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _busy ? null : () => google.open(back: widget.back),
              icon: Image.asset('assets/brand/google_g.png', width: 20, height: 20, excludeFromSemantics: true),
              label: Text(say('Đăng nhập bằng Google', 'Sign in with Google')),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 52),
                backgroundColor: Colors.white,
                foregroundColor: AppColors.text,
                side: const BorderSide(color: AppColors.border),
              ),
            ),
            if (widget.allowSignUp && !_signUp) ...[
              const SizedBox(height: 12),
              _Consent(say('Lần đầu dùng Google, app sẽ tạo tài khoản mới. Khi đó bạn',
                  'The first time you use Google, the app creates a new account. By doing so, you')),
            ],
          ],
        ],
      ),
    );
  }
}

class _Consent extends StatelessWidget {
  final String start;
  const _Consent(this.start);

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
          say('$start đồng ý để app lưu tên, email, địa điểm đã lưu, con dấu, bài đã nghe và chuyến đi '
        '(kể cả ghi chú) trên Firebase của Google. Chỉ dùng để giữ dữ liệu cho bạn khi đổi máy. '
        'Khách khác không xem được, chỉ người quản lý Firebase của app có thể xem. '
        'Bạn xoá được tài khoản bất cứ lúc nào.', "$start agree that the app stores your name, email, saved places, stamps, audio guides you have heard and your trip (including notes) on Google Firebase. This is only used to keep your data when you change phones. Other guests cannot see it. Only the person who runs the app's Firebase can. You can delete your account at any time."),
          style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted),
        ),
        TextButton(
          onPressed: () => context.push('/privacy'),
          style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 44)),
          child: Text(say('Đọc Quyền riêng tư và điều khoản', 'Read Privacy and terms')),
        ),
      ]);
}
