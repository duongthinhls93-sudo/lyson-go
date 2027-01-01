import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/data/contacts.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/contact.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/pressable.dart';
import '../../map/data/map_focus.dart';

/// Nút SOS nhỏ ở đầu trang, để lúc gấp không phải cuộn tìm.
class SosButton extends StatelessWidget {
  const SosButton({super.key});

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: () => showSos(context),
        label: say('Gọi số khẩn cấp', 'Emergency numbers'),
        child: ExcludeSemantics(
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            alignment: Alignment.center,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
              decoration: BoxDecoration(color: AppColors.redBg, borderRadius: BorderRadius.circular(18)),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(LucideIcons.siren, size: 17, color: AppColors.red),
                  SizedBox(width: 6),
                  Text('SOS', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.redText)),
                ],
              ),
            ),
          ),
        ),
      );
}

/// Các số gọi khi có chuyện gấp và đường tới Trung tâm Y tế.
void showSos(BuildContext context) => showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        contentPadding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
        title: Row(
          children: [
            const IconTile.danger(LucideIcons.siren, size: 40),
            const SizedBox(width: 12),
            Expanded(child: Text(say('SOS Lý Sơn', 'Lý Sơn SOS'))),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, c) in [...nationalEmergency, ...islandEmergency].indexed) ...[
                if (i > 0) const Divider(height: 1, color: AppColors.borderLight),
                _SosOption(c.shownName, c.phone, c.icon),
              ],
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    MapFocus.pointId.value = 'health_center';
                    context.go('/map');
                  },
                  icon: const Icon(LucideIcons.map, size: 18),
                  label: Text(say('Đường đến Trung tâm Y tế', 'Directions to the medical center')),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                say('Nói rõ bạn đang ở đảo Lý Sơn, tỉnh Quảng Ngãi, và mốc dễ nhận ra gần đó.',
                    'Say that you are on Lý Sơn island, Quảng Ngãi province, and name a landmark near you.'),
                style: const TextStyle(fontSize: 13, color: AppColors.muted, height: 1.4),
              ),
            ],
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(say('Đóng', 'Close')))],
      ),
    );

class _SosOption extends StatelessWidget {
  final String label, phone;
  final IconData icon;
  const _SosOption(this.label, this.phone, this.icon);

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: () => callPhone(context, phone),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Icon(icon, color: AppColors.red, size: 21),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(phone,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.redText)),
                    Text(label, style: const TextStyle(fontSize: 13, height: 1.35, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const Icon(LucideIcons.phone, color: AppColors.red, size: 20),
            ],
          ),
        ),
      );
}
