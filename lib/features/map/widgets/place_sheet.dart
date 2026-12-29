import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/contact.dart';
import '../../../core/utils/open_hours.dart';
import '../../../core/widgets/favorite_button.dart';
import '../../../core/widgets/pressable.dart';
import '../../booking/data/places.dart';
import '../../booking/screens/booking_screen.dart';
import '../../booking/widgets/availability_badge.dart';
import '../../booking/widgets/place_facts.dart';
import '../../listen/data/audio_guides.dart' show audioGuideFor, listenFromApp;
import '../../reviews/widgets/stars.dart';
import '../../sights/data/sights.dart';
import '../data/map_data.dart';
import 'place_marker.dart';
import '../../sights/widgets/sight_thumb.dart';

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
    final place = placeOf(point);
    final guide = audioGuideFor(point.id);
    final hours = place == null ? point.shownHours : (place.hasHours ? place.shownHours : '');
    final open = place == null ? point.isOpen() : isOpenAt(place.hours);
    final phone = place == null ? point.phone : (place.hasPhone ? place.phone : '');
    // Cơ sở đã cập nhật thì theo lời của cơ sở, không lấy ghi chú cũ của cái ghim.
    final about = place?.updatedAt != null
        ? place!.shownDescription
        : point.shownDescription.isNotEmpty
            ? point.shownDescription
            : place?.shownDescription ?? sight?.shownSub ?? '';
    final detail = place != null ? '/place/${place.id}' : (sight == null ? null : '/sight/${sight.id}');
    final icon = ColoredBox(
      color: AppColors.tealLight,
      child: Icon(pointIcon(point), size: 30, color: AppColors.teal),
    );
    final actions = [
      point.needsBoat
          ? _Action(LucideIcons.ship, say('Xem bến tàu', 'Go to port'), onShowPort, main: true)
          : _Action(LucideIcons.navigation, say('Chỉ đường', 'Directions'), onDirections, main: true),
      if (phone.isNotEmpty)
        _Action(
          LucideIcons.phone,
          say('Gọi', 'Call'),
          () => callPhone(context, phone),
        ),
      if (point.id == 'sight_cang')
        _Action(LucideIcons.clock, say('Lịch tàu', 'Ferry times'), () => BookingScreen.open(context, 'tau'))
      else if (detail != null)
        _Action(LucideIcons.info, say('Chi tiết', 'Details'), () => context.push(detail)),
    ];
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
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: SizedBox.square(
                        dimension: 88,
                        child: sight != null
                            ? SightThumb(sight, empty: icon)
                            : (place == null ? icon : PlacePhoto(place, empty: icon)),
                      ),
                    ),
                    if (sight != null || place != null)
                      Positioned(
                        top: 0,
                        right: 0,
                        child: FavoriteButton(id: place?.id ?? point.id, name: point.shownName),
                      ),
                  ],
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
                              sight?.shownArea ?? (place == null ? point.layerName : '${point.layerName} · ${place.shownArea}'),
                              style: const TextStyle(fontSize: 13, color: AppColors.muted),
                            ),
                          ),
                        ],
                      ),
                      if (hours.isNotEmpty)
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
                                    true => '${say('Đang mở cửa', 'Open now')} · $hours',
                                    false => '${say('Đã đóng cửa', 'Closed')} · $hours',
                                    null => hours,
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
                      if (phone.isNotEmpty || place != null)
                        _line(LucideIcons.phone,
                            phone.isEmpty ? say('Chưa có số điện thoại', 'No phone number yet') : phone),
                      if (place != null && place.hasPrice) _line(LucideIcons.banknote, place.shownPrice),
                      if (place != null) AvailabilityBadge(place),
                      if (place?.verifiedAt != null)
                        Padding(padding: const EdgeInsets.only(top: 6), child: VerifiedLine(place!)),
                      if (place != null) RatingLine(place.id, padding: const EdgeInsets.only(top: 6)),
                      if (guide != null)
                        Pressable(
                          onTap: () => context.push('/listen/${point.id}', extra: listenFromApp),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 44),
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
              ],
            ),
            const SizedBox(height: 10),
            if (about.isNotEmpty)
              Text(
                about,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13.5, height: 1.4, color: AppColors.textSecondary),
              ),
            const SizedBox(height: 14),
            Row(
              spacing: 8,
              children: [
                for (final a in actions) Expanded(child: a),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static Widget _line(IconData icon, String text) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(
          children: [
            Icon(icon, size: 14, color: AppColors.teal),
            const SizedBox(width: 6),
            Expanded(child: Text(text, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary))),
          ],
        ),
      );
}

/// Nút ở đáy bảng: hình trên, chữ dưới, để ba nút vừa một hàng trên máy hẹp.
class _Action extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool main;
  const _Action(this.icon, this.label, this.onTap, {this.main = false});

  @override
  Widget build(BuildContext context) {
    final color = main ? Colors.white : AppColors.teal;
    return Pressable(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: main ? AppColors.teal : AppColors.surface,
          border: Border.all(color: AppColors.teal),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 19, color: color),
            const SizedBox(height: 3),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: color)),
            ),
          ],
        ),
      ),
    );
  }
}
