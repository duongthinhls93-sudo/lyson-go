import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';
import '../data/departure.dart';
import '../data/trip_plan.dart';
import '../services/calendar_file.dart';

/// Hỏi khách lưu giờ có mặt ở cảng vào lịch nào. Dùng ở lịch tàu và trong chuyến đi.
Future<void> showReminderSheet(BuildContext context, Departure d) => showModalBottomSheet<void>(
      useRootNavigator: true,
      context: context,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Đặt chuông nhắc', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(
                'Có mặt ở ${d.portName} lúc ${hm(d.portAt)} ngày ${d.boatAt.day}/${d.boatAt.month}, '
                'trước giờ tàu chạy $portLeadMinutes phút.',
                style: const TextStyle(fontSize: 15, height: 1.5, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              const Text(
                'Khi app đã đóng thì app không tự reo được. Hãy lưu giờ này vào lịch của điện thoại để máy nhắc bạn.',
                style: TextStyle(fontSize: 14, height: 1.5, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 8),
              if (calendarFileSupported)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(LucideIcons.calendarPlus, color: AppColors.teal),
                  title: const Text('Lịch trên điện thoại', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Tải một file nhỏ, mở ra rồi bấm lưu. Dùng được khi mất mạng.'),
                  onTap: () {
                    openCalendarFile(calendarFile(d, createdUtc: DateTime.now().toUtc()), 'ra-cang-${isoDate(d.boatAt)}.ics');
                    Navigator.pop(sheet);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Đã tải file lịch. Mở file và bấm lưu để máy nhắc bạn.')),
                    );
                  },
                ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(LucideIcons.externalLink, color: AppColors.teal),
                title: const Text('Google Lịch', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Cần có mạng. Bấm Lưu trong Google Lịch.'),
                onTap: () {
                  launchUrl(googleCalendarLink(d), mode: LaunchMode.externalApplication);
                  Navigator.pop(sheet);
                },
              ),
              const SizedBox(height: 8),
              const Text(
                'Lưu xong, hãy xem lại chuông nhắc đã bật chưa. Nếu bạn đổi tàu, xoá nhắc cũ rồi đặt lại. '
                'Cần kiểm tra lại với cảng Sa Kỳ trước khi đi.',
                style: TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
