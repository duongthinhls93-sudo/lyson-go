import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import '../services/language.dart';
import '../theme/app_theme.dart';

/// Trang hiện khi đường dẫn hoặc nội dung không còn.
class NotFoundView extends StatelessWidget {
  final String? message;

  /// Câu giải thích, khi lý do không phải là nội dung bị gỡ.
  final String? detail;
  const NotFoundView({super.key, this.message, this.detail});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(LucideIcons.mapPinOff, size: 48, color: AppColors.teal),
              const SizedBox(height: 16),
              Text(
                message ?? say('Không tìm thấy trang này', 'Page not found'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                detail ?? say('Có thể nội dung đã được gỡ hoặc đường dẫn bị sai.',
                    'It may have been removed, or the link may be wrong.'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: AppColors.muted),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => context.go('/home'),
                style: ElevatedButton.styleFrom(minimumSize: const Size(160, 48)),
                child: Text(say('Về Trang chủ', 'Go to Home')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
