import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/data/auth_service.dart';
import '../../handbook/screens/handbook_screen.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  @override
  void initState() {
    super.initState();
    AuthService.instance.addListener(_onAuthChanged);
  }

  @override
  void dispose() {
    AuthService.instance.removeListener(_onAuthChanged);
    super.dispose();
  }

  void _onAuthChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthService.instance;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
        children: [
          _buildProfileHeader(auth),
          const SizedBox(height: 16),
          if (auth.isLoggedIn) ...[
            _buildPointsCard(),
            const SizedBox(height: 16),
          ],
          if (auth.isAdmin) ...[
            _buildAdminCard(context),
            const SizedBox(height: 16),
          ],
          _buildMenuCard(auth),
          const SizedBox(height: 16),
          _buildSosButton(context),
          if (auth.isLoggedIn) ...[
            const SizedBox(height: 12),
            _buildLogoutButton(auth),
          ],
        ],
      ),
    );
  }

  Widget _buildProfileHeader(AuthService auth) {
    if (!auth.isLoggedIn) {
      return GestureDetector(
        onTap: () => context.push('/login'),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.placeholder,
                borderRadius: BorderRadius.circular(28),
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.person_outline, color: AppColors.teal, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Khách', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(
                    'Nhấn để đăng nhập',
                    style: TextStyle(fontSize: 13, color: AppColors.teal, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: AppColors.muted, size: 16),
          ],
        ),
      );
    }

    final user = auth.user!;
    return Row(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: auth.isAdmin ? AppColors.teal : AppColors.green,
            borderRadius: BorderRadius.circular(28),
          ),
          alignment: Alignment.center,
          child: Text(
            user.initials,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(user.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Row(
                children: [
                  if (auth.isAdmin)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.teal.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'Admin',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.teal),
                      ),
                    ),
                  if (auth.isAdmin) const SizedBox(width: 6),
                  Text(user.phone, style: TextStyle(fontSize: 13, color: AppColors.muted)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPointsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.goldBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Điểm thưởng', style: TextStyle(fontSize: 13, color: AppColors.gold)),
              const SizedBox(height: 2),
              Text('0 Tỏi xu', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: const Color(0xFF3D3210))),
            ],
          ),
          Text('Đổi ưu đãi ›', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.gold)),
        ],
      ),
    );
  }

  Widget _buildAdminCard(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/admin'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.teal, Color(0xFF0A5A63)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.admin_panel_settings, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bảng quản trị',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Quản lý địa điểm, lịch tàu, đánh giá',
                    style: TextStyle(fontSize: 13, color: Colors.white70),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(AuthService auth) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          if (auth.isLoggedIn) ...[
            _menuItem(Icons.receipt_long, 'Đơn đặt chỗ'),
            _divider(),
            _menuItem(Icons.favorite_border, 'Địa điểm đã lưu'),
            _divider(),
          ],
          _menuItemTap(Icons.menu_book, 'Cẩm nang an toàn biển đảo', () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const HandbookScreen()));
          }),
          _divider(),
          _menuItem(Icons.language, 'Ngôn ngữ: Tiếng Việt / English'),
          _divider(),
          _menuItemTap(Icons.info_outline, 'Về Lý Sơn Go', () => _showAbout(context)),
        ],
      ),
    );
  }

  Widget _menuItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: AppColors.muted, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 15))),
          Icon(Icons.chevron_right, color: AppColors.muted, size: 20),
        ],
      ),
    );
  }

  Widget _menuItemTap(IconData icon, String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: _menuItem(icon, text),
    );
  }

  void _showAbout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Text('LS', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.teal)),
            SizedBox(width: 8),
            Text('Lý Sơn Go', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Phiên bản 1.0.0 (MVP)', style: TextStyle(fontSize: 14, color: AppColors.muted)),
            const SizedBox(height: 10),
            const Text(
              'App du lịch dành riêng cho đảo Lý Sơn. Gom tàu cao tốc, homestay, ăn uống, tour, bản đồ offline vào một ứng dụng.',
              style: TextStyle(fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 10),
            Text(
              'Được xây dựng bởi người dân Lý Sơn, với tình yêu dành cho hòn đảo.',
              style: TextStyle(fontSize: 13, color: AppColors.muted, fontStyle: FontStyle.italic),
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

  Widget _divider() {
    return const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFEEEAE0));
  }

  Widget _buildSosButton(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        onPressed: () => _showSosDialog(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.red,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: const Text('SOS · Gọi cứu hộ và gửi vị trí'),
      ),
    );
  }

  Widget _buildLogoutButton(AuthService auth) {
    return SizedBox(
      height: 44,
      child: OutlinedButton(
        onPressed: () {
          auth.logout();
        },
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.muted,
          side: const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: const Text('Đăng xuất'),
      ),
    );
  }

  void _showSosDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.emergency, color: Color(0xFFB23A0C), size: 28),
            SizedBox(width: 10),
            Text('SOS Lý Sơn', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _sosOption(ctx, 'Công an', '113', Icons.local_police),
            const SizedBox(height: 10),
            _sosOption(ctx, 'Cấp cứu', '115', Icons.medical_services),
            const SizedBox(height: 10),
            _sosOption(ctx, 'Trạm y tế Lý Sơn', '02553862115', Icons.local_hospital),
            const SizedBox(height: 10),
            _sosOption(ctx, 'Cứu nạn biển', '02553822026', Icons.sailing),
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
            Icon(Icons.phone, color: AppColors.red, size: 20),
          ],
        ),
      ),
    );
  }
}
