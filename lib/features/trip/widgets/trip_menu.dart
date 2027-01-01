import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../data/trip_plan.dart';

/// Nút tròn ba chấm ở tab Chuyến đi: chọn tàu, gửi nhóm, chia tiền, sửa, xoá.
class TripMenu extends StatelessWidget {
  const TripMenu({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: TripStore.instance,
        builder: (context, _) {
          final has = TripStore.instance.plan != null;
          final rows = [
            if (has) (LucideIcons.ship, say('Chọn, đổi chuyến tàu', 'Choose or change ferries'), '/trip/ferries'),
            if (has) (LucideIcons.qrCode, say('Gửi cho nhóm', 'Send to group'), '/trip/share'),
            (LucideIcons.wallet, say('Chia tiền', 'Split costs'), '/trip/money'),
            has
                ? (LucideIcons.pencil, say('Sửa chuyến đi', 'Edit trip'), '/trip/edit')
                : (LucideIcons.calendarPlus, say('Lập chuyến đi', 'Plan a trip'), '/trip/edit'),
            if (has) (LucideIcons.trash2, say('Xoá chuyến đi', 'Delete trip'), ''),
          ];
          return PopupMenuButton<String>(
            tooltip: say('Thêm việc với chuyến đi', 'More trip options'),
            onSelected: (route) => route.isEmpty ? _delete(context) : context.push(route),
            itemBuilder: (_) => [
              for (final (icon, label, route) in rows)
                PopupMenuItem(
                  value: route,
                  child: Row(
                    children: [
                      Icon(icon, size: 20, color: route.isEmpty ? AppColors.red : AppColors.teal),
                      const SizedBox(width: 12),
                      Flexible(
                        child: Text(label,
                            style: TextStyle(fontSize: 15, color: route.isEmpty ? AppColors.redText : AppColors.text)),
                      ),
                    ],
                  ),
                ),
            ],
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.borderLight),
              ),
              child: const Icon(LucideIcons.ellipsis, size: 22, color: AppColors.ink),
            ),
          );
        },
      );

  Future<void> _delete(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(say('Xoá chuyến đi?', 'Delete this trip?')),
        content: Text(say('Lịch, chuyến tàu đã chọn và ghi chú vé sẽ mất.',
            'The plan, your chosen ferries and your ticket notes will be lost.')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(say('Giữ lại', 'Keep'))),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            child: Text(say('Xoá', 'Delete')),
          ),
        ],
      ),
    );
    if (yes == true) TripStore.instance.clear();
  }
}
