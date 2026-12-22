import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/data/service_kinds.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pressable.dart';
import '../data/map_data.dart';

/// Biểu tượng của điểm trên bản đồ, hợp với từng nơi.
IconData pointIcon(MapPoint point) => switch (point.id) {
      'sight_daobe' => LucideIcons.treePalm,
      'sight_chuahang' => LucideIcons.landmark,
      'sight_thoiloi' => LucideIcons.mountain,
      'sight_hangcau' => LucideIcons.waves,
      'sight_cang' => LucideIcons.anchor,
      _ => ServiceKind.of(point.category)?.icon ?? LucideIcons.mapPin,
    };

/// Chùa Hang và đỉnh Thới Lới sát nhau: một tên đặt trên, một tên đặt dưới.
AxisDirection _labelSide(MapPoint point) => switch (point.id) {
      'sight_chuahang' => AxisDirection.up,
      'sight_thoiloi' => AxisDirection.down,
      _ => AxisDirection.right,
    };

const _dot = 48.0;

/// Chấm tròn kèm tên, tâm chấm nằm đúng toạ độ.
Marker placeMarker(MapPoint point, {required bool selected, required VoidCallback onTap}) {
  final side = _labelSide(point);
  final beside = side == AxisDirection.right;
  final width = beside ? 180.0 : 150.0;
  final height = beside ? _dot : _dot + 28;
  return Marker(
    point: point.position,
    width: width,
    height: height,
    alignment: Marker.computePixelAlignment(
      width: width,
      height: height,
      left: beside ? _dot / 2 : width / 2,
      top: side == AxisDirection.up ? height - _dot / 2 : _dot / 2,
    ),
    child: _PlaceMarker(point: point, side: side, selected: selected, onTap: onTap),
  );
}

class _PlaceMarker extends StatelessWidget {
  final MapPoint point;
  final AxisDirection side;
  final bool selected;
  final VoidCallback onTap;

  const _PlaceMarker({required this.point, required this.side, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final dot = SizedBox.square(
      dimension: _dot,
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: EdgeInsets.all(selected ? 5 : 0),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFF7C9A6) : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: Container(
            width: selected ? 34 : 28,
            height: selected ? 34 : 28,
            decoration: BoxDecoration(
              color: selected ? AppColors.coral : AppColors.teal,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: Icon(pointIcon(point), color: Colors.white, size: selected ? 18 : 15),
          ),
        ),
      ),
    );
    final label = Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(9), boxShadow: AppShadows.card),
      child: Text(
        point.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2),
        style: const TextStyle(fontSize: 12, height: 1.35, fontWeight: FontWeight.w700, color: AppColors.text),
      ),
    );
    // Tên nằm sát chấm, đè nhẹ lên phần trống quanh chấm.
    final child = switch (side) {
      AxisDirection.up => Stack(
          alignment: Alignment.bottomCenter,
          children: [dot, Padding(padding: const EdgeInsets.only(bottom: 41), child: label)],
        ),
      AxisDirection.down => Stack(
          alignment: Alignment.topCenter,
          children: [dot, Padding(padding: const EdgeInsets.only(top: 41), child: label)],
        ),
      _ => Stack(
          alignment: Alignment.centerLeft,
          children: [Padding(padding: const EdgeInsets.only(left: 41), child: label), dot],
        ),
    };
    return Align(
      alignment: switch (side) {
        AxisDirection.up => Alignment.bottomCenter,
        AxisDirection.down => Alignment.topCenter,
        _ => Alignment.centerLeft,
      },
      child: Pressable(onTap: onTap, selected: selected, child: child),
    );
  }
}
