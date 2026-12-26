import 'dart:math' as math;
import 'package:latlong2/latlong.dart';
import '../../../core/services/language.dart';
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

enum TravelMode {
  bike('Xe máy', 'Motorbike', 20),
  walk('Đi bộ', 'On foot', 4.5);

  final String label;
  final String english;
  final double kmh;
  const TravelMode(this.label, this.english, this.kmh);

  String get title => say(label, english);
}

/// Một chặng của đường đi. [offRoad]: xe máy không vào được, hoặc nối từ mép đường vào nhà.
typedef RouteLeg = ({List<LatLng> points, bool offRoad});

/// Đường đi tìm được trên đảo.
class IslandRoute {
  final TravelMode mode;
  final List<RouteLeg> legs;
  const IslandRoute(this.mode, this.legs);

  List<LatLng> get path => [for (final l in legs) ...l.points];

  static double _length(RouteLeg l) {
    var d = 0.0;
    for (var i = 1; i < l.points.length; i++) {
      d += _meters(l.points[i - 1], l.points[i]);
    }
    return d;
  }

  double get meters => legs.fold(0, (d, l) => d + _length(l));

  /// Quãng phải xuống xe đi bộ ở cuối đường, mét.
  double get walkAtEnd => mode == TravelMode.bike && legs.last.offRoad ? _length(legs.last) : 0;

  Duration get time {
    var hours = 0.0;
    for (final l in legs) {
      hours += _length(l) / 1000 / (l.offRoad ? TravelMode.walk.kmh : mode.kmh);
    }
    return Duration(seconds: (hours * 3600).round());
  }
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

  bool get footOnly => kind == 'f';

  /// Ưu tiên đường lớn cho dễ đi. Đi xe máy thì tránh đường đất, và thà chạy xa thêm
  /// một chút còn hơn dừng xe đi bộ.
  double weight(TravelMode mode) => switch ((mode, kind)) {
        (_, 'm') => 1,
        (_, 'r') => 1.03,
        (TravelMode.bike, 't') => 3,
        (TravelMode.walk, 't') => 1.1,
        (TravelMode.bike, _) => 10,
        (TravelMode.walk, _) => 1.05,
      };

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

  /// Chỗ dừng xe: chọn chỗ thật gần nơi đến.
  double costToArrive(TravelMode mode) => away * (mode == TravelMode.bike ? 12 : 3);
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
      near[e.to].add((e, false));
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
  static List<_Access> _access(LatLng p, TravelMode mode) {
    final all = [for (final e in edges) _project(p, e)]..sort((a, b) => a.away.compareTo(b.away));
    if (all.first.away > _maxAway) return const [];
    List<_Access> near(Iterable<_Access> list) => list.takeWhile((a) => a.away <= list.first.away + 30).toList();
    return {
      ...near(all),
      // Gần nhất là lối đi bộ thì xét thêm đường xe chạy gần đó.
      if (mode == TravelMode.bike) ...near(all.where((a) => !a.edge.footOnly).toList()),
    }.toList();
  }

  // Đi xe máy có ba chặng: ra tới đường (đi bộ), chạy xe, rồi vào tới nơi (đi bộ).
  // Nhờ vậy lối đi bộ không bao giờ nằm giữa đường xe chạy.
  static const _phases = 3;

  /// Chặng tiếp theo khi đi vào [edge], hoặc null nếu không được đi.
  static int? _enter(int phase, RoadEdge edge, bool forward, TravelMode mode) {
    if (mode == TravelMode.walk) return 1;
    if (edge.footOnly) return phase == 1 ? 2 : phase;
    if (edge.oneWay && !forward) return null;
    return phase == 2 ? null : 1;
  }

  /// Đường đi từ [from] tới [to]. Null nếu một trong hai điểm không ở trên đảo,
  /// hoặc phải đi tàu mới tới.
  static IslandRoute? findRoute(LatLng from, LatLng to, {TravelMode mode = TravelMode.bike}) {
    final starts = _access(from, mode), ends = _access(to, mode);
    if (starts.isEmpty || ends.isEmpty) return null;

    var best = double.infinity;
    List<(List<LatLng>, RoadEdge)>? parts;

    // Hai điểm trên cùng một đoạn đường.
    for (final s in starts) {
      for (final e in ends) {
        if (s.edge != e.edge || _enter(0, s.edge, e.at >= s.at, mode) == null) continue;
        final cost = s.cost + e.costToArrive(mode) + (s.at - e.at).abs() * s.edge.weight(mode);
        if (cost < best) {
          best = cost;
          parts = [(s.edge.between(s.at, e.at), s.edge)];
        }
      }
    }

    // Dijkstra từ các chỗ vào đường tới mọi ngã rẽ. Mỗi ngã rẽ có một ô cho từng chặng.
    final size = _near.length * _phases;
    final dist = List.filled(size, double.infinity);
    final came = List<(int, RoadEdge, bool)?>.filled(size, null);
    final entry = List<(_Access, bool)?>.filled(size, null);
    void start(_Access a, bool forward) {
      final phase = _enter(0, a.edge, forward, mode);
      if (phase == null) return;
      final cell = (forward ? a.edge.to : a.edge.from) * _phases + phase;
      final cost = a.cost + (forward ? a.edge.length - a.at : a.at) * a.edge.weight(mode);
      if (cost >= dist[cell]) return;
      dist[cell] = cost;
      entry[cell] = (a, forward);
    }

    for (final s in starts) {
      start(s, true);
      start(s, false);
    }
    final open = <int>{
      for (var i = 0; i < size; i++)
        if (dist[i] < double.infinity) i
    };
    while (open.isNotEmpty) {
      final at = open.reduce((a, b) => dist[b] < dist[a] ? b : a);
      if (dist[at] >= best) break;
      open.remove(at);
      for (final (edge, forward) in _near[at ~/ _phases]) {
        final phase = _enter(at % _phases, edge, forward, mode);
        if (phase == null) continue;
        final next = (forward ? edge.to : edge.from) * _phases + phase;
        final cost = dist[at] + edge.length * edge.weight(mode);
        if (cost >= dist[next]) continue;
        dist[next] = cost;
        came[next] = (at, edge, forward);
        entry[next] = null;
        open.add(next);
      }
    }

    // Chọn chỗ ra khỏi đường gần đích nhất tính cả quãng đã đi.
    (int, _Access, bool)? last;
    for (final e in ends) {
      for (final forward in [true, false]) {
        for (var phase = 0; phase < _phases; phase++) {
          if (_enter(phase, e.edge, forward, mode) == null) continue;
          final cell = (forward ? e.edge.from : e.edge.to) * _phases + phase;
          final cost = dist[cell] + (forward ? e.at : e.edge.length - e.at) * e.edge.weight(mode) + e.costToArrive(mode);
          if (cost < best) {
            best = cost;
            last = (cell, e, forward);
          }
        }
      }
    }
    if (last case (var at, final end, final forward)) {
      final back = [(end.edge.between(forward ? 0 : end.edge.length, end.at), end.edge)];
      while (entry[at] == null) {
        final (previous, edge, ahead) = came[at]!;
        back.add((ahead ? edge.points : edge.points.reversed.toList(), edge));
        at = previous;
      }
      final (first, ahead) = entry[at]!;
      back.add((first.edge.between(first.at, ahead ? first.edge.length : 0), first.edge));
      parts = back.reversed.toList();
    }
    if (parts == null) return null;

    final legs = <RouteLeg>[];
    void add(List<LatLng> points, bool offRoad) {
      if (legs.isEmpty || legs.last.offRoad != offRoad) {
        legs.add((points: [if (legs.isNotEmpty) legs.last.points.last], offRoad: offRoad));
      }
      final leg = legs.last.points;
      for (final p in points) {
        if (leg.isEmpty || _meters(leg.last, p) >= 0.5) leg.add(p);
      }
    }

    add([from, parts.first.$1.first], true);
    for (final (points, edge) in parts) {
      add(points, mode == TravelMode.bike && edge.footOnly);
    }
    add([parts.last.$1.last, to], true);
    return IslandRoute(mode, legs);
  }
}
