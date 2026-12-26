import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../../../core/services/account.dart';
import '../../../core/services/firebase_rest.dart';
import '../../../core/services/storage_service.dart';

/// Cách khách cho biết mình đã đến cơ sở.
enum VisitHow {
  /// Máy của khách báo đang ở đó. Quy tắc bảo mật không kiểm tra được, nên chỉ để ngăn viết đùa.
  gps,

  /// Quét đúng mã của cơ sở. Firebase kiểm tra mã này.
  code,
}

/// Đứng gần hơn mức này thì tính là đang ở cơ sở. Máy báo sai số thì được cộng thêm, tối đa 100 m.
const visitRadius = 150.0;

bool isAtPlace(double away, double accuracy) => away <= visitRadius + min(accuracy, 100);

class Visit {
  final VisitHow how;
  final String code;
  final DateTime at;

  /// Tài khoản đã giữ lần đến này. Null khi mới nằm trên máy.
  final String? uid;
  const Visit(this.how, this.at, {this.code = '', this.uid});

  static Visit? fromJson(Object? raw, {String? uid}) {
    if (raw is! Map) return null;
    final how = VisitHow.values.asNameMap()[raw['how']], at = DateTime.tryParse('${raw['at']}');
    if (how == null || at == null) return null;
    return Visit(how, at, code: '${raw['code'] ?? ''}', uid: uid ?? raw['uid'] as String?);
  }

  /// Đúng ba mục này thì Firebase mới nhận.
  Map<String, String> toDoc() => {'how': how.name, 'code': code, 'at': at.toUtc().toIso8601String()};
}

/// Những cơ sở khách đã đến. Ghi ngay trên máy nên mất mạng vẫn xác nhận được,
/// lúc gửi đánh giá mới đưa lên tài khoản. Không lưu vị trí.
class Visits extends ChangeNotifier {
  Visits._();
  static final instance = Visits._();

  static const _key = 'visits_v1';

  Map<String, Visit>? _all;
  Map<String, Visit> get _visits => _all ??= _read();

  static Map<String, Visit> _read() {
    try {
      final raw = jsonDecode(StorageService.getString(_key) ?? '{}') as Map<String, dynamic>;
      return {
        for (final e in raw.entries)
          if (Visit.fromJson(e.value) case final v?) e.key: v,
      };
    } catch (_) {
      return {};
    }
  }

  void _save() {
    StorageService.setString(
        _key, jsonEncode(_visits.map((k, v) => MapEntry(k, {...v.toDoc(), if (v.uid != null) 'uid': v.uid}))));
    notifyListeners();
  }

  Visit? of(String placeId) => _visits[placeId];

  /// Mã quét được luôn có giá trị hơn vị trí, nên vị trí không đè lên mã.
  void add(String placeId, VisitHow how, {String code = ''}) {
    final old = of(placeId);
    if (old != null && (how == VisitHow.gps || (old.how == how && old.code == code))) return;
    _visits[placeId] = Visit(how, DateTime.now(), code: code);
    _save();
  }

  void drop(String placeId) {
    if (_visits.remove(placeId) != null) _save();
  }

  /// Xoá hết khỏi máy, kể cả lần đến chưa đưa lên tài khoản.
  void clear() {
    _visits.clear();
    _save();
  }

  /// Đăng xuất: gỡ phần đã nằm trong tài khoản, lần sau đăng nhập là có lại.
  void forget(String? uid) {
    final before = _visits.length;
    _visits.removeWhere((_, v) => v.uid != null && v.uid == uid);
    if (_visits.length != before) _save();
  }

  /// Lần đến của khách ở [placeId], chắc chắn đã nằm trong tài khoản.
  /// Báo 'NO_VISIT' khi chưa đến, 'WRONG_CODE' khi mã đã đổi hoặc sai.
  Future<Visit> confirm(String placeId) async {
    final account = Account.instance, uid = account.uid;
    if (uid == null) throw const FirebaseRestException('UNAUTHENTICATED');
    final path = 'users/$uid/visits/$placeId', token = await account.idToken();
    final cloud = Visit.fromJson(await FirestoreRest.getPrivate(path, token), uid: uid);
    final mine = of(placeId);
    if (cloud != null && (cloud.how == VisitHow.code || mine?.how != VisitHow.code)) {
      _visits[placeId] = cloud;
      _save();
      return cloud;
    }
    if (mine == null) throw const FirebaseRestException('NO_VISIT');
    try {
      await FirestoreRest.setDoc(path, mine.toDoc(), token);
    } on FirebaseRestException catch (e) {
      if (mine.how != VisitHow.code || !e.code.contains('PERMISSION_DENIED')) rethrow;
      drop(placeId);
      throw const FirebaseRestException('WRONG_CODE');
    }
    final sent = Visit(mine.how, mine.at, code: mine.code, uid: uid);
    _visits[placeId] = sent;
    _save();
    return sent;
  }

  @visibleForTesting
  void debugClear() {
    _all = null;
    StorageService.remove(_key);
  }
}

/// Địa chỉ trong mã QR ở quầy. Quét bằng máy ảnh của điện thoại hay bằng app đều mở trang viết đánh giá.
const reviewBase = 'https://duongthinhls93-sudo.github.io/lyson-go/#/review/';

String reviewUrl(String placeId, String code) => '$reviewBase$placeId?ma=$code';

/// Mã cơ sở và mã bí mật trong QR, hoặc null nếu không phải mã đánh giá của Lý Sơn Go.
(String, String)? reviewFromQr(String? raw) {
  final m = RegExp(r'^([A-Za-z0-9_]{1,40})\?ma=([A-Z0-9]{8,16})$')
      .firstMatch(raw != null && raw.trim().startsWith(reviewBase) ? raw.trim().substring(reviewBase.length) : '');
  return m == null ? null : (m[1]!, m[2]!);
}

/// Mã bí mật của từng cơ sở. Chỉ người quản lý cơ sở và quản trị xem được.
class PlaceCodes {
  /// Bỏ các chữ dễ đọc nhầm: I, L, O, 0, 1.
  static const _letters = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

  static String _new() {
    final random = Random.secure();
    return String.fromCharCodes([for (var i = 0; i < 10; i++) _letters.codeUnitAt(random.nextInt(_letters.length))]);
  }

  /// Mã đang dùng. Cơ sở chưa có mã thì tạo luôn.
  static Future<String> load(String placeId) async {
    final doc = await FirestoreRest.getPrivate('place_codes/$placeId', await Account.instance.idToken());
    return switch ('${doc?['code'] ?? ''}') { '' => change(placeId), final code => code };
  }

  /// Đổi mã mới. Mã cũ hết dùng ngay, đánh giá đã có vẫn giữ.
  static Future<String> change(String placeId) async {
    final code = _new();
    await FirestoreRest.setDoc(
      'place_codes/$placeId',
      {'code': code, 'updated_at': DateTime.now().toUtc().toIso8601String()},
      await Account.instance.idToken(),
    );
    return code;
  }
}
