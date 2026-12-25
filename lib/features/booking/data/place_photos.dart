import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../core/services/firebase_rest.dart';
import '../../../core/services/storage_service.dart';
import 'places.dart';

/// Ảnh thật của cơ sở, do chủ cơ sở hoặc quản trị đưa lên. Mỗi cơ sở một ảnh.
/// Ảnh điểm đến do quản trị chụp cũng nằm ở đây, mã bắt đầu bằng "sight_".
///
/// Danh sách cơ sở chỉ kèm giờ đổi ảnh; ảnh chỉ tải khi thẻ hiện ra, rồi giữ lại
/// trên máy để lần sau khỏi tải và mất mạng vẫn xem được.
class PlacePhotos extends ChangeNotifier {
  PlacePhotos._();
  static final instance = PlacePhotos._();
  static const collection = 'place_photos';

  /// Khổ ảnh và mức nặng nhất, khớp với giới hạn trong quy tắc bảo mật.
  static const width = 800, height = 600, maxBytes = 112 * 1024;

  /// Bộ nhớ của trình duyệt có hạn: chỉ giữ chừng này ảnh trên máy.
  static const _keep = 20;
  static const _indexKey = 'place_photo_ids';
  static String _key(String id) => 'place_photo_$id';

  final _ready = <String, (String, Uint8List)>{};
  final _asked = <String>{};

  /// Ảnh của một cơ sở hoặc điểm đến, null khi chưa có hoặc đang tải.
  Uint8List? of(String id) {
    final at = Places.instance.photoAt(id);
    if (at == null) return null;
    if (_ready[id] case (final known, final bytes) when known == at) return bytes;
    if (_stored(id, at) case final bytes?) {
      _ready[id] = (at, bytes);
      return bytes;
    }
    if (_asked.add('$id $at')) _load(id, at);
    // Ảnh mới chưa tải xong thì vẫn hiện ảnh cũ.
    return _ready[id]?.$2;
  }

  static Uint8List? _stored(String id, String at) {
    final raw = StorageService.getString(_key(id));
    if (raw == null || !raw.startsWith('$at|')) return null;
    return _decode(raw.substring(at.length + 1));
  }

  static Uint8List? _decode(String text) {
    try {
      return base64Decode(text);
    } catch (_) {
      return null;
    }
  }

  Future<void> _load(String id, String at) async {
    final doc = await FirestoreRest.getDoc('$collection/$id');
    final text = '${doc?['jpeg'] ?? ''}', bytes = _decode(text);
    if (bytes == null || bytes.isEmpty) {
      // Mất mạng: lần tải danh sách sau sẽ thử lại.
      _asked.remove('$id $at');
      return;
    }
    _ready[id] = (at, bytes);
    _store(id, at, text);
    notifyListeners();
  }

  void _store(String id, String at, String text) {
    final ids = (StorageService.getString(_indexKey) ?? '').split(',').where((s) => s.isNotEmpty && s != id).toList()..add(id);
    while (ids.length > _keep) {
      StorageService.remove(_key(ids.removeAt(0)));
    }
    StorageService.setString(_indexKey, ids.join(','));
    // Bộ nhớ đầy thì thôi, ảnh vẫn hiện trong lần mở này.
    StorageService.setString(_key(id), '$at|$text').catchError((_) => false);
  }

  Future<void> save(String id, Uint8List jpeg, String idToken) async {
    final at = DateTime.now().toUtc().toIso8601String(), text = base64Encode(jpeg);
    await FirestoreRest.setDoc('$collection/$id', {'jpeg': text, 'updated_at': at}, idToken);
    _ready[id] = (at, jpeg);
    _store(id, at, text);
    Places.instance.setPhoto(id, at);
    notifyListeners();
  }

  Future<void> delete(String id, String idToken) async {
    await FirestoreRest.deleteDoc('$collection/$id', idToken);
    _ready.remove(id);
    StorageService.remove(_key(id));
    Places.instance.setPhoto(id, null);
    notifyListeners();
  }

  @visibleForTesting
  void debugClear() {
    _ready.clear();
    _asked.clear();
  }
}
