import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/app_settings.dart';
import '../../../core/services/account.dart';
import '../../../core/services/language.dart';
import '../../../core/services/offline/offline_card.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/home_leading.dart';
import '../../../core/widgets/island_chat.dart';
import '../../../core/widgets/language_switch.dart';
import '../../../core/widgets/link_card.dart';
import '../../handbook/screens/handbook_screen.dart';
import '../widgets/profile_header.dart';

/// Cài đặt: tài khoản, thứ tiếng, thông báo, tải về máy và thông tin app.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  /// Giờ đóng gói, điền lúc build, để biết máy đang chạy bản nào.
  static const _build = String.fromEnvironment('BUILD');

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(leading: homeLeading(context, to: '/account'), title: Text(say('Cài đặt', 'Settings'))),
        body: ListenableBuilder(
          listenable: Account.instance,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
            children: [
              const ProfileHeader(),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 8, 14, 8),
                decoration: AppCard.box,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(say('Ngôn ngữ', 'Language'),
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(width: 8),
                    const LanguageSwitch(),
                  ],
                ),
              ),
              const OfflineCard(),
              const SizedBox(height: 12),
              LinkCard(plain: true, [
                LinkRow(LucideIcons.bell, say('Thông báo', 'Alerts'), () => context.push('/alerts'),
                    sub: say('Lịch tàu, điểm tham quan gần bạn', 'Ferries, sights near you')),
                LinkRow(LucideIcons.heart, say('Địa điểm đã lưu', 'Saved places'), () => context.push('/saved')),
                if (featureOn(AppFeature.assistant))
                  LinkRow(null, art: const IslandChat(), say('Hỏi trợ lý', 'Ask Lý Sơn Go'), () => context.push('/chat')),
                LinkRow(LucideIcons.bookOpen, say('Cẩm nang an toàn biển đảo', 'Guidebook and sea safety'),
                    () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HandbookScreen()))),
                LinkRow(LucideIcons.copyright, say('Nguồn ảnh và bản quyền', 'Photo and data credits'),
                    () => context.push('/credits')),
                LinkRow(LucideIcons.info, say('Về Lý Sơn Go', 'About Lý Sơn Go'), () => _showAbout(context)),
              ]),
              if (Account.instance.role == null) ...[
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    onPressed: () => context.push('/admin'),
                    child: Text(say('Dành cho quản trị viên', 'For administrators'),
                        style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                  ),
                ),
              ],
              if (_build.isNotEmpty)
                Text(say('Bản $_build', 'Version $_build'),
                    textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            ],
          ),
        ),
      );

  void _showAbout(BuildContext context) => showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Row(
            children: [
              Image.asset('assets/brand/logo.webp', width: 44, height: 44, semanticLabel: 'Logo Lý Sơn Go'),
              const SizedBox(width: 10),
              const Text('Lý Sơn Go', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: AppColors.tealLight, borderRadius: BorderRadius.circular(6)),
                child: const Text('v1.0.0 MVP',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.teal)),
              ),
              const SizedBox(height: 12),
              Text(
                say('App du lịch dành riêng cho đảo Lý Sơn. Gom tàu cao tốc, homestay, ăn uống, tour, bản đồ offline vào một ứng dụng.',
                    'A travel app just for Lý Sơn island. Speedboats, homestays, food, tours and an offline map in one app.'),
                style: const TextStyle(fontSize: 14, height: 1.5),
              ),
              const SizedBox(height: 12),
              Text(
                say('Được xây dựng bởi người dân Lý Sơn, với tình yêu dành cho hòn đảo.',
                    'Made by people from Lý Sơn, with love for the island.'),
                style: const TextStyle(fontSize: 13, color: AppColors.muted, fontStyle: FontStyle.italic),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              style: TextButton.styleFrom(foregroundColor: AppColors.teal),
              child: Text(say('Đóng', 'Close'), style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );
}
