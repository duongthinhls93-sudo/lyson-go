import 'dart:math' as math;
import 'package:latlong2/latlong.dart';
import 'roads.g.dart';

double _meters(LatLng a, LatLng b) {
  const r = 6371000.0;
  final dLat = (b.latitude - a.latitude) * math.pi / 180;
  final dLng = (b.longitude - a.longitude) * math.pi / 180;
  final sinLat = math.sin(dLat / 2);
  final sinLng = math.sin(dLng / 2);
  final h = sinLat * sinLat +
      math.cos(a.latitude * math.pi / 180) * math.cos(b.latitude * math.pi / 180) * sinLng * sinLng;
  return 2 * r * math.asin(math.sqrt(h));
}

/// Một đoạn đường giữa hai ngã rẽ.
class RoadEdge {
  final String kind;
  final bool oneWay;
  final List<LatLng> points;

  /// Quãng đường từ đầu đoạn tới từng điểm, mét.
  final List<double> at;
  final int from;
  final int to;

  RoadEdge._(this.kind, this.oneWay, this.points, this.at, this.from, this.to);

  double get length => at.last;

  /// Ưu tiên đường lớn cho dễ đi; đường đất và lối đi bộ chỉ dùng khi đáng đi.
  double get weight => switch (kind) { 'm' => 1, 'r' => 1.03, 't' => 1.5, _ => 2.5 };

  /// Các điểm từ quãng [a] tới quãng [b] trên đoạn này (đi ngược nếu a > b).
  List<LatLng> between(double a, double b) {
    final lo = math.min(a, b), hi = math.max(a, b);
    final mid = [
      for (final (i, p) in points.indexed)
        if (at[i] > lo && at[i] < hi) p
    ];
    final all = [pointAt(lo), ...mid, pointAt(hi)];
    return a <= b ? all : all.reversed.toList();
  }

  LatLng pointAt(double d) {
    for (var i = 1; i < at.length; i++) {
      if (d > at[i]) continue;
      final span = at[i] - at[i - 1];
      final t = span == 0 ? 0.0 : (d - at[i - 1]) / span;
      final a = points[i - 1], b = points[i];
      return LatLng(a.latitude + (b.latitude - a.latitude) * t, a.longitude + (b.longitude - a.longitude) * t);
    }
    return points.last;
  }
}

/// Chỗ gần nhất trên một đoạn đường so với một vị trí.
class _Access {
  final RoadEdge edge;

  /// Quãng từ đầu đoạn, và khoảng cách từ vị trí tới đó, mét.
  final double at;
  final double away;
  const _Access(this.edge, this.at, this.away);

  /// Đi ngoài đường chỉ là chặng nối ngắn, nên tính nặng hơn.
  double get cost => away * 3;
}

/// Tìm đường trên đảo ngay trong máy, không cần mạng.
/// Dùng toàn bộ đường OpenStreetMap trong roads.g.dart.
class OfflineRouter {
  /// Xa đường hơn mức này coi như không ở trên đảo.
  static const _maxAway = 1000.0;

  static int _nodeCount = 0;
  static final List<RoadEdge> edges = _build();
  static final List<List<(RoadEdge, bool)>> _near = () {
    final near = List.generate(_nodeCount, (_) => <(RoadEdge, bool)>[]);
    for (final e in edges) {
      near[e.from].add((e, true));
      if (!e.oneWay) near[e.to].add((e, false));
    }
    return near;
  }();

  static List<RoadEdge> _build() {
    final ids = <(int, int), int>{};
    final out = <RoadEdge>[];
    for (final (kind, line) in roadLines) {
      final raw = _decode(line);
      final points = [for (final (lat, lng) in raw) LatLng(lat / 1e5, lng / 1e5)];
      final at = <double>[0];
      for (var i = 1; i < points.length; i++) {
        at.add(at.last + _meters(points[i - 1], points[i]));
      }
      int id((int, int) p) => ids.putIfAbsent(p, () => ids.length);
      out.add(RoadEdge._(kind[0], kind.length > 1, points, at, id(raw.first), id(raw.last)));
    }
    _nodeCount = ids.length;
    return out;
  }

  static List<(int, int)> _decode(String s) {
    var i = 0, lat = 0, lng = 0;
    int next() {
      var shift = 0, value = 0, c = 0;
      do {
        c = s.codeUnitAt(i++) - 63;
        value |= (c & 0x1f) << shift;
        shift += 5;
      } while (c >= 0x20);
      return value.isOdd ? -((value + 1) >> 1) : value >> 1;
    }

    final out = <(int, int)>[];
    while (i < s.length) {
      lat += next();
      lng += next();
      out.add((lat, lng));
    }
    return out;
  }

  static _Access _project(LatLng p, RoadEdge e) {
    final kx = math.cos(p.latitude * math.pi / 180);
    var best = _Access(e, 0, double.infinity);
    for (var i = 1; i < e.points.length; i++) {
      final a = e.points[i - 1], b = e.points[i];
      final dx = (b.longitude - a.longitude) * kx, dy = b.latitude - a.latitude;
      final len = dx * dx + dy * dy;
      final t = len == 0
          ? 0.0
          : (((p.longitude - a.longitude) * kx * dx + (p.latitude - a.latitude) * dy) / len).clamp(0.0, 1.0);
      final q = LatLng(a.latitude + (b.latitude - a.latitude) * t, a.longitude + (b.longitude - a.longitude) * t);
      final away = _meters(p, q);
      if (away < best.away) best = _Access(e, e.at[i - 1] + (e.at[i] - e.at[i - 1]) * t, away);
    }
    return best;
  }

  /// Các đoạn đường có thể vào từ vị trí này: đoạn gần nhất và những đoạn xa hơn không đáng kể
  /// (GPS lệch vài chục mét, không nên bám cứng một đoạn).
  static List<_Access> _access(LatLng p) {
    final all = [for (final e in edges) _project(p, e)]..sort((a, b) => a.away.compareTo(b.away));
    if (all.first.away > _maxAway) return const [];
    return all.takeWhile((a) => a.away <= all.first.away + 30).toList();
  }

  /// Đường đi và quãng đường (mét). Null nếu một trong hai điểm không ở trên đảo,
  /// hoặc phải đi tàu mới tới.
  static (List<LatLng> path, double distance)? findRoute(LatLng from, LatLng to) {
    final starts = _access(from), ends = _access(to);
    if (starts.isEmpty || ends.isEmpty) return null;

    var best = double.infinity;
    List<LatLng>? middle;

    // Hai điểm trên cùng một đoạn đường.
    for (final s in starts) {
      for (final e in ends) {
        if (s.edge != e.edge || (s.edge.oneWay && e.at < s.at)) continue;
        final cost = s.cost + e.cost + (s.at - e.at).abs() * s.edge.weight;
        if (cost < best) {
          best = cost;
          middle = s.edge.between(s.at, e.at);
        }
      }
    }

    // Dijkstra từ các chỗ vào đường tới mọi ngã rẽ.
    final dist = List.filled(_near.length, double.infinity);
    final came = List<(RoadEdge, bool)?>.filled(_near.length, null);
    final entry = List<(_Access, bool)?>.filled(_near.length, null);
    void enter(int node, double cost, _Access a, bool forward) {
      if (cost >= dist[node]) return;
      dist[node] = cost;
      entry[node] = (a, forward);
    }

    for (final s in starts) {
      enter(s.edge.to, s.cost + (s.edge.length - s.at) * s.edge.weight, s, true);
      if (!s.edge.oneWay) enter(s.edge.from, s.cost + s.at * s.edge.weight, s, false);
    }
    final done = List.filled(_near.length, false);
    while (true) {
      var at = -1;
      for (var i = 0; i < dist.length; i++) {
        if (!done[i] && dist[i] < double.infinity && (at < 0 || dist[i] < dist[at])) at = i;
      }
      if (at < 0 || dist[at] >= best) break;
      done[at] = true;
      for (final (edge, forward) in _near[at]) {
        final next = forward ? edge.to : edge.from;
        final cost = dist[at] + edge.length * edge.weight;
        if (cost >= dist[next]) continue;
        dist[next] = cost;
        came[next] = (edge, forward);
        entry[next] = null;
      }
    }

    // Chọn chỗ ra khỏi đường gần đích nhất tính cả quãng đã đi.
    (int, _Access, bool)? last;
    for (final e in ends) {
      final forward = dist[e.edge.from] + e.at * e.edge.weight + e.cost;
      if (forward < best) {
        best = forward;
        last = (e.edge.from, e, true);
      }
      if (e.edge.oneWay) continue;
      final backward = dist[e.edge.to] + (e.edge.length - e.at) * e.edge.weight + e.cost;
      if (backward < best) {
        best = backward;
        last = (e.edge.to, e, false);
      }
    }
    if (last case (final node, final end, final forward)) {
      final parts = [end.edge.between(forward ? 0 : end.edge.length, end.at)];
      var at = node;
      while (entry[at] == null) {
        final (edge, ahead) = came[at]!;
        parts.add(ahead ? edge.points : edge.points.reversed.toList());
        at = ahead ? edge.from : edge.to;
      }
      final (start, ahead) = entry[at]!;
      parts.add(start.edge.between(start.at, ahead ? start.edge.length : 0));
      middle = [for (final p in parts.reversed) ...p];
    }
    if (middle == null) return null;

    final path = <LatLng>[from];
    var total = 0.0;
    for (final p in [...middle, to]) {
      final step = _meters(path.last, p);
      if (step < 0.5 && !identical(p, to)) continue;
      total += step;
      path.add(p);
    }
    return (path, total);
  }
}
