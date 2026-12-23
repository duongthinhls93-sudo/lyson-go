import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../services/language.dart';
import '../theme/app_theme.dart';
import 'pressable.dart';

/// Nút đổi thứ tiếng. Luôn ghi tên thứ tiếng sẽ chuyển sang, bằng chính thứ tiếng đó.
class LanguageSwitch extends StatelessWidget {
  /// Nằm trên ảnh tối ở đầu Trang chủ.
  final bool onPhoto;
  const LanguageSwitch({super.key, this.onPhoto = false});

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
              constraints: const BoxConstraints(minHeight: 44),
              // Chỉ rộng bằng chữ, để đứng sát mép phải ở đầu Trang chủ.
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: onPhoto ? const Color(0xB3073D42) : AppColors.tealLight,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(LucideIcons.languages, size: 17, color: color),
                      const SizedBox(width: 6),
                      Text(say('English', 'Tiếng Việt'),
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
