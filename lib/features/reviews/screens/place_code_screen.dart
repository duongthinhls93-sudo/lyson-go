import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../core/services/firebase_rest.dart';
import '../../../core/theme/app_theme.dart';
import '../../booking/data/sample_places.dart';
import '../../passport/services/share_image.dart';
import '../../trip/screens/trip_share_screen.dart' show copyText;
import '../data/code_sign.dart';
import '../data/visits.dart';

/// Mã QR để khách viết đánh giá. Dành cho người quản lý cơ sở và quản trị.
class PlaceCodeScreen extends StatefulWidget {
  final Place place;
  const PlaceCodeScreen({super.key, required this.place});

  static void open(BuildContext context, Place place) =>
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => PlaceCodeScreen(place: place)));

  @override
  State<PlaceCodeScreen> createState() => _PlaceCodeScreenState();
}

class _PlaceCodeScreenState extends State<PlaceCodeScreen> {
  String? _code, _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _run(() async => _code = await PlaceCodes.load(widget.place.id));
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    String? error;
    try {
      await action();
    } on FirebaseRestException catch (e) {
      error = e.code.contains('PERMISSION_DENIED')
          ? 'Chưa mở được mã. Có thể chủ app chưa cập nhật quy tắc bảo mật, hoặc bạn không còn quản lý cơ sở này.'
          : e.messageVi;
    } catch (_) {
      error = 'Chưa tạo được ảnh. Bạn chụp màn hình trang này để in.';
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _error = error;
      });
    }
  }

  Future<void> _change() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Đổi mã mới?'),
        content: const Text('Mã đang đặt ở quầy hết dùng ngay, bạn phải in lại. Đánh giá đã có vẫn giữ nguyên.\n\n'
            'Chỉ cần đổi khi mã bị người chưa đến đem dùng.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Thôi')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Đổi mã')),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    await _run(() async => _code = await PlaceCodes.change(widget.place.id));
  }

  @override
  Widget build(BuildContext context) {
    final code = _code, place = widget.place;
    final url = code == null ? null : reviewUrl(place.id, code);
    return Scaffold(
      appBar: AppBar(title: const Text('Mã đánh giá')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Text(place.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const Text('Đặt mã này ở quầy. Khách quét thì viết được đánh giá, có dấu "Khách của cơ sở".',
                style: TextStyle(fontSize: 15, height: 1.5, color: AppColors.textSecondary)),
            const SizedBox(height: 18),
            if (url == null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Center(child: Text(_busy ? 'Đang mở mã' : 'Chưa có mã', style: const TextStyle(fontSize: 15))),
              )
            else ...[
              Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 300),
                  padding: const EdgeInsets.all(18),
                  decoration: AppCard.box,
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: QrImageView(
                      data: url,
                      padding: EdgeInsets.zero,
                      errorCorrectionLevel: QrErrorCorrectLevel.M,
                      semanticsLabel: 'Mã QR đánh giá của ${place.name}',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              if (imageSaveSupported)
                ElevatedButton.icon(
                  onPressed: _busy
                      ? null
                      : () => _run(() async => saveImage(await drawCodeSign(place.name, url), 'ma-danh-gia-${place.id}.jpg')),
                  icon: const Icon(LucideIcons.download, size: 18),
                  label: const Text('Lưu ảnh để in'),
                ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => copyText(context, url, 'Đã chép. Dán vào Zalo để gửi cho khách.'),
                icon: const Icon(LucideIcons.copy, size: 18),
                label: const Text('Chép đường dẫn gửi khách'),
              ),
              const SizedBox(height: 6),
              const Text('Chỉ gửi cho khách đã đến hoặc đã dùng dịch vụ. Có mã là viết được, nên đừng đăng lên mạng.',
                  style: TextStyle(fontSize: 13, height: 1.45, color: AppColors.muted)),
              const SizedBox(height: 10),
              TextButton(onPressed: _busy ? null : _change, child: const Text('Đổi mã mới')),
            ],
            if (_error case final error?)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(error, style: const TextStyle(fontSize: 14, height: 1.45, color: AppColors.red)),
              ),
            if (url == null && !_busy)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: OutlinedButton(
                  onPressed: () => _run(() async => _code = await PlaceCodes.load(place.id)),
                  child: const Text('Thử lại'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
