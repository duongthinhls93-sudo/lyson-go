import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/vi_text.dart';
import '../../../core/widgets/pressable.dart';
import '../data/map_data.dart';

/// Biểu tượng của điểm trên bản đồ, hợp với từng nơi.
IconData pointIcon(MapPoint point) => switch (point.id) {
      'sight_daobe' => LucideIcons.treePalm,
      'sight_chuahang' || 'sight_chuaduc' => LucideIcons.landmark,
      'sight_thoiloi' => LucideIcons.mountain,
      'sight_hangcau' => LucideIcons.waves,
      'sight_tovo' => LucideIcons.sunset,
      _ => _iconByName(point.name) ?? mapLayers[point.category]?.icon ?? LucideIcons.mapPin,
    };

/// Điểm admin thêm chỉ cần đặt tên đúng là có biểu tượng hợp.
IconData? _iconByName(String name) {
  final words = ' ${foldVi(name)} ';
  for (final (keys, icon) in const [
    (['atm', 'ngan hang', 'agribank'], LucideIcons.banknote),
    (['cay xang', 'tram xang'], LucideIcons.fuel),
    (['nha ve sinh', 'wc'], LucideIcons.toilet),
    (['do xe', 'giu xe'], LucideIcons.squareParking),
    (['nha thuoc', 'quay thuoc'], LucideIcons.pill),
    (['buu dien'], LucideIcons.mail),
    (['cong an', 'bien phong'], LucideIcons.shield),
    (['sua xe'], LucideIcons.wrench),
  ]) {
    if (keys.any((k) => words.contains(' $k '))) return icon;
  }
  return null;
}

Color _pointColor(MapPoint point) => mapLayers[point.category]?.color ?? AppColors.teal;

/// Phía ưu tiên đặt tên: các điểm sát nhau thì tên đặt về hai phía khác nhau.
AxisDirection _labelSide(MapPoint point) => switch (point.id) {
      'sight_chuahang' || 'sight_tovo' => AxisDirection.up,
      'sight_thoiloi' => AxisDirection.down,
      _ => AxisDirection.right,
    };

const _dot = 48.0;

/// Điểm trên bản đồ sau khi xếp chỗ. [side] là phía đặt tên, null thì chỉ hiện chấm.
typedef PlacedPoint = ({MapPoint point, AxisDirection? side});

/// Điểm tham quan và bến cảng luôn hiện, các loại khác nhường chỗ khi chật.
bool _isMain(MapPoint p) => p.category == 'sight' || p.category == 'service';

/// Xếp chỗ cho các điểm sao cho tên không đè lên nhau.
///
/// [at] đổi điểm ra vị trí trên màn hình. [keepAll]: đang lọc một nhóm thì mọi
/// chấm đều hiện; xem tất cả thì chấm phụ bị che sẽ ẩn, phóng to lên lại thấy.
List<PlacedPoint> layoutPoints(
  List<MapPoint> points, {
  required Offset Function(MapPoint) at,
  required bool keepAll,
  double textScale = 1,
  double screenWidth = double.infinity,
  String? selectedId,
}) {
  final order = [
    ...points.where((p) => p.id == selectedId),
    ...points.where((p) => p.id != selectedId && _isMain(p)),
    ...points.where((p) => p.id != selectedId && !_isMain(p)),
  ];
  final labels = <Rect>[];
  // Chấm chính chiếm chỗ trước, để tên của điểm khác không che mất.
  final dots = {
    for (final p in order)
      if (keepAll || p.id == selectedId || _isMain(p)) p.id: Rect.fromCircle(center: at(p), radius: 14),
  };
  final placed = <PlacedPoint>[];
  for (final p in order) {
    final c = at(p);
    final dot = Rect.fromCircle(center: c, radius: 14);
    if (!dots.containsKey(p.id) && [...labels, ...dots.values].any(dot.overlaps)) continue;
    dots[p.id] = dot;
    final w = math.min(p.mapLabel.length * 7.2 * textScale + 18, 139.0), h = 25.0 * textScale;
    Rect labelAt(AxisDirection side) => switch (side) {
      AxisDirection.up => Rect.fromLTWH(c.dx - w / 2, c.dy - 17 - h, w, h),
      AxisDirection.down => Rect.fromLTWH(c.dx - w / 2, c.dy + 17, w, h),
      _ => Rect.fromLTWH(c.dx + 17, c.dy - h / 2, w, h),
    };
    bool free(AxisDirection side) {
      final label = labelAt(side);
      // Tên bị mép màn hình cắt mất chữ thì thà không hiện.
      if (label.left < 0 || label.right > screenWidth) return false;
      return !labels.any(label.overlaps) && !dots.entries.any((d) => d.key != p.id && label.overlaps(d.value));
    }

    final preferred = _labelSide(p);
    final side = p.id == selectedId
        ? preferred
        : {preferred, AxisDirection.right, AxisDirection.up, AxisDirection.down}.where(free).firstOrNull;
    if (side != null) labels.add(labelAt(side));
    placed.add((point: p, side: side));
  }
  // Vẽ điểm phụ trước, điểm chính và điểm đang chọn nằm trên cùng.
  return placed.reversed.toList();
}

/// Lớp các điểm trên bản đồ, tự xếp lại tên mỗi khi phóng to hay kéo bản đồ.
class PlaceMarkers extends StatelessWidget {
  final List<MapPoint> points;
  final String? selectedId;
  final bool keepAll;
  final ValueChanged<MapPoint> onTap;

  const PlaceMarkers({super.key, required this.points, this.selectedId, required this.keepAll, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final camera = MapCamera.of(context);
    final placed = layoutPoints(
      points,
      at: (p) {
        final o = camera.latLngToScreenPoint(p.position);
        return Offset(o.x.toDouble(), o.y.toDouble());
      },
      keepAll: keepAll,
      selectedId: selectedId,
      screenWidth: camera.nonRotatedSize.x,
      textScale: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2).scale(1),
    );
    return MarkerLayer(
      markers: [
        for (final (:point, :side) in placed)
          placeMarker(point, selected: point.id == selectedId, side: side, onTap: () => onTap(point)),
      ],
    );
  }
}

/// Chấm tròn kèm tên, tâm chấm nằm đúng toạ độ.
Marker placeMarker(
  MapPoint point, {
  required bool selected,
  required AxisDirection? side,
  required VoidCallback onTap,
}) {
  final labeled = side != null;
  final beside = side == AxisDirection.right;
  final width = !labeled ? _dot : beside ? 180.0 : 150.0;
  final height = beside || !labeled ? _dot : _dot + 28;
  return Marker(
    key: ValueKey(point.id),
    point: point.position,
    width: width,
    height: height,
    alignment: Marker.computePixelAlignment(
      width: width,
      height: height,
      left: beside || !labeled ? _dot / 2 : width / 2,
      top: side == AxisDirection.up && labeled ? height - _dot / 2 : _dot / 2,
    ),
    child: _PlaceMarker(point: point, side: side, selected: selected, onTap: onTap),
  );
}

class _PlaceMarker extends StatelessWidget {
  final MapPoint point;
  final AxisDirection? side;
  final bool selected;
  final VoidCallback onTap;

  const _PlaceMarker({
    required this.point,
    required this.side,
    required this.selected,
    required this.onTap,
  });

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
              color: selected ? AppColors.coral : _pointColor(point),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: Icon(pointIcon(point), color: Colors.white, size: selected ? 18 : 15),
          ),
        ),
      ),
    );
    if (side == null) return Pressable(onTap: onTap, selected: selected, label: point.shownName, child: dot);
    final label = Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(9), boxShadow: AppShadows.card),
      child: Text(
        point.mapLabel,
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
