import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../core/services/account.dart';
import '../../../core/services/favorites.dart';
import '../../../core/services/firebase_rest.dart';
import '../../../core/services/storage_service.dart';
import '../../passport/data/passport.dart';
import '../../reviews/data/reviews.dart';
import '../../reviews/data/visits.dart';
import '../../trip/data/trip_plan.dart';

enum SyncState {
  /// Chưa đăng nhập, hoặc chưa thử lần nào.
  idle,
  working,
  saved,

  /// Có thay đổi chưa gửi được vì mất mạng. Sẽ tự gửi lại.
  offline,

  /// Firebase từ chối (thường do quy tắc bảo mật còn bản cũ).
  refused,
}

/// Giữ một bản sao địa điểm đã lưu, con dấu, bài đã nghe và chuyến đi trong tài khoản,
/// để khách đổi máy không bị mất. Sổ chia tiền của nhóm không gửi lên.
class AccountSync extends ChangeNotifier {
  AccountSync._();
  static final instance = AccountSync._();

  /// Tài khoản mà dữ liệu trên máy đã gộp xong.
  static const _uidKey = 'account_synced_uid';
  static const _dirtyKey = 'account_dirty';

  SyncState _state = SyncState.idle;
  SyncState get state => _state;

  bool _started = false;
  bool _applying = false;
  bool _paused = false;
  int _edits = 0;
  Timer? _timer;
  Future<void> _last = Future.value();
  String? _uid;

  Account get _account => Account.instance;
  bool get _merged => StorageService.getString(_uidKey) == _account.uid;
  bool get _dirty => StorageService.getString(_dirtyKey) == '1';

  void start() {
    if (_started) return;
    _started = true;
    Listenable.merge([Favorites.instance, Passport.instance, TripStore.instance]).addListener(_onEdit);
    _account.addListener(_onAccount);
    _onAccount();
  }

  void _onAccount() {
    final uid = _account.uid;
    // Hết phiên thì quên dấu "đã gộp": lần đăng nhập sau sẽ gộp, không đè lên điều khách sửa lúc chưa đăng nhập.
    if (uid == null && !_account.isSignedIn) _forget();
    if (uid == _uid) return;
    _uid = uid;
    _set(SyncState.idle);
    if (uid != null) sync();
  }

  void _onEdit() {
    if (_applying || !_account.isSignedIn) return;
    _edits++;
    StorageService.setString(_dirtyKey, '1');
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 2), sync);
  }

  void _set(SyncState s) {
    if (_state == s) return;
    _state = s;
    notifyListeners();
  }

  /// Lấy bản trong tài khoản về, gộp với máy này nếu cần, rồi gửi lên.
  /// Trả về true nếu tài khoản đã có đủ dữ liệu của máy này.
  Future<bool> sync() {
    final run = _last.then((_) => _run());
    // Một lần hỏng không được chặn các lần sau.
    _last = run.then((_) {}, onError: (_) {});
    return run;
  }

  Future<bool> _run() async {
    final uid = _account.uid;
    if (_paused || uid == null) return false;
    _set(SyncState.working);
    try {
      final path = 'users/$uid';
      final cloud = await FirestoreRest.getPrivate(path, await _account.idToken());
      if (_paused || _account.uid != uid) return false;
      // Đọc sau khi tải xong, để không bỏ sót điều khách vừa bấm.
      final first = !_merged, keepMine = first || _dirty;
      final added = cloud != null && _apply(cloud, merge: keepMine, preferCloudTrip: first && !TripStore.instance.hasOpenTrip);
      // Ghi dấu trước khi gửi, để mất mạng giữa chừng thì lần sau vẫn gửi.
      if (added) await StorageService.setString(_dirtyKey, '1');
      if (cloud == null || keepMine || added) {
        final edits = _edits;
        await FirestoreRest.setDoc(path, _export(), await _account.idToken());
        if (_account.uid != uid) return false;
        await StorageService.setString(_uidKey, uid);
        if (edits == _edits) await StorageService.remove(_dirtyKey);
      }
      _set(SyncState.saved);
      return !_dirty;
    } on FirebaseRestException catch (e) {
      _set(e.code == 'NETWORK' ? SyncState.offline : SyncState.refused);
      return false;
    }
  }

  static Map<String, dynamic> _export() {
    final trip = TripStore.instance.plan;
    return {
      'favorites': jsonEncode(Favorites.instance.ids.toList()),
      'stamps': Passport.encodeStamps(Passport.instance.stamps),
      'heard': Passport.instance.heard.join(','),
      'trip': trip == null ? '' : jsonEncode(trip.toJson()),
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
  }

  /// Trả về true nếu chuyến trong tài khoản được thêm nơi đang chờ trên máy này, nên cần gửi lại.
  bool _apply(Map<String, dynamic> cloud, {required bool merge, required bool preferCloudTrip}) {
    final favorites = _favorites(cloud['favorites']);
    final stamps = Passport.decodeStamps(cloud['stamps'] as String?);
    final heard = Passport.decodeHeard(cloud['heard'] as String?);
    final trip = _trip(cloud['trip']);
    var added = false;
    _applying = true;
    try {
      if (merge) {
        final mine = Passport.instance.stamps;
        favorites.addAll(Favorites.instance.ids);
        heard.addAll(Passport.instance.heard);
        // Cùng một điểm thì giữ ngày đến sớm hơn.
        for (final e in mine.entries) {
          final other = stamps[e.key];
          if (other == null || e.value.isBefore(other)) stamps[e.key] = e.value;
        }
      }
      if (!setEquals(favorites, Favorites.instance.ids)) Favorites.instance.replace(favorites);
      if (!mapEquals(stamps, Passport.instance.stamps) || !setEquals(heard, Passport.instance.heard)) {
        Passport.instance.replace(stamps: stamps, heard: heard);
      }
      if (!merge || preferCloudTrip) {
        final mine = TripStore.instance.plan;
        if (trip == null) {
          // Chỉ xoá khi tài khoản ghi rõ là không có chuyến; bản không đọc được thì giữ của máy.
          if (!merge && mine != null && cloud['trip'] == '') TripStore.instance.clear();
        } else if (merge && mine != null && TripStore.isOver(trip)) {
          // Cả hai chuyến đều đã qua thì giữ của máy này.
        } else if (mine == null || jsonEncode(mine.toJson()) != jsonEncode(trip.toJson())) {
          TripStore.instance.save(trip);
          added = !setEquals(TripStore.instance.plan?.places, trip.places);
        }
      }
    } finally {
      _applying = false;
    }
    return added;
  }

  static Set<String> _favorites(Object? raw) {
    try {
      return {...(jsonDecode(raw as String) as List).cast<String>()};
    } catch (_) {
      return {};
    }
  }

  static TripPlan? _trip(Object? raw) {
    try {
      return raw == '' ? null : TripPlan.fromJson(jsonDecode(raw as String) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  /// Đăng xuất. Đã sao lưu xong thì gỡ dữ liệu khỏi máy (đăng nhập lại là có lại) và trả về true.
  /// Chưa sao lưu được thì để nguyên trên máy, không làm mất gì.
  Future<bool> signOut() async {
    _timer?.cancel();
    final saved = _merged && !_dirty || await sync();
    if (saved) {
      _applying = true;
      Favorites.instance.replace({});
      Passport.instance.replace(stamps: {}, heard: {});
      TripStore.instance.clear(everything: true);
      _applying = false;
      Visits.instance.forget(_account.uid);
    }
    _forget();
    _account.signOut();
    return saved;
  }

  /// Xoá tài khoản và bản sao trên Firebase. Dữ liệu trên máy này vẫn còn.
  /// Tài khoản chỉ có Google thì không có [password], thay vào đó phải vừa đăng nhập lại.
  Future<void> deleteAccount([String? password]) async {
    if (password == null && !_account.signedInJustNow) throw const FirebaseRestException('CREDENTIAL_TOO_OLD');
    final token = password == null ? await _account.idToken() : await _account.confirmPassword(password);
    // Không để lần gửi nào chạy chen vào và tạo lại bản vừa xoá.
    _paused = true;
    _timer?.cancel();
    try {
      await _last;
      await _deleteReviews(token);
      try {
        await FirestoreRest.deleteDoc('users/${_account.uid}', token);
      } on FirebaseRestException catch (e) {
        // Quy tắc cũ chưa cho ghi thì cũng chưa có gì để xoá.
        if (!(_account.rulesReady == false && e.code.contains('PERMISSION_DENIED'))) rethrow;
      }
      // Yêu cầu nhận cơ sở và quyền quản lý cơ sở, nếu có. Quy tắc cũ chưa có hai mục này.
      for (final path in ['partner_requests/${_account.uid}', 'partners/${Uri.encodeComponent(_account.email)}']) {
        try {
          await FirestoreRest.deleteDoc(path, token);
        } on FirebaseRestException catch (e) {
          if (!e.code.contains('PERMISSION_DENIED')) rethrow;
        }
      }
      await _account.delete();
      _forget();
    } finally {
      _paused = false;
    }
  }

  /// Đánh giá đã đăng và những nơi đã xác nhận là đến. Có đánh giá thì luôn có lần đến kèm theo.
  Future<void> _deleteReviews(String token) async {
    if (_account.reviewsReady == false) return;
    final uid = _account.uid!;
    final visits = await FirestoreRest.list('users/$uid/visits', idToken: token);
    if (visits == null) {
      // Quy tắc cũ chưa có phần này thì cũng chưa có gì để xoá.
      if (await FirestoreRest.canRead('meta/reviews') == false) return;
      throw const FirebaseRestException('NETWORK');
    }
    for (final place in visits.keys) {
      await FirestoreRest.deleteDoc('reviews/${Review.idOf(place, uid)}', token);
      await FirestoreRest.deleteDoc('users/$uid/visits/$place', token);
    }
    Visits.instance.forget(uid);
    if (visits.isNotEmpty) unawaited(Reviews.instance.refresh(force: true));
  }

  void _forget() {
    StorageService.remove(_uidKey);
    StorageService.remove(_dirtyKey);
  }
}
