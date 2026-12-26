import '../../../core/services/language.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/contact.dart';
import '../../map/data/map_focus.dart';
import '../../../core/services/account.dart';
import '../../../core/data/contacts.dart';
import '../../../core/data/service_kinds.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/language_switch.dart';
import '../../../core/widgets/link_card.dart';
import '../../../core/widgets/tab_title.dart';
import '../../around/widgets/around_card.dart';
import '../../handbook/screens/handbook_screen.dart';
import '../../../core/services/offline/offline_card.dart';
import '../../../core/services/push/push_opt_in_card.dart';
import '../../../core/widgets/pressable.dart';
import '../../partner/data/partner_access.dart';
import '../widgets/profile_header.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  /// Giờ đóng gói, điền lúc build, để biết máy đang chạy bản nào.
  static const _build = String.fromEnvironment('BUILD');

  @override
  void initState() {
    super.initState();
    Account.instance.addListener(_onAuthChanged);
  }

  @override
  void dispose() {
    Account.instance.removeListener(_onAuthChanged);
    super.dispose();
  }

  void _onAuthChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final account = Account.instance;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
        children: [
          TabTitle(say('Cá nhân', 'Profile'), actions: const [LanguageSwitch()]),
          const SizedBox(height: 14),
          const ProfileHeader(),
          const SizedBox(height: 12),
          // Nằm trên cùng để lúc gấp không phải cuộn tìm.
          _buildSosCard(context),
          if (account.isAdmin) ...[const SizedBox(height: 12), _buildAdminCard(context)],
          ListenableBuilder(
            listenable: PartnerAccess.instance,
            builder: (context, _) => PartnerAccess.instance.isPartner
                ? Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: ElevatedButton.icon(
                      onPressed: () => context.push('/partner'),
                      icon: const Icon(LucideIcons.store, size: 20),
                      label: Text(say('Cơ sở của tôi', 'My business')),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          const PushOptInCard(),
          const SizedBox(height: 12),
          const AroundCard(),
          const OfflineCard(),
          const SizedBox(height: 12),
          _buildMenuCard(),
          if (account.role == null) ...[
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: () => context.push('/admin'),
                child: Text(
                  say('Dành cho quản trị viên', 'For administrators'),
                  style: TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ),
            ),
          ],
          if (_build.isNotEmpty)
            Text(say('Bản $_build',
                'Version $_build'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        ],
      ),
    );
  }

  Widget _buildAdminCard(BuildContext context) {
    return Pressable(
      onTap: () => context.push('/admin'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(color: AppColors.tealDark, borderRadius: AppCard.radius),
        child: Row(
          children: [
            IconTile(LucideIcons.shieldUser, color: Colors.white, background: Colors.white.withValues(alpha: 0.14)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    say('Bảng quản trị', 'Admin panel'),
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: -0.2),
                  ),
                  SizedBox(height: 3),
                  ValueListenableBuilder(
                    valueListenable: PartnerAdmin.waiting,
                    builder: (_, waiting, __) => waiting == 0
                        ? Text(
                            say('Bản tin biển, điểm trên bản đồ', 'Sea notices, points on the map'),
                            style: const TextStyle(fontSize: 13, color: Colors.white70),
                          )
                        : Text(
                            say('$waiting cơ sở đang chờ duyệt',
                                '$waiting ${waiting == 1 ? 'business is' : 'businesses are'} waiting for approval'),
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white),
                          ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(LucideIcons.chevronRight, size: 20, color: Colors.white),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard() => LinkCard([
        LinkRow(LucideIcons.lifeBuoy, say('Trợ giúp, cách dùng app', 'Help and how to use the app'),
            () => context.push('/help')),
        LinkRow(LucideIcons.heart, say('Địa điểm đã lưu', 'Saved places'), () => context.push('/saved')),
        LinkRow(LucideIcons.headphones, say('Nghe thuyết minh', 'Audio guides'), () => context.push('/listen')),
        LinkRow(ServiceKind.assistant.icon, say('Hỏi trợ lý Lý Sơn', 'Ask the Lý Sơn assistant'),
            () => context.push('/chat')),
        LinkRow(LucideIcons.bookOpen, say('Cẩm nang an toàn biển đảo', 'Handbook and sea safety'),
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HandbookScreen()))),
        LinkRow(LucideIcons.store, say('Dành cho cơ sở dịch vụ', 'For local businesses'), () => context.push('/partner')),
        LinkRow(LucideIcons.shieldCheck, say('Quyền riêng tư và điều khoản', 'Privacy and terms'),
            () => context.push('/privacy')),
        LinkRow(LucideIcons.info, say('Về Lý Sơn Go', 'About Lý Sơn Go'), () => _showAbout(context)),
      ]);

  void _showAbout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Image.asset(
              'assets/brand/logo.webp',
              width: 44,
              height: 44,
              semanticLabel: 'Logo Lý Sơn Go',
            ),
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
              decoration: BoxDecoration(
                color: AppColors.tealLight,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text('v1.0.0 MVP', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.teal)),
            ),
            const SizedBox(height: 12),
            Text(
              say('App du lịch dành riêng cho đảo Lý Sơn. Gom tàu cao tốc, homestay, ăn uống, tour, bản đồ offline vào một ứng dụng.',
                  'A travel app just for Lý Sơn island. Speedboats, homestays, food, tours and an offline map in one app.'),
              style: TextStyle(fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 12),
            Text(
              say('Được xây dựng bởi người dân Lý Sơn, với tình yêu dành cho hòn đảo.',
                  'Made by people from Lý Sơn, with love for the island.'),
              style: TextStyle(fontSize: 13, color: AppColors.muted, fontStyle: FontStyle.italic),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            style: TextButton.styleFrom(foregroundColor: AppColors.teal),
            child: Text(say('Đóng', 'Close'), style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _buildSosCard(BuildContext context) => Pressable(
        onTap: () => _showSosDialog(context),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(color: AppColors.redBg, borderRadius: AppCard.radius),
          child: Row(
            children: [
              const Icon(LucideIcons.siren, size: 24, color: AppColors.red),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(say('Gọi số khẩn cấp', 'Emergency numbers'),
                        style: const TextStyle(
                            fontSize: 16, height: 1.35, fontWeight: FontWeight.w700, color: AppColors.redText)),
                    Text(say('Cấp cứu, công an, cứu hoả', 'Ambulance, police, fire'),
                        style: const TextStyle(fontSize: 13, height: 1.35, color: AppColors.redText)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(LucideIcons.chevronRight, size: 20, color: AppColors.red),
            ],
          ),
        ),
      );

  void _showSosDialog(BuildContext context) {
    showDialog(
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
              _sosOption(ctx, c.shownName, c.phone, c.icon),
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
              style: TextStyle(fontSize: 13, color: AppColors.muted, height: 1.4),
            ),
          ],
        ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(say('Đóng', 'Close')),
          ),
        ],
      ),
    );
  }

  Widget _sosOption(BuildContext context, String label, String phone, IconData icon) => Pressable(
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
                    Text(phone, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.redText)),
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
