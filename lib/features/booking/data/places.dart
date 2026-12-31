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

/// Mã cơ sở của một điểm trên bản đồ. Khách sạn, quán ăn, chỗ thuê xe, tiệm thuốc,
/// cây xăng chỉ có trên bản đồ thì chính điểm đó cũng là một cơ sở, dùng luôn mã của điểm.
String? placeIdOf(MapPoint p) =>
    p.placeId ?? (const ['stay', 'eat', 'bike', ...utilityCategories].contains(p.category) ? p.id : null);

Place? placeOf(MapPoint p) => switch (placeIdOf(p)) { null => null, final id => placeById(id) };

/// Vị trí trên bản đồ của một cơ sở. Null nếu chưa có toạ độ xác minh.
MapPoint? pointOf(String placeId) => mapPoints.where((p) => placeIdOf(p) == placeId).firstOrNull;

/// Cơ sở nằm trên Đảo Bé: phải đi ca nô mới tới.
bool placeOnSmallIsland(Place p) {
  if (pointOf(p.id) case final pin?) return pin.needsBoat || MapConfig.onSmallIsland(pin.position);
  return p.area.contains('Đảo Bé') || p.area.contains('An Bình');
}

/// Cơ sở khách đã thêm vào chuyến, bỏ qua nơi không còn trong app.
List<Place> pickedPlaces(Iterable<String> ids, [String? category]) => [
      for (final id in ids)
        if (placeById(id) case final p? when category == null || p.category == category) p,
    ];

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

  /// Cơ sở mới, và phần chủ app sửa cho cơ sở có sẵn. Chỉ chủ app ghi được.
  static const collection = 'places';

  /// Phần cơ sở tự sửa, mỗi cơ sở một tài liệu.
  static const infoCollection = 'place_info';

  /// Cơ sở đã được Lý Sơn Go kiểm tra, chỉ quản trị ghi được.
  static const checksCollection = 'place_checks';

  static const _addedKey = 'places_added_v1', _infoKey = 'places_info_v1', _timeKey = 'places_at';
  static const _checksKey = 'places_checks_v1', _photosKey = 'places_photos_v1';

  /// "Còn phòng" đổi trong ngày, nên tải lại thường hơn bản đồ.
  static const _every = Duration(minutes: 30);

  Map<String, Map<String, dynamic>>? _added, _info, _checks, _photos;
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
  Map<String, Map<String, dynamic>> get _checkDocs => _checks ??= _read(_checksKey);

  /// Chỉ có giờ đổi ảnh, không có ảnh.
  Map<String, Map<String, dynamic>> get _photoDocs => _photos ??= _read(_photosKey);

  List<Place> get all => _all ??= List.unmodifiable(_merge());

  Iterable<Place> _merge() sync* {
    final pinned = {for (final p in mapPoints) if (p.placeId case final id?) id: p};
    for (final p in [
      for (final p in samplePlaces)
        if (!isHidden(p.id)) p.edited(_addedDocs[p.id]),
      for (final e in _addedDocs.entries)
        if (!isBuiltIn(e.key))
          if (Place.added(e.key, e.value) case final p?) p,
    ]) {
      final point = pinned[p.id];
      yield _withInfo(point == null ? p : p.filledFrom(point));
    }
    for (final p in mapPoints) {
      if (p.placeId == null && placeIdOf(p) != null) yield _withInfo(Place.onMap(p));
    }
  }

  Place _withInfo(Place p) {
    final own = _infoDocs[p.id] == null ? p : p.withInfo(_infoDocs[p.id]!);
    final checked = DateTime.tryParse('${_checkDocs[p.id]?['verified_at'] ?? ''}');
    final photo = photoAt(p.id);
    return checked == null && photo == null ? own : own.withCheck(verifiedAt: checked, photoAt: photo);
  }

  /// Giờ đổi ảnh của một cơ sở hoặc điểm đến. Null khi chưa có ảnh.
  String? photoAt(String id) => switch ('${_photoDocs[id]?['updated_at'] ?? ''}') { '' => null, final at => at };

  /// Cơ sở ghi sẵn trong app. Bỏ thì chỉ ẩn, đưa lại được.
  static bool isBuiltIn(String id) => samplePlaces.any((p) => p.id == id);

  /// Cơ sở có sẵn mà chủ app đã bỏ.
  bool isHidden(String id) => _addedDocs[id]?['hidden'] == true;

  /// Nơi chỉ có trên bản đồ: tên và loại nằm ở chính cái ghim.
  static bool isOnMap(String id) => pointOf(id) != null && pointOf(id)!.placeId == null;

  /// Cơ sở đã bỏ mà còn đưa lại được.
  List<Place> get removed => [
        for (final p in samplePlaces)
          if (isHidden(p.id)) p.edited(_addedDocs[p.id]),
        for (final p in builtInPoints)
          if (MapPoints.instance.isHidden(p.id) && p.placeId == null && placeIdOf(p) != null) Place.onMap(p),
      ];

  void _set({
    Map<String, Map<String, dynamic>>? added,
    Map<String, Map<String, dynamic>>? info,
    Map<String, Map<String, dynamic>>? checks,
    Map<String, Map<String, dynamic>>? photos,
  }) {
    if (added != null) {
      _added = added;
      StorageService.setString(_addedKey, jsonEncode(added));
    }
    if (info != null) {
      _info = info;
      StorageService.setString(_infoKey, jsonEncode(info));
    }
    if (checks != null) {
      _checks = checks;
      StorageService.setString(_checksKey, jsonEncode(checks));
    }
    if (photos != null) {
      _photos = photos;
      StorageService.setString(_photosKey, jsonEncode(photos));
    }
    _all = null;
    notifyListeners();
  }

  Future<void> refresh({bool force = false}) async {
    final last = DateTime.tryParse(StorageService.getString(_timeKey) ?? '');
    if (!force && last != null && DateTime.now().difference(last).abs() < _every) return;
    final [added, info, checks, photos] = await Future.wait([
      FirestoreRest.list(collection),
      FirestoreRest.list(infoCollection),
      FirestoreRest.list(checksCollection),
      FirestoreRest.list('place_photos', only: 'updated_at'),
    ]);
    // Mất mạng, hoặc Firebase còn quy tắc cũ: giữ bản đã lưu.
    if (added == null || info == null) return;
    StorageService.setString(_timeKey, DateTime.now().toIso8601String());
    // Hai phần sau có thể chưa đọc được khi Firebase chưa dán quy tắc mới.
    _set(added: added, info: info, checks: checks, photos: photos);
  }

  Future<void> saveInfo(String id, Map<String, dynamic> info, String idToken) async {
    await FirestoreRest.setDoc('$infoCollection/$id', info, idToken);
    _set(info: {..._infoDocs, id: info});
  }

  /// Đánh dấu đã kiểm tra hôm nay, hoặc bỏ dấu.
  Future<void> setVerified(String id, bool verified, String idToken) async {
    final checks = {..._checkDocs}..remove(id);
    if (verified) {
      final data = {'verified_at': DateTime.now().toUtc().toIso8601String()};
      await FirestoreRest.setDoc('$checksCollection/$id', data, idToken);
      checks[id] = data;
    } else {
      await FirestoreRest.deleteDoc('$checksCollection/$id', idToken);
    }
    _set(checks: checks);
  }

  void setPhoto(String id, String? at) => _set(photos: {
        ...{..._photoDocs}..remove(id),
        if (at != null) id: {'updated_at': at},
      });

  Future<void> add(String id, Map<String, dynamic> data, String idToken) async {
    await FirestoreRest.setDoc('$collection/$id', data, idToken);
    _set(added: {..._addedDocs, id: data});
  }

  /// Lưu tên, loại, khu vực, địa chỉ, điểm nổi bật; cũng dùng để thêm cơ sở mới.
  /// Địa chỉ và điểm nổi bật để null khi Firebase chưa có quy tắc cho hai mục này.
  Future<void> saveProfile(String id, String idToken,
      {required String name, required String category, required String area, String? address, String? tags}) async {
    final old = placeById(id), pin = pointOf(id);
    if (pin != null && isOnMap(id)) {
      return MapPoints.instance
          .save(pin.withProfile(name: name, category: category, area: area, address: address, tags: tags), idToken);
    }
    // Ghim trước, cơ sở sau: lỡ mất mạng giữa chừng thì bấm Lưu lại vẫn đủ cả hai.
    if (pin != null && old != null && (old.name != name || old.category != category)) {
      await MapPoints.instance.save(pin.withProfile(name: name, category: category), idToken);
    }
    await add(
      id,
      {
        'name': name,
        'category': category,
        'area': area,
        'added_at': '${_addedDocs[id]?['added_at'] ?? DateTime.now().toUtc().toIso8601String()}',
        if (address != null) 'address': address,
        if (tags != null) 'tags': tags,
      },
      idToken,
    );
  }

  /// Bỏ một cơ sở khỏi app. Nơi có sẵn thì ẩn, nơi thêm sau thì xoá hẳn.
  Future<void> remove(String id, String idToken) async {
    final p = placeById(id), pin = pointOf(id);
    if (p == null) return;
    if (isBuiltIn(id)) {
      if (pin != null) await MapPoints.instance.hide(pin, idToken);
      final data = {'name': p.name, 'category': p.category, 'area': p.area, 'added_at': '', ...?_addedDocs[id], 'hidden': true};
      return add(id, data, idToken);
    }
    if (pin != null && isOnMap(id) && MapPoints.isBuiltIn(pin.id)) return MapPoints.instance.remove(pin, idToken);
    // Xoá phần kèm theo trước. Lỡ mất mạng thì cơ sở vẫn còn trong danh sách để bấm lại.
    await Future.wait([
      for (final c in [infoCollection, checksCollection, 'place_photos', 'place_codes'])
        FirestoreRest.deleteDoc('$c/$id', idToken),
    ]);
    if (_addedDocs.containsKey(id)) await FirestoreRest.deleteDoc('$collection/$id', idToken);
    if (pin != null) await MapPoints.instance.remove(pin, idToken);
    _set(
      added: {..._addedDocs}..remove(id),
      info: {..._infoDocs}..remove(id),
      checks: {..._checkDocs}..remove(id),
      photos: {..._photoDocs}..remove(id),
    );
  }

  /// Đưa lại cơ sở đã bỏ.
  Future<void> restore(String id, String idToken) async {
    if (isBuiltIn(id)) await add(id, {..._addedDocs[id]!}..remove('hidden'), idToken);
    await MapPoints.instance.show(id, idToken);
  }

  @visibleForTesting
  void debugSet({
    Map<String, Map<String, dynamic>> added = const {},
    Map<String, Map<String, dynamic>> info = const {},
    Map<String, Map<String, dynamic>> checks = const {},
    Map<String, Map<String, dynamic>> photos = const {},
  }) =>
      _set(added: {...added}, info: {...info}, checks: {...checks}, photos: {...photos});
}
