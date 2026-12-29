import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../core/services/firebase_rest.dart';
import '../../../core/services/storage_service.dart';
import 'map_data.dart';

/// Điểm trên bản đồ: có sẵn trong app, cộng với điểm admin thêm hoặc sửa.
///
/// Điểm admin nằm trong Firestore (collection [collection]) và được lưu lại
/// trên máy, nên mất mạng vẫn xem được. Trùng mã thì bản của admin thay bản có sẵn.
class MapPoints extends ChangeNotifier {
  MapPoints._();
  static final instance = MapPoints._();

  static const collection = 'map_points';
  static const _key = 'map_points_v1', _timeKey = 'map_points_at';

  /// Khách không cần tải lại liên tục; admin lưu xong thì máy admin thấy ngay.
  static const _every = Duration(hours: 6);

  Map<String, Map<String, dynamic>>? _saved;
  List<MapPoint>? _all;

  Map<String, Map<String, dynamic>> get _docs => _saved ??= _read();

  static Map<String, Map<String, dynamic>> _read() {
    try {
      final raw = jsonDecode(StorageService.getString(_key) ?? '{}') as Map<String, dynamic>;
      return raw.map((k, v) => MapEntry(k, v as Map<String, dynamic>));
    } catch (_) {
      return {};
    }
  }

  List<MapPoint> get all => _all ??= _merge();

  List<MapPoint> _merge() {
    final edited = {
      for (final e in _docs.entries)
        if (e.value['hidden'] != true)
          if (MapPoint.fromJson(e.key, e.value) case final p?) e.key: p,
    };
    return List.unmodifiable([
      for (final p in builtInPoints)
        if (!isHidden(p.id)) edited.remove(p.id) ?? p,
      ...edited.values,
    ]);
  }

  static bool isBuiltIn(String id) => builtInPoints.any((p) => p.id == id);
  bool isHidden(String id) => _docs[id]?['hidden'] == true;
  bool isEdited(String id) => _docs.containsKey(id);

  void _set(Map<String, Map<String, dynamic>> docs) {
    _saved = docs;
    _all = null;
    notifyListeners();
    StorageService.setString(_key, jsonEncode(docs));
  }

  Future<void> refresh({bool force = false}) async {
    final last = DateTime.tryParse(StorageService.getString(_timeKey) ?? '');
    if (!force && last != null && DateTime.now().difference(last).abs() < _every) return;
    final docs = await FirestoreRest.list(collection);
    if (docs == null) return; // Mất mạng: giữ bản đã lưu.
    StorageService.setString(_timeKey, DateTime.now().toIso8601String());
    _set(docs);
  }

  Future<void> save(MapPoint p, String idToken) => _write(p.id, p.toJson(), idToken);

  /// Điểm admin thêm thì xoá hẳn; điểm có sẵn trong app thì đánh dấu ẩn.
  Future<void> remove(MapPoint p, String idToken) =>
      isBuiltIn(p.id) ? _write(p.id, {...p.toJson(), 'hidden': true}, idToken) : restore(p.id, idToken);

  /// Tạm giấu ghim của một cơ sở vừa bỏ khỏi app, giữ lại vị trí để đưa về được.
  Future<void> hide(MapPoint p, String idToken) => _write(p.id, {...p.toJson(), 'hidden': true}, idToken);

  /// Hiện lại ghim mã [id], hoặc ghim của cơ sở mã [id]. Không có thì thôi.
  Future<void> show(String id, String idToken) async {
    for (final e in _docs.entries.toList()) {
      if (e.value['hidden'] == true && (e.key == id || e.value['place_id'] == id)) {
        await _write(e.key, {...e.value}..remove('hidden'), idToken);
      }
    }
  }

  /// Bỏ phần admin đã sửa: điểm có sẵn trở về như ban đầu.
  Future<void> restore(String id, String idToken) async {
    await FirestoreRest.deleteDoc('$collection/$id', idToken);
    _set({..._docs}..remove(id));
  }

  Future<void> _write(String id, Map<String, dynamic> data, String idToken) async {
    await FirestoreRest.setDoc('$collection/$id', data, idToken);
    _set({..._docs, id: data});
  }

  @visibleForTesting
  void debugSet(Map<String, Map<String, dynamic>> docs) => _set(docs);
}
