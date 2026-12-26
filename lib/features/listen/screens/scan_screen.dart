import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../core/theme/app_theme.dart';
import '../../passport/data/passport.dart';
import '../../reviews/data/visits.dart' show reviewFromQr;
import '../../sights/data/sights.dart';
import '../../trip/data/trip_share.dart';
import '../data/audio_guides.dart';
import '../widgets/scan_frame.dart';

/// Quét mã QR trên bảng ở điểm tham quan để nghe, mã đánh giá ở quầy của cơ sở,
/// hoặc mã lịch chuyến đi bạn bè gửi.
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  late final MobileScannerController _controller;
  late final StreamSubscription<BarcodeCapture> _codes;
  Timer? _forget;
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
    _forget?.cancel();
    _codes.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_done || !mounted) return;
    for (final code in capture.barcodes) {
      if (tripCodeFromQr(code.rawValue) case final trip?) {
        _done = true;
        _forget?.cancel();
        HapticFeedback.mediumImpact();
        context.pushReplacement('/trip/join?d=${Uri.encodeQueryComponent(trip)}');
        return;
      }
      if (reviewFromQr(code.rawValue) case (final place, final secret)?) {
        _done = true;
        _forget?.cancel();
        HapticFeedback.mediumImpact();
        context.pushReplacement('/review/$place?ma=$secret');
        return;
      }
      final id = sightIdFromQr(code.rawValue);
      if (id != null) {
        _done = true;
        _forget?.cancel();
        HapticFeedback.mediumImpact();
        var stamped = false;
        final title = Passport.instance.titleGainedBy(() => stamped = Passport.instance.stamp(id));
        if (stamped) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(say('Đã đóng dấu ${sightById(id)!.name} vào Hộ chiếu Lý Sơn.'
                  '${title == null ? '' : ' Bạn vừa đạt danh hiệu "$title".'}', '${sightById(id)!.shownName} is now stamped in your Lý Sơn Passport.${title == null ? '' : ' You just earned the title "$title".'}')),
            ),
          );
        }
        context.pushReplacement('/listen/$id', extra: listenFromApp);
        return;
      }
    }
    if (capture.barcodes.isEmpty) return;
    if (!_wrongCode) setState(() => _wrongCode = true);
    // Mã lạ ra khỏi khung một lúc thì trở lại lời hướng dẫn.
    _forget?.cancel();
    _forget = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _wrongCode = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dark,
      appBar: AppBar(
        title: Text(say('Quét mã QR', 'Scan QR code')),
        backgroundColor: AppColors.dark,
        foregroundColor: Colors.white,
        titleTextStyle: const TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
        leading: IconButton(
          tooltip: context.canPop() ? say('Quay lại', 'Back') : say('Về Trang chủ', 'Go to Home'),
          icon: Icon(context.canPop() ? LucideIcons.arrowLeft : LucideIcons.house),
          onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _failed
                ? _CameraMessage(icon: LucideIcons.cameraOff, text: _cannotOpen)
                : MobileScanner(
                    controller: _controller,
                    overlayBuilder: (_, __) => ScanFrame(wrongCode: _wrongCode),
                    placeholderBuilder: (_, __) => _CameraMessage(
                      icon: LucideIcons.camera,
                      text: say('Đang mở máy ảnh. Nếu điện thoại hỏi, bạn chọn Cho phép.',
                          'Opening the camera. If your phone asks, tap Allow.'),
                    ),
                    errorBuilder: (_, error, __) => _CameraMessage(
                      icon: LucideIcons.cameraOff,
                      text: error.errorCode == MobileScannerErrorCode.permissionDenied
                          ? say(
                              'App chưa được dùng máy ảnh. Bạn cho phép máy ảnh trong cài đặt, '
                                  'hoặc chọn bài nghe trong danh sách.',
                              'The app may not use the camera. Allow it in your settings, '
                                  'or pick a guide from the list.')
                          : _cannotOpen,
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
                  ValueListenableBuilder(
                    valueListenable: _controller,
                    // Máy ảnh chưa mở được: phần trên đã nói rõ, không mời đưa mã vào khung.
                    builder: (_, camera, hint) => _failed || camera.error != null ? const SizedBox.shrink() : hint!,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          _wrongCode
                              ? say('Mã này không phải mã của Lý Sơn Go. Bạn tìm bảng có tên Lý Sơn Go.',
                                  'This is not a Lý Sơn Go code. Look for a sign with the name Lý Sơn Go.')
                              : say('Đưa mã QR vào trong khung. App tự mở bài nghe, trang đánh giá hoặc lịch bạn bè gửi.',
                                  'Point the camera at the QR code. The audio guide or review page opens by itself.'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15,
                            height: 1.45,
                            fontWeight: FontWeight.w500,
                            color: _wrongCode ? AppColors.scanWarning : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () => context.pushReplacement('/listen'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white70),
                    ),
                    child: Text(say('Chọn trong danh sách', 'Pick from the list')),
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

String get _cannotOpen => say('Không mở được máy ảnh trên máy này. Bạn có thể chọn bài nghe trong danh sách.',
    'The camera could not be opened. You can pick a guide from the list.');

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
