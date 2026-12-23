import '../../features/booking/data/places.dart';
import '../../features/booking/data/sample_places.dart';
import '../../features/map/data/map_data.dart';
import '../../features/sights/data/sights.dart';
import '../services/language.dart';
import '../utils/vi_text.dart';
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

  /// "Lưu trú", "Tham quan", "Y tế"...
  String get kindName => ServiceKind.of(category)?.title ?? layerTitle(category);

  /// Trang chi tiết. Null thì chỉ xem được trên bản đồ, ví dụ cây xăng.
  String? get route => place != null
      ? '/place/${place!.id}'
      : sight != null
          ? '/sight/${sight!.id}'
          : null;

  /// Tên, loại và đặc điểm: khớp ở đây thì xếp trước.
  String get _main {
    final kind = '${ServiceKind.of(category)?.label ?? ''} ${mapLayers[category]?.label ?? ''}';
    final name = '${place?.name ?? ''} ${point?.name ?? ''}';
    // "Hotel" và "khách sạn" là một: gõ chữ nào cũng ra đủ.
    final hotel = matchesVi(name, 'hotel') || matchesVi(name, 'khách sạn') ? 'khách sạn hotel' : '';
    final vi = '$name ${place?.tags ?? ''} ${sight?.searchText ?? ''} $hotel $kind';
    return say(vi, '$vi $shownName ${place?.shownTags ?? ''} ${point?.shownName ?? ''} $kindName ${layerTitle(category)}');
  }

  String get _more {
    final vi = '${place?.area ?? ''} ${place?.description ?? ''} ${point?.description ?? ''}';
    return say(vi, '$vi ${place?.shownArea ?? ''} ${place?.shownDescription ?? ''} ${point?.shownDescription ?? ''}');
  }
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

/// Khớp tên hoặc đặc điểm xếp trước, khớp trong phần mô tả xếp sau.
List<Spot> searchSpots(String query) {
  if (query.trim().isEmpty) return const [];
  final all = allSpots;
  final first = all.where((s) => matchesWords(s._main, query)).toList();
  return [...first, ...all.where((s) => !first.contains(s) && matchesWords('${s._main} ${s._more}', query))];
}

/// Tiếng Anh: đủ các từ là khớp, không cần đúng thứ tự ("Đảo Bé tour", "tour to Đảo Bé").
bool matchesWords(String text, String query) => AppLanguage.english
    ? query.trim().split(RegExp(r'\s+')).every((w) => matchesVi(text, w))
    : matchesVi(text, query);
