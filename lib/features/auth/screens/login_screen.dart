import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../data/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  bool _otpSent = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  String _formatPhone(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('84') && digits.length > 2) return '0${digits.substring(2)}';
    return digits;
  }

  Future<void> _sendOtp() async {
    final phone = _formatPhone(_phoneCtrl.text);
    if (phone.length < 9) {
      setState(() => _error = 'Số điện thoại không hợp lệ');
      return;
    }
    setState(() { _loading = true; _error = null; });
    final ok = await AuthService.instance.sendOtp(phone);
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (ok) {
        _otpSent = true;
      } else {
        _error = 'Không gửi được mã. Thử lại sau.';
      }
    });
  }

  Future<void> _verify() async {
    final phone = _formatPhone(_phoneCtrl.text);
    final otp = _otpCtrl.text.trim();
    if (otp.length != 4) {
      setState(() => _error = 'Nhập mã 4 chữ số');
      return;
    }
    setState(() { _loading = true; _error = null; });
    final ok = await AuthService.instance.verifyOtp(phone, otp);
    if (!mounted) return;
    if (ok) {
      context.go('/account');
    } else {
      setState(() { _loading = false; _error = 'Mã xác nhận không đúng'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('Đăng nhập'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.placeholder,
                  borderRadius: BorderRadius.circular(32),
                ),
                alignment: Alignment.center,
                child: Icon(Icons.person_outline, color: AppColors.teal, size: 32),
              ),
              const SizedBox(height: 20),
              const Text(
                'Chào mừng đến Lý Sơn Go',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                'Đăng nhập để đặt chỗ, viết đánh giá và nhận ưu đãi',
                style: TextStyle(fontSize: 14, color: AppColors.muted),
              ),
              const SizedBox(height: 28),
              const Text('Số điện thoại', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                enabled: !_otpSent,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(11),
                ],
                decoration: InputDecoration(
                  hintText: '0901 234 567',
                  prefixIcon: Padding(
                    padding: const EdgeInsets.only(left: 14, top: 12, bottom: 12, right: 8),
                    child: Text('+84', style: TextStyle(fontSize: 15, color: AppColors.muted)),
                  ),
                ),
              ),
              if (_otpSent) ...[
                const SizedBox(height: 20),
                const Text('Mã xác nhận', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextField(
                  controller: _otpCtrl,
                  keyboardType: TextInputType.number,
                  autofocus: true,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                  decoration: const InputDecoration(
                    hintText: '4 chữ số',
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Nhập bất kỳ 4 số để xác nhận (bản thử nghiệm)',
                  style: TextStyle(fontSize: 12, color: AppColors.muted, fontStyle: FontStyle.italic),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: TextStyle(fontSize: 13, color: AppColors.red)),
              ],
              const SizedBox(height: 24),
              SizedBox(
                height: 52,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : (_otpSent ? _verify : _sendOtp),
                  child: _loading
                      ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Text(_otpSent ? 'Xác nhận' : 'Gửi mã xác nhận'),
                ),
              ),
              if (_otpSent) ...[
                const SizedBox(height: 12),
                Center(
                  child: TextButton(
                    onPressed: () => setState(() { _otpSent = false; _otpCtrl.clear(); _error = null; }),
                    child: const Text('Đổi số điện thoại'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
