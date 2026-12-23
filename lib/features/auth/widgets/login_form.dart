import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
        ? 'Nhập tên của bạn.'
        : !looksLikeEmail(_email.text)
            ? 'Nhập đúng địa chỉ email.'
            : _password.text.isEmpty
                ? 'Nhập mật khẩu.'
                : _signUp && _password.text.length < Account.minPassword
                    ? 'Mật khẩu cần ít nhất ${Account.minPassword} ký tự.'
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
        _error = 'Nhập email ở ô trên rồi bấm lại Quên mật khẩu.';
        _info = null;
      });
      return;
    }
    _run(() async {
      await Account.sendPasswordReset(_email.text);
      if (mounted) {
        setState(() =>
            _info = 'Nếu email này có tài khoản, thư đặt lại mật khẩu đã được gửi. Không thấy thì xem mục Thư rác.');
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
              decoration: const InputDecoration(labelText: 'Tên của bạn', counterText: ''),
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
              labelText: 'Mật khẩu',
              helperText: _signUp ? 'Ít nhất ${Account.minPassword} ký tự' : null,
              suffixIcon: IconButton(
                tooltip: _hide ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
                icon: Icon(_hide ? LucideIcons.eye : LucideIcons.eyeOff, size: 20),
                onPressed: () => setState(() => _hide = !_hide),
              ),
            ),
          ),
          if (!_signUp)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: _busy ? null : _forgot, child: const Text('Quên mật khẩu?')),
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
            const _Consent('Khi tạo tài khoản, bạn'),
          ],
          const SizedBox(height: 16),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: _busy ? null : _submit,
              child: _busy
                  ? const SizedBox(
                      width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(_signUp ? 'Tạo tài khoản' : 'Đăng nhập'),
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
              child: Text(_signUp ? 'Đã có tài khoản? Đăng nhập' : 'Chưa có tài khoản? Tạo tài khoản'),
            ),
          ],
          if (GoogleLogin.blockedHere) ...[
            const SizedBox(height: 16),
            const Text(
              'Muốn đăng nhập bằng Google, hãy mở app bằng Safari hoặc Chrome. '
              'Google không cho đăng nhập trong trình duyệt của Zalo, Facebook.',
              style: TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted),
            ),
          ],
          if (_google case final google?) ...[
            const SizedBox(height: 12),
            const Row(children: [
              Expanded(child: Divider(color: AppColors.border)),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text('hoặc', style: TextStyle(fontSize: 13, color: AppColors.muted)),
              ),
              Expanded(child: Divider(color: AppColors.border)),
            ]),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _busy ? null : () => google.open(back: widget.back),
              icon: Image.asset('assets/brand/google_g.png', width: 20, height: 20, excludeFromSemantics: true),
              label: const Text('Đăng nhập bằng Google'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 52),
                backgroundColor: Colors.white,
                foregroundColor: AppColors.text,
                side: const BorderSide(color: AppColors.border),
              ),
            ),
            if (widget.allowSignUp && !_signUp) ...[
              const SizedBox(height: 12),
              const _Consent('Lần đầu dùng Google, app sẽ tạo tài khoản mới. Khi đó bạn'),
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
  Widget build(BuildContext context) => Text(
        '$start đồng ý để app lưu tên, email, địa điểm đã lưu, con dấu, bài đã nghe và chuyến đi '
        '(kể cả ghi chú) trên Firebase của Google. Chỉ dùng để giữ dữ liệu cho bạn khi đổi máy. '
        'Khách khác không xem được, chỉ người quản lý Firebase của app có thể xem. '
        'Bạn xoá được tài khoản bất cứ lúc nào.',
        style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted),
      );
}
