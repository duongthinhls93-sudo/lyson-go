import '../../features/booking/data/places.dart';
import '../../features/booking/data/sample_places.dart';
import '../../features/map/data/map_data.dart';
import '../../features/passport/data/passport.dart' show formatMeters, metersBetween;
import '../../features/sights/data/sights.dart';
import '../../features/trip/data/planner.dart';
import '../../features/trip/data/trip_plan.dart' show Interest;
import '../services/language.dart';
import '../utils/money.dart';
import 'search_query.dart';
import 'service_kinds.dart';

/// Một địa điểm trên đảo, ghép từ điểm trên bản đồ, cơ sở dịch vụ và điểm tham quan.
/// Bản đồ, Dịch vụ và Tìm kiếm đều đọc từ đây nên cùng một nơi luôn hiện như nhau.
class Spot {
  final MapPoint? point;
  final Place? place;
  final Sight? sight;
  const Spot({this.point, this.place, this.sight});

  String get id => place?.id ?? sight?.id ?? point!.id;
  String get category => place?.category ?? (sight != null ? 'sight' : point!.category);
  String get shownName => place?.shownName ?? sight?.shownName ?? point!.shownName;
  String get shownArea => place?.shownArea ?? sight?.shownArea ?? kindName;

  /// "Chỗ ở", "Điểm tham quan", "Y tế"...
  String get kindName => ServiceKind.of(category)?.title ?? layerTitle(category);

  /// Trang chi tiết. Null thì mở thẳng bản đồ: người tìm cây xăng, tiệm thuốc cần đường đi trước.
  String? get route => place != null && !(place!.isUtility && point != null)
      ? '/place/${place!.id}'
      : sight != null
          ? '/sight/${sight!.id}'
          : null;

  /// Tên, loại và đặc điểm: khớp ở đây thì xếp trước.
  String get _main {
    final kind = '${ServiceKind.of(category)?.label ?? ''} | ${ServiceKind.of(category)?.formerNames ?? ''} | ${mapLayers[category]?.label ?? ''}';
    final vi = '${place?.name ?? ''} | ${point?.name ?? ''} | ${place?.tags ?? ''} | ${sight?.name ?? ''} | ${sight?.aliases.join(' | ') ?? ''} | ${sight?.sub ?? ''} | $kind';
    return say(vi,
        '$vi | $shownName | ${place?.shownTags ?? ''} | ${sight?.shownSub ?? ''} | ${point?.shownName ?? ''} | $kindName | ${layerTitle(category)}');
  }

  String get _more {
    final vi = '${place?.area ?? ''} | ${place?.description ?? ''} | ${sight?.area ?? ''} | ${point?.description ?? ''}';
    return say(vi,
        '$vi | ${place?.shownArea ?? ''} | ${place?.shownDescription ?? ''} | ${sight?.shownArea ?? ''} | ${point?.shownDescription ?? ''}');
  }

  bool get onSmallIsland {
    if (point case final p?) return p.needsBoat || MapConfig.onSmallIsland(p.position);
    if (sight case final s?) return s.group == SightGroup.smallIsland;
    return place != null && placeOnSmallIsland(place!);
  }

  /// Nơi chưa có vị trí mà ghi cả hai đảo (tour) thì tính cho cả hai.
  bool isOn({required bool smallIsland}) =>
      onSmallIsland == smallIsland || (!smallIsland && point == null && (place?.area.contains('Đảo Lớn') ?? false));
}

/// Mọi địa điểm: điểm tham quan, cơ sở dịch vụ, rồi các điểm khác trên bản đồ.
List<Spot> get allSpots {
  final byPlace = {for (final p in mapPoints) if (placeIdOf(p) case final id?) id: p};
  final byId = {for (final p in mapPoints) p.id: p};
  return [
    for (final s in sights) Spot(sight: s, point: byId[s.id]),
    for (final p in allPlaces) Spot(place: p, point: byPlace[p.id]),
    for (final p in mapPoints)
      if (placeOf(p) == null && sightById(p.id) == null) Spot(point: p),
  ];
}

/// Đi bộ hoặc chạy xe vài phút: trong khoảng này mới gọi là gần.
const nearMeters = 1500.0;

/// Điểm hợp với trẻ nhỏ, dùng chung với phần xếp lịch chuyến đi.
final _familySights = {
  for (final a in activities.values)
    if (a.interests.contains(Interest.family) && a.sightId != null) a.sightId!,
};

/// Khoảng cách tới mốc khách nêu. Null khi chưa có vị trí hoặc ở đảo bên kia.
double? _away(Spot spot, MapPoint from) =>
    spot.point == null || spot.onSmallIsland != MapConfig.onSmallIsland(from.position)
        ? null
        : metersBetween(from.position, spot.point!.position);

/// Phần chữ của một địa điểm, tách sẵn để so nhiều lần.
class _Entry {
  final int order;
  final Spot spot;
  final List<String> main, all;
  final List<List<String>> names;
  _Entry(this.order, this.spot)
      : main = searchTokens(spot._main),
        all = searchTokens('${spot._main} | ${spot._more}'),
        names = [
          for (final n in {spot.place?.name, spot.point?.name, spot.sight?.name, spot.shownName}.nonNulls) searchTokens(n),
        ];

  bool _kind(SearchQuery q) {
    if (q.hotelOnly && !names.any((n) => hasWords(n, const ['khách', 'sạn']) || hasWords(n, const ['hotel']))) return false;
    if (q.homestayOnly && !hasWords(all, const ['homestay'])) return false;
    if (q.motorbikeOnly && hasWords(all, const ['xe', 'điện']) && !hasWords(all, const ['xe', 'máy'])) return false;
    return _sameKind(q);
  }

  /// Cùng nhóm, cùng đảo, chưa xét các ý khác.
  bool _sameKind(SearchQuery q) =>
      (q.category == null || spot.category == q.category) &&
      (q.smallIsland == null || q.smallIsland == spot.onSmallIsland);

  bool _near(SearchQuery q) {
    final from = q.near;
    if (from == null) return true;
    if (from.id == spot.point?.id) return false;
    final m = _away(spot, from);
    if (m != null) return m <= nearMeters;
    // Chưa ghim vị trí nhưng phần giới thiệu có ghi "gần cảng", "gần chợ".
    final word = switch (from.id) { 'sight_cang' || 'port_daobe' => 'cảng', 'shop_market' => 'chợ', _ => null };
    return word != null && spot.point == null && hasWords(all, ['gần', word]);
  }

  bool _price(SearchQuery q) {
    if (!q.hasPrice) return true;
    final range = spot.place == null ? null : priceRangeOf(spot.place!.priceRange);
    return range != null && range.low <= (q.maxPrice ?? range.low) && range.high >= (q.minPrice ?? 0);
  }

  bool _rest(SearchQuery q) =>
      q.terms.every((t) => hasTerm(all, t)) &&
      _near(q) &&
      (!q.kids ||
          _familySights.contains(spot.sight?.id) ||
          const [['gia', 'đình'], ['trẻ', 'nhỏ'], ['trẻ', 'em']].any((t) => hasWords(all, t)));

  /// Càng nhỏ càng khớp: đúng tên, có trong tên, có trong đặc điểm, chỉ có trong mô tả.
  int _rank(SearchQuery q) {
    if (names.any((n) => n.length == q.typed.length && hasWords(n, q.typed))) return 0;
    if (names.any((n) => hasWords(n, q.typed, open: true))) return 1;
    if (q.terms.isEmpty) return 2;
    if (q.terms.every((t) => names.any((n) => hasTerm(n, t)))) return 2;
    return q.terms.every((t) => hasTerm(main, t)) ? 3 : 4;
  }
}

/// Kết quả tìm kiếm.
class SpotSearch {
  final SearchQuery query;

  /// Nơi khớp đủ mọi ý.
  final List<Spot> found;

  /// Khi ít nơi khớp đủ: nơi cùng loại, cùng đảo để khách tham khảo. Không có nơi chắc chắn quá giá.
  final List<Spot> similar;

  /// Số nơi khớp mọi ý khác nhưng chưa có giá trong app nên không xếp vào kết quả.
  final int noPrice;
  const SpotSearch(this.query, this.found, this.similar, this.noPrice);

  /// Khoảng cách tới mốc khách nêu, theo đường chim bay.
  double? metersOf(Spot s) => query.near == null ? null : _away(s, query.near!);

  /// Kết quả xếp theo khoảng cách hoặc giá, không phải theo tên.
  bool get ordered => query.near != null || query.hasPrice || query.cheap;

  /// Điều khách hỏi tới của nơi này: cách mốc bao xa, giá bao nhiêu. Rỗng nếu không hỏi.
  String factOf(Spot s) => [
        if (query.near case final from?)
          if (metersOf(s) case final m?)
            say('Cách ${from.name} ${formatMeters(m)}', '${formatMeters(m)} from ${from.mapLabel}')
          else if (found.contains(s))
            say('Phần giới thiệu có ghi ở gần', 'Listed as nearby'),
        if (query.hasPrice || query.cheap)
          if (s.place case final p?) p.shownPrice,
      ].join(' · ');
}

SpotSearch? findSpots(String input) {
  if (input.trim().isEmpty) return null;
  final entries = [for (final (i, s) in allSpots.indexed) _Entry(i, s)];
  final q = SearchQuery.parse(input, phraseCount: (w) => entries.where((e) => hasWords(e.all, w, open: true)).length);
  if (q.terms.isEmpty && !q.understood) return SpotSearch(q, const [], const [], 0);

  final matched = entries.where((e) => e._kind(q) && e._rest(q)).toList();
  bool priced(_Entry e) => e.spot.place?.hasPrice ?? false;
  // Chỉ gõ "giá rẻ" thì tìm những nơi có ghi giá.
  final onlyCheap = q.cheap && q.category == null && q.smallIsland == null && q.near == null && !q.kids && q.terms.isEmpty;
  final hits = matched.where((e) => e._price(q) && (!onlyCheap || priced(e))).toList();
  int compare(_Entry a, _Entry b) {
    if (q.near case final from?) {
      final byWay = (_away(a.spot, from) ?? double.infinity).compareTo(_away(b.spot, from) ?? double.infinity);
      if (byWay != 0) return byWay;
    }
    if (q.cheap || q.hasPrice) {
      final x = a.spot.place, y = b.spot.place;
      final byPrice = x == null || y == null ? (x == null ? 1 : 0) - (y == null ? 1 : 0) : comparePrice(x, y);
      if (byPrice != 0) return byPrice;
    }
    final byRank = a._rank(q).compareTo(b._rank(q));
    return byRank != 0 ? byRank : a.order.compareTo(b.order);
  }

  hits.sort(compare);
  final similar = hits.length > 2 || (q.category == null && (q.smallIsland == null || hits.isNotEmpty))
      ? <_Entry>[]
      : entries.where((e) => e._sameKind(q) && !hits.contains(e) && (!priced(e) || e._price(q))).toList()
    ..sort(compare);
  return SpotSearch(
    q,
    [for (final e in hits) e.spot],
    [for (final e in similar.take(5)) e.spot],
    q.hasPrice ? matched.where((e) => e.spot.place != null && !priced(e)).length : 0,
  );
}

/// Các nơi khớp với câu khách gõ, nơi hợp nhất đứng trước.
List<Spot> searchSpots(String query) => findSpots(query)?.found ?? const [];
