import '../../../core/services/language.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/account.dart';
import '../../../core/services/firebase_rest.dart';
import '../../../core/services/google/google_login.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/close_page.dart';
import '../data/account_sync.dart';
import '../widgets/profile_header.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/home_leading.dart';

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
      builder: (_) => _TextDialog(title: say('Đổi tên',
          'Change name'), label: say('Tên của bạn',
          'Your name'), initial: _account.name, action: say('Lưu',
          'Save')),
    );
    if (name == null || name.trim().isEmpty) return;
    await _run(() => _account.rename(name));
  }

  Future<void> _verify() => _run(() async {
        await _account.sendVerification();
        if (mounted) {
          _say(say('Đã gửi thư xác minh. Không thấy thì xem mục Thư rác.',
            'Verification email sent. If you do not see it, check your spam folder.'));
        }
      });

  Future<void> _checkVerified() => _run(() async {
        await _account.refresh();
        if (mounted && !_account.isVerified) {
          _say(say('Chưa thấy xác minh. Mở thư, bấm vào đường link rồi thử lại.',
            'Not verified yet. Open the email, tap the link, then try again.'));
        }
      });

  Future<void> _resetPassword() => _run(() async {
        await Account.sendPasswordReset(_account.email);
        if (mounted) {
          _say(say('Đã gửi thư đổi mật khẩu. Không thấy thì xem mục Thư rác.',
            'Password reset email sent. If you do not see it, check your spam folder.'));
        }
      });

  Future<void> _backUp() => _run(() async {
        final ok = await _sync.sync();
        if (mounted && ok) _say(say('Đã sao lưu', 'Backed up'));
      });

  Future<void> _signOut() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(say('Đăng xuất?', 'Sign out?')),
        content: Text(
          say('Địa điểm đã lưu, con dấu và chuyến đi sẽ được cất trong tài khoản và gỡ khỏi máy này. '
          'Đăng nhập lại là có lại. Sổ chia tiền vẫn ở trên máy.', 'Your saved places, stamps and trip will be kept in your account and removed from this phone. Sign in again to get them back. The shared expenses stay on this phone.'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(say('Ở lại', 'Stay signed in'))),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(say('Đăng xuất', 'Sign out'))),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    await _run(() async {
      final saved = await _sync.signOut();
      messenger.showSnackBar(SnackBar(
        content: Text(saved ? say('Đã đăng xuất',
            'Signed out') : say('Đã đăng xuất. Chưa sao lưu được nên dữ liệu vẫn còn trên máy này.',
            'Signed out. The backup did not go through, so your data is still on this phone.')),
      ));
      _leave();
    });
  }

  static String get _deleteWarning => say(
      'Tài khoản, bản sao dữ liệu và các đánh giá bạn đã viết sẽ mất hẳn, không lấy lại được. Dữ liệu trên máy này vẫn còn.',
      'Your account, its backup and the reviews you wrote will be gone for good and cannot be restored. The data on this phone stays.');

  /// Tài khoản Google không có mật khẩu để hỏi lại, nên phải vừa đăng nhập Google xong.
  Future<void> _deleteGoogle() async {
    final fresh = _account.signedInJustNow;
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(say('Xoá tài khoản?', 'Delete account?')),
        content: Text(fresh
            ? _deleteWarning
            : say('Để chắc đúng là bạn, hãy đăng nhập lại bằng Google. Quay về trang này rồi bấm Xoá tài khoản lần nữa.',
                'To make sure it is you, please sign in with Google again. Then come back to this page and tap Delete account once more.')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(say('Thôi', 'Cancel'))),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: fresh ? TextButton.styleFrom(foregroundColor: AppColors.red) : null,
            child: Text(fresh ? say('Xoá hẳn', 'Delete for good') : say('Đăng nhập lại', 'Sign in again')),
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
      builder: (_) => _TextDialog(
        title: say('Xoá tài khoản?', 'Delete account?'),
        message: _deleteWarning,
        label: say('Nhập mật khẩu để xác nhận', 'Enter your password to confirm'),
        action: say('Xoá hẳn', 'Delete for good'),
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
      messenger.showSnackBar(SnackBar(content: Text(say('Đã xoá tài khoản', 'Account deleted'))));
      _leave();
    });
  }

  void _leave() {
    if (mounted) closePage(context, home: '/account');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: homeLeading(context, to: '/account'), title: Text(say('Tài khoản của tôi', 'My account'))),
      body: ListenableBuilder(
        listenable: Listenable.merge([_account, _sync]),
        builder: (context, _) {
          if (!_account.isSignedIn) {
            return SingleChildScrollView(
              child: EmptyView(
                icon: LucideIcons.circleUserRound,
                title: say('Bạn chưa đăng nhập', 'You are not signed in'),
                text: say('Đăng nhập để giữ địa điểm đã lưu, con dấu và chuyến đi khi đổi máy.',
                    'Sign in to keep your saved places, stamps and trip when you change phones.'),
                action: say('Đăng nhập', 'Sign in'),
                onAction: () => context.push('/login'),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              if (_busy) const LinearProgressIndicator(minHeight: 2),
              _row(LucideIcons.userRound, say('Tên', 'Name'), _account.displayName, say('Đổi', 'Change'), _rename),
              _row(
                LucideIcons.mail,
                'Email',
                say('${_account.email}\n${_account.isVerified ? 'Đã xác minh' : 'Chưa xác minh'}',
                    '${_account.email}\n${_account.isVerified ? 'Verified' : 'Not verified yet'}'),
                null,
                null,
              ),
              if (!_account.isVerified)
                Padding(
                  padding: const EdgeInsets.only(left: 40, bottom: 8),
                  child: Wrap(
                    spacing: 8,
                    children: [
                      TextButton(onPressed: _busy ? null : _verify, child: Text(say('Gửi lại thư', 'Send again'))),
                      TextButton(onPressed: _busy ? null : _checkVerified, child: Text(say('Tôi đã xác minh',
                          'I have verified it'))),
                    ],
                  ),
                ),
              _row(LucideIcons.cloudUpload, say('Sao lưu',
                  'Backup'), syncText(_sync.state), say('Sao lưu ngay',
                  'Back up now'), _backUp),
              if (_account.hasPassword)
                _row(LucideIcons.keyRound, say('Mật khẩu',
                    'Password'), say('Đổi qua thư gửi tới email của bạn',
                    'Change it through an email we send you'), say('Gửi thư',
                    'Send email'), _resetPassword)
              else
                _row(LucideIcons.keyRound, say('Đăng nhập',
                    'Sign-in'), say('Bằng tài khoản Google, không cần mật khẩu',
                    'With your Google account, no password needed'), null, null),
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: _busy ? null : _signOut,
                style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
                child: Text(say('Đăng xuất', 'Sign out')),
              ),
              const SizedBox(height: 8),
              // Mất tài khoản chủ app thì người khác có thể đăng ký lại đúng email đó.
              if (_account.role == AccountRole.guest || _account.role == AccountRole.helper)
                TextButton(
                  onPressed: _busy ? null : _delete,
                  style: TextButton.styleFrom(
                      foregroundColor: AppColors.red, minimumSize: const Size(double.infinity, 48)),
                  child: Text(say('Xoá tài khoản', 'Delete account')),
                )
              else
                Text(
                  _account.isOwner
                      ? say('Đây là tài khoản chủ app nên không xoá được ở đây.',
                          "This is the app owner's account, so it cannot be deleted here.")
                      : _account.rulesReady == false
                          ? say('Tạm thời chưa xoá được tài khoản. Thử lại sau.',
                              'The account cannot be deleted right now. Please try again later.')
                          : say('Cần có mạng để xoá tài khoản.',
                              'You need an internet connection to delete the account.'),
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
          TextButton(onPressed: () => Navigator.pop(context), child: Text(say('Thôi', 'Cancel'))),
          TextButton(
            onPressed: () => Navigator.pop(context, _text.text),
            style: widget.secret ? TextButton.styleFrom(foregroundColor: AppColors.red) : null,
            child: Text(widget.action),
          ),
        ],
      );
}
