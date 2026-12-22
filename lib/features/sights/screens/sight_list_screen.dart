import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/favorites.dart';
import '../../../core/theme/app_theme.dart';
import '../data/sights.dart';
import '../widgets/sight_card.dart';

/// Tất cả điểm đến, hoặc chỉ những điểm khách đã lưu.
class SightListScreen extends StatelessWidget {
  final bool savedOnly;
  const SightListScreen({super.key, this.savedOnly = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(savedOnly ? 'Địa điểm đã lưu' : 'Điểm đến nổi bật')),
      body: ListenableBuilder(
        listenable: Favorites.instance,
        builder: (context, _) {
          final shown = savedOnly ? sights.where((s) => Favorites.instance.contains(s.id)).toList() : sights;
          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
            children: [
              if (shown.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48, horizontal: 12),
                  child: Text(
                    'Bạn chưa lưu địa điểm nào. Bấm hình trái tim trên ảnh để lưu lại đây.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, height: 1.5, color: AppColors.muted),
                  ),
                ),
              if (savedOnly && shown.isEmpty)
                OutlinedButton(onPressed: () => context.push('/sights'), child: const Text('Xem điểm đến')),
              LayoutBuilder(
                builder: (_, box) => Wrap(
                  spacing: 14,
                  runSpacing: 20,
                  children: [for (final s in shown) SightCard(sight: s, width: (box.maxWidth - 14) / 2)],
                ),
              ),
              if (!savedOnly) ...[
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: () => context.push('/listen'),
                  icon: const Icon(LucideIcons.headphones, size: 18),
                  label: const Text('Các bài nghe thuyết minh'),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
