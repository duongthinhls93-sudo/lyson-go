import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/favorite_button.dart';
import '../../../core/widgets/pressable.dart';
import '../../booking/screens/booking_screen.dart';
import '../../listen/data/audio_guides.dart' show audioGuideFor, listenFromApp;
import '../../sights/data/sights.dart';
import '../data/map_data.dart';
import 'place_marker.dart';

/// Bảng thông tin điểm đang chọn, nằm sát đáy bản đồ. Kéo xuống để đóng.
class PlaceSheet extends StatelessWidget {
  final MapPoint point;
  final VoidCallback onClose;
  final VoidCallback onDirections;

  /// Đảo Bé phải đi tàu: chuyển sang cảng thay vì vẽ đường qua biển.
  final VoidCallback onShowPort;

  const PlaceSheet({
    super.key,
    required this.point,
    required this.onClose,
    required this.onDirections,
    required this.onShowPort,
  });

  @override
  Widget build(BuildContext context) {
    final sight = sightById(point.id);
    final guide = audioGuideFor(point.id);
    final isPort = point.id == 'sight_cang';
    final open = point.isOpen();
    final detail = point.placeId != null ? '/place/${point.placeId}' : (sight == null ? null : '/sight/${sight.id}');
    final secondary = isPort
        ? OutlinedButton(onPressed: () => BookingScreen.open(context, 'tau'), child: Text(say('Lịch tàu', 'Ferry times')))
        : detail == null
            ? null
            : OutlinedButton(onPressed: () => context.push(detail), child: Text(say('Chi tiết', 'Details')));
    final primary = point.needsBoat
        ? ElevatedButton.icon(
            onPressed: onShowPort,
            icon: const Icon(LucideIcons.ship, size: 18),
            label: Text(say('Xem bến tàu', 'Go to port')),
          )
        : ElevatedButton.icon(
            onPressed: onDirections,
            icon: const Icon(LucideIcons.navigation, size: 18),
            label: Text(say('Chỉ đường', 'Directions')),
          );
    return GestureDetector(
      onVerticalDragEnd: (d) {
        if ((d.primaryVelocity ?? 0) > 150) onClose();
      },
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Pressable(
              onTap: onClose,
              label: say('Đóng', 'Close'),
              child: Container(
                height: 28,
                alignment: Alignment.center,
                child: Container(
                  width: 46,
                  height: 4,
                  decoration: BoxDecoration(color: const Color(0xFFC9DDD7), borderRadius: BorderRadius.circular(2)),
                ),
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox.square(
                    dimension: 88,
                    child: sight?.thumb == null
                        ? ColoredBox(
                            color: AppColors.tealLight,
                            child: Icon(pointIcon(point), size: 30, color: AppColors.teal),
                          )
                        : Image.asset(sight!.thumb!, fit: BoxFit.cover, excludeFromSemantics: true),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        point.shownName,
                        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600, letterSpacing: -0.3),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(LucideIcons.mapPin, size: 14, color: AppColors.teal),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              sight?.shownArea ?? point.layerName,
                              style: const TextStyle(fontSize: 13, color: AppColors.muted),
                            ),
                          ),
                        ],
                      ),
                      if (point.hours.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Row(
                            children: [
                              Icon(
                                LucideIcons.clock,
                                size: 14,
                                color: open == false ? AppColors.red : AppColors.green,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  switch (open) {
                                    true => '${say('Đang mở cửa', 'Open now')} · ${point.shownHours}',
                                    false => '${say('Đã đóng cửa', 'Closed')} · ${point.shownHours}',
                                    null => point.shownHours,
                                  },
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: open == false ? AppColors.red : AppColors.greenDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (guide != null)
                        Pressable(
                          onTap: () => context.push('/listen/${point.id}', extra: listenFromApp),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 40),
                            child: Row(
                              children: [
                                const Icon(LucideIcons.headphones, size: 14, color: AppColors.teal),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    '${say('Nghe thuyết minh', 'Audio guide')} · ${guide.length}',
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.teal),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (sight != null) FavoriteButton(id: point.id, name: point.shownName, background: AppColors.ground),
              ],
            ),
            const SizedBox(height: 10),
            if (point.description.isNotEmpty)
              Text(
                point.shownDescription,
                style: const TextStyle(fontSize: 13.5, height: 1.4, color: AppColors.textSecondary),
              ),
            if (point.phone.isNotEmpty)
              Pressable(
                onTap: () => launchUrl(Uri(scheme: 'tel', path: point.phone.replaceAll(RegExp(r'[^0-9+]'), ''))),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Row(
                    children: [
                      const Icon(LucideIcons.phone, size: 16, color: AppColors.teal),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${say('Gọi', 'Call')} ${point.phone}',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.teal),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 14),
            Row(
              spacing: 10,
              children: [
                if (secondary != null) Expanded(flex: 4, child: _sized(secondary)),
                Expanded(flex: 5, child: _sized(primary)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static Widget _sized(Widget button) => Theme(
        data: ThemeData(
          fontFamily: AppTheme.fontFamily,
          elevatedButtonTheme: ElevatedButtonThemeData(style: _style(AppTheme.light.elevatedButtonTheme.style!)),
          outlinedButtonTheme: OutlinedButtonThemeData(style: _style(AppTheme.light.outlinedButtonTheme.style!)),
        ),
        child: button,
      );

  static ButtonStyle _style(ButtonStyle base) => base.copyWith(
        minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 10)),
      );
}
