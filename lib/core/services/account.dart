import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'firebase_rest.dart';
import 'language.dart';
import 'storage_service.dart';

/// Quyền của tài khoản. Quy tắc bảo mật trên Firebase mới là nơi chặn thật,
/// app chỉ hỏi để biết nên hiện nút nào.
enum AccountRole {
  guest,

  /// Người phụ do chủ app thêm: đăng bản tin, sửa bản đồ.
  helper,

  /// Chủ app: thêm quyền chọn người phụ.
  owner,
}

/// Tài khoản thật bằng email và mật khẩu hoặc bằng Google, do Firebase Authentication giữ.
/// Khách và người quản trị dùng chung một cách đăng nhập. App không lưu mật khẩu.
class Account extends ChangeNotifier {
  static final instance = Account._();
  Account._();

  // Hai khoá đầu giữ tên cũ để máy đang đăng nhập quản trị không bị thoát ra.
  static const _refreshKey = 'admin_refresh_token';
  static const _emailKey = 'admin_email';
  static const _uidKey = 'account_uid', _nameKey = 'account_name';
  static const _verifiedKey = 'account_verified', _roleKey = 'account_role';
  static const _passwordKey = 'account_has_password';

  static const minPassword = 8;

  String? _uid, _email, _idToken, _refreshToken;
  String _name = '';
  bool _verified = false;
  bool _hasPassword = true;
  AccountRole? _role;
  bool? _rulesReady, _partnersReady, _cardsReady, _alertsReady, _reviewsReady, _kindsReady, _editsReady, _settingsReady;
  DateTime? _expiresAt;

  bool get isSignedIn => _refreshToken != null;
  String? get uid => _uid;
  String get email => _email ?? '';
  String get name => _name;
  bool get isVerified => _verified;

  /// False: tài khoản chỉ đăng nhập bằng Google, không có mật khẩu.
  bool get hasPassword => _hasPassword;

  /// Null khi chưa hỏi được (mất mạng, hoặc quy tắc trên Firebase còn bản cũ).
  AccountRole? get role => _role;
  bool get isOwner => _role == AccountRole.owner;
  bool get isAdmin => isOwner || _role == AccountRole.helper;

  /// False: Firebase còn dùng quy tắc cũ, chưa cho lưu dữ liệu theo tài khoản.
  bool? get rulesReady => _rulesReady;

  /// False: quy tắc trên Firebase chưa có phần cho cơ sở dịch vụ.
  bool? get partnersReady => _partnersReady;

  /// False: quy tắc trên Firebase chưa có phần ảnh và xác minh cơ sở.
  bool? get cardsReady => _cardsReady;

  /// False: quy tắc trên Firebase chưa cho chủ app bật báo có yêu cầu mới.
  bool? get alertsReady => _alertsReady;

  /// False: quy tắc trên Firebase chưa có phần đánh giá của khách.
  bool? get reviewsReady => _reviewsReady;

  /// Firebase đã có quy tắc cho tiệm thuốc tây và cây xăng chưa. Null là chưa biết.
  bool? get kindsReady => _kindsReady;

  /// Quy tắc đã cho chủ app sửa địa chỉ, điểm nổi bật và bỏ cơ sở có sẵn chưa.
  bool? get editsReady => _editsReady;

  /// Quy tắc đã có phần cài đặt của app và tin chủ app soạn chưa.
  bool? get settingsReady => _settingsReady;

  /// Tên để hiện: tên đã đặt, không có thì phần đầu của email.
  String get displayName => _name.isNotEmpty ? _name : email.split('@').first;

  String get initial => displayName.isEmpty ? '?' : String.fromCharCode(displayName.runes.first).toUpperCase();

  static Future<Map<String, dynamic>> _send(String url, String body, String type) async {
    final http.Response resp;
    try {
      resp = await http
          .post(Uri.parse('$url?key=${FirebaseConfig.apiKey}'),
              // Thư xác minh và thư đặt lại mật khẩu gửi theo thứ tiếng khách chọn.
              headers: {'Content-Type': type, 'X-Firebase-Locale': say('vi', 'en')},
              body: body)
          .timeout(const Duration(seconds: 12));
    } catch (_) {
      throw const FirebaseRestException('NETWORK');
    }
    if (resp.statusCode != 200) throw FirebaseRestException(firebaseErrorCode(resp.body));
    return jsonDecode(resp.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> _identity(String action, Map<String, dynamic> body) =>
      _send('${FirebaseConfig.identity}/v1/accounts:$action', jsonEncode(body), 'application/json');

  void _setTokens(String idToken, String refreshToken, Object? expiresIn) {
    _idToken = idToken;
    _refreshToken = refreshToken;
    _expiresAt = DateTime.now().add(Duration(seconds: int.tryParse('$expiresIn') ?? 3600));
    StorageService.setString(_refreshKey, refreshToken);
  }

  void _setProfile({required String uid, required String email, required String name, required bool verified}) {
    _uid = uid;
    _email = email;
    _name = name;
    _verified = verified;
    StorageService.setString(_uidKey, uid);
    StorageService.setString(_emailKey, email);
    StorageService.setString(_nameKey, name);
    StorageService.setString(_verifiedKey, '$verified');
  }

  void _setHasPassword(bool value) {
    _hasPassword = value;
    StorageService.setString(_passwordKey, '$value');
  }

  void _setRole(AccountRole? role) {
    _role = role;
    role == null ? StorageService.remove(_roleKey) : StorageService.setString(_roleKey, role.name);
  }

  Future<void> signUp({required String name, required String email, required String password}) async {
    final data = await _identity('signUp', {
      'email': email.trim(),
      'password': password,
      'displayName': name.trim(),
      'returnSecureToken': true,
    });
    _start(data, name.trim());
    // Tài khoản đã tạo xong; thư gửi không được thì khách bấm gửi lại sau.
    try {
      await sendVerification();
    } on FirebaseRestException {
      debugPrint('Chưa gửi được thư xác minh');
    }
    await refresh();
  }

  Future<void> signIn(String email, String password) async {
    final data = await _identity('signInWithPassword', {
      'email': email.trim(),
      'password': password,
      'returnSecureToken': true,
    });
    _start(data, '${data['displayName'] ?? ''}');
    await refresh();
  }

  /// Xin Firebase đường dẫn sang trang Google. Trả về (đường dẫn, mã phiên cần giữ lại).
  static Future<(String, String)> googleUrl(String home, {String? email}) async {
    final data = await _identity('createAuthUri', {
      'providerId': 'google.com',
      'continueUri': home,
      'authFlowType': 'CODE_FLOW',
      // Không xin thì Google không cho biết tên của khách.
      'oauthScope': 'profile',
      'customParameter': {if (email != null) 'login_hint': email else 'prompt': 'select_account'},
    });
    return (data['authUri'] as String, data['sessionId'] as String);
  }

  /// [url] là địa chỉ đầy đủ mà Google đưa về. Trả về true nếu tài khoản vừa được tạo.
  Future<bool> signInWithGoogle(String url, String session) async {
    final data = await _identity('signInWithIdp', {
      'requestUri': url,
      'sessionId': session,
      'returnSecureToken': true,
    });
    final created = data['isNewUser'] == true;
    if (data['needConfirmation'] == true || data['idToken'] == null) {
      throw const FirebaseRestException('GOOGLE_NEEDS_PASSWORD');
    }
    // Đang đăng nhập mà chọn nhầm tài khoản Google khác: không trộn dữ liệu của hai người.
    if (isSignedIn && _uid != null && data['localId'] != _uid) {
      if (created) await _identity('delete', {'idToken': data['idToken']});
      throw const FirebaseRestException('GOOGLE_OTHER_ACCOUNT');
    }
    _start(data, '${data['displayName'] ?? data['fullName'] ?? ''}', hasPassword: false);
    await refresh();
    return created;
  }

  void _start(Map<String, dynamic> data, String name, {bool hasPassword = true}) {
    _setHasPassword(hasPassword);
    _setRole(null);
    _setTokens(data['idToken'] as String, data['refreshToken'] as String, data['expiresIn']);
    _setProfile(uid: data['localId'] as String, email: data['email'] as String, name: name, verified: false);
    notifyListeners();
  }

  /// Khôi phục phiên đã lưu trên máy, không cần mạng.
  void restore() {
    final saved = StorageService.getString(_refreshKey);
    if (isSignedIn || saved == null) return;
    _refreshToken = saved;
    _uid = StorageService.getString(_uidKey);
    _email = StorageService.getString(_emailKey);
    _name = StorageService.getString(_nameKey) ?? '';
    _verified = StorageService.getString(_verifiedKey) == 'true';
    _hasPassword = StorageService.getString(_passwordKey) != 'false';
    _role = AccountRole.values.asNameMap()[StorageService.getString(_roleKey)];
    notifyListeners();
  }

  /// Hỏi lại Firebase: tên, email đã xác minh chưa, có quyền gì. Mất mạng thì giữ như cũ.
  Future<void> refresh() async {
    if (!isSignedIn) return;
    try {
      final data = await _identity('lookup', {'idToken': await idToken()});
      final user = (data['users'] as List).first as Map<String, dynamic>;
      if (!isSignedIn) return;
      final verified = user['emailVerified'] == true;
      // Quyền của người phụ dựa vào dấu "đã xác minh" trong vé đăng nhập, nên phải xin vé mới.
      if (verified && !_verified) _expiresAt = null;
      _setProfile(
        uid: user['localId'] as String,
        email: '${user['email'] ?? email}',
        name: '${user['displayName'] ?? ''}',
        verified: verified,
      );
      final providers = [for (final p in user['providerUserInfo'] as List? ?? const []) (p as Map)['providerId']];
      if (providers.isNotEmpty) _setHasPassword(providers.contains('password'));
      notifyListeners();
      await _refreshRole(await idToken());
    } on FirebaseRestException catch (e) {
      debugPrint('Chưa tải được tài khoản: ${e.code}');
    }
  }

  Future<void> _refreshRole(String token) async {
    final who = _uid;
    final [ready, owner, admin, partners, cards, alerts, reviews, kinds, edits, settings] = await Future.wait([
      FirestoreRest.canRead('meta/public'),
      FirestoreRest.canRead('meta/owner', token),
      FirestoreRest.canRead('meta/admin', token),
      FirestoreRest.canRead('meta/partners'),
      FirestoreRest.canRead('meta/cards'),
      FirestoreRest.canRead('meta/alerts'),
      FirestoreRest.canRead('meta/reviews'),
      FirestoreRest.canRead('meta/kinds'),
      FirestoreRest.canRead('meta/edits'),
      FirestoreRest.canRead('meta/settings'),
    ]);
    if (_uid != who || !isSignedIn) return;
    if (ready != null) _rulesReady = ready;
    if (partners != null) _partnersReady = partners;
    if (cards != null) _cardsReady = cards;
    if (alerts != null) _alertsReady = alerts;
    if (reviews != null) _reviewsReady = reviews;
    if (kinds != null) _kindsReady = kinds;
    if (edits != null) _editsReady = edits;
    if (settings != null) _settingsReady = settings;
    if (ready == false) {
      _setRole(null);
    } else if (owner == true) {
      _setRole(AccountRole.owner);
    } else if (admin == true && owner == false) {
      _setRole(AccountRole.helper);
    } else if (admin == false && owner == false) {
      _setRole(AccountRole.guest);
    }
    notifyListeners();
  }

  /// Vé đăng nhập để gửi kèm khi đọc, ghi dữ liệu. Tự xin vé mới khi gần hết hạn.
  Future<String> idToken() => _pending ??= _freshToken().whenComplete(() => _pending = null);

  /// Nhiều nơi hỏi cùng lúc thì chỉ xin vé một lần.
  Future<String>? _pending;

  Future<String> _freshToken() async {
    final refresh = _refreshToken;
    if (refresh == null) throw const FirebaseRestException('UNAUTHENTICATED');
    final token = _idToken, expires = _expiresAt;
    if (token != null && expires != null && DateTime.now().isBefore(expires.subtract(const Duration(minutes: 2)))) {
      return token;
    }
    try {
      final data = await _send(
        '${FirebaseConfig.secureToken}/v1/token',
        'grant_type=refresh_token&refresh_token=${Uri.encodeQueryComponent(refresh)}',
        'application/x-www-form-urlencoded',
      );
      if (_refreshToken != refresh) throw const FirebaseRestException('UNAUTHENTICATED');
      _setTokens(data['id_token'] as String, data['refresh_token'] as String, data['expires_in']);
      return _idToken!;
    } on FirebaseRestException catch (e) {
      // Chỉ thoát khi Firebase nói rõ phiên không còn dùng được, không thoát vì lỗi máy chủ.
      const ended = ['TOKEN_EXPIRED', 'INVALID_REFRESH_TOKEN', 'USER_NOT_FOUND', 'USER_DISABLED'];
      if (_refreshToken == refresh && ended.any(e.code.contains)) signOut();
      rethrow;
    }
  }

  Future<void> sendVerification() async =>
      _identity('sendOobCode', {'requestType': 'VERIFY_EMAIL', 'idToken': await idToken()});

  /// Không cho biết email có tài khoản hay không, để người lạ không dò được.
  static Future<void> sendPasswordReset(String email) async {
    try {
      await _identity('sendOobCode', {'requestType': 'PASSWORD_RESET', 'email': email.trim()});
    } on FirebaseRestException catch (e) {
      if (!e.code.contains('EMAIL_NOT_FOUND')) rethrow;
    }
  }

  Future<void> rename(String name) async {
    await _identity('update', {'idToken': await idToken(), 'displayName': name.trim(), 'returnSecureToken': false});
    _name = name.trim();
    StorageService.setString(_nameKey, _name);
    notifyListeners();
  }

  /// Kiểm tra lại mật khẩu trước khi làm việc quan trọng. Trả về vé mới.
  Future<String> confirmPassword(String password) async {
    final data =
        await _identity('signInWithPassword', {'email': email, 'password': password, 'returnSecureToken': true});
    _setTokens(data['idToken'] as String, data['refreshToken'] as String, data['expiresIn']);
    return _idToken!;
  }

  /// Firebase chỉ cho xoá tài khoản trong vài phút sau khi đăng nhập.
  bool get signedInJustNow {
    try {
      final part = base64Url.normalize(_idToken!.split('.')[1]);
      final at = (jsonDecode(utf8.decode(base64Url.decode(part))) as Map)['auth_time'] as int;
      return DateTime.now().millisecondsSinceEpoch ~/ 1000 - at < 240;
    } catch (_) {
      return false;
    }
  }

  /// Xoá hẳn tài khoản trên Firebase. Phải vừa đăng nhập hoặc gọi [confirmPassword] ngay trước đó.
  Future<void> delete() async {
    await _identity('delete', {'idToken': await idToken()});
    signOut();
  }

  void signOut() {
    _uid = _email = _idToken = _refreshToken = null;
    _name = '';
    _verified = false;
    _hasPassword = true;
    _role = null;
    _expiresAt = null;
    for (final key in [_refreshKey, _emailKey, _uidKey, _nameKey, _verifiedKey, _roleKey, _passwordKey]) {
      StorageService.remove(key);
    }
    notifyListeners();
  }
}
