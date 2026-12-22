import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/pressable.dart';

/// Lối vào phần nghe thuyết minh, kèm nút quét mã QR.
class ListenCard extends StatelessWidget {
  const ListenCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Pressable(
            onTap: () => context.push('/listen'),
            child: const Row(
              children: [
                IconTile(Icons.headphones_rounded),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Nghe chuyện của đảo', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      SizedBox(height: 2),
                      Text(
                        'Bài thuyết minh ngắn cho từng điểm tham quan',
                        style: TextStyle(fontSize: 13, height: 1.35, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: AppColors.muted),
              ],
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => context.push('/scan'),
            icon: const Icon(Icons.qr_code_scanner_rounded, size: 20),
            label: const Text('Quét mã QR'),
          ),
        ],
      ),
    );
  }
}
