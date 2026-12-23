import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/data/contacts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pressable.dart';

/// Chỉ hiện khi khách chọn English: phần nào đã có tiếng Anh và các số khẩn cấp.
class EnglishNote extends StatelessWidget {
  const EnglishNote({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Emergency numbers', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          LayoutBuilder(builder: (context, box) {
            // Chữ phóng to thì mỗi số một hàng.
            final wide = box.maxWidth / (MediaQuery.textScalerOf(context).scale(14) / 14) >= 270;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in nationalEmergency)
                  SizedBox(width: wide ? (box.maxWidth - 8) / 2 : box.maxWidth, child: _Number(c)),
              ],
            );
          }),
          const SizedBox(height: 12),
          const Text(
            'In English so far: ferry times and alerts, weather, the map, places to see and the audio guide. Other pages are still in Vietnamese.',
            style: TextStyle(fontSize: 13, height: 1.45, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _Number extends StatelessWidget {
  final PhoneContact contact;
  const _Number(this.contact);

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: () => launchUrl(Uri(scheme: 'tel', path: contact.dial)),
      label: 'Call ${contact.phone}, ${contact.english}',
      child: ExcludeSemantics(
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(color: AppColors.alertBg, borderRadius: BorderRadius.circular(12)),
          child: Row(
            children: [
              Icon(contact.icon, size: 18, color: AppColors.redText),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(contact.phone,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.redText)),
                    Text(contact.english ?? '', style: const TextStyle(fontSize: 12.5, color: AppColors.text)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Đầu các mục chưa dịch, để khách không tưởng app bị lỗi.
class VietnameseOnlyNote extends StatelessWidget {
  const VietnameseOnlyNote({super.key});

  @override
  Widget build(BuildContext context) => const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(LucideIcons.info, size: 17, color: AppColors.teal),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'This list is in Vietnamese for now. Names and phone numbers work as they are.',
              style: TextStyle(fontSize: 13.5, height: 1.4, color: AppColors.textSecondary),
            ),
          ),
        ],
      );
}
