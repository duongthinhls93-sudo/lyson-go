import 'package:latlong2/latlong.dart';
import '../../map/data/map_data.dart';
import '../../passport/data/passport.dart' show metersBetween, stampRadius;
import 'sights.dart';

/// Vị trí trên bản đồ của một điểm đến. Null khi chưa ai xác minh.
MapPoint? sightPoint(Sight s) => mapPoints.where((p) => p.id == s.id).firstOrNull;

/// Nơi ở nhiều chỗ trên đảo, hoặc ở ngoài khơi chỉ thợ lặn đưa tới được: không cần báo thiếu vị trí.
const _noPin = {'sight_toi', 'sight_cangca', 'sight_tovonuoc'};

/// Chưa có vị trí và cần báo cho khách biết.
bool needsPosition(Sight s) => !_noPin.contains(s.id) && sightPoint(s) == null;

/// Điểm đến gần nhất mà khách đang đứng trong vùng của nó ([stampRadius]). Null khi quanh đây không có điểm nào.
(Sight, double)? sightAround(LatLng here) {
  (Sight, double)? best;
  for (final s in sights) {
    final p = sightPoint(s);
    if (p == null) continue;
    final m = metersBetween(here, p.position);
    if (m <= stampRadius(s.id) && (best == null || m < best.$2)) best = (s, m);
  }
  return best;
}

/// Gợi ý ở cuối trang: các điểm gần nhất cùng đảo (kèm số mét đường chim bay).
/// Chưa có vị trí thì gợi ý các điểm cùng nhóm, không kèm khoảng cách.
List<(Sight, double?)> nearbySights(Sight sight, {int count = 4}) {
  final here = sightPoint(sight);
  if (here == null) {
    return [for (final s in sights) if (s.group == sight.group && s.id != sight.id) (s, null)].take(count).toList();
  }
  final island = MapConfig.onSmallIsland(here.position);
  final near = [
    for (final s in sights)
      if (s.id != sight.id)
        if (sightPoint(s) case final p? when MapConfig.onSmallIsland(p.position) == island)
          (s, metersBetween(here.position, p.position)),
  ]..sort((a, b) => a.$2.compareTo(b.$2));
  if (near.isNotEmpty) return near.take(count).toList();
  // Đảo Bé: các điểm trên đảo chưa có vị trí riêng.
  return [for (final s in sights) if (s.group == sight.group && s.id != sight.id) (s, null)].take(count).toList();
}
