import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/data/contacts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pressable.dart';

/// Chỉ hiện khi khách chọn English: các số khẩn cấp.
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
          const SizedBox(height: 6),
          TextButton(
            onPressed: () => context.push('/help'),
            child: const Text('Medical center, police and border guard on Lý Sơn', textAlign: TextAlign.center),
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
      label: 'Call ${contact.phone}, ${contact.shownName}',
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
                    Text(contact.shownName, style: const TextStyle(fontSize: 12.5, color: AppColors.text)),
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
