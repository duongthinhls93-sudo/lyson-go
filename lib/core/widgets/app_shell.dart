import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import '../data/service_kinds.dart';
import '../services/language.dart';
import '../theme/app_theme.dart';
import 'pressable.dart';

class AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  const AppShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder(valueListenable: AppLanguage.changes, builder: (context, _, __) => _shell(context));

  Widget _shell(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: navigationShell,
      // Bản đồ và Dịch vụ có nút riêng ở góc phải nên không đặt nút trợ lý ở đó.
      floatingActionButton: const {0, 3, 4}.contains(navigationShell.currentIndex)
          ? FloatingActionButton(
              onPressed: () => context.push('/chat'),
              tooltip: say('Hỏi trợ lý Lý Sơn', 'Ask the assistant (in Vietnamese)'),
              backgroundColor: AppColors.teal,
              foregroundColor: Colors.white,
              shape: const CircleBorder(),
              child: Icon(ServiceKind.assistant.icon, size: 24),
            )
          : null,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                for (final (i, (icon, label)) in _items.indexed)
                  Expanded(
                    child: _NavItem(
                      icon: icon,
                      label: label,
                      active: navigationShell.currentIndex == i,
                      onTap: () => navigationShell.goBranch(i, initialLocation: i == navigationShell.currentIndex),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static List<(IconData, String)> get _items => [
    (LucideIcons.house, say('Trang chủ', 'Home')),
    (LucideIcons.map, say('Bản đồ', 'Map')),
    (LucideIcons.ticket, say('Dịch vụ', 'Services')),
    (LucideIcons.luggage, say('Chuyến đi', 'My trip')),
    (LucideIcons.circleUserRound, say('Cá nhân', 'Profile')),
  ];
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      selected: active,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: active ? AppColors.tealLight : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                color: active ? AppColors.teal : AppColors.muted,
                size: 22,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              // Thanh dưới có chỗ cố định: chữ phóng to tối đa 1,3 lần.
              textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
              style: TextStyle(
                fontSize: 11,
                fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                color: active ? AppColors.teal : AppColors.muted,
                letterSpacing: active ? 0.1 : 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
