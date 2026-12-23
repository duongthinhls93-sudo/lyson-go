import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/services/language.dart';
import '../../../core/data/contacts.dart';
import '../../../core/theme/app_theme.dart';
import '../../booking/data/ferry_service.dart';
import 'port_notice_button.dart';

/// Thẻ trạng thái tàu dùng chung cho Trang chủ, Lịch tàu và Đặt chỗ,
/// để ba nơi luôn nói cùng một điều.
class SeaStatusBanner extends StatelessWidget {
  final FerrySchedule? schedule;

  /// Dòng thêm dưới phần mô tả, vd. giờ tàu hôm nay.
  final String? extra;

  /// Có thì hiện gợi ý tìm chỗ ở khi tàu ngừng chạy.
  final VoidCallback? onFindStay;

  const SeaStatusBanner({super.key, required this.schedule, this.extra, this.onFindStay});

  @override
  Widget build(BuildContext context) {
    final status = schedule?.seaStatus;
    if (status == null) return const SizedBox.shrink();

    final (Color bg, Color accent, Color body, IconData icon) = switch (status.level) {
      SeaLevel.suspended => (AppColors.alertBg, AppColors.redText, AppColors.redBody, LucideIcons.triangleAlert),
      SeaLevel.warning => (AppColors.amberBg, AppColors.amber, AppColors.amberBody, LucideIcons.waves),
      SeaLevel.ok => (AppColors.greenBg, AppColors.greenDark, AppColors.greenText, LucideIcons.circleCheck),
    };
    final resume = status.resume;
    // Phần mô tả thường đã có ngày dự kiến: không lặp lại.
    final date = resume == null ? null : RegExp(r'\d{1,2}/\d{1,2}/\d{4}|\d{1,2} [A-Z][a-z]{2} \d{4}').firstMatch(resume)?[0];
    final showResume = resume != null && (date == null || !status.body.contains(date));
    final stopped = status.level != SeaLevel.ok;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accent, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  status.title,
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: accent),
                ),
              ),
            ],
          ),
          if (status.body.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(status.body, style: TextStyle(fontSize: 14, height: 1.45, color: body)),
          ],
          if (showResume) ...[
            const SizedBox(height: 4),
            Text(
              say('Dự kiến chạy lại: $resume', 'Expected to run again: $resume'),
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: body),
            ),
          ],
          if (extra != null && extra!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(extra!, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: body)),
          ],
          if (stopped || status.noticeImage != null) ...[
            const SizedBox(height: 12),
            _Actions(
              accent: accent,
              noticeUrl: status.noticeImage,
              onCall: stopped ? _callPort : null,
              onFindStay: status.isSuspended ? onFindStay : null,
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _callPort() async {
    final uri = Uri(scheme: 'tel', path: schedule?.saKyPort?.phone ?? PortInfo.saKyPhone);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }
}

class _Actions extends StatelessWidget {
  final Color accent;
  final String? noticeUrl;
  final VoidCallback? onCall;
  final VoidCallback? onFindStay;

  const _Actions({required this.accent, this.noticeUrl, this.onCall, this.onFindStay});

  @override
  Widget build(BuildContext context) {
    final style = OutlinedButton.styleFrom(
      foregroundColor: accent,
      iconColor: accent,
      side: BorderSide(color: accent.withValues(alpha: 0.6)),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      minimumSize: const Size(0, 44),
    );
    final buttons = [
      if (noticeUrl != null)
        OutlinedButton.icon(
          onPressed: () => showPortNotice(context, noticeUrl!),
          icon: const Icon(LucideIcons.megaphone, size: 18),
          label: Text(say('Xem thông báo', 'See notice')),
          style: style,
        ),
      if (onCall != null)
        OutlinedButton.icon(
          onPressed: onCall,
          icon: const Icon(LucideIcons.phone, size: 18),
          label: Text(say('Gọi cảng', 'Call port')),
          style: style,
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(builder: (context, box) {
          // Máy hẹp hoặc chữ phóng to: xếp nút thành cột để chữ không bị ngắt.
          final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
          if (buttons.length < 2 || box.maxWidth / scale < 290) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: buttons,
            );
          }
          return Row(spacing: 10, children: [for (final b in buttons) Expanded(child: b)]);
        }),
        if (onFindStay != null)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: onFindStay,
              icon: const Icon(LucideIcons.bedDouble, size: 18),
              label: Text(say('Cần ở lại thêm? Tìm chỗ ở', 'Need to stay longer? Find a room')),
              style: TextButton.styleFrom(
                foregroundColor: accent,
                iconColor: accent,
                padding: const EdgeInsets.only(top: 6),
                minimumSize: const Size(0, 44),
              ),
            ),
          ),
      ],
    );
  }
}
