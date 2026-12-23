import '../../../core/services/language.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/account.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pressable.dart';
import '../data/account_sync.dart';

String syncText(SyncState state) => switch (state) {
      SyncState.idle => say('Chưa sao lưu', 'Not backed up yet'),
      SyncState.working => say('Đang sao lưu', 'Backing up'),
      SyncState.saved => say('Đã sao lưu', 'Backed up'),
      SyncState.offline => say('Chưa sao lưu, sẽ thử lại khi có mạng', 'Not backed up yet, will try again when online'),
      SyncState.refused => say('Chưa sao lưu được', 'Backup did not go through'),
    };

/// Thẻ đầu tab Cá nhân: mời đăng nhập, hoặc tên và tình trạng sao lưu.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([Account.instance, AccountSync.instance]),
        builder: (context, _) {
          final account = Account.instance, signedIn = account.isSignedIn;
          return Pressable(
            onTap: () => context.push(signedIn ? '/profile' : '/login'),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: AppShadows.card,
              ),
              child: Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: signedIn ? AppColors.teal : AppColors.tealLight,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    alignment: Alignment.center,
                    child: signedIn
                        ? Text(account.initial,
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white))
                        : const Icon(LucideIcons.circleUserRound, color: AppColors.teal, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          signedIn ? account.displayName : say('Đăng nhập', 'Sign in'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          signedIn
                              ? syncText(AccountSync.instance.state)
                              : say('Hoặc tạo tài khoản để giữ dữ liệu khi đổi máy',
                                  'Or create an account to keep your data when you change phones'),
                          style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(LucideIcons.chevronRight, color: AppColors.muted, size: 18),
                ],
              ),
            ),
          );
        },
      );
}
