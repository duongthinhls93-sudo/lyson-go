import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import '../../features/map/data/map_data.dart';
import 'location_service.dart';

/// Vị trí của khách, chỉ để tính khoảng cách. Nằm trong bộ nhớ khi app đang mở,
/// không lưu lại và không gửi đi đâu.
class Here extends ChangeNotifier {
  Here._();
  static final instance = Here._();

  LatLng? _at;
  DateTime? _when;

  LatLng? get position => _at;

  /// Vị trí dùng được để tính khoảng cách. Null khi chưa biết, hoặc khách chưa ở trên đảo.
  LatLng? get onIsland => _at != null && MapConfig.contains(_at!) ? _at : null;

  /// Lấy lại vị trí nếu khách đã cho phép từ trước. Không bao giờ tự hỏi quyền.
  Future<void> refresh({Future<LatLng?> Function() locate = LocationService.ifAllowed}) async {
    final last = _when;
    if (last != null && DateTime.now().difference(last) < const Duration(minutes: 2)) return;
    _when = DateTime.now();
    await _load(locate);
  }

  /// Khách bấm nút: hỏi quyền nếu cần. False nếu không lấy được.
  Future<bool> ask({Future<LatLng?> Function() locate = LocationService.getCurrentPosition}) => _load(locate);

  Future<bool> _load(Future<LatLng?> Function() locate) async {
    LatLng? at;
    try {
      at = await locate();
    } catch (_) {
      // Máy không có định vị, hoặc chờ quá lâu.
    }
    if (at == null) return false;
    _when = DateTime.now();
    _at = at;
    notifyListeners();
    return true;
  }

  /// Vị trí mới lấy từ chỗ khác trong app.
  void moved(LatLng at) {
    _at = at;
    _when = DateTime.now();
    notifyListeners();
  }

  @visibleForTesting
  void debugSet(LatLng? at) {
    _at = at;
    _when = at == null ? null : DateTime.now();
    notifyListeners();
  }
}
