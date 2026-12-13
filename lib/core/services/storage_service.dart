import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  static String? getString(String key) => _prefs?.getString(key);

  static Future<bool> setString(String key, String value) async {
    try {
      await init();
      return _prefs!.setString(key, value);
    } catch (_) {
      return false;
    }
  }

  static Future<bool> remove(String key) async {
    try {
      await init();
      return _prefs!.remove(key);
    } catch (_) {
      return false;
    }
  }
}
