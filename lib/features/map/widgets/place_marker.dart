import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/vi_text.dart';
import '../../../core/widgets/pressable.dart';
import '../../sights/data/sights.dart' show sightById;
import '../data/map_data.dart';

/// Biểu tượng của điểm trên bản đồ, hợp với từng nơi.
IconData pointIcon(MapPoint point) => switch (point.id) {
      'sight_daobe' => LucideIcons.treePalm,
      'sight_chuahang' || 'sight_chuaduc' => LucideIcons.landmark,
      'sight_thoiloi' => LucideIcons.mountain,
      'sight_hangcau' => LucideIcons.waves,
      'sight_tovo' => LucideIcons.sunset,
      'sight_mucu' => LucideIcons.sunrise,
      'sight_haidang' => LucideIcons.towerControl,
      'sight_langtan' => LucideIcons.fish,
      'sight_nhatrungbay' || 'sight_amlinhtu' => LucideIcons.sailboat,
      'sight_giengtien' => LucideIcons.mountain,
      _ => sightById(point.id)?.group.icon ?? _iconByName(point.name) ?? mapLayers[point.category]?.icon ?? LucideIcons.mapPin,
    };

/// Điểm admin thêm chỉ cần đặt tên đúng là có biểu tượng hợp.
IconData? _iconByName(String name) {
  final words = ' ${foldVi(name)} ';
  for (final (keys, icon) in const [
    (['atm', 'ngan hang', 'agribank'], LucideIcons.banknote),
    (['cay xang', 'tram xang', 'xang dau'], LucideIcons.fuel),
    (['nha ve sinh', 'wc'], LucideIcons.toilet),
    (['do xe', 'giu xe'], LucideIcons.squareParking),
    (['nha thuoc', 'quay thuoc', 'tiem thuoc', 'hieu thuoc', 'thuoc tay'], LucideIcons.pill),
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

/// Các điểm nằm chung một chỗ sau khi xếp. Một điểm là chấm thường, từ hai điểm là một cụm.
/// [side] là phía đặt tên, null thì không hiện tên. [center] và [label] là chỗ của chấm và của tên trên màn hình.
typedef PlacedGroup = ({List<MapPoint> points, AxisDirection? side, Offset center, Rect? label});

/// Điểm tham quan chính, luôn giữ tên khi nhìn cả đảo.
const _headline = {
  'sight_daobe', 'sight_tovo', 'sight_chuahang', 'sight_thoiloi', 'sight_hangcau', 'sight_chuaduc', //
};

/// Điểm tham quan chính và bến cảng được ưu tiên giữ riêng và giữ tên. Các điểm đến còn lại
/// gộp vào cụm khi nhìn cả đảo, phóng to thì tách ra, để bản đồ lúc mới mở không rối.
bool _isMain(MapPoint p) =>
    p.category == 'service' || p.category == 'sight' && (_headline.contains(p.id) || sightById(p.id) == null);

/// Khoảng cách đủ để bấm trúng từng chấm. Hai điểm chính chỉ cần không đè lên nhau.
/// Điểm đến khác nằm cạnh điểm chính thì gộp sớm hơn, để điểm chính còn chỗ ghi tên.
const _apart = 44.0, _mainApart = 28.0, _besideMain = 56.0;

/// Ở mức phóng to nhất, các điểm gần hơn chừng này mét vẫn dính vào nhau.
const inseparableMeters = 26.0;

/// Các điểm quyết định chỗ đặt cụm: có điểm chính thì đặt đúng chỗ điểm chính, để
/// Cổng Tò Vò hay bến cảng không bị kéo lệch theo mấy điểm phụ bên cạnh.
List<MapPoint> _anchors(List<MapPoint> group) {
  final main = group.where(_isMain).toList();
  final sights = main.isEmpty ? group.where((p) => p.category == 'sight').toList() : main;
  return sights.isEmpty ? group : sights;
}

/// Điểm chính, điểm đến khác, rồi các nơi còn lại. Cụm gọi theo điểm đứng đầu.
int _rank(MapPoint p) => _isMain(p) ? 0 : (p.category == 'sight' ? 1 : 2);

/// Chỗ đặt cụm trên màn hình.
Offset groupCenter(List<MapPoint> group, Offset Function(MapPoint) at) {
  final all = _anchors(group).map(at);
  return all.reduce((a, b) => a + b) / all.length.toDouble();
}

/// Gom những điểm nằm sát nhau trên màn hình, hai nhóm gần nhau nhất gom trước.
/// Điểm đang chọn luôn đứng riêng.
List<List<MapPoint>> groupPoints(List<MapPoint> points, {required Offset Function(MapPoint) at, String? selectedId}) {
  final groups = [
    for (final p in points)
      if (p.id != selectedId) (points: [p], center: at(p), main: _isMain(p)),
  ];
  double reach(List<MapPoint> a, bool aMain, List<MapPoint> b, bool bMain) {
    if (aMain && bMain) return _mainApart;
    bool sights(List<MapPoint> g) => g.every((p) => p.category == 'sight');
    return aMain != bMain && sights(aMain ? b : a) ? _besideMain : _apart;
  }

  while (true) {
    (int, int)? best;
    var least = double.infinity;
    for (var i = 0; i < groups.length; i++) {
      for (var k = i + 1; k < groups.length; k++) {
        final d = (groups[i].center - groups[k].center).distance;
        if (d < least && d < reach(groups[i].points, groups[i].main, groups[k].points, groups[k].main)) {
          least = d;
          best = (i, k);
        }
      }
    }
    if (best == null) break;
    final (i, k) = best;
    final a = groups[i], b = groups.removeAt(k);
    final all = [...a.points, ...b.points];
    groups[i] = (points: all, center: groupCenter(all, at), main: a.main || b.main);
  }
  return [
    for (final p in points) if (p.id == selectedId) [p],
    for (final g in groups) [for (var r = 0; r < 3; r++) ...g.points.where((p) => _rank(p) == r)],
  ];
}

/// Tên ghi cạnh chấm. Cụm có điểm đến hoặc bến cảng thì gọi theo điểm đó, cùng loại thì gọi tên loại.
String groupLabel(List<MapPoint> group) {
  final first = group.first;
  if (group.length == 1 || _rank(first) < 2) return first.mapLabel;
  return group.every((p) => p.category == first.category) ? first.layerName : '';
}

/// Gom các điểm sát nhau thành cụm, rồi xếp tên sao cho không đè lên nhau.
/// [at] đổi điểm ra vị trí trên màn hình.
List<PlacedGroup> layoutPoints(
  List<MapPoint> points, {
  required Offset Function(MapPoint) at,
  double textScale = 1,
  double screenWidth = double.infinity,
  String? selectedId,
}) {
  final groups = groupPoints(points, at: at, selectedId: selectedId);
  bool isSelected(List<MapPoint> g) => g.first.id == selectedId;
  final order = [
    ...groups.where(isSelected),
    ...groups.where((g) => !isSelected(g) && _isMain(g.first)),
    ...groups.where((g) => !isSelected(g) && !_isMain(g.first)),
  ];
  final centers = [for (final g in order) groupCenter(g, at)];
  // Chấm chiếm chỗ trước, để tên của điểm khác không che mất.
  final dots = [
    for (final (i, g) in order.indexed) Rect.fromCircle(center: centers[i], radius: g.length > 1 ? 16 : 14),
  ];
  final labels = <Rect>[];
  final placed = <PlacedGroup>[];
  for (final (i, g) in order.indexed) {
    final c = centers[i], text = groupLabel(g);
    final gap = dots[i].width / 2 + 3;
    final w = math.min(text.length * 7.2 * textScale + 18, 139.0), h = 25.0 * textScale;
    Rect labelAt(AxisDirection side) => switch (side) {
      AxisDirection.up => Rect.fromLTWH(c.dx - w / 2, c.dy - gap - h, w, h),
      AxisDirection.down => Rect.fromLTWH(c.dx - w / 2, c.dy + gap, w, h),
      _ => Rect.fromLTWH(c.dx + gap, c.dy - h / 2, w, h),
    };
    bool free(AxisDirection side) {
      final label = labelAt(side);
      // Tên bị mép màn hình cắt mất chữ thì thà không hiện.
      if (label.left < 0 || label.right > screenWidth) return false;
      return !labels.any(label.overlaps) && !dots.indexed.any((d) => d.$1 != i && label.overlaps(d.$2));
    }

    final preferred = _labelSide(g.first);
    final side = text.isEmpty
        ? null
        : isSelected(g)
            ? preferred
            : {preferred, AxisDirection.right, AxisDirection.up, AxisDirection.down}.where(free).firstOrNull;
    final label = side == null ? null : labelAt(side);
    if (label != null) labels.add(label);
    placed.add((points: g, side: side, center: c, label: label));
  }
  // Vẽ điểm phụ trước, điểm chính và điểm đang chọn nằm trên cùng.
  return placed.reversed.toList();
}

/// Chạm ở [at] thì mở nhóm nào: trúng tên nào thì nhóm đó, không thì chấm gần nhất, rồi mới tới tên nằm sát bên.
/// Vùng bấm của các ghim hay đè lên nhau, nên không để ghim vẽ trên cùng giành hết.
PlacedGroup? groupAt(List<PlacedGroup> placed, Offset at) {
  PlacedGroup? nearest(double Function(PlacedGroup) away) {
    PlacedGroup? best;
    var least = double.infinity;
    for (final g in placed) {
      final d = away(g);
      if (d < least) (least, best) = (d, g);
    }
    return best;
  }

  return placed.reversed.where((g) => g.label?.contains(at) ?? false).firstOrNull ??
      nearest((g) {
        final d = at - g.center;
        return math.max(d.dx.abs(), d.dy.abs()) > _dot / 2 ? double.infinity : d.distance;
      }) ??
      nearest((g) {
        final r = g.label;
        if (r == null) return double.infinity;
        final d = (at - Offset(at.dx.clamp(r.left, r.right), at.dy.clamp(r.top, r.bottom))).distance;
        return d > 12 ? double.infinity : d;
      });
}

/// Lớp các điểm trên bản đồ, tự gom và tách cụm mỗi khi phóng to hay kéo bản đồ.
class PlaceMarkers extends StatelessWidget {
  final List<MapPoint> points;
  final String? selectedId;
  final ValueChanged<MapPoint> onTap;
  final ValueChanged<List<MapPoint>> onTapGroup;

  const PlaceMarkers({super.key, required this.points, this.selectedId, required this.onTap, required this.onTapGroup});

  @override
  Widget build(BuildContext context) {
    final camera = MapCamera.of(context);
    final placed = layoutPoints(
      points,
      at: (p) {
        final o = camera.latLngToScreenPoint(p.position);
        return Offset(o.x.toDouble(), o.y.toDouble());
      },
      selectedId: selectedId,
      screenWidth: camera.nonRotatedSize.x,
      textScale: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2).scale(1),
    );
    return MarkerLayer(
      markers: [
        for (final g in placed)
          placeMarker(
            g.points,
            selected: g.points.first.id == selectedId,
            side: g.side,
            owns: (fromDot) => groupAt(placed, g.center + fromDot) == g,
            onTap: () => g.points.length == 1 ? onTap(g.points.single) : onTapGroup(g.points),
          ),
      ],
    );
  }
}

/// Chấm tròn kèm tên, tâm chấm nằm đúng toạ độ. [owns] cho biết chỗ chạm, tính từ tâm chấm, có thuộc ghim này không.
Marker placeMarker(
  List<MapPoint> group, {
  required bool selected,
  required AxisDirection? side,
  required bool Function(Offset fromDot) owns,
  required VoidCallback onTap,
}) {
  final anchors = _anchors(group);
  final labeled = side != null;
  final beside = side == AxisDirection.right;
  final width = !labeled ? _dot : beside ? 180.0 : 150.0;
  final height = beside || !labeled ? _dot : _dot + 28;
  return Marker(
    key: ValueKey(group.map((p) => p.id).join('+')),
    point: LatLng(
      anchors.fold(0.0, (s, p) => s + p.position.latitude) / anchors.length,
      anchors.fold(0.0, (s, p) => s + p.position.longitude) / anchors.length,
    ),
    width: width,
    height: height,
    alignment: Marker.computePixelAlignment(
      width: width,
      height: height,
      left: beside || !labeled ? _dot / 2 : width / 2,
      top: side == AxisDirection.up && labeled ? height - _dot / 2 : _dot / 2,
    ),
    child: _PlaceMarker(group: group, side: side, selected: selected, owns: owns, onTap: onTap),
  );
}

class _PlaceMarker extends StatelessWidget {
  final List<MapPoint> group;
  final AxisDirection? side;
  final bool selected;
  final bool Function(Offset fromDot) owns;
  final VoidCallback onTap;

  const _PlaceMarker({
    required this.group,
    required this.side,
    required this.selected,
    required this.owns,
    required this.onTap,
  });

  bool get _many => group.length > 1;

  /// Vòng tròn có số lượng. Cùng một loại thì dùng màu của loại đó.
  Widget _count(BuildContext context) => Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: group.every((p) => p.category == group.first.category) ? _pointColor(group.first) : AppColors.tealDark,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: AppShadows.cardHover,
        ),
        child: Text(
          '${group.length}',
          textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2),
          style: const TextStyle(fontSize: 14, height: 1.1, fontWeight: FontWeight.w800, color: Colors.white),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final point = group.first;
    final spoken = _many
        ? say('Cụm ${group.length} địa điểm: ${group.map((p) => p.shownName).join(', ')}. Bấm để phóng to',
            'Group of ${group.length} places: ${group.map((p) => p.shownName).join(', ')}. Tap to zoom in')
        : null;
    final dot = SizedBox.square(
      dimension: _dot,
      child: Center(
        child: _many ? _count(context) : AnimatedContainer(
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
    if (side == null) {
      return _PinHitArea(
        side: side,
        owns: owns,
        child: Pressable(onTap: onTap, selected: selected, label: spoken ?? point.shownName, child: dot),
      );
    }
    final label = Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(9), boxShadow: AppShadows.card),
      child: Text(
        groupLabel(group),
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
      child: _PinHitArea(
        side: side,
        owns: owns,
        child: Pressable(
          onTap: onTap,
          selected: selected,
          label: spoken,
          child: _many ? ExcludeSemantics(child: child) : child,
        ),
      ),
    );
  }
}

/// Chỉ nhận những chỗ chạm thuộc ghim này, phần còn lại nhường cho ghim bên cạnh hoặc cho bản đồ.
class _PinHitArea extends SingleChildRenderObjectWidget {
  final AxisDirection? side;
  final bool Function(Offset fromDot) owns;
  const _PinHitArea({required this.side, required this.owns, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderPinHitArea(side, owns);

  @override
  void updateRenderObject(BuildContext context, _RenderPinHitArea renderObject) => renderObject
    ..side = side
    ..owns = owns;
}

class _RenderPinHitArea extends RenderProxyBox {
  _RenderPinHitArea(this.side, this.owns);
  AxisDirection? side;
  bool Function(Offset fromDot) owns;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final dot = switch (side) {
      AxisDirection.up => Offset(size.width / 2, size.height - _dot / 2),
      AxisDirection.down => Offset(size.width / 2, _dot / 2),
      _ => Offset(_dot / 2, size.height / 2),
    };
    return owns(position - dot) && super.hitTest(result, position: position);
  }
}
