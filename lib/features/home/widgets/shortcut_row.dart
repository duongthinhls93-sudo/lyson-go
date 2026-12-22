import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data/service_kinds.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/pressable.dart';
import '../../booking/screens/booking_screen.dart';

/// Năm mục chính trên một hàng.
class ShortcutRow extends StatelessWidget {
  const ShortcutRow({super.key});

  static const kinds = [ServiceKind.stay, ServiceKind.eat, ServiceKind.bike, ServiceKind.tour, ServiceKind.handbook];

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final kind in kinds)
          Expanded(
            child: Pressable(
              onTap: () =>
                  kind == ServiceKind.handbook ? context.push('/handbook') : BookingScreen.open(context, kind.name),
              child: Column(
                children: [
                  IconTile(kind.icon, size: 46, color: kind.color, background: kind.background),
                  const SizedBox(height: 7),
                  Text(
                    kind.label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12.5, height: 1.3, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
