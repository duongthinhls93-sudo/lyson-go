import 'package:flutter/foundation.dart';
import '../account.dart';
import '../app_refresh.dart';
import '../firebase_rest.dart';
import '../language.dart';
import '../storage_service.dart';
import 'push_platform.dart' if (dart.library.js_interop) 'push_platform_web.dart'
    as platform;

enum PushState { unsupported, off, on, blocked }

/// Loại tin máy này muốn nhận. Mỗi loại có danh sách máy riêng trên Firestore và bật, tắt riêng.
enum PushKind {
  /// Tàu ngừng chạy, đổi lịch, chạy lại. Khách nào cũng bật được, không cần đăng nhập.
  ferry('push_tokens', 'push_token'),

  /// Có cơ sở gửi yêu cầu. Quy tắc bảo mật chỉ cho chủ app bật.
  requests('owner_devices', 'push_owner_token');

  final String collection, key;
  const PushKind(this.collection, this.key);
}

/// Thông báo đẩy. Mã nhận thông báo của máy được lưu ở Firestore;
/// GitHub Actions đọc danh sách này để gửi khi có tin.
class PushService extends ChangeNotifier {
  PushService._();
  static final instance = PushService._();

  bool busy = false;

  static String? _saved(PushKind kind) {
    final token = StorageService.getString(kind.key) ?? '';
    return token.isEmpty ? null : token;
  }

  PushState state(PushKind kind) {
    final s = platform.pushStatus();
    if (s == 'unsupported') return PushState.unsupported;
    if (s == 'denied') return PushState.blocked;
    return s == 'granted' && _saved(kind) != null ? PushState.on : PushState.off;
  }

  /// Gọi khi mở app: lấy lại mã (mã có thể đổi) và báo app tải lại khi có thông báo.
  Future<void> init() async {
    // Thông báo hiện theo thứ tiếng khách đang chọn, kể cả khi app đã đóng.
    void sync() => platform.pushLanguage(AppLanguage.english ? 'en' : 'vi');
    sync();
    AppLanguage.changes.addListener(sync);
    platform.pushOnMessage(() => AppRefresh.instance.tick.value++);
    Account.instance.removeListener(_onAccount);
    Account.instance.addListener(_onAccount);
    _onAccount();
    if (PushKind.values.every((k) => _saved(k) == null)) return;
    final fresh = await platform.pushRefresh();
    if (fresh.isEmpty) return;
    for (final kind in PushKind.values) {
      final saved = _saved(kind);
      if (saved == null || saved == fresh) continue;
      try {
        await _save(kind, fresh);
        await FirestoreRest.deleteDocPublic('${kind.collection}/$saved');
      } catch (_) {}
    }
  }

  /// Đăng xuất thì máy này không nhận tin riêng của chủ app nữa.
  void _onAccount() {
    if (!Account.instance.isSignedIn && _saved(PushKind.requests) != null) disable(PushKind.requests);
  }

  /// Bật thông báo. Trả về null nếu thành công, hoặc câu báo lỗi.
  Future<String?> enable(PushKind kind) async {
    busy = true;
    notifyListeners();
    try {
      final r = await platform.pushEnable();
      if (r.startsWith('error:')) return _errorText(r.substring(6));
      await _save(kind, r);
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

  /// Tắt một loại tin trên máy này. Trả về null nếu xong, hoặc câu báo lỗi.
  Future<String?> disable(PushKind kind) async {
    busy = true;
    notifyListeners();
    try {
      final saved = _saved(kind);
      final removed = saved == null || await FirestoreRest.deleteDocPublic('${kind.collection}/$saved');
      // Máy chỉ có một mã cho mọi loại tin. Còn loại khác đang bật thì không được bỏ mã này.
      final last = PushKind.values.every((k) => k == kind || _saved(k) == null);
      final silent = last && await platform.pushDisable() == 'ok';
      // Chưa gỡ khỏi danh sách mà mã vẫn dùng được thì tin vẫn tới, nên chưa được ghi là đã tắt.
      if (!removed && !silent) {
        return say('Chưa tắt được. Kiểm tra mạng rồi thử lại.',
            'Could not turn this off. Check your internet and try again.');
      }
      await StorageService.remove(kind.key);
      return null;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  static Future<void> _save(PushKind kind, String token) async {
    await FirestoreRest.setDoc(
      '${kind.collection}/$token',
      {
        'token': token,
        'platform': kIsWeb ? 'web' : defaultTargetPlatform.name,
        if (kind == PushKind.ferry) 'topic': 'ferry_alerts',
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      kind == PushKind.requests ? await Account.instance.idToken() : null,
    );
    await StorageService.setString(kind.key, token);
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
