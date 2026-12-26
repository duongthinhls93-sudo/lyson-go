import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../core/services/account.dart';
import '../../../core/services/firebase_rest.dart';
import '../../../core/services/language.dart';
import '../../../core/services/storage_service.dart';
import 'visits.dart';

class Review {
  final String id, place, text, name;
  final int stars;
  final VisitHow how;
  final DateTime createdAt, updatedAt;
  const Review({
    required this.id,
    required this.place,
    required this.stars,
    required this.text,
    required this.name,
    required this.how,
    required this.createdAt,
    required this.updatedAt,
  });

  static const maxText = 600, maxName = 40;

  /// Mã đánh giá là mã cơ sở, gạch dưới, rồi mã tài khoản: mỗi người một đánh giá cho mỗi cơ sở.
  static String idOf(String place, String uid) => '${place}_$uid';

  /// Null nếu dữ liệu hỏng, để một đánh giá lạ không làm hỏng cả trang.
  static Review? fromJson(String id, Map<String, dynamic> j) {
    final place = '${j['place'] ?? ''}', stars = j['stars'], name = '${j['name'] ?? ''}'.trim();
    final how = VisitHow.values.asNameMap()[j['how']];
    final created = DateTime.tryParse('${j['created_at']}'), updated = DateTime.tryParse('${j['updated_at']}');
    if (place.isEmpty || !id.startsWith('${place}_') || stars is! int || stars < 1 || stars > 5) return null;
    if (name.isEmpty || how == null || created == null || updated == null) return null;
    return Review(
      id: id, place: place, stars: stars, text: '${j['text'] ?? ''}'.trim(), name: name, how: how, //
      createdAt: created, updatedAt: updated,
    );
  }
}

/// Đánh giá có đường dẫn thì Firebase từ chối, để không ai đăng quảng cáo ở đây.
bool hasLink(String text) => RegExp(r'https?:|www\.', caseSensitive: false).hasMatch(text);

/// "4,5" hoặc "4.5".
String ratingText(double average) => average.toStringAsFixed(1).replaceAll('.', say(',', '.'));

/// Đánh giá của khách đã đến. Lưu lại trên máy nên mất mạng vẫn đọc được.
class Reviews extends ChangeNotifier {
  Reviews._();
  static final instance = Reviews._();

  static const _key = 'reviews_v1', _timeKey = 'reviews_at', _readyKey = 'reviews_ready';
  static const _every = Duration(minutes: 30);

  Map<String, Map<String, dynamic>>? _docs;
  Map<String, List<Review>>? _byPlace;

  Map<String, Map<String, dynamic>> get _saved => _docs ??= _read();

  static Map<String, Map<String, dynamic>> _read() {
    try {
      final raw = jsonDecode(StorageService.getString(_key) ?? '{}') as Map<String, dynamic>;
      return raw.map((k, v) => MapEntry(k, v as Map<String, dynamic>));
    } catch (_) {
      return {};
    }
  }

  /// Firebase đã có quy tắc cho phần đánh giá. Chưa có thì khách không thấy nút viết.
  bool get ready => StorageService.getString(_readyKey) == '1';

  void _setReady(bool on) => on ? StorageService.setString(_readyKey, '1') : StorageService.remove(_readyKey);

  int _edits = 0;

  void _set(Map<String, Map<String, dynamic>> docs) {
    _edits++;
    _docs = docs;
    _byPlace = null;
    StorageService.setString(_key, jsonEncode(docs));
    notifyListeners();
  }

  Map<String, List<Review>> get _groups {
    if (_byPlace case final groups?) return groups;
    final groups = <String, List<Review>>{};
    for (final e in _saved.entries) {
      if (Review.fromJson(e.key, e.value) case final r?) (groups[r.place] ??= []).add(r);
    }
    for (final list in groups.values) {
      list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    }
    return _byPlace = groups;
  }

  /// Mới nhất trước.
  List<Review> of(String placeId) => _groups[placeId] ?? const [];

  List<Review> get all =>
      [for (final list in _groups.values) ...list]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  /// Điểm trung bình. Null khi chưa có đánh giá nào.
  double? averageOf(String placeId) {
    final list = of(placeId);
    return list.isEmpty ? null : list.fold(0, (sum, r) => sum + r.stars) / list.length;
  }

  Review? mineAt(String placeId) {
    final uid = Account.instance.uid;
    if (uid == null) return null;
    final id = Review.idOf(placeId, uid);
    return of(placeId).where((r) => r.id == id).firstOrNull;
  }

  Future<void> refresh({bool force = false}) async {
    final last = DateTime.tryParse(StorageService.getString(_timeKey) ?? '');
    if (!force && last != null && DateTime.now().difference(last).abs() < _every) return;
    final edits = _edits, docs = await FirestoreRest.list('reviews');
    if (docs == null) {
      // Mất mạng thì giữ như cũ; quy tắc cũ thì mới tắt.
      if (await FirestoreRest.canRead('meta/reviews') == false && ready) {
        _setReady(false);
        notifyListeners();
      }
      return;
    }
    StorageService.setString(_timeKey, DateTime.now().toIso8601String());
    _setReady(true);
    // Khách vừa đăng hoặc xoá trong lúc đang tải: bản tải về đã cũ, không đè lên.
    edits == _edits ? _set(docs) : notifyListeners();
  }

  /// Đăng mới hoặc sửa đánh giá của mình.
  Future<void> save(String placeId, {required int stars, required String text, required String name}) async {
    final visit = await Visits.instance.confirm(placeId);
    final account = Account.instance, token = await account.idToken();
    final id = Review.idOf(placeId, account.uid!), path = 'reviews/$id';
    final now = DateTime.now().toUtc().toIso8601String();
    // Có thể đã viết từ máy khác. Ngày viết đầu tiên phải giữ nguyên.
    final old = await FirestoreRest.getPrivate(path, token);
    final data = {
      'place': placeId,
      'stars': stars,
      'text': text.trim(),
      'name': name.trim(),
      'how': visit.how.name,
      'created_at': '${old?['created_at'] ?? now}',
      'updated_at': now,
    };
    try {
      await FirestoreRest.setDoc(path, data, token);
    } on FirebaseRestException catch (e) {
      if (!e.code.contains('PERMISSION_DENIED')) rethrow;
      final removed = await FirestoreRest.getPrivate('review_bans/$id', token) != null;
      throw FirebaseRestException(removed ? 'REVIEW_REMOVED' : 'REVIEW_REFUSED');
    }
    _set({..._saved, id: data});
  }

  Future<void> deleteMine(String placeId) async {
    final id = Review.idOf(placeId, Account.instance.uid!);
    await FirestoreRest.deleteDoc('reviews/$id', await Account.instance.idToken());
    _set({..._saved}..remove(id));
  }

  /// Báo cho quản trị xem lại. Không ghi ai báo.
  Future<void> report(Review r, ReportReason reason) async => FirestoreRest.setDoc('review_reports/${r.id}',
      {'reason': reason.key, 'at': DateTime.now().toUtc().toIso8601String()}, await Account.instance.idToken());

  @visibleForTesting
  void debugSet(Map<String, Map<String, dynamic>> docs, {bool ready = true}) {
    _setReady(ready);
    _set({...docs});
  }
}

enum ReportReason {
  notTrue('false', 'Không đúng sự thật', 'Not true'),
  rude('rude', 'Lời lẽ xúc phạm', 'Rude or hurtful words'),
  ad('ad', 'Quảng cáo', 'Advertising');

  final String key, _vi, _en;
  const ReportReason(this.key, this._vi, this._en);
  String get label => say(_vi, _en);
}

/// Việc duyệt đánh giá, dành cho chủ app và người phụ.
class ReviewAdmin {
  /// Số đánh giá khách báo sai, để nhắc ở trang Quản trị.
  static final reported = ValueNotifier<int>(0);

  /// Mã đánh giá → lý do. Null nếu không tải được.
  static Future<Map<String, ReportReason>?> reports() async {
    final docs = await FirestoreRest.list('review_reports', idToken: await Account.instance.idToken());
    if (docs == null) return null;
    final found = {
      for (final e in docs.entries)
        if (ReportReason.values.where((r) => r.key == e.value['reason']).firstOrNull case final r?) e.key: r,
    };
    reported.value = found.length;
    return found;
  }

  /// Gỡ hẳn. Chặn trước rồi mới xoá, để người viết không kịp đăng lại.
  static Future<void> remove(Review r) async {
    final token = await Account.instance.idToken();
    await FirestoreRest.setDoc('review_bans/${r.id}', {'at': DateTime.now().toUtc().toIso8601String()}, token);
    await FirestoreRest.deleteDoc('reviews/${r.id}', token);
    await FirestoreRest.deleteDoc('review_reports/${r.id}', token);
    final store = Reviews.instance;
    store._set({...store._saved}..remove(r.id));
  }

  /// Đã xem, không có gì sai.
  static Future<void> keep(Review r) async =>
      FirestoreRest.deleteDoc('review_reports/${r.id}', await Account.instance.idToken());
}
