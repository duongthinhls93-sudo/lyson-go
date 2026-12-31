import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/utils/bar_space.dart';
import '../../../core/services/account.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/link_card.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/tab_title.dart';
import '../../partner/data/partner_access.dart';
import '../../passport/widgets/passport_card.dart';
import '../data/account_sync.dart';
import '../widgets/collection.dart';
import '../widgets/profile_header.dart';
import '../widgets/sos.dart';

/// Tab Cá nhân: Hộ chiếu, Bộ sưu tập và các lối vào. Phần bật tắt nằm ở trang Cài đặt.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) => SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: Listenable.merge([Account.instance, AccountSync.instance, PartnerAccess.instance]),
          builder: (context, _) {
            final account = Account.instance;
            return ListView(
              padding: EdgeInsets.fromLTRB(18, 16, 18, barSpace(context)),
              children: [
                TabTitle(say('Cá nhân', 'Profile'), actions: [
                  const SosButton(),
                  IconButton(
                    tooltip: say('Cài đặt', 'Settings'),
                    onPressed: () => context.push('/settings'),
                    style: IconButton.styleFrom(padding: EdgeInsets.zero, alignment: Alignment.centerRight),
                    icon: const Icon(LucideIcons.settings, size: 26, color: AppColors.ink),
                  ),
                ]),
                const SizedBox(height: 14),
                const PassportCard(),
                if (account.isAdmin) ...[const SizedBox(height: 12), const _AdminCard()],
                if (PartnerAccess.instance.isPartner)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: ElevatedButton.icon(
                      onPressed: () => context.push('/partner'),
                      icon: const Icon(LucideIcons.store, size: 20),
                      label: Text(say('Cơ sở của tôi', 'My business')),
                    ),
                  ),
                const SizedBox(height: 18),
                const Collection(),
                const SizedBox(height: 20),
                LinkCard(plain: true, [
                  LinkRow(LucideIcons.route, say('Chuyến đi của tôi', 'My trip'), () => context.go('/itinerary')),
                  LinkRow(LucideIcons.headphones, say('Bài nghe thuyết minh', 'Audio guides'), () => context.push('/listen')),
                  LinkRow(LucideIcons.bell, say('Thông báo lịch tàu', 'Ferry alerts'), () => context.push('/alerts')),
                  LinkRow(LucideIcons.shieldCheck, say('Quyền riêng tư và điều khoản', 'Privacy and terms'),
                      () => context.push('/privacy')),
                ]),
                const SizedBox(height: 14),
                LinkCard(plain: true, [
                  account.isSignedIn
                      ? LinkRow(LucideIcons.userRound, account.displayName, () => context.push('/profile'),
                          sub: syncText(AccountSync.instance.state))
                      : LinkRow(LucideIcons.logIn, say('Đăng nhập', 'Sign in'), () => context.push('/login'),
                          sub: say('Giữ dữ liệu khi đổi máy', 'Keep your data when you change phones')),
                  LinkRow(LucideIcons.lifeBuoy, say('Trợ giúp, cách dùng app', 'Help and how to use the app'),
                      () => context.push('/help')),
                  LinkRow(LucideIcons.store, say('Dành cho cơ sở dịch vụ', 'For local businesses'),
                      () => context.push('/partner')),
                ]),
              ],
            );
          },
        ),
      );
}

class _AdminCard extends StatelessWidget {
  const _AdminCard();

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: () => context.push('/admin'),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: AppCard.box,
          child: Row(
            children: [
              const IconTile(LucideIcons.shieldUser),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(say('Bảng quản trị', 'Admin panel'),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: -0.2)),
                    const SizedBox(height: 3),
                    ValueListenableBuilder(
                      valueListenable: PartnerAdmin.waiting,
                      builder: (_, waiting, __) => waiting == 0
                          ? Text(
                              say('Bản tin biển, điểm trên bản đồ', 'Sea notices, points on the map'),
                              style: const TextStyle(fontSize: 13, color: AppColors.muted),
                            )
                          : Text(
                              say('$waiting cơ sở đang chờ duyệt',
                                  '$waiting ${waiting == 1 ? 'business is' : 'businesses are'} waiting for approval'),
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.redText),
                            ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(LucideIcons.chevronRight, size: 20, color: AppColors.muted),
            ],
          ),
        ),
      );
}
