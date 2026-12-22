import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../core/theme/app_theme.dart';
import '../data/audio_guides.dart';

/// Quét mã QR trên bảng ở điểm tham quan rồi mở bài nghe.
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  late final MobileScannerController _controller;
  late final StreamSubscription<BarcodeCapture> _codes;
  bool _done = false;
  bool _wrongCode = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      // Thư viện đọc mã để sẵn trong app, không tải từ trang khác.
      MobileScannerPlatform.instance.setBarcodeLibraryScriptUrl(Uri.base.resolve('zxing/zxing.min.js').toString());
    }
    _controller = MobileScannerController(formats: const [BarcodeFormat.qrCode], autoStart: false);
    _codes = _controller.barcodes.listen(_onDetect, onError: (Object _) {});
    _start();
  }

  Future<void> _start() async {
    try {
      await _controller.start();
    } catch (_) {
      // Lỗi ngoài dự kiến của thư viện: vẫn phải báo, không để màn hình chờ mãi.
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _codes.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_done || !mounted) return;
    for (final code in capture.barcodes) {
      final id = sightIdFromQr(code.rawValue);
      if (id != null) {
        _done = true;
        context.pushReplacement('/listen/$id');
        return;
      }
    }
    if (capture.barcodes.isNotEmpty && !_wrongCode) setState(() => _wrongCode = true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quét mã QR')),
      body: Column(
        children: [
          Expanded(
            child: ColoredBox(
              color: AppColors.dark,
              child: _failed
                  ? const _CameraMessage(icon: Icons.no_photography_outlined, text: _cannotOpen)
                  : MobileScanner(
                      controller: _controller,
                      placeholderBuilder: (_, __) => const _CameraMessage(
                        icon: Icons.photo_camera_outlined,
                        text: 'Đang mở máy ảnh. Nếu điện thoại hỏi, bạn chọn Cho phép.',
                      ),
                      errorBuilder: (_, error, __) => _CameraMessage(
                        icon: Icons.no_photography_outlined,
                        text: error.errorCode == MobileScannerErrorCode.permissionDenied
                            ? 'App chưa được dùng máy ảnh. Bạn cho phép trong cài đặt của trình duyệt, '
                                'hoặc chọn bài nghe trong danh sách.'
                            : _cannotOpen,
                      ),
                    ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      _wrongCode
                          ? 'Mã này không phải mã nghe của Lý Sơn Go. Bạn tìm bảng có tên Lý Sơn Go.'
                          : 'Đưa mã QR trên bảng vào giữa khung hình.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.45,
                        fontWeight: FontWeight.w500,
                        color: _wrongCode ? AppColors.redText : AppColors.text,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => context.pushReplacement('/listen'),
                    child: const Text('Chọn trong danh sách'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

const _cannotOpen = 'Không mở được máy ảnh trên máy này. Bạn có thể quét bằng ứng dụng Máy ảnh '
    'của điện thoại, hoặc chọn bài nghe trong danh sách.';

class _CameraMessage extends StatelessWidget {
  final IconData icon;
  final String text;
  const _CameraMessage({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.dark,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 40),
              const SizedBox(height: 14),
              Text(
                text,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
