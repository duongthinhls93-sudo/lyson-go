import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'storage_service.dart';

/// Dự án Firebase "lyson-go". apiKey chỉ là mã định danh công khai của dự án;
/// quyền đọc/ghi do quy tắc bảo mật Firestore quyết định.
class FirebaseConfig {
  static const apiKey = 'AIzaSyAF1PHRqNvv-luZEyB9TqdMvNpHhoTFjDA';
  static const projectId = 'lyson-go';
}

class FirebaseRestException implements Exception {
  final String code;
  const FirebaseRestException(this.code);

  String get messageVi {
    if (code.contains('INVALID_LOGIN_CREDENTIALS') ||
        code.contains('INVALID_PASSWORD') ||
        code.contains('EMAIL_NOT_FOUND') ||
        code.contains('INVALID_EMAIL')) {
      return 'Sai email hoặc mật khẩu.';
    }
    if (code.contains('TOO_MANY_ATTEMPTS')) {
      return 'Đăng nhập sai quá nhiều lần. Thử lại sau ít phút.';
    }
    if (code.contains('USER_DISABLED')) return 'Tài khoản đã bị khóa.';
    if (code.contains('PERMISSION_DENIED')) {
      return 'Tài khoản này chưa có quyền admin trong quy tắc bảo mật Firestore.';
    }
    if (code.contains('TOKEN_EXPIRED') || code.contains('UNAUTHENTICATED')) {
      return 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';
    }
    if (code == 'NETWORK') {
      return 'Không kết nối được. Kiểm tra mạng rồi thử lại.';
    }
    return 'Có lỗi xảy ra ($code).';
  }

  @override
  String toString() => 'FirebaseRestException($code)';
}

String _errorCode(String body) {
  try {
    final err = (jsonDecode(body) as Map<String, dynamic>)['error'];
    if (err is Map) {
      return '${err['status'] ?? ''} ${err['message'] ?? ''}'.trim();
    }
    if (err is String) return err;
  } catch (_) {}
  return 'UNKNOWN';
}

/// Đọc/ghi tài liệu Firestore qua REST API.
class FirestoreRest {
  static String _docUrl(String path) =>
      'https://firestore.googleapis.com/v1/projects/${FirebaseConfig.projectId}'
      '/databases/(default)/documents/$path';

  static Future<Map<String, dynamic>?> getDoc(String path) async {
    try {
      final resp = await http
          .get(Uri.parse('${_docUrl(path)}?key=${FirebaseConfig.apiKey}'))
          .timeout(const Duration(seconds: 6));
      if (resp.statusCode != 200) return null;
      final body = jsonDecode(resp.body) as Map<String, dynamic>;
      return decodeFields(body['fields'] as Map<String, dynamic>? ?? {});
    } catch (e) {
      debugPrint('Firestore get $path failed: $e');
      return null;
    }
  }

  /// Ghi tài liệu. idToken = null: ghi không đăng nhập (chỉ được khi quy tắc bảo mật cho phép,
  /// ví dụ mã nhận thông báo đẩy trong push_tokens).
  static Future<void> setDoc(
      String path, Map<String, dynamic> data, String? idToken) async {
    final http.Response resp;
    try {
      resp = await http
          .patch(
            Uri.parse(idToken == null
                ? '${_docUrl(path)}?key=${FirebaseConfig.apiKey}'
                : _docUrl(path)),
            headers: {
              if (idToken != null) 'Authorization': 'Bearer $idToken',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'fields': encodeFields(data)}),
          )
          .timeout(const Duration(seconds: 10));
    } catch (_) {
      throw const FirebaseRestException('NETWORK');
    }
    if (resp.statusCode != 200) {
      throw FirebaseRestException(_errorCode(resp.body));
    }
  }

  /// Mọi tài liệu trong một collection, theo mã. Null nếu không tải được.
  static Future<Map<String, Map<String, dynamic>>?> list(String collection) async {
    final docs = <String, Map<String, dynamic>>{};
    var page = '';
    try {
      do {
        final resp = await http
            .get(Uri.parse('${_docUrl(collection)}?key=${FirebaseConfig.apiKey}&pageSize=300'
                '${page.isEmpty ? '' : '&pageToken=${Uri.encodeQueryComponent(page)}'}'))
            .timeout(const Duration(seconds: 10));
        if (resp.statusCode != 200) return null;
        final body = jsonDecode(resp.body) as Map<String, dynamic>;
        for (final d in (body['documents'] as List? ?? const []).cast<Map<String, dynamic>>()) {
          docs['${d['name']}'.split('/').last] = decodeFields(d['fields'] as Map<String, dynamic>? ?? {});
        }
        page = '${body['nextPageToken'] ?? ''}';
      } while (page.isNotEmpty);
      return docs;
    } catch (e) {
      debugPrint('Firestore list $collection failed: $e');
      return null;
    }
  }

  /// Xoá tài liệu bằng quyền admin.
  static Future<void> deleteDoc(String path, String idToken) async {
    final http.Response resp;
    try {
      resp = await http
          .delete(Uri.parse(_docUrl(path)), headers: {'Authorization': 'Bearer $idToken'})
          .timeout(const Duration(seconds: 10));
    } catch (_) {
      throw const FirebaseRestException('NETWORK');
    }
    if (resp.statusCode != 200) throw FirebaseRestException(_errorCode(resp.body));
  }

  /// Xoá tài liệu không cần đăng nhập (nếu quy tắc bảo mật cho phép).
  static Future<bool> deleteDocPublic(String path) async {
    try {
      final resp = await http
          .delete(Uri.parse('${_docUrl(path)}?key=${FirebaseConfig.apiKey}'))
          .timeout(const Duration(seconds: 8));
      return resp.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  static Map<String, dynamic> encodeFields(Map<String, dynamic> data) =>
      data.map((k, v) {
        final Map<String, dynamic> value;
        if (v == null) {
          value = {'nullValue': null};
        } else if (v is bool) {
          value = {'booleanValue': v};
        } else if (v is int) {
          value = {'integerValue': '$v'};
        } else if (v is double) {
          value = {'doubleValue': v};
        } else {
          value = {'stringValue': '$v'};
        }
        return MapEntry(k, value);
      });

  static Map<String, dynamic> decodeFields(Map<String, dynamic> fields) =>
      fields.map((k, v) {
        final m = v as Map<String, dynamic>;
        final dynamic value;
        if (m.containsKey('stringValue')) {
          value = m['stringValue'];
        } else if (m.containsKey('integerValue')) {
          value = int.tryParse('${m['integerValue']}');
        } else if (m.containsKey('doubleValue')) {
          value = (m['doubleValue'] as num).toDouble();
        } else if (m.containsKey('booleanValue')) {
          value = m['booleanValue'];
        } else if (m.containsKey('timestampValue')) {
          value = m['timestampValue'];
        } else {
          value = null;
        }
        return MapEntry(k, value);
      });
}

/// Đăng nhập admin bằng Email/Mật khẩu của Firebase Authentication.
class AdminAuth extends ChangeNotifier {
  static final instance = AdminAuth._();
  AdminAuth._();

  static const _refreshKey = 'admin_refresh_token';
  static const _emailKey = 'admin_email';

  String? _email;
  String? _idToken;
  String? _refreshToken;
  DateTime? _expiresAt;
  bool _restored = false;

  String? get email => _email;
  bool get isSignedIn => _refreshToken != null;

  Future<Map<String, dynamic>> _post(String url, Object body,
      {bool form = false}) async {
    final http.Response resp;
    try {
      resp = await http
          .post(
            Uri.parse(url),
            headers: {
              'Content-Type': form
                  ? 'application/x-www-form-urlencoded'
                  : 'application/json'
            },
            body: form ? body : jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
    } catch (_) {
      throw const FirebaseRestException('NETWORK');
    }
    if (resp.statusCode != 200) {
      throw FirebaseRestException(_errorCode(resp.body));
    }
    return jsonDecode(resp.body) as Map<String, dynamic>;
  }

  void _setSession(
      String email, String idToken, String refreshToken, String expiresIn) {
    _email = email;
    _idToken = idToken;
    _refreshToken = refreshToken;
    _expiresAt =
        DateTime.now().add(Duration(seconds: int.tryParse(expiresIn) ?? 3600));
    StorageService.setString(_refreshKey, refreshToken);
    StorageService.setString(_emailKey, email);
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    final data = await _post(
      'https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=${FirebaseConfig.apiKey}',
      {'email': email.trim(), 'password': password, 'returnSecureToken': true},
    );
    _setSession(
      data['email'] as String,
      data['idToken'] as String,
      data['refreshToken'] as String,
      data['expiresIn'] as String,
    );
  }

  /// Khôi phục phiên đăng nhập đã lưu trên máy (không cần nhập lại mật khẩu).
  Future<void> restore() async {
    if (_restored || isSignedIn) return;
    _restored = true;
    final saved = StorageService.getString(_refreshKey);
    if (saved == null) return;
    _refreshToken = saved;
    _email = StorageService.getString(_emailKey);
    notifyListeners();
  }

  Future<String> idToken() async {
    if (_refreshToken == null) {
      throw const FirebaseRestException('UNAUTHENTICATED');
    }
    final expires = _expiresAt;
    if (_idToken != null &&
        expires != null &&
        DateTime.now().isBefore(expires.subtract(const Duration(minutes: 2)))) {
      return _idToken!;
    }
    try {
      final data = await _post(
        'https://securetoken.googleapis.com/v1/token?key=${FirebaseConfig.apiKey}',
        'grant_type=refresh_token&refresh_token=${Uri.encodeQueryComponent(_refreshToken!)}',
        form: true,
      );
      _setSession(
        _email ?? '',
        data['id_token'] as String,
        data['refresh_token'] as String,
        '${data['expires_in']}',
      );
      return _idToken!;
    } on FirebaseRestException catch (e) {
      if (e.code != 'NETWORK') signOut();
      rethrow;
    }
  }

  void signOut() {
    _email = null;
    _idToken = null;
    _refreshToken = null;
    _expiresAt = null;
    StorageService.remove(_refreshKey);
    StorageService.remove(_emailKey);
    notifyListeners();
  }
}
