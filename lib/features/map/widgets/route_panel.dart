import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/pressable.dart';
import '../../passport/data/passport.dart' show formatMeters;
import '../data/map_data.dart';
import '../data/road_network.dart';
import 'place_marker.dart';

/// Bảng dưới bản đồ khi đang chỉ đường.
class RoutePanel extends StatelessWidget {
  final MapPoint point;

  /// Null khi không có đường bộ tới đó.
  final IslandRoute? route;

  /// Khoảng cách thẳng tới điểm đến và sai số vị trí, mét.
  final double straight;
  final double accuracy;
  final TravelMode mode;

  /// Bản đồ đang chạy theo vị trí khách.
  final bool following;
  final ValueChanged<TravelMode> onMode;
  final VoidCallback onClose;
  final VoidCallback onGoogleMaps;
  final VoidCallback onFollow;
  final VoidCallback onRetry;

  const RoutePanel({
    super.key,
    required this.point,
    required this.route,
    required this.straight,
    required this.accuracy,
    required this.mode,
    required this.following,
    required this.onMode,
    required this.onClose,
    required this.onGoogleMaps,
    required this.onFollow,
    required this.onRetry,
  });

  static String _time(Duration t) {
    final minutes = (t.inSeconds / 60).round();
    if (minutes < 1) return 'Dưới 1 phút';
    if (minutes < 60) return '$minutes phút';
    return minutes % 60 == 0 ? '${minutes ~/ 60} giờ' : '${minutes ~/ 60} giờ ${minutes % 60} phút';
  }

  @override
  Widget build(BuildContext context) {
    const note = TextStyle(fontSize: 13, height: 1.4, color: AppColors.textSecondary);
    final route = this.route;
    final arrived = route != null && straight < 30 && accuracy <= 80;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(pointIcon(point), color: AppColors.teal, size: 22),
              const SizedBox(width: 10),
              Expanded(child: Text(point.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
              Pressable(
                onTap: onClose,
                label: 'Đóng chỉ đường',
                child: const SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(LucideIcons.x, size: 20, color: AppColors.muted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (route == null)
            Text(
              'Không có đường bộ từ chỗ bạn tới đây (cách ${formatMeters(straight)} đường chim bay). '
              'Bạn cần đi tàu hoặc ca nô, tới đảo rồi bấm Cập nhật.',
              style: note.copyWith(fontSize: 14),
            )
          else if (arrived)
            const Text('Bạn đã tới nơi.',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.greenDark))
          else ...[
            Wrap(
              spacing: 16,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text.rich(
                  TextSpan(children: [
                    TextSpan(
                      text: _time(route.time),
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.teal),
                    ),
                    TextSpan(
                      text: '  ${formatMeters(route.meters)}',
                      style: const TextStyle(fontSize: 15, color: AppColors.textSecondary),
                    ),
                  ]),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final m in TravelMode.values)
                      ChoicePill(label: m.label, selected: m == mode, onTap: () => onMode(m)),
                  ],
                ),
              ],
            ),
            if (route.walkAtEnd >= 40) ...[
              const SizedBox(height: 8),
              Text('Cuối đường phải đi bộ khoảng ${formatMeters(route.walkAtEnd)} (nét đứt).', style: note),
            ],
          ],
          if (accuracy > 80) ...[
            const SizedBox(height: 8),
            Text(
              'Vị trí của bạn có thể lệch khoảng ${formatMeters(accuracy)}. Ra chỗ thoáng để máy bắt đúng hơn.',
              style: note.copyWith(color: AppColors.redText),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onGoogleMaps,
                  icon: const Icon(LucideIcons.map, size: 18),
                  label: const Text('Google Maps'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: route == null
                    ? ElevatedButton.icon(
                        onPressed: onRetry,
                        icon: const Icon(LucideIcons.locateFixed, size: 18),
                        label: const Text('Cập nhật'),
                      )
                    : ElevatedButton.icon(
                        onPressed: onFollow,
                        icon: Icon(following ? LucideIcons.route : LucideIcons.navigation, size: 18),
                        label: Text(following ? 'Toàn tuyến' : 'Đi theo tôi'),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
