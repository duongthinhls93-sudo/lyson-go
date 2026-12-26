import 'package:flutter/material.dart';
import '../../../core/services/account.dart';
import '../../../core/services/firebase_rest.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';

/// Nhắc khách bấm vào đường link trong thư xác minh, trước khi làm việc cần đúng người.
class VerifyEmail extends StatefulWidget {
  /// Hỏi lại Firebase. Mặc định chỉ tải lại tài khoản.
  final Future<void> Function()? refresh;
  const VerifyEmail({super.key, this.refresh});

  @override
  State<VerifyEmail> createState() => _VerifyEmailState();
}

class _VerifyEmailState extends State<VerifyEmail> {
  final _account = Account.instance;
  bool _busy = false;
  String? _note;

  Future<void> _run(Future<String?> Function() action) async {
    setState(() {
      _busy = true;
      _note = null;
    });
    String? note;
    try {
      note = await action();
    } on FirebaseRestException catch (e) {
      note = e.messageVi;
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _note = note;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(say('Xác minh email trước', 'Verify your email first'),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(
            say('Mở thư gửi tới ${_account.email}, bấm vào đường link trong đó, rồi quay lại đây. Không thấy thì xem mục Thư rác.',
                'Open the email we sent to ${_account.email}, tap the link in it, then come back here. If you cannot find it, check your spam folder.'),
            style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.muted),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _busy
                ? null
                : () => _run(() async {
                      await (widget.refresh ?? _account.refresh)();
                      return _account.isVerified
                          ? null
                          : say('Chưa thấy xác minh. Bấm vào đường link trong thư rồi thử lại.',
                              'Not verified yet. Tap the link in the email, then try again.');
                    }),
            child: Text(_busy ? say('Đang kiểm tra', 'Checking') : say('Tôi đã xác minh', 'I have verified it')),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _busy
                ? null
                : () => _run(() async {
                      await _account.sendVerification();
                      return say('Đã gửi thư.', 'Email sent.');
                    }),
            child: Text(say('Gửi lại thư xác minh', 'Send the email again')),
          ),
          if (_note case final note?)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(note, style: const TextStyle(fontSize: 14, color: AppColors.red)),
            ),
        ],
      );
}
