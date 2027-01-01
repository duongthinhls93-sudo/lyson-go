import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'firebase_rest.dart';
import 'storage_service.dart';

/// Tính năng chủ app bật tắt được trong trang quản trị. [usual] là khi chủ app chưa chọn gì.
enum AppFeature {
  assistant,
  signup,
  around,
  panorama,
  forecast(usual: false),
  ferryPush(key: 'ferry_push');

  final bool usual;
  final String? _key;
  const AppFeature({this.usual = true, String? key}) : _key = key;
  String get key => _key ?? name;
}

/// Cài đặt của app do chủ app sửa trong trang quản trị, lưu ở settings/app trên Firestore.
/// Máy khách giữ một bản để mất mạng vẫn đúng.
class AppSettings extends ChangeNotifier {
  AppSettings._();
  static final instance = AppSettings._();

  static const doc = 'settings/app';
  static const _key = 'app_settings_v1';
  static const defaultRoughWave = 2.0;

  Map<String, String>? _saved;
  Map<String, String> get _data => _saved ??= _read();

  static Map<String, String> _read() {
    try {
      final raw = jsonDecode(StorageService.getString(_key) ?? '{}') as Map<String, dynamic>;
      return {for (final e in raw.entries) e.key: '${e.value}'};
    } catch (_) {
      return {};
    }
  }

  String get(String field) => _data[field]?.trim() ?? '';

  /// "forecast:on,around:off" thành từng cặp.
  Map<String, String> _pairs(String field) => {
        for (final part in get(field).split(','))
          if (part.split(':') case [final k, final v]) k: v,
      };

  static String _join(Map<String, String> pairs) => [for (final e in pairs.entries) '${e.key}:${e.value}'].join(',');

  bool isOn(AppFeature f) => switch (_pairs('switches')[f.key]) { 'on' => true, 'off' => false, _ => f.usual };

  /// Lựa chọn của chủ app cho một hướng phát triển: 'yes', 'later', 'no'. Null là chưa chọn.
  String? planOf(String id) => _pairs('plans')[id];

  /// Sóng cao từ mức này (mét) thì app báo biển động.
  double get roughWave => double.tryParse(get('rough_wave')) ?? defaultRoughWave;

  void _set(Map<String, String> data) {
    if (mapEquals(data, _data)) return;
    _saved = data;
    StorageService.setString(_key, jsonEncode(data));
    notifyListeners();
  }

  /// Mất mạng hoặc chủ app chưa cài đặt gì thì giữ bản trên máy.
  Future<void> refresh() async {
    final docs = await FirestoreRest.getDoc(doc);
    if (docs != null) _set({for (final e in docs.entries) e.key: '${e.value ?? ''}'});
  }

  /// Lưu vài mục, các mục khác giữ nguyên như trên máy chủ.
  Future<void> save(Map<String, String> changes, String idToken) async {
    final now = await FirestoreRest.getPrivate(doc, idToken) ?? const {};
    final next = {
      for (final e in now.entries) e.key: '${e.value ?? ''}',
      ...changes,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
    await FirestoreRest.setDoc(doc, next, idToken);
    _set(next);
  }

  Future<void> setFeature(AppFeature f, bool on, String idToken) async {
    await refresh();
    await save({
      'switches': _join({..._pairs('switches'), f.key: on ? 'on' : 'off'})
    }, idToken);
  }

  Future<void> setPlan(String id, String choice, String idToken) async {
    await refresh();
    await save({
      'plans': _join({..._pairs('plans'), id: choice})
    }, idToken);
  }

  @visibleForTesting
  void debugSet(Map<String, String> data) {
    _saved = data;
    notifyListeners();
  }
}

/// Tính năng này có đang bật không.
bool featureOn(AppFeature f) => AppSettings.instance.isOn(f);
