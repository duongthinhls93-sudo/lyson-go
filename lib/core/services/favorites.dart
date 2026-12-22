import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'storage_service.dart';

/// Địa điểm khách bấm tim. Chỉ lưu trên máy này, không gửi đi đâu.
class Favorites extends ChangeNotifier {
  Favorites._();
  static final instance = Favorites._();
  static const _key = 'favorites_v1';

  Set<String>? _ids;

  Set<String> get ids => _ids ??= _read();

  static Set<String> _read() {
    try {
      return {...(jsonDecode(StorageService.getString(_key) ?? '[]') as List).cast<String>()};
    } catch (_) {
      return {};
    }
  }

  bool contains(String id) => ids.contains(id);

  void toggle(String id) {
    if (!ids.remove(id)) ids.add(id);
    notifyListeners();
    StorageService.setString(_key, jsonEncode(ids.toList()));
  }
}
