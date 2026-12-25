import 'language.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Dự án Firebase "lyson-go". apiKey chỉ là mã định danh công khai của dự án;
/// quyền đọc/ghi do quy tắc bảo mật Firestore quyết định.
class FirebaseConfig {
  static const apiKey = 'AIzaSyAF1PHRqNvv-luZEyB9TqdMvNpHhoTFjDA';
  static const projectId = 'lyson-go';

  /// Chỉ dùng khi thử với Firebase giả lập, ví dụ 127.0.0.1. Bản thật để trống.
  static const _emulator = String.fromEnvironment('FIREBASE_EMULATOR');

  static const firestore =
      _emulator == '' ? 'https://firestore.googleapis.com' : 'http://$_emulator:8085';
  static const identity = _emulator == ''
      ? 'https://identitytoolkit.googleapis.com'
      : 'http://$_emulator:9099/identitytoolkit.googleapis.com';
  static const secureToken = _emulator == ''
      ? 'https://securetoken.googleapis.com'
      : 'http://$_emulator:9099/securetoken.googleapis.com';
}

class FirebaseRestException implements Exception {
  final String code;
  const FirebaseRestException(this.code);

  String get messageVi {
    if (code.contains('INVALID_LOGIN_CREDENTIALS') ||
        code.contains('INVALID_PASSWORD') ||
        code.contains('EMAIL_NOT_FOUND')) {
      return say('Sai email hoặc mật khẩu.', 'Wrong email or password.');
    }
    if (code.contains('INVALID_EMAIL')) {
      return say('Địa chỉ email chưa đúng.',
        'That email address does not look right.');
    }
    if (code.contains('EMAIL_EXISTS')) {
      return say('Email này đã có tài khoản. Hãy đăng nhập.',
        'This email already has an account. Please sign in.');
    }
    if (code.contains('WEAK_PASSWORD') || code.contains('PASSWORD_DOES_NOT_MEET')) {
      return say('Mật khẩu quá yếu. Hãy đặt mật khẩu dài hơn.',
          'This password is too weak. Please choose a longer one.');
    }
    if (code.contains('OPERATION_NOT_ALLOWED') || code.contains('ADMIN_ONLY_OPERATION')) {
      return say('Hiện chưa mở đăng ký tài khoản.', 'New accounts are not open at the moment.');
    }
    if (code == 'GOOGLE_CANCELLED') {
      return say('Bạn chưa chọn tài khoản Google.',
        'You did not choose a Google account.');
    }
    if (code == 'GOOGLE_EXPIRED' || code.contains('INVALID_IDP_RESPONSE') || code.contains('SESSION')) {
      return say('Lần đăng nhập Google này không dùng được nữa. Bấm lại nút Google.',
          'This Google sign-in can no longer be used. Tap the Google button again.');
    }
    if (code == 'GOOGLE_OTHER_ACCOUNT') {
      return say('Bạn vừa chọn một tài khoản Google khác. Hãy chọn đúng tài khoản đang dùng.',
        'You chose a different Google account. Please choose the one you are using here.');
    }
    if (code == 'GOOGLE_NEEDS_PASSWORD') {
      return say('Email này đã có tài khoản bằng mật khẩu. Hãy đăng nhập bằng mật khẩu.',
          'This email already has an account with a password. Please sign in with the password.');
    }
    if (code.contains('CREDENTIAL_TOO_OLD')) {
      return say('Hãy đăng nhập lại rồi thử lần nữa.',
        'Please sign in again, then try once more.');
    }
    if (code == 'NO_VISIT') {
      return say('Chưa thấy lần bạn đến cơ sở này. Xác nhận lại rồi thử tiếp.',
          'We could not find your visit to this place. Confirm it again, then retry.');
    }
    if (code == 'WRONG_CODE') {
      return say('Mã này không còn đúng. Quét lại mã đang đặt tại cơ sở.',
          'This code no longer works. Scan the code now shown at the place.');
    }
    if (code == 'REVIEW_REMOVED') {
      return say('Quản trị đã gỡ đánh giá trước của bạn, nên bạn không viết lại được cho cơ sở này.',
          'Your earlier review was removed by the app team, so you cannot review this place again.');
    }
    if (code == 'REVIEW_REFUSED') {
      return say('Chưa đăng được đánh giá này. Đợi một phút rồi thử lại.',
          'This review could not be posted. Wait a minute and try again.');
    }
    if (code.contains('TOO_MANY_ATTEMPTS')) {
      return say('Thử quá nhiều lần. Đợi ít phút rồi thử lại.', 'Too many tries. Wait a few minutes and try again.');
    }
    if (code.contains('USER_DISABLED')) return say('Tài khoản đã bị khóa.', 'This account has been locked.');
    if (code.contains('PERMISSION_DENIED')) {
      return say('Tài khoản này chưa có quyền admin trong quy tắc bảo mật Firestore.',
          'This account does not have admin rights in the Firestore security rules.');
    }
    if (code.contains('TOKEN_EXPIRED') || code.contains('UNAUTHENTICATED')) {
      return say('Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
          'Your sign-in has expired. Please sign in again.');
    }
    if (code == 'NETWORK') {
      return say('Không kết nối được. Kiểm tra mạng rồi thử lại.',
          'Could not connect. Check your internet and try again.');
    }
    return say('Có lỗi xảy ra ($code).', 'Something went wrong ($code).');
  }

  @override
  String toString() => 'FirebaseRestException($code)';
}

String firebaseErrorCode(String body) {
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
      '${FirebaseConfig.firestore}/v1/projects/${FirebaseConfig.projectId}'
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

  static Map<String, String> _auth(String? idToken) => {if (idToken != null) 'Authorization': 'Bearer $idToken'};

  /// Quy tắc bảo mật có cho đọc địa chỉ này không. Null nếu chưa biết (không có mạng).
  static Future<bool?> canRead(String path, [String? idToken]) async {
    try {
      final resp = await http
          .get(Uri.parse('${_docUrl(path)}?key=${FirebaseConfig.apiKey}'), headers: _auth(idToken))
          .timeout(const Duration(seconds: 8));
      return switch (resp.statusCode) { 200 || 404 => true, 401 || 403 => false, _ => null };
    } catch (_) {
      return null;
    }
  }

  /// Đọc tài liệu riêng của người đang đăng nhập. Null nếu chưa có tài liệu.
  static Future<Map<String, dynamic>?> getPrivate(String path, String idToken) async {
    final http.Response resp;
    try {
      resp = await http.get(Uri.parse(_docUrl(path)), headers: _auth(idToken)).timeout(const Duration(seconds: 10));
    } catch (_) {
      throw const FirebaseRestException('NETWORK');
    }
    if (resp.statusCode == 404) return null;
    if (resp.statusCode != 200) throw FirebaseRestException(firebaseErrorCode(resp.body));
    final body = jsonDecode(resp.body) as Map<String, dynamic>;
    return decodeFields(body['fields'] as Map<String, dynamic>? ?? {});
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
      throw FirebaseRestException(firebaseErrorCode(resp.body));
    }
  }

  /// Mọi tài liệu trong một collection, theo mã. Null nếu không tải được.
  /// [only]: chỉ lấy mục này của mỗi tài liệu, để khỏi tải phần nặng.
  static Future<Map<String, Map<String, dynamic>>?> list(String collection, {String? idToken, String? only}) async {
    final docs = <String, Map<String, dynamic>>{};
    var page = '';
    try {
      do {
        final resp = await http
            .get(Uri.parse('${_docUrl(collection)}?key=${FirebaseConfig.apiKey}&pageSize=300${only == null ? '' : '&mask.fieldPaths=$only'}'
                '${page.isEmpty ? '' : '&pageToken=${Uri.encodeQueryComponent(page)}'}'),
                headers: _auth(idToken))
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
    if (resp.statusCode != 200) throw FirebaseRestException(firebaseErrorCode(resp.body));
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
