import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lyson_go/core/services/account.dart';
import 'package:lyson_go/core/services/favorites.dart';
import 'package:lyson_go/core/services/firebase_rest.dart';
import 'package:lyson_go/core/services/google/google_login.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/features/account/data/account_sync.dart';
import 'package:lyson_go/features/account/data/device_data.dart';
import 'package:lyson_go/features/account/screens/profile_screen.dart';
import 'package:lyson_go/features/account/widgets/profile_header.dart';
import 'package:lyson_go/features/admin/screens/admin_dashboard.dart';
import 'package:lyson_go/features/admin/widgets/admin_access.dart';
import 'package:lyson_go/features/auth/screens/login_screen.dart';
import 'package:lyson_go/features/auth/widgets/login_form.dart';
import 'package:lyson_go/features/passport/data/passport.dart';
import 'package:lyson_go/features/trip/data/trip_plan.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Firebase giả trong bộ nhớ, đủ cho đăng ký, đăng nhập và quy tắc quyền.
class FakeFirebase {
  final users = <String, Map<String, dynamic>>{}; // theo email
  final docs = <String, Map<String, dynamic>>{};
  final helpers = <String>{};
  bool online = true, newRules = true, partnerRules = true, alertRules = true, reviewRules = true, kindRules = true, editRules = true, settingRules = true;
  int writes = 0;

  /// Máy chủ trả lời chậm, để thử lúc khách rời trang khi việc chưa xong.
  Future<void>? wait;

  late final client = MockClient((r) async {
    if (wait case final w?) await w;
    return _handle(r);
  });

  http.Response _ok(Object body) =>
      http.Response.bytes(utf8.encode(jsonEncode(body)), 200, headers: {'content-type': 'application/json'});
  http.Response _err(int code, String message) => http.Response(
      jsonEncode({
        'error': {'code': code, 'message': message}
      }),
      code);

  Map<String, dynamic> _session(String email) => {
        'localId': users[email]!['uid'],
        'email': email,
        'displayName': users[email]!['name'],
        'idToken': '$email|${users[email]!['verified']}',
        'refreshToken': email,
        'expiresIn': '3600',
      };

  static String? _field(http.Request r, String key) => (jsonDecode(r.body)['fields'][key] as Map?)?['stringValue'] as String?;
  String? _doc(String path, String key) => docs[path]?['fields'][key]?['stringValue'] as String?;

  /// Quy tắc cũ chưa nhận địa chỉ, điểm nổi bật, đã ẩn.
  bool _knownEdits(http.Request r) =>
      r.method == 'DELETE' ||
      editRules ||
      !(jsonDecode(r.body)['fields'] as Map).keys.any(const ['address', 'tags', 'hidden'].contains);

  /// Quy tắc cũ chưa biết tiệm thuốc tây và cây xăng.
  bool _knownKind(http.Request r) =>
      r.method == 'DELETE' || kindRules || !const ['pharmacy', 'fuel'].contains(_field(r, 'category'));

  bool _mayVisit(http.Request r, String place) => switch (_field(r, 'how')) {
        'gps' => _field(r, 'code') == '',
        'code' => _field(r, 'code') == _doc('place_codes/$place', 'code'),
        _ => false,
      };

  bool _mayReview(http.Request r, String id, String uid, List<String> runs) {
    final place = _field(r, 'place'), old = _doc('reviews/$id', 'created_at');
    return id == '${place}_$uid' &&
        !runs.contains(place) &&
        !docs.containsKey('review_bans/$id') &&
        _field(r, 'how') == _doc('users/$uid/visits/$place', 'how') &&
        (old == null || old == _field(r, 'created_at'));
  }

  Future<http.Response> _handle(http.Request r) async {
    if (!online) throw http.ClientException('offline');
    final path = Uri.decodeComponent(r.url.path);
    if (path.endsWith('/token')) {
      final email = Uri.splitQueryString(r.body)['refresh_token']!;
      if (!users.containsKey(email)) return _err(400, 'USER_NOT_FOUND');
      final s = _session(email);
      return _ok({'id_token': s['idToken'], 'refresh_token': email, 'expires_in': '3600'});
    }
    if (path.contains('/v1/accounts:')) {
      final b = jsonDecode(r.body) as Map<String, dynamic>;
      final who = '${b['idToken']}'.split('|').first;
      switch (path.split(':').last) {
        case 'signUp':
          final email = '${b['email']}'.toLowerCase();
          if (users.containsKey(email)) return _err(400, 'EMAIL_EXISTS');
          users[email] = {
            'uid': 'uid${users.length}',
            'password': b['password'],
            'name': b['displayName'],
            'verified': false,
          };
          return _ok(_session(email));
        case 'signInWithPassword':
          final u = users[b['email']];
          return u == null || u['password'] != b['password']
              ? _err(400, 'INVALID_LOGIN_CREDENTIALS')
              : _ok(_session(b['email'] as String));
        case 'createAuthUri':
          return _ok({
            'authUri': 'https://accounts.google.com/x?login_hint=${b['customParameter']['login_hint']}',
            'sessionId': 's1'
          });
        case 'signInWithIdp':
          if (b['sessionId'] != 's1') return _err(400, 'INVALID_IDP_RESPONSE');
          final email = Uri.parse('${b['requestUri']}').queryParameters['code']!;
          if (email == 'xungdot@vidu.vn') return _ok({'needConfirmation': true, 'email': email});
          final isNew = !users.containsKey(email);
          users.putIfAbsent(email, () => {'uid': 'uid$email', 'name': 'Tên Google'});
          users[email]!['verified'] = true;
          users[email]!['google'] = true;
          return _ok({..._session(email), 'isNewUser': isNew});
        case 'lookup':
          final u = users[who]!;
          return _ok({
            'users': [
              {
                'localId': u['uid'],
                'email': who,
                'displayName': u['name'],
                'emailVerified': u['verified'],
                'providerUserInfo': [
                  if (u['password'] != null) {'providerId': 'password'},
                  if (u['google'] == true) {'providerId': 'google.com'},
                ]
              }
            ]
          });
        case 'update':
          users[who]!['name'] = b['displayName'];
          return _ok({});
        case 'delete':
          users.remove(who);
          return _ok({});
        default:
          return _ok({});
      }
    }
    final doc = path.split('/documents/').last;
    final [who, verified] = (r.headers['Authorization'] ?? '|').replaceFirst('Bearer ', '').split('|');
    final owner = who == 'chu@vidu.vn', admin = owner || (verified == 'true' && helpers.contains(who));
    final cut = doc.lastIndexOf('/');
    // "users/uid1/visits" là một danh sách, không phải một tài liệu.
    final isList = cut < 0 || doc.split('/').length.isOdd;
    final (group, id) = isList ? (doc, '') : (doc.substring(0, cut), doc.substring(cut + 1));
    final uid = users[who]?['uid'] as String?;
    final runs = verified == 'true'
        ? '${docs['partners/$who']?['fields']['places']['stringValue'] ?? ''}'.split(',')
        : const <String>[];
    final read = r.method == 'GET';
    final allowed = newRules &&
        switch (doc) {
          'meta/partners' || 'meta/cards' => partnerRules,
          'meta/alerts' => partnerRules && alertRules,
          'meta/reviews' => reviewRules,
          'meta/kinds' => kindRules,
          'meta/edits' => editRules,
          'meta/settings' => settingRules,
          'status/sea' => read || admin,
          'settings/app' => settingRules && (read || owner),
          _ when group == 'outbox' => settingRules && owner,
          _ when group == 'reviews' => reviewRules &&
              (read || (verified == 'true' && id.endsWith('_$uid') && (r.method == 'DELETE' || _mayReview(r, id, uid!, runs))) ||
                  (admin && r.method == 'DELETE')),
          _ when group == 'review_bans' => reviewRules && (admin || (read && id.endsWith('_$uid'))),
          _ when group == 'review_reports' =>
            reviewRules && (admin || (r.method == 'PATCH' && uid != null && docs.containsKey('reviews/$id'))),
          _ when group == 'place_codes' => reviewRules && id.isNotEmpty && (admin || runs.contains(id)),
          _ when doc.startsWith('users/$uid/visits') =>
            reviewRules && (r.method != 'PATCH' || (verified == 'true' && _mayVisit(r, doc.split('/').last))),
          _ when group == 'push_tokens' => !read,
          _ when group == 'owner_devices' =>
            partnerRules && alertRules && (r.method == 'DELETE' || (owner && r.method == 'PATCH')),
          _ when group == 'map_points' => read || (admin && _knownKind(r)),
          _ when group == 'places' => partnerRules && (read || (owner && _knownKind(r) && _knownEdits(r))),
          _ when group == 'place_info' => partnerRules && (read || admin || runs.contains(id)),
          _ when group == 'place_checks' => partnerRules && (read || admin),
          _ when group == 'place_photos' => partnerRules && (read || admin || runs.contains(id)),
          _ when group == 'partners' => partnerRules && (owner || (id == who && r.method != 'PATCH')),
          _ when group == 'partner_requests' =>
            partnerRules && (owner || (id == users[who]?['uid'] && (read || (verified == 'true' && _knownKind(r))))),
          'meta/public' => true,
          'meta/owner' => owner,
          'meta/admin' => admin,
          _ => doc == 'users/${users[who]?['uid']}',
        };
    if (!allowed) return _err(403, 'PERMISSION_DENIED');
    switch (r.method) {
      case 'PATCH':
        writes++;
        docs[doc] = jsonDecode(r.body) as Map<String, dynamic>;
        return _ok(docs[doc]!);
      case 'DELETE':
        docs.remove(doc);
        return _ok({});
      default:
        if (id.isEmpty) {
          return _ok({
            'documents': [
              for (final e in docs.entries)
                if (e.key.startsWith('$doc/')) {...e.value, 'name': e.key},
            ]
          });
        }
        return docs[doc] == null ? _err(404, 'NOT_FOUND') : _ok(docs[doc]!);
    }
  }
}

final account = Account.instance, sync = AccountSync.instance;
final favorites = Favorites.instance, passport = Passport.instance, trips = TripStore.instance;

void clearPhone() {
  account.signOut();
  favorites.replace({});
  passport.replace(stamps: {}, heard: {});
  trips.clear();
}

void main() {
  late FakeFirebase server;

  setUpAll(() async {
    final font = FontLoader(AppTheme.fontFamily);
    for (final f in Directory('assets').listSync(recursive: true).whereType<File>()) {
      if (f.path.contains('BeVietnamPro') && f.path.endsWith('.ttf')) {
        font.addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
      }
    }
    await font.load();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
    server = FakeFirebase();
    sync.start();
    clearPhone();
    await StorageService.remove('account_synced_uid');
    await StorageService.remove('account_dirty');
  });

  Future<void> run(Future<void> Function() body) => http.runWithClient(body, () => server.client);

  Future<void> signUp(String email) => account.signUp(name: 'Lan Anh', email: email, password: 'matkhau123');

  test(
      'tạo tài khoản rồi đăng nhập lại, sai mật khẩu thì báo tiếng Việt',
      () => run(() async {
            await signUp('khach@vidu.vn');
            expect(account.displayName, 'Lan Anh');
            expect(account.role, AccountRole.guest);
            expect(account.isAdmin, isFalse);
            account.signOut();
            expect(account.isSignedIn, isFalse);
            await expectLater(
              account.signIn('khach@vidu.vn', 'sai'),
              throwsA(isA<FirebaseRestException>().having((e) => e.messageVi, 'lời báo', 'Sai email hoặc mật khẩu.')),
            );
            await expectLater(
              signUp('khach@vidu.vn'),
              throwsA(isA<FirebaseRestException>().having((e) => e.messageVi, 'lời báo', contains('đã có tài khoản'))),
            );
            await account.signIn('khach@vidu.vn', 'matkhau123');
            expect(account.name, 'Lan Anh');
          }));

  test(
      'chủ app và người phụ: người phụ phải xác minh email mới có quyền',
      () => run(() async {
            await signUp('chu@vidu.vn');
            expect(account.role, AccountRole.owner);
            account.signOut();
            server.helpers.add('phu@vidu.vn');
            await signUp('phu@vidu.vn');
            expect(account.role, AccountRole.guest);
            server.users['phu@vidu.vn']!['verified'] = true;
            await account.refresh();
            expect(account.isVerified, isTrue);
            expect(account.role, AccountRole.helper);
            server.helpers.clear();
            await account.refresh();
            expect(account.role, AccountRole.guest);
          }));

  test(
      'quy tắc cũ hoặc mất mạng thì không đoán quyền',
      () => run(() async {
            server.newRules = false;
            await signUp('chu@vidu.vn');
            expect(account.rulesReady, isFalse);
            expect(account.role, isNull);
            server.newRules = true;
            await account.refresh();
            expect(account.role, AccountRole.owner);
            server.online = false;
            await account.refresh();
            expect(account.role, AccountRole.owner);
            expect(account.isSignedIn, isTrue);
          }));

  test(
      'dữ liệu theo tài khoản sang máy khác, đăng nhập lần đầu thì gộp',
      () => run(() async {
            final plan = TripPlan(start: DateTime(2027, 1, 5), note: 'mã vé 123');
            favorites.replace({'a', 'b'});
            passport.stamp('sight_tovo', at: DateTime(2026, 12, 20));
            trips.save(plan);
            await signUp('khach@vidu.vn');
            expect(await sync.sync(), isTrue);

            // Máy khác, đã có sẵn vài thứ riêng.
            clearPhone();
            favorites.replace({'c'});
            passport.stamp('sight_tovo', at: DateTime(2026, 12, 22));
            passport.stamp('sight_hangcau', at: DateTime(2026, 12, 22));
            await account.signIn('khach@vidu.vn', 'matkhau123');
            expect(await sync.sync(), isTrue);
            expect(favorites.ids, {'a', 'b', 'c'});
            expect(passport.stamps['sight_tovo'], DateTime(2026, 12, 20));
            expect(passport.stamps.keys, containsAll(['sight_tovo', 'sight_hangcau']));
            expect(trips.plan?.note, 'mã vé 123');
          }));

  test(
      'nơi đang chờ trên máy được thêm vào chuyến lập ở máy khác và gửi lên',
      () => run(() async {
            await signUp('khach@vidu.vn');
            await sync.sync();
            trips.togglePlace('h1');
            await sync.sync();
            final t = DateTime.now().add(const Duration(days: 5));
            final doc = server.docs['users/${account.uid}']!['fields'] as Map<String, dynamic>;
            doc['trip'] = {'stringValue': jsonEncode(TripPlan(start: DateTime(t.year, t.month, t.day)).toJson())};
            expect(await sync.sync(), isTrue);
            expect(trips.plan!.places, {'h1'});
            expect('${server.docs['users/${account.uid}']}', contains('h1'));
            await sync.sync();
            expect(trips.plan!.places, {'h1'});
          }));

  test(
      'máy còn chuyến đã qua thì đăng nhập lấy chuyến sắp tới trong tài khoản',
      () => run(() async {
            final t = DateTime.now().add(const Duration(days: 5));
            trips.save(TripPlan(start: DateTime(t.year, t.month, t.day), note: 'chuyến mới'));
            await signUp('khach@vidu.vn');
            await sync.sync();
            clearPhone();
            trips.save(TripPlan(start: DateTime(2026, 1, 5), note: 'chuyến cũ'));
            await account.signIn('khach@vidu.vn', 'matkhau123');
            expect(await sync.sync(), isTrue);
            expect(trips.plan?.note, 'chuyến mới');
          }));

  test(
      'bỏ tim ở máy khác thì máy này bỏ theo, không ghi lại khi không có gì đổi',
      () => run(() async {
            favorites.replace({'a', 'b'});
            await signUp('khach@vidu.vn');
            await sync.sync();
            final writes = server.writes;
            final doc = server.docs['users/${account.uid}']!['fields'] as Map<String, dynamic>;
            doc['favorites'] = {'stringValue': '["b"]'};
            await sync.sync();
            expect(favorites.ids, {'b'});
            expect(server.writes, writes);
          }));

  test(
      'đăng xuất: đã sao lưu thì gỡ khỏi máy, chưa sao lưu được thì giữ lại',
      () => run(() async {
            favorites.replace({'a'});
            await signUp('khach@vidu.vn');
            expect(await sync.signOut(), isTrue);
            expect(favorites.ids, isEmpty);
            await account.signIn('khach@vidu.vn', 'matkhau123');
            await sync.sync();
            expect(favorites.ids, {'a'});
            account.signOut();

            await signUp('khac@vidu.vn');
            server.online = false;
            favorites.toggle('b');
            expect(await sync.signOut(), isFalse);
            expect(favorites.ids, {'a', 'b'});
            expect(account.isSignedIn, isFalse);
          }));

  test(
      'xoá dữ liệu trên máy khi đang đăng nhập: đăng xuất, bản sao trong tài khoản vẫn còn',
      () => run(() async {
            favorites.replace({'a'});
            await signUp('khach@vidu.vn');
            expect(await eraseDeviceData(), isTrue);
            expect(account.isSignedIn, isFalse);
            expect(favorites.ids, isEmpty);
            await account.signIn('khach@vidu.vn', 'matkhau123');
            await sync.sync();
            expect(favorites.ids, {'a'});

            // Mất mạng, chưa sao lưu được phần vừa sửa: chưa xoá, bấm lần nữa mới xoá.
            server.online = false;
            favorites.toggle('b');
            expect(await eraseDeviceData(), isFalse);
            expect(favorites.ids, {'a', 'b'});
            expect(await eraseDeviceData(), isTrue);
            expect(favorites.ids, isEmpty);
            server.online = true;
            await account.signIn('khach@vidu.vn', 'matkhau123');
            await sync.sync();
            expect(favorites.ids, {'a'}, reason: 'máy trống không được đè lên tài khoản');
          }));

  test(
      'phiên bị huỷ rồi sửa tiếp: đăng nhập lại không mất phần vừa sửa',
      () => run(() async {
            favorites.replace({'a'});
            await signUp('khach@vidu.vn');
            await sync.sync();
            account.signOut(); // như khi Firebase huỷ phiên
            favorites.toggle('b');
            await account.signIn('khach@vidu.vn', 'matkhau123');
            await sync.sync();
            expect(favorites.ids, {'a', 'b'});
          }));

  test(
      'sửa lúc đang đăng nhập, mất mạng: có mạng lại thì gửi lên đủ',
      () => run(() async {
            await signUp('khach@vidu.vn');
            await sync.sync();
            server.online = false;
            favorites.toggle('a');
            expect(await sync.sync(), isFalse);
            expect(sync.state, SyncState.offline);
            server.online = true;
            expect(await sync.sync(), isTrue);
            expect(favorites.ids, {'a'});
            expect('${server.docs['users/${account.uid}']}', contains('"a"'));
          }));

  test(
      'xoá tài khoản: cần đúng mật khẩu, xoá cả bản sao, giữ dữ liệu trên máy',
      () => run(() async {
            favorites.replace({'a'});
            await signUp('khach@vidu.vn');
            await sync.sync();
            expect(server.docs, isNotEmpty);
            await expectLater(sync.deleteAccount('sai'), throwsA(isA<FirebaseRestException>()));
            expect(account.isSignedIn, isTrue);
            await sync.deleteAccount('matkhau123');
            expect(server.docs, isEmpty);
            expect(server.users, isEmpty);
            expect(account.isSignedIn, isFalse);
            expect(favorites.ids, {'a'});
          }));

  test(
      'máy đang đăng nhập quản trị từ bản cũ không bị thoát ra',
      () => run(() async {
            await signUp('chu@vidu.vn');
            account.signOut();
            await StorageService.setString('admin_refresh_token', 'chu@vidu.vn');
            await StorageService.setString('admin_email', 'chu@vidu.vn');
            account.restore();
            expect(account.isSignedIn, isTrue);
            await account.refresh();
            expect(account.isOwner, isTrue);
            expect(account.uid, isNotNull);
          }));

  test('quy tắc để chép đã điền email chủ app, file trong kho thì không có email', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final template = await rootBundle.loadString('docs/firestore.rules');
    expect(template, contains("in ['EMAIL-ADMIN']"));
    expect(template.contains('@gmail'), isFalse);
    expect(rulesFor(template, 'chu@vidu.vn'), contains("in ['chu@vidu.vn']"));
  });

  group('đăng nhập bằng Google', () {
    const home = 'https://vidu.vn/lyson-go/';

    test(
        'lần đầu tạo tài khoản, lần sau vào lại, gộp với tài khoản mật khẩu cùng email',
        () => run(() async {
              expect((await Account.googleUrl(home)).$2, 's1');
              expect(await account.signInWithGoogle('$home?state=a&code=lan@vidu.vn', 's1'), isTrue);
              expect(account.isVerified, isTrue);
              expect(account.hasPassword, isFalse);
              expect(account.name, 'Tên Google');
              account.signOut();
              expect(account.hasPassword, isTrue);
              expect(await account.signInWithGoogle('$home?state=a&code=lan@vidu.vn', 's1'), isFalse);
              account.signOut();
              await signUp('chu@vidu.vn');
              final uid = account.uid;
              account.signOut();
              await account.signInWithGoogle('$home?state=a&code=chu@vidu.vn', 's1');
              expect(account.uid, uid);
              expect(account.isOwner, isTrue);
              expect(account.hasPassword, isTrue);
            }));

    test(
        'sai phiên, email trùng, hoặc chọn nhầm tài khoản thì không vào',
        () => run(() async {
              Matcher says(String text) =>
                  throwsA(isA<FirebaseRestException>().having((e) => e.messageVi, 'lời báo', contains(text)));
              await expectLater(account.signInWithGoogle('$home?code=a@vidu.vn', 'khac'), says('Bấm lại nút Google'));
              await expectLater(account.signInWithGoogle('$home?code=xungdot@vidu.vn', 's1'), says('bằng mật khẩu'));
              expect(account.isSignedIn, isFalse);
              await signUp('khach@vidu.vn');
              await expectLater(account.signInWithGoogle('$home?code=la@vidu.vn', 's1'), says('tài khoản Google khác'));
              expect(account.email, 'khach@vidu.vn');
              expect(server.users.keys, ['khach@vidu.vn']);
            }));

    test(
        'chưa đăng nhập lại thì không xoá được tài khoản Google',
        () => run(() async {
              await account.signInWithGoogle('$home?code=lan@vidu.vn', 's1');
              await sync.sync();
              await expectLater(sync.deleteAccount(), throwsA(isA<FirebaseRestException>()));
              expect(server.docs, isNotEmpty);
              expect(server.users, isNotEmpty);
            }));

    test('đọc kết quả Google đưa về', () {
      final now = DateTime(2026, 12, 23, 12);
      String saved(Duration ago) =>
          jsonEncode({'session': 's1', 'back': '/admin', 'at': now.subtract(ago).millisecondsSinceEpoch});
      final ok = GoogleReturn.parse('$home?state=a&code=1', saved(const Duration(minutes: 2)), now: now);
      expect((ok.session, ok.back, ok.cancelled), ('s1', '/admin', false));
      expect(GoogleReturn.parse('$home?state=a&code=1', saved(const Duration(hours: 1)), now: now).session, isNull);
      expect(GoogleReturn.parse('$home?state=a&code=1', null).session, isNull);
      expect(GoogleReturn.parse('$home?state=a&error=access_denied', null).cancelled, isTrue);
    });

    test('nhận ra trình duyệt trong Zalo, Facebook; không chặn nhầm Safari, Chrome', () {
      for (final ua in [
        'Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 Mobile/15E148 Zalo iOS/600',
        'Mozilla/5.0 (Linux; Android 14; SM-A546E; wv) AppleWebKit/537.36 Chrome/130 Mobile Safari/537.36',
        'Mozilla/5.0 (iPhone) AppleWebKit/605.1.15 Mobile/15E148 [FBAN/FBIOS;FBAV/480.0]',
      ]) {
        expect(GoogleLogin.isInAppBrowser(ua), isTrue, reason: ua);
      }
      for (final ua in [
        'Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 Version/18.0 Mobile/15E148 Safari/604.1',
        'Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0 Mobile Safari/537.36',
      ]) {
        expect(GoogleLogin.isInAppBrowser(ua), isFalse, reason: ua);
      }
    });
  });

  test('nhận ra email viết sai', () {
    for (final ok in ['a@b.vn', ' lan.anh@gmail.com ']) {
      expect(looksLikeEmail(ok), isTrue, reason: ok);
    }
    for (final bad in ['', 'a', 'a@b', 'a b@c.vn', 'a@b/c.vn']) {
      expect(looksLikeEmail(bad), isFalse, reason: bad);
    }
  });

  group('màn hình trên máy nhỏ, chữ to', () {
    Future<void> pump(WidgetTester tester, Widget child) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light,
        builder: (context, c) =>
            MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.5)), child: c!),
        home: child,
      ));
      await tester.pump(const Duration(milliseconds: 300));
    }

    testWidgets(
        'tạo tài khoản kiểm tra từng ô trước khi gửi',
        (tester) => run(() async {
              await pump(tester, const LoginScreen());
              final toSignUp = find.textContaining('Chưa có tài khoản?', skipOffstage: false);
              await tester.ensureVisible(toSignUp);
              await tester.pump();
              await tester.tap(toSignUp);
              await tester.pump();
              final submit = find.widgetWithText(ElevatedButton, 'Tạo tài khoản', skipOffstage: false);
              Future<void> press() async {
                tester.widget<ElevatedButton>(submit).onPressed!();
                await tester.pump();
              }

              Finder field(String label) => find.widgetWithText(TextField, label, skipOffstage: false);
              await press();
              expect(find.text('Nhập tên của bạn.', skipOffstage: false), findsOneWidget);
              await tester.enterText(field('Tên của bạn'), 'Lan');
              await tester.enterText(field('Email'), 'lan');
              await press();
              expect(find.text('Nhập đúng địa chỉ email.', skipOffstage: false), findsOneWidget);
              await tester.enterText(field('Email'), 'lan@vidu.vn');
              await tester.enterText(field('Mật khẩu'), 'ngan');
              await press();
              expect(find.text('Mật khẩu cần ít nhất 8 ký tự.', skipOffstage: false), findsOneWidget);
              expect(server.users, isEmpty);
              expect(tester.takeException(), isNull);
            }));

    testWidgets(
        'trang tài khoản, trang quản trị theo quyền',
        (tester) => run(() async {
              await tester.runAsync(() => signUp('khach@vidu.vn').then((_) => sync.sync()));
              await pump(tester, const ProfileScreen());
              expect(find.textContaining('khach@vidu.vn'), findsOneWidget);
              expect(find.textContaining('Chưa xác minh'), findsOneWidget);
              expect(tester.takeException(), isNull);
              await pump(tester, const AdminDashboard());
              expect(find.text('Tài khoản này chưa có quyền quản trị'), findsOneWidget);
              expect(find.text('Cập nhật trạng thái'), findsNothing);
              expect(tester.takeException(), isNull);
              await pump(tester, const Scaffold(body: ProfileHeader()));
              expect(find.text('Lan Anh'), findsOneWidget);
              expect(tester.takeException(), isNull);
            }));

    testWidgets(
        'quy tắc cũ thì trang quản trị chỉ cách cập nhật',
        (tester) => run(() async {
              server.newRules = false;
              await tester.runAsync(() => signUp('chu@vidu.vn').then((_) => sync.sync()));
              await pump(tester, const AdminDashboard());
              expect(find.text('Cần cập nhật quy tắc bảo mật', skipOffstage: false), findsOneWidget);
              expect(tester.takeException(), isNull);
            }));
  });
}
