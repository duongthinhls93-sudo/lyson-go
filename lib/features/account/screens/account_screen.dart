import '../../../core/services/language.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/contact.dart';
import '../../map/data/map_focus.dart';
import '../../../core/services/account.dart';
import '../../../core/data/contacts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/language_switch.dart';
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
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          const Align(alignment: Alignment.centerRight, child: LanguageSwitch()),
          const SizedBox(height: 8),
          const ProfileHeader(),
          const SizedBox(height: 16),
          if (account.isAdmin) ...[
            _buildAdminCard(context),
            const SizedBox(height: 16),
          ],
          ListenableBuilder(
            listenable: PartnerAccess.instance,
            builder: (context, _) => PartnerAccess.instance.isPartner
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: ElevatedButton.icon(
                      onPressed: () => context.push('/partner'),
                      icon: const Icon(LucideIcons.store, size: 20),
                      label: Text(say('Cơ sở của tôi', 'My business')),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          const PushOptInCard(),
          const OfflineCard(),
          const SizedBox(height: 16),
          _buildMenuCard(),
          const SizedBox(height: 16),
          _buildSosButton(context),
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
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.teal, Color(0xFF085A63), Color(0xFF064950)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.teal.withValues(alpha: 0.3),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.admin_panel_settings_rounded, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 14),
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
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(LucideIcons.chevronRight, color: Colors.white70, size: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        children: [
          _menuItemTap(LucideIcons.lifeBuoy, say('Trợ giúp, cách dùng app',
              'Help and how to use the app'), () => context.push('/help')),
          _divider(),
          _menuItemTap(LucideIcons.heart, say('Địa điểm đã lưu', 'Saved places'), () => context.push('/saved')),
          _divider(),
          _menuItemTap(LucideIcons.headphones, say('Nghe thuyết minh', 'Audio guides'), () => context.push('/listen')),
          _divider(),
          _menuItemTap(LucideIcons.circleQuestionMark, say('Hỏi trợ lý Lý Sơn',
              'Ask the Lý Sơn assistant'), () => context.push('/chat')),
          _divider(),
          _menuItemTap(LucideIcons.bookOpen, say('Cẩm nang an toàn biển đảo', 'Handbook and sea safety'), () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const HandbookScreen()));
          }),
          _divider(),
          _menuItemTap(LucideIcons.store, say('Dành cho cơ sở dịch vụ', 'For local businesses'), () => context.push('/partner')),
          _divider(),
          _menuItemTap(LucideIcons.info, say('Về Lý Sơn Go', 'About Lý Sơn Go'), () => _showAbout(context)),
        ],
      ),
    );
  }

  Widget _menuItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.teal.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.teal, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500))),
          Icon(LucideIcons.chevronRight, color: AppColors.muted.withValues(alpha: 0.5), size: 18),
        ],
      ),
    );
  }

  Widget _menuItemTap(IconData icon, String text, VoidCallback onTap) {
    return Pressable(
      onTap: onTap,
      child: _menuItem(icon, text),
    );
  }

  void _showAbout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
                color: AppColors.teal.withValues(alpha: 0.08),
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

  Widget _divider() {
    return const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFEEEAE0));
  }

  Widget _buildSosButton(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () => _showSosDialog(context),
      icon: const Icon(Icons.sos_rounded),
      label: Text(say('Gọi số khẩn cấp', 'Emergency numbers')),
      style: ElevatedButton.styleFrom(backgroundColor: AppColors.red),
    );
  }

  void _showSosDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(LucideIcons.siren, color: Color(0xFFB23A0C), size: 28),
            SizedBox(width: 10),
            Text(say('SOS Lý Sơn', 'Lý Sơn SOS'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final c in [...nationalEmergency, ...islandEmergency]) ...[
              _sosOption(ctx, c.shownName, c.phone, c.icon),
              const SizedBox(height: 10),
            ],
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

  Widget _sosOption(BuildContext context, String label, String phone, IconData icon) {
    return InkWell(
      onTap: () => callPhone(context, phone),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.red, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  Text(phone, style: TextStyle(fontSize: 13, color: AppColors.muted)),
                ],
              ),
            ),
            Icon(LucideIcons.phone, color: AppColors.red, size: 20),
          ],
        ),
      ),
    );
  }
}
