import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';

/// Nút mở ảnh thông báo mà cảng Sa Kỳ đăng trên cangsaky.com.vn
/// (ví dụ "Không xuất tàu"). Chỉ hiện khi trang cảng có thông báo.
class PortNoticeButton extends StatelessWidget {
  final String? url;
  const PortNoticeButton({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    final u = url;
    if (u == null || u.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: SizedBox(
        width: double.infinity,
        height: 44,
        child: OutlinedButton.icon(
          onPressed: () => _open(context, u),
          icon: const Icon(Icons.campaign_outlined, size: 20),
          label: const Text('Xem thông báo của cảng Sa Kỳ'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.teal,
            side: BorderSide(color: AppColors.teal.withValues(alpha: 0.4)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context, String u) async {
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
}
