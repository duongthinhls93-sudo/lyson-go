import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/services/storage_service.dart';
import '../../map/data/map_data.dart';
import '../../sights/data/sights.dart';

/// Con dấu điện tử của từng điểm đến. Chỉ lưu trên máy này.
class Passport extends ChangeNotifier {
  Passport._();
  static final instance = Passport._();
  static const _key = 'passport_v1';

  Map<String, DateTime>? _stamps;

  Map<String, DateTime> get stamps => _stamps ??= _read();

  static Map<String, DateTime> _read() {
    try {
      final raw = jsonDecode(StorageService.getString(_key) ?? '{}') as Map<String, dynamic>;
      return {
        for (final e in raw.entries)
          if (sightById(e.key) != null) e.key: DateTime.parse(e.value as String),
      };
    } catch (_) {
      return {};
    }
  }

  /// Đóng dấu một điểm. Trả về false nếu đã có dấu từ trước.
  bool stamp(String sightId, {DateTime? at}) {
    if (sightById(sightId) == null || stamps.containsKey(sightId)) return false;
    stamps[sightId] = at ?? DateTime.now();
    notifyListeners();
    StorageService.setString(_key, jsonEncode({for (final e in stamps.entries) e.key: e.value.toIso8601String()}));
    return true;
  }

  @visibleForTesting
  void reload() => _stamps = null;
}

/// Danh hiệu theo số con dấu. Số điểm trong app hiện là [sights].length.
const passportLevels = [(3, 'Người khám phá'), (6, 'Nhà thám hiểm')];

String? levelFor(int count) {
  String? name;
  for (final (need, title) in passportLevels) {
    if (count >= need) name = title;
  }
  return name;
}

/// Điểm có vị trí trên bản đồ mới đóng dấu bằng định vị được.
LatLng? stampPosition(String sightId) => mapPoints.where((p) => p.id == sightId).firstOrNull?.position;

/// Phải đứng trong khoảng này (mét). Đảo Bé và Thới Lới là cả một vùng rộng.
int stampRadius(String sightId) => switch (sightId) {
      'sight_daobe' => 1000,
      'sight_thoiloi' => 500,
      _ => 250,
    };

double metersBetween(LatLng a, LatLng b) => const Distance().as(LengthUnit.Meter, a, b);

String formatMeters(double m) => m < 1000 ? '${m.round()} m' : '${(m / 1000).toStringAsFixed(1).replaceAll('.', ',')} km';
