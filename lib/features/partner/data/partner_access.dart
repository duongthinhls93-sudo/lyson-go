import 'package:flutter/foundation.dart';
import '../../../core/services/account.dart';
import '../../../core/services/firebase_rest.dart';
import '../../../core/services/storage_service.dart';
import '../../booking/data/places.dart';
import '../../booking/data/sample_places.dart';

/// Yêu cầu nhận quản lý một cơ sở, gửi cho chủ app duyệt.
class PartnerRequest {
  /// Tài khoản gửi yêu cầu.
  final String uid;

  /// Mã cơ sở có sẵn trong app, rỗng nếu là cơ sở mới.
  final String placeId;
  final String name, category, area, phone, email, createdAt;

  const PartnerRequest({
    required this.uid,
    required this.placeId,
    required this.name,
    required this.category,
    required this.area,
    required this.phone,
    required this.email,
    required this.createdAt,
  });

  static PartnerRequest fromJson(String uid, Map<String, dynamic> j) => PartnerRequest(
        uid: uid,
        placeId: '${j['place'] ?? ''}',
        name: '${j['name'] ?? ''}',
        category: '${j['category'] ?? ''}',
        area: '${j['area'] ?? ''}',
        phone: '${j['phone'] ?? ''}',
        email: '${j['email'] ?? ''}',
        createdAt: '${j['created_at'] ?? ''}',
      );

  Map<String, dynamic> toJson() => {
        'place': placeId,
        'name': name,
        'category': category,
        'area': area,
        'phone': phone,
        'email': email,
        'created_at': createdAt,
      };

  bool get isNew => placeId.isEmpty;

  /// Mã cơ sở sau khi duyệt. Cùng một yêu cầu luôn ra cùng một mã, nên duyệt lại
  /// khi mạng chập chờn không tạo ra hai cơ sở.
  String get approvedId {
    if (!isNew) return placeId;
    final at = DateTime.tryParse(createdAt)?.millisecondsSinceEpoch ?? 0;
    return 'c${at.toRadixString(36)}${uid.replaceAll(RegExp('[^A-Za-z0-9]'), '').padRight(4, '0').substring(0, 4)}';
  }
}

String partnerPath(String email) => 'partners/${Uri.encodeComponent(email)}';
String _nowIso() => DateTime.now().toUtc().toIso8601String();

/// Tài khoản đang đăng nhập quản lý những cơ sở nào.
///
/// Quy tắc bảo mật trên Firebase mới là nơi chặn thật; ở đây chỉ để biết nên hiện gì.
class PartnerAccess extends ChangeNotifier {
  PartnerAccess._();
  static final instance = PartnerAccess._();

  static const _uidKey = 'partner_uid', _placesKey = 'partner_places';

  Account get _account => Account.instance;

  List<String> _placeIds = const [];
  PartnerRequest? _request;
  bool _loaded = false;
  (String?, bool, bool?, bool)? _seen;

  /// Mã các cơ sở được giao, còn có trong app.
  List<String> get placeIds => _placeIds;
  bool get isPartner => _placeIds.isNotEmpty;
  PartnerRequest? get request => _request;

  /// Đã hỏi Firebase xong ít nhất một lần cho tài khoản này.
  bool get loaded => _loaded;

  void start() {
    _account.removeListener(_onAccount);
    _account.addListener(_onAccount);
    _onAccount();
  }

  void _onAccount() {
    final now = (_account.uid, _account.isVerified, _account.partnersReady, _account.isOwner);
    if (now == _seen) return;
    final changed = _seen?.$1 != now.$1;
    _seen = now;
    if (changed) {
      final uid = now.$1;
      final saved = uid != null && StorageService.getString(_uidKey) == uid ? StorageService.getString(_placesKey) : null;
      _placeIds = _split(saved ?? '');
      _request = null;
      _loaded = false;
      if (uid == null) _save();
      notifyListeners();
    }
    PartnerAdmin.count();
    refresh();
  }

  static List<String> _split(String s) => [
        for (final id in s.split(','))
          if (id.isNotEmpty) id,
      ];

  void _save() {
    final uid = _account.uid;
    if (uid == null || _placeIds.isEmpty) {
      StorageService.remove(_uidKey);
      StorageService.remove(_placesKey);
    } else {
      StorageService.setString(_uidKey, uid);
      StorageService.setString(_placesKey, _placeIds.join(','));
    }
  }

  /// Hỏi lại Firebase. Mất mạng thì giữ như cũ. Trả về false nếu chưa hỏi được.
  Future<bool> refresh() async {
    final uid = _account.uid;
    if (uid == null || !_account.isVerified || _account.partnersReady != true) return false;
    try {
      final token = await _account.idToken();
      final [mine, request] = await Future.wait([
        FirestoreRest.getPrivate(partnerPath(_account.email), token),
        FirestoreRest.getPrivate('partner_requests/$uid', token),
      ]);
      if (_account.uid != uid) return false;
      _placeIds = _split('${mine?['places'] ?? ''}');
      _request = request == null ? null : PartnerRequest.fromJson(uid, request);
      _loaded = true;
      _save();
      notifyListeners();
      return true;
    } on FirebaseRestException catch (e) {
      debugPrint('Chưa tải được cơ sở: ${e.code}');
      return false;
    }
  }

  Future<void> send({
    required String placeId,
    required String name,
    required String category,
    required String area,
    required String phone,
  }) async {
    final r = PartnerRequest(
      uid: _account.uid!, placeId: placeId, name: name, category: category, area: area,
      phone: phone, email: _account.email, createdAt: _nowIso(), //
    );
    await FirestoreRest.setDoc('partner_requests/${r.uid}', r.toJson(), await _account.idToken());
    _request = r;
    notifyListeners();
  }

  Future<void> cancel() async {
    await FirestoreRest.deleteDoc('partner_requests/${_account.uid}', await _account.idToken());
    _request = null;
    notifyListeners();
  }
}

/// Việc duyệt, chỉ chủ app làm được.
class PartnerAdmin {
  /// Số yêu cầu đang chờ duyệt, để nhắc ở tab Cá nhân và Bảng quản trị.
  static final waiting = ValueNotifier<int>(0);

  /// Đếm lại số đang chờ. Mất mạng thì giữ số cũ, không phải chủ app thì luôn là 0.
  static Future<void> count() async {
    if (!Account.instance.isOwner) {
      waiting.value = 0;
    } else if (Account.instance.partnersReady == true) {
      try {
        await requests();
      } on FirebaseRestException catch (_) {}
    }
  }

  /// Null nếu không tải được.
  static Future<List<PartnerRequest>?> requests() async {
    final docs = await FirestoreRest.list('partner_requests', idToken: await Account.instance.idToken());
    if (docs == null) return null;
    waiting.value = docs.length;
    return [for (final e in docs.entries) PartnerRequest.fromJson(e.key, e.value)]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  /// Email → các mã cơ sở. Null nếu không tải được.
  static Future<Map<String, List<String>>?> partners() async {
    final docs = await FirestoreRest.list('partners', idToken: await Account.instance.idToken());
    return docs?.map((k, v) => MapEntry(Uri.decodeComponent(k), PartnerAccess._split('${v['places'] ?? ''}')));
  }

  static Future<void> approve(PartnerRequest r) async {
    final token = await Account.instance.idToken();
    final id = r.approvedId;
    if (r.isNew) {
      await Places.instance.add(
          id, {'name': r.name, 'category': r.category, 'area': r.area, 'added_at': _nowIso()}, token);
      await Places.instance.saveInfo(id, placeInfo(phone: r.phone), token);
    }
    // Đọc bản mới nhất, để không làm mất cơ sở người này đang quản lý.
    final now = await FirestoreRest.getPrivate(partnerPath(r.email), token);
    final ids = {...PartnerAccess._split('${now?['places'] ?? ''}'), id};
    await FirestoreRest.setDoc(partnerPath(r.email), {'places': ids.join(','), 'added_at': _nowIso()}, token);
    await FirestoreRest.deleteDoc('partner_requests/${r.uid}', token);
  }

  static Future<void> decline(PartnerRequest r) async =>
      FirestoreRest.deleteDoc('partner_requests/${r.uid}', await Account.instance.idToken());

  static Future<void> remove(String email) async =>
      FirestoreRest.deleteDoc(partnerPath(email), await Account.instance.idToken());

  /// Gỡ một cơ sở vừa xoá khỏi mọi người đang quản lý nó.
  static Future<void> forget(String placeId) async {
    final token = await Account.instance.idToken();
    for (final MapEntry(key: email, value: ids) in (await partners() ?? const {}).entries) {
      if (!ids.contains(placeId)) continue;
      final left = ids.where((id) => id != placeId);
      await (left.isEmpty
          ? FirestoreRest.deleteDoc(partnerPath(email), token)
          : FirestoreRest.setDoc(partnerPath(email), {'places': left.join(','), 'added_at': _nowIso()}, token));
    }
  }
}

/// Tài liệu cơ sở tự cập nhật, luôn đủ các mục như quy tắc bảo mật yêu cầu.
Map<String, dynamic> placeInfo({
  String phone = '',
  String price = '',
  String hours = '',
  String description = '',
  String status = '',
  String statusAt = '',
}) =>
    {
      'phone': phone,
      'price': price,
      'hours': hours,
      'description': description,
      'status': status,
      'status_at': statusAt,
      'updated_at': _nowIso(),
    };

/// "0379647871" → "0379 647 871". Null nếu không phải số điện thoại Việt Nam:
/// di động có 10 số, máy bàn (bắt đầu bằng 02) có 11 số.
String? formatPhone(String raw) {
  var d = raw.replaceAll(RegExp(r'[\s.\-()]'), '');
  if (d.startsWith('+84')) d = '0${d.substring(3)}';
  final m = RegExp(r'^(0\d{3})(\d{3,4})(\d{3})$').firstMatch(d);
  return m == null || d.length != (d.startsWith('02') ? 11 : 10) ? null : '${m[1]} ${m[2]} ${m[3]}';
}

/// Lời báo khi số điện thoại sai. Null nếu số đúng.
String? phoneProblem(String raw) {
  if (formatPhone(raw) != null) return null;
  final d = raw.replaceAll(RegExp(r'\D'), '');
  return RegExp('^0[35789]').hasMatch(d) && d.length != 10
      ? 'Số di động có 10 chữ số, số này có ${d.length}. Bạn xem lại.'
      : 'Nhập đúng số điện thoại, ví dụ 0912 345 678.';
}

/// Thông tin đang hiện của cơ sở, dạng sẵn sàng để sửa một phần rồi lưu lại.
Map<String, dynamic> infoOf(Place p) {
  String known(String s) => s.startsWith('[') ? '' : s;
  return {
    ...placeInfo(
      phone: known(p.phone),
      price: known(p.priceRange),
      hours: known(p.hours),
      description: known(p.description),
      status: p.status?.name ?? '',
      statusAt: p.statusAt?.toIso8601String() ?? '',
    ),
    'updated_at': p.updatedAt?.toIso8601String() ?? '',
  };
}
