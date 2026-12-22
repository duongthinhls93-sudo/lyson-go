import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/offline/offline_card.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/pressable.dart';
import '../../sights/data/sights.dart';
import '../data/audio_guides.dart';

/// Danh sách bài thuyết minh, kèm nút quét mã QR.
class ListenListScreen extends StatelessWidget {
  const ListenListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nghe thuyết minh')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          const Text(
            'Đến điểm tham quan có bảng Lý Sơn Go, bạn bấm nút dưới đây và quét mã để nghe. '
            'Bạn cũng có thể chọn bài trong danh sách.',
            style: TextStyle(fontSize: 14, height: 1.5, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => context.push('/scan'),
            icon: const Icon(LucideIcons.scanQrCode, size: 20),
            label: const Text('Quét mã QR'),
          ),
          const OfflineCard(),
          const SizedBox(height: 20),
          for (final g in audioGuides) _GuideRow(guide: g),
        ],
      ),
    );
  }
}

class _GuideRow extends StatelessWidget {
  final AudioGuide guide;
  const _GuideRow({required this.guide});

  @override
  Widget build(BuildContext context) {
    final sight = sightById(guide.sightId);
    if (sight == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Pressable(
        onTap: () => context.push('/listen/${guide.sightId}', extra: listenFromApp),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: AppShadows.soft,
          ),
          child: Row(
            children: [
              if (sight.thumb == null)
                const IconTile(LucideIcons.headphones, size: 64)
              else
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child:
                      Image.asset(sight.thumb!, width: 64, height: 64, fit: BoxFit.cover, excludeFromSemantics: true),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(sight.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(
                      '${sight.sub} · ${guide.length}',
                      style: const TextStyle(fontSize: 13, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(LucideIcons.circlePlay, color: AppColors.teal, size: 30),
            ],
          ),
        ),
      ),
    );
  }
}
