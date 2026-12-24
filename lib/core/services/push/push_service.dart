import 'package:flutter/foundation.dart';
import '../firebase_rest.dart';
import '../language.dart';
import '../storage_service.dart';
import '../app_refresh.dart';
import 'push_platform.dart' if (dart.library.js_interop) 'push_platform_web.dart'
    as platform;

enum PushState { unsupported, off, on, blocked }

/// Thông báo đẩy "tàu ngừng chạy / đổi lịch / chạy lại".
/// Mã nhận thông báo của máy được lưu ở Firestore push_tokens/{mã};
/// GitHub Actions đọc danh sách này để gửi khi lịch tàu đổi trạng thái.
class PushService extends ChangeNotifier {
  PushService._();
  static final instance = PushService._();

  static const _tokenKey = 'push_token';
  static const topic = 'ferry_alerts';

  bool busy = false;

  String? get _savedToken => StorageService.getString(_tokenKey);

  PushState get state {
    final s = platform.pushStatus();
    if (s == 'unsupported') return PushState.unsupported;
    if (s == 'denied') return PushState.blocked;
    if (s == 'granted' && (_savedToken ?? '').isNotEmpty) return PushState.on;
    return PushState.off;
  }

  /// Gọi khi mở app: lấy lại mã (mã có thể đổi) và báo app tải lại khi có thông báo.
  Future<void> init() async {
    // Thông báo hiện theo thứ tiếng khách đang chọn, kể cả khi app đã đóng.
    void sync() => platform.pushLanguage(AppLanguage.english ? 'en' : 'vi');
    sync();
    AppLanguage.changes.addListener(sync);
    platform.pushOnMessage(() => AppRefresh.instance.tick.value++);
    final saved = _savedToken;
    if (saved == null || saved.isEmpty) return;
    final fresh = await platform.pushRefresh();
    if (fresh.isNotEmpty && fresh != saved) {
      try {
        await _save(fresh);
        await FirestoreRest.deleteDocPublic('push_tokens/$saved');
      } catch (_) {}
    }
  }

  /// Bật thông báo. Trả về null nếu thành công, hoặc câu báo lỗi.
  Future<String?> enable() async {
    busy = true;
    notifyListeners();
    try {
      final r = await platform.pushEnable();
      if (r.startsWith('error:')) return _errorText(r.substring(6));
      await _save(r);
      return null;
    } on FirebaseRestException catch (e) {
      debugPrint('push save failed: $e');
      return e.code.contains('PERMISSION_DENIED')
          ? say('Máy chủ chưa mở quyền lưu đăng ký nhận thông báo. Vui lòng thử lại sau.',
              'The server could not save your sign-up. Please try again later.')
          : say(e.messageVi, 'Could not connect. Check your internet and try again.');
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> disable() async {
    busy = true;
    notifyListeners();
    final saved = _savedToken;
    if (saved != null && saved.isNotEmpty) {
      await FirestoreRest.deleteDocPublic('push_tokens/$saved');
    }
    await platform.pushDisable();
    await StorageService.remove(_tokenKey);
    busy = false;
    notifyListeners();
  }

  Future<void> _save(String token) async {
    await FirestoreRest.setDoc(
      'push_tokens/$token',
      {
        'token': token,
        'platform': kIsWeb ? 'web' : defaultTargetPlatform.name,
        'topic': topic,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      null,
    );
    await StorageService.setString(_tokenKey, token);
  }

  static String _errorText(String code) {
    if (code == 'denied') {
      return say('Bạn đã chặn thông báo. Hãy cho phép thông báo trong cài đặt trình duyệt rồi thử lại.',
          'Notifications are blocked. Allow them in your browser settings, then try again.');
    }
    if (code == 'default') return say('Bạn chưa cho phép thông báo.', 'You have not allowed notifications yet.');
    if (code == 'unsupported') return say('Trình duyệt này chưa hỗ trợ thông báo đẩy.', 'This browser does not support notifications.');
    if (code.contains('push service') || code.contains('AbortError')) {
      return say('Trình duyệt này không kết nối được dịch vụ thông báo. Hãy mở app bằng Chrome hoặc Safari.',
          'This browser cannot reach the notification service. Open the app in Chrome or Safari.');
    }
    return say('Chưa bật được thông báo ($code). Thử lại sau.', 'Could not turn on alerts ($code). Try again later.');
  }
}
