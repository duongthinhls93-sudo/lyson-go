import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../core/services/firebase_rest.dart';
import '../../../core/services/storage_service.dart';
import '../../map/data/map_data.dart';
import '../../map/data/map_points.dart';
import 'sample_places.dart';

/// Mọi cơ sở đang hiện cho khách.
List<Place> get allPlaces => Places.instance.all;

Place? placeById(String id) => allPlaces.where((p) => p.id == id).firstOrNull;

/// Mã cơ sở của một điểm trên bản đồ. Khách sạn, quán ăn, chỗ thuê xe chỉ có trên
/// bản đồ thì chính điểm đó cũng là một cơ sở, dùng luôn mã của điểm.
String? placeIdOf(MapPoint p) =>
    p.placeId ?? (const ['stay', 'eat', 'bike'].contains(p.category) ? p.id : null);

Place? placeOf(MapPoint p) => switch (placeIdOf(p)) { null => null, final id => placeById(id) };

/// Vị trí trên bản đồ của một cơ sở. Null nếu chưa có toạ độ xác minh.
MapPoint? pointOf(String placeId) => mapPoints.where((p) => placeIdOf(p) == placeId).firstOrNull;

/// Cơ sở có sẵn trong app, cơ sở mới chủ app đã duyệt, cơ sở chỉ có trên bản đồ, rồi đè lên
/// phần thông tin do chính cơ sở cập nhật (giá, số điện thoại, giờ, còn chỗ hay không).
///
/// Lưu lại trên máy nên mất mạng vẫn xem được.
class Places extends ChangeNotifier {
  Places._() {
    MapPoints.instance.addListener(() {
      _all = null;
      notifyListeners();
    });
  }
  static final instance = Places._();

  /// Cơ sở mới, chỉ chủ app thêm được.
  static const collection = 'places';

  /// Phần cơ sở tự sửa, mỗi cơ sở một tài liệu.
  static const infoCollection = 'place_info';

  static const _addedKey = 'places_added_v1', _infoKey = 'places_info_v1', _timeKey = 'places_at';

  /// "Còn phòng" đổi trong ngày, nên tải lại thường hơn bản đồ.
  static const _every = Duration(minutes: 30);

  Map<String, Map<String, dynamic>>? _added, _info;
  List<Place>? _all;

  static Map<String, Map<String, dynamic>> _read(String key) {
    try {
      final raw = jsonDecode(StorageService.getString(key) ?? '{}') as Map<String, dynamic>;
      return raw.map((k, v) => MapEntry(k, v as Map<String, dynamic>));
    } catch (_) {
      return {};
    }
  }

  Map<String, Map<String, dynamic>> get _addedDocs => _added ??= _read(_addedKey);
  Map<String, Map<String, dynamic>> get _infoDocs => _info ??= _read(_infoKey);

  List<Place> get all => _all ??= List.unmodifiable(_merge());

  Iterable<Place> _merge() sync* {
    final pinned = {for (final p in mapPoints) if (p.placeId case final id?) id: p};
    for (final p in [
      ...samplePlaces,
      for (final e in _addedDocs.entries)
        if (Place.added(e.key, e.value) case final p?) p,
    ]) {
      final point = pinned[p.id];
      yield _withInfo(point == null ? p : p.filledFrom(point));
    }
    for (final p in mapPoints) {
      if (p.placeId == null && placeIdOf(p) != null) yield _withInfo(Place.onMap(p));
    }
  }

  Place _withInfo(Place p) => _infoDocs[p.id] == null ? p : p.withInfo(_infoDocs[p.id]!);

  bool isAdded(String id) => _addedDocs.containsKey(id);

  void _set({Map<String, Map<String, dynamic>>? added, Map<String, Map<String, dynamic>>? info}) {
    if (added != null) {
      _added = added;
      StorageService.setString(_addedKey, jsonEncode(added));
    }
    if (info != null) {
      _info = info;
      StorageService.setString(_infoKey, jsonEncode(info));
    }
    _all = null;
    notifyListeners();
  }

  Future<void> refresh({bool force = false}) async {
    final last = DateTime.tryParse(StorageService.getString(_timeKey) ?? '');
    if (!force && last != null && DateTime.now().difference(last).abs() < _every) return;
    final [added, info] = await Future.wait([
      FirestoreRest.list(collection),
      FirestoreRest.list(infoCollection),
    ]);
    // Mất mạng, hoặc Firebase còn quy tắc cũ: giữ bản đã lưu.
    if (added == null || info == null) return;
    StorageService.setString(_timeKey, DateTime.now().toIso8601String());
    _set(added: added, info: info);
  }

  Future<void> saveInfo(String id, Map<String, dynamic> info, String idToken) async {
    await FirestoreRest.setDoc('$infoCollection/$id', info, idToken);
    _set(info: {..._infoDocs, id: info});
  }

  Future<void> add(String id, Map<String, dynamic> data, String idToken) async {
    await FirestoreRest.setDoc('$collection/$id', data, idToken);
    _set(added: {..._addedDocs, id: data});
  }

  /// Bỏ phần cơ sở đã sửa. Cơ sở thêm sau thì bỏ hẳn khỏi app.
  Future<void> reset(String id, String idToken) async {
    if (isAdded(id)) await FirestoreRest.deleteDoc('$collection/$id', idToken);
    await FirestoreRest.deleteDoc('$infoCollection/$id', idToken);
    _set(added: {..._addedDocs}..remove(id), info: {..._infoDocs}..remove(id));
  }

  @visibleForTesting
  void debugSet({Map<String, Map<String, dynamic>> added = const {}, Map<String, Map<String, dynamic>> info = const {}}) =>
      _set(added: {...added}, info: {...info});
}
