import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/account.dart';
import '../../../core/services/firebase_rest.dart';
import '../../../core/services/google/google_login.dart';
import '../../../core/theme/app_theme.dart';
import '../data/account_sync.dart';
import '../widgets/profile_header.dart';

/// Tài khoản của tôi: tên, email, sao lưu, mật khẩu, đăng xuất, xoá.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _account = Account.instance;
  final _sync = AccountSync.instance;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _account.refresh();
  }

  void _say(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } on FirebaseRestException catch (e) {
      if (mounted) _say(e.messageVi);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _rename() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _TextDialog(title: 'Đổi tên', label: 'Tên của bạn', initial: _account.name, action: 'Lưu'),
    );
    if (name == null || name.trim().isEmpty) return;
    await _run(() => _account.rename(name));
  }

  Future<void> _verify() => _run(() async {
        await _account.sendVerification();
        if (mounted) _say('Đã gửi thư xác minh. Không thấy thì xem mục Thư rác.');
      });

  Future<void> _checkVerified() => _run(() async {
        await _account.refresh();
        if (mounted && !_account.isVerified) _say('Chưa thấy xác minh. Mở thư, bấm vào đường link rồi thử lại.');
      });

  Future<void> _resetPassword() => _run(() async {
        await Account.sendPasswordReset(_account.email);
        if (mounted) _say('Đã gửi thư đổi mật khẩu. Không thấy thì xem mục Thư rác.');
      });

  Future<void> _backUp() => _run(() async {
        final ok = await _sync.sync();
        if (mounted && ok) _say('Đã sao lưu');
      });

  Future<void> _signOut() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Đăng xuất?'),
        content: const Text(
          'Địa điểm đã lưu, con dấu và chuyến đi sẽ được cất trong tài khoản và gỡ khỏi máy này. '
          'Đăng nhập lại là có lại. Sổ chia tiền vẫn ở trên máy.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Ở lại')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Đăng xuất')),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    await _run(() async {
      final saved = await _sync.signOut();
      messenger.showSnackBar(SnackBar(
        content: Text(saved ? 'Đã đăng xuất' : 'Đã đăng xuất. Chưa sao lưu được nên dữ liệu vẫn còn trên máy này.'),
      ));
      _leave();
    });
  }

  static const _deleteWarning =
      'Tài khoản và bản sao dữ liệu sẽ mất hẳn, không lấy lại được. Dữ liệu trên máy này vẫn còn.';

  /// Tài khoản Google không có mật khẩu để hỏi lại, nên phải vừa đăng nhập Google xong.
  Future<void> _deleteGoogle() async {
    final fresh = _account.signedInJustNow;
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xoá tài khoản?'),
        content: Text(fresh
            ? _deleteWarning
            : 'Để chắc đúng là bạn, hãy đăng nhập lại bằng Google. Quay về trang này rồi bấm Xoá tài khoản lần nữa.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Thôi')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: fresh ? TextButton.styleFrom(foregroundColor: AppColors.red) : null,
            child: Text(fresh ? 'Xoá hẳn' : 'Đăng nhập lại'),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    if (fresh) return _deleteNow(null);
    await _run(() async {
      final google = await GoogleLogin.prepare(email: _account.email);
      if (google == null) throw const FirebaseRestException('NETWORK');
      await google.open(back: '/profile');
    });
  }

  Future<void> _delete() async {
    if (!_account.hasPassword) return _deleteGoogle();
    final password = await showDialog<String>(
      context: context,
      builder: (_) => const _TextDialog(
        title: 'Xoá tài khoản?',
        message: _deleteWarning,
        label: 'Nhập mật khẩu để xác nhận',
        action: 'Xoá hẳn',
        secret: true,
      ),
    );
    if (password == null || password.isEmpty || !mounted) return;
    await _deleteNow(password);
  }

  Future<void> _deleteNow(String? password) async {
    final messenger = ScaffoldMessenger.of(context);
    await _run(() async {
      await _sync.deleteAccount(password);
      messenger.showSnackBar(const SnackBar(content: Text('Đã xoá tài khoản')));
      _leave();
    });
  }

  void _leave() {
    if (mounted) context.canPop() ? context.pop() : context.go('/account');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tài khoản của tôi')),
      body: ListenableBuilder(
        listenable: Listenable.merge([_account, _sync]),
        builder: (context, _) {
          if (!_account.isSignedIn) {
            return Center(
              child: ElevatedButton(onPressed: () => context.push('/login'), child: const Text('Đăng nhập')),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              if (_busy) const LinearProgressIndicator(minHeight: 2),
              _row(LucideIcons.userRound, 'Tên', _account.displayName, 'Đổi', _rename),
              _row(
                LucideIcons.mail,
                'Email',
                '${_account.email}\n${_account.isVerified ? 'Đã xác minh' : 'Chưa xác minh'}',
                null,
                null,
              ),
              if (!_account.isVerified)
                Padding(
                  padding: const EdgeInsets.only(left: 40, bottom: 8),
                  child: Wrap(
                    spacing: 8,
                    children: [
                      TextButton(onPressed: _busy ? null : _verify, child: const Text('Gửi lại thư')),
                      TextButton(onPressed: _busy ? null : _checkVerified, child: const Text('Tôi đã xác minh')),
                    ],
                  ),
                ),
              _row(LucideIcons.cloudUpload, 'Sao lưu', syncText(_sync.state), 'Sao lưu ngay', _backUp),
              if (_account.hasPassword)
                _row(LucideIcons.keyRound, 'Mật khẩu', 'Đổi qua thư gửi tới email của bạn', 'Gửi thư', _resetPassword)
              else
                _row(LucideIcons.keyRound, 'Đăng nhập', 'Bằng tài khoản Google, không cần mật khẩu', null, null),
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: _busy ? null : _signOut,
                style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
                child: const Text('Đăng xuất'),
              ),
              const SizedBox(height: 8),
              // Mất tài khoản chủ app thì người khác có thể đăng ký lại đúng email đó.
              if (_account.role == AccountRole.guest || _account.role == AccountRole.helper)
                TextButton(
                  onPressed: _busy ? null : _delete,
                  style: TextButton.styleFrom(
                      foregroundColor: AppColors.red, minimumSize: const Size(double.infinity, 48)),
                  child: const Text('Xoá tài khoản'),
                )
              else
                Text(
                  _account.isOwner
                      ? 'Đây là tài khoản chủ app nên không xoá được ở đây.'
                      : _account.rulesReady == false
                          ? 'Tạm thời chưa xoá được tài khoản. Thử lại sau.'
                          : 'Cần có mạng để xoá tài khoản.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13, color: AppColors.muted),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _row(IconData icon, String title, String value, String? action, VoidCallback? onTap) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(icon, color: AppColors.teal, size: 22),
        minLeadingWidth: 24,
        title: Text(title, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
        subtitle: Text(value, style: const TextStyle(fontSize: 15, height: 1.45, color: AppColors.text)),
        trailing: action == null ? null : TextButton(onPressed: _busy ? null : onTap, child: Text(action)),
      );
}

class _TextDialog extends StatefulWidget {
  final String title, label, action, initial;
  final String? message;
  final bool secret;
  const _TextDialog({
    required this.title,
    required this.label,
    required this.action,
    this.initial = '',
    this.message,
    this.secret = false,
  });

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.message case final m?) ...[Text(m), const SizedBox(height: 16)],
            TextField(
              controller: _text,
              autofocus: true,
              obscureText: widget.secret,
              maxLength: widget.secret ? null : 40,
              decoration: InputDecoration(labelText: widget.label, counterText: ''),
              onSubmitted: (v) => Navigator.pop(context, v),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Thôi')),
          TextButton(
            onPressed: () => Navigator.pop(context, _text.text),
            style: widget.secret ? TextButton.styleFrom(foregroundColor: AppColors.red) : null,
            child: Text(widget.action),
          ),
        ],
      );
}
