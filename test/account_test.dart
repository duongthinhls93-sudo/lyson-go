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
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/features/account/data/account_sync.dart';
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
  bool online = true, newRules = true;
  int writes = 0;

  late final client = MockClient(_handle);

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
        case 'lookup':
          final u = users[who]!;
          return _ok({
            'users': [
              {'localId': u['uid'], 'email': who, 'displayName': u['name'], 'emailVerified': u['verified']}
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
    final allowed = newRules &&
        switch (doc) {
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

  test('tạo tài khoản rồi đăng nhập lại, sai mật khẩu thì báo tiếng Việt', () => run(() async {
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

  test('chủ app và người phụ: người phụ phải xác minh email mới có quyền', () => run(() async {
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

  test('quy tắc cũ hoặc mất mạng thì không đoán quyền', () => run(() async {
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

  test('dữ liệu theo tài khoản sang máy khác, đăng nhập lần đầu thì gộp', () => run(() async {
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

  test('bỏ tim ở máy khác thì máy này bỏ theo, không ghi lại khi không có gì đổi', () => run(() async {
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

  test('đăng xuất: đã sao lưu thì gỡ khỏi máy, chưa sao lưu được thì giữ lại', () => run(() async {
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

  test('phiên bị huỷ rồi sửa tiếp: đăng nhập lại không mất phần vừa sửa', () => run(() async {
        favorites.replace({'a'});
        await signUp('khach@vidu.vn');
        await sync.sync();
        account.signOut(); // như khi Firebase huỷ phiên
        favorites.toggle('b');
        await account.signIn('khach@vidu.vn', 'matkhau123');
        await sync.sync();
        expect(favorites.ids, {'a', 'b'});
      }));

  test('sửa lúc đang đăng nhập, mất mạng: có mạng lại thì gửi lên đủ', () => run(() async {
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

  test('xoá tài khoản: cần đúng mật khẩu, xoá cả bản sao, giữ dữ liệu trên máy', () => run(() async {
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

  test('máy đang đăng nhập quản trị từ bản cũ không bị thoát ra', () => run(() async {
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
        builder: (context, c) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.5)), child: c!),
        home: child,
      ));
      await tester.pump(const Duration(milliseconds: 300));
    }

    testWidgets('tạo tài khoản kiểm tra từng ô trước khi gửi', (tester) => run(() async {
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

    testWidgets('trang tài khoản, trang quản trị theo quyền', (tester) => run(() async {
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

    testWidgets('quy tắc cũ thì trang quản trị chỉ cách cập nhật', (tester) => run(() async {
          server.newRules = false;
          await tester.runAsync(() => signUp('chu@vidu.vn').then((_) => sync.sync()));
          await pump(tester, const AdminDashboard());
          expect(find.text('Cần cập nhật quy tắc bảo mật', skipOffstage: false), findsOneWidget);
          expect(tester.takeException(), isNull);
        }));
  });
}
