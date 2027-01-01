import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../services/language.dart';
import '../theme/app_theme.dart';
import 'pressable.dart';

/// Nút đổi thứ tiếng bằng một chạm. Ở mọi trang đều có quả địa cầu và ghi thứ tiếng sẽ chuyển sang.
class LanguageSwitch extends StatelessWidget {
  /// Nằm trên ảnh tối ở đầu Trang chủ, ghi tắt cho vừa một hàng với thời tiết.
  final bool onPhoto;

  /// Thanh trên cùng đã có tên trang và nút khác thì chỉ ghi EN hoặc VI.
  final bool short;
  const LanguageSwitch({super.key, this.onPhoto = false, this.short = false});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: AppLanguage.changes,
      builder: (context, _, __) {
        final color = onPhoto ? Colors.white : AppColors.teal;
        return Pressable(
          onTap: () => AppLanguage.useEnglish(!AppLanguage.english),
          label: say('Switch to English', 'Chuyển sang tiếng Việt'),
          child: ExcludeSemantics(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: onPhoto ? 11 : 13, vertical: 7),
                  decoration: BoxDecoration(
                    color: onPhoto ? AppColors.onPhoto : AppColors.tealLight,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Máy rất hẹp: nhường chỗ cho tên app và thời tiết.
                      if (!onPhoto || MediaQuery.sizeOf(context).width >= 350) ...[
                        Icon(LucideIcons.globe, size: 17, color: color),
                        const SizedBox(width: 6),
                      ],
                      Text(onPhoto || short ? say('EN', 'VI') : say('English', 'Tiếng Việt'),
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
