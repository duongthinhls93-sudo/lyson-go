import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../map/data/map_focus.dart';
import '../../../core/services/account.dart';
import '../../../core/data/contacts.dart';
import '../../../core/theme/app_theme.dart';
import '../../handbook/screens/handbook_screen.dart';
import '../../../core/services/offline/offline_card.dart';
import '../../../core/services/push/push_opt_in_card.dart';
import '../../../core/widgets/pressable.dart';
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
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 100),
        children: [
          const ProfileHeader(),
          const SizedBox(height: 16),
          if (account.isAdmin) ...[
            _buildAdminCard(context),
            const SizedBox(height: 16),
          ],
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
                  'Dành cho quản trị viên',
                  style: TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ),
            ),
          ],
          if (_build.isNotEmpty)
            Text('Bản $_build', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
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
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bảng quản trị',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: -0.2),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Bản tin biển, điểm trên bản đồ',
                    style: TextStyle(fontSize: 13, color: Colors.white70),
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
          _menuItemTap(LucideIcons.lifeBuoy, 'Trợ giúp, cách dùng app', () => context.push('/help')),
          _divider(),
          _menuItemTap(LucideIcons.heart, 'Địa điểm đã lưu', () => context.push('/saved')),
          _divider(),
          _menuItemTap(LucideIcons.headphones, 'Nghe thuyết minh', () => context.push('/listen')),
          _divider(),
          _menuItemTap(LucideIcons.circleQuestionMark, 'Hỏi trợ lý Lý Sơn', () => context.push('/chat')),
          _divider(),
          _menuItemTap(LucideIcons.bookOpen, 'Cẩm nang an toàn biển đảo', () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const HandbookScreen()));
          }),
          _divider(),
          _menuItemTap(LucideIcons.info, 'Về Lý Sơn Go', () => _showAbout(context)),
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
            const Text(
              'App du lịch dành riêng cho đảo Lý Sơn. Gom tàu cao tốc, homestay, ăn uống, tour, bản đồ offline vào một ứng dụng.',
              style: TextStyle(fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 12),
            Text(
              'Được xây dựng bởi người dân Lý Sơn, với tình yêu dành cho hòn đảo.',
              style: TextStyle(fontSize: 13, color: AppColors.muted, fontStyle: FontStyle.italic),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            style: TextButton.styleFrom(foregroundColor: AppColors.teal),
            child: const Text('Đóng', style: TextStyle(fontWeight: FontWeight.w600)),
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
      label: const Text('Gọi số khẩn cấp'),
      style: ElevatedButton.styleFrom(backgroundColor: AppColors.red),
    );
  }

  void _showSosDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(LucideIcons.siren, color: Color(0xFFB23A0C), size: 28),
            SizedBox(width: 10),
            Text('SOS Lý Sơn', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final c in nationalEmergency) ...[
              _sosOption(ctx, c.name, c.phone, c.icon),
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
                label: const Text('Đường đến Trung tâm Y tế'),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Nói rõ bạn đang ở đảo Lý Sơn, tỉnh Quảng Ngãi, và mốc dễ nhận ra gần đó.',
              style: TextStyle(fontSize: 13, color: AppColors.muted, height: 1.4),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  Widget _sosOption(BuildContext context, String label, String phone, IconData icon) {
    return InkWell(
      onTap: () async {
        final uri = Uri(scheme: 'tel', path: phone);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri);
        } else {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Không thể gọi $phone')),
            );
          }
        }
      },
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
