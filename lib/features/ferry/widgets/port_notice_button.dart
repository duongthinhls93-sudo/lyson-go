import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Mở ảnh thông báo mà cảng Sa Kỳ đăng trên cangsaky.com.vn
/// (ví dụ "Không xuất tàu").
Future<void> showPortNotice(BuildContext context, String u) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InteractiveViewer(
              child: Image.network(
                u,
                fit: BoxFit.contain,
                loadingBuilder: (c, child, progress) => progress == null
                    ? child
                    : const SizedBox(
                        height: 200,
                        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                      ),
                errorBuilder: (c, e, s) => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Không tải được ảnh thông báo. Kiểm tra kết nối mạng.'),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
              child: Row(
                children: [
                  TextButton(
                    onPressed: () => launchUrl(Uri.parse(u), mode: LaunchMode.externalApplication),
                    child: const Text('Mở ảnh gốc'),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('Đóng'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
}
