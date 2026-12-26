import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import '../services/language.dart';
import 'empty_view.dart';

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
        child: SingleChildScrollView(
          child: EmptyView(
            icon: LucideIcons.mapPinOff,
            title: message ?? say('Không tìm thấy trang này', 'Page not found'),
            text: detail ??
                say('Có thể nội dung đã được gỡ hoặc đường dẫn bị sai.',
                    'It may have been removed, or the link may be wrong.'),
            action: say('Về Trang chủ', 'Go to Home'),
            onAction: () => context.go('/home'),
          ),
        ),
      ),
    );
  }
}
