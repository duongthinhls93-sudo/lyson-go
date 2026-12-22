import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data/service_kinds.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/pressable.dart';
import '../../booking/screens/booking_screen.dart';

/// Tám chức năng chính, gom về một chỗ, nút nào cũng có tên.
/// Xếp theo thứ tự khách cần: đi tàu, chỗ ở, ăn, xe, rồi đến việc trên đảo.
class ShortcutGrid extends StatelessWidget {
  const ShortcutGrid({super.key});

  static const _columns = 4;

  void _open(BuildContext context, ServiceKind kind) {
    switch (kind) {
      case ServiceKind.ferry:
        context.push('/ferry');
      case ServiceKind.stay || ServiceKind.eat || ServiceKind.bike || ServiceKind.tour:
        BookingScreen.open(context, kind.name);
      case ServiceKind.scan:
        context.push('/scan');
      case ServiceKind.handbook:
        context.push('/handbook');
      case ServiceKind.assistant:
        context.push('/chat');
    }
  }

  @override
  Widget build(BuildContext context) {
    const kinds = ServiceKind.values;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        children: [
          for (var row = 0; row < kinds.length; row += _columns)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final kind in kinds.skip(row).take(_columns))
                  Expanded(
                    child: Pressable(
                      onTap: () => _open(context, kind),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
                        child: Column(
                          children: [
                            IconTile(kind.icon, size: 48),
                            const SizedBox(height: 6),
                            Text(
                              kind.label,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 13, height: 1.3, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
