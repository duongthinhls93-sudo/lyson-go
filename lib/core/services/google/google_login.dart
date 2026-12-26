import 'dart:convert';
import '../account.dart';
import '../firebase_rest.dart';
import '../storage_service.dart';
import 'google_platform.dart' if (dart.library.js_interop) 'google_platform_web.dart';

/// Đăng nhập bằng Google: rời app sang trang của Google, chọn tài khoản rồi quay lại.
/// Firebase tạo đường dẫn và tự kiểm tra kết quả, app không giữ khoá nào của Google.
class GoogleLogin {
  static const _key = 'google_login';

  /// Đường dẫn sang Google đã sẵn sàng.
  final String _url;
  final String _session;
  const GoogleLogin._(this._url, this._session);

  /// Google chặn đăng nhập trong trình duyệt nằm bên trong app khác.
  static bool get blockedHere => isInAppBrowser(googleBrowser());

  static bool isInAppBrowser(String agent) =>
      RegExp(r'Zalo|FBAN|FBAV|Instagram|TikTok|musical_ly|BytedanceWebview|; wv\)', caseSensitive: false)
          .hasMatch(agent);

  /// Null nếu chưa dùng được: Google chưa bật trên Firebase, mất mạng, hoặc không phải bản web.
  static Future<GoogleLogin?> prepare({String? email}) async {
    final home = googleHome();
    if (home == null) return null;
    try {
      final (url, session) = await Account.googleUrl(home, email: email);
      return GoogleLogin._(url, session);
    } on FirebaseRestException {
      return null;
    }
  }

  /// Sang trang Google. Xong việc thì app mở lại ở trang [back].
  Future<void> open({String? back}) async {
    await StorageService.setString(
        _key, jsonEncode({'session': _session, 'back': back, 'at': DateTime.now().millisecondsSinceEpoch}));
    googleOpen(_url);
  }

  /// Khách vừa từ Google về thì trả về kết quả cần xử lý, chỉ một lần.
  static GoogleReturn? takeReturn() {
    final url = googleReturn(), saved = StorageService.getString(_key);
    if (saved != null) StorageService.remove(_key);
    return url == null ? null : GoogleReturn.parse(url, saved);
  }
}

class GoogleReturn {
  final String url;

  /// Null: không khớp lần bấm nào trên máy này, hoặc đã quá lâu.
  final String? session;
  final String? back;
  final bool cancelled;
  const GoogleReturn(this.url, {this.session, this.back, this.cancelled = false});

  factory GoogleReturn.parse(String url, String? saved, {DateTime? now}) {
    final cancelled = !Uri.parse(url).queryParameters.containsKey('code');
    try {
      final j = jsonDecode(saved!) as Map<String, dynamic>;
      final age = (now ?? DateTime.now()).millisecondsSinceEpoch - (j['at'] as int);
      final fresh = age >= 0 && age < const Duration(minutes: 30).inMilliseconds;
      return GoogleReturn(url,
          session: fresh ? j['session'] as String : null, back: j['back'] as String?, cancelled: cancelled);
    } catch (_) {
      return GoogleReturn(url, cancelled: cancelled);
    }
  }

  /// Trả về true nếu tài khoản vừa được tạo mới.
  Future<bool> finish() {
    final id = session;
    if (cancelled) throw const FirebaseRestException('GOOGLE_CANCELLED');
    if (id == null) throw const FirebaseRestException('GOOGLE_EXPIRED');
    return Account.instance.signInWithGoogle(url, id);
  }
}
