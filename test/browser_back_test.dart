import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lyson_go/core/router/browser_back.dart';
import 'package:lyson_go/core/router/browser_port.dart';
import 'package:lyson_go/core/widgets/unsaved_guard.dart';

/// Trình duyệt giả: giữ danh sách trang như trình duyệt thật và báo cho app khi lùi.
class _Browser implements BrowserPort {
  final WidgetTester t;
  final pages = <Map<dynamic, dynamic>>[{'uri': '/'}];
  int at = 0;

  /// Đã lùi quá trang đầu: khách ra khỏi app.
  bool left = false;
  _Browser(this.t) {
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.navigation, (call) async {
      if (call.method != 'routeInformationUpdated') return null;
      final a = call.arguments as Map<dynamic, dynamic>;
      if (a['replace'] != true) {
        pages.removeRange(++at, pages.length);
        pages.add(a);
      } else {
        pages[at] = a;
      }
      return null;
    });
  }

  @override
  int get serial => at;

  @override
  void back() {
    if (at == 0) {
      left = true;
      return;
    }
    at--;
    // Trình duyệt báo sau, không báo ngay trong lúc gọi.
    Future<void>.delayed(const Duration(milliseconds: 5), () {
      t.binding.defaultBinaryMessenger.handlePlatformMessage(
        'flutter/navigation',
        const JSONMethodCodec().encodeMethodCall(
            MethodCall('pushRouteInformation', {'location': pages[at]['uri'], 'state': pages[at]['state']})),
        (_) {},
      );
    });
  }

  /// Khách bấm nút Back.
  Future<void> press() async {
    back();
    await t.pumpAndSettle();
  }
}

class _Form extends StatefulWidget {
  const _Form();
  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  final text = TextEditingController();
  @override
  Widget build(BuildContext context) => UnsavedGuard(
        fields: text,
        changed: () => text.text.isNotEmpty,
        child: Scaffold(
          appBar: AppBar(title: const Text('Trang form')),
          body: Column(children: [
            TextField(controller: text),
            TextButton(onPressed: () => context.pushReplacement('/result'), child: const Text('Lưu')),
          ]),
        ),
      );
}

Widget _page(String name, [Map<String, void Function(BuildContext)> buttons = const {}]) => Builder(
      builder: (context) => Scaffold(
        appBar: AppBar(title: Text('Trang $name')),
        body: Column(children: [
          for (final e in buttons.entries) TextButton(onPressed: () => e.value(context), child: Text(e.key)),
        ]),
      ),
    );

void main() {
  late _Browser browser;

  Future<void> start(WidgetTester t) async {
    browser = _Browser(t);
    final root = GlobalKey<NavigatorState>(), open = OpenRoutes();
    void sheet(BuildContext c) =>
        showModalBottomSheet<void>(context: c, builder: (_) => const SizedBox(height: 200, child: Text('Bảng nhỏ')));
    final router = GoRouter(
      navigatorKey: root,
      initialLocation: '/home',
      observers: [open.observer()],
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (_, __, shell) => Column(children: [
            Expanded(child: shell),
            Material(
              child: Row(children: [
                TextButton(onPressed: () => shell.goBranch(0), child: const Text('Tab nhà')),
                TextButton(onPressed: () => shell.goBranch(1), child: const Text('Tab tôi')),
              ]),
            ),
          ]),
          branches: [
            StatefulShellBranch(observers: [open.observer()], routes: [
              GoRoute(path: '/home', builder: (_, __) => _page('nhà', {'Mở bảng': sheet})),
            ]),
            StatefulShellBranch(observers: [open.observer()], routes: [
              GoRoute(
                path: '/me',
                builder: (_, __) => _page('tôi', {
                  'Mở bảng': sheet,
                  'Cài đặt': (c) => c.push('/settings'),
                  'Form': (c) => c.push('/form'),
                }),
              ),
            ]),
          ],
        ),
        GoRoute(
          parentNavigatorKey: root,
          path: '/settings',
          builder: (_, __) => _page('cài đặt', {
            'Trang con': (c) => Navigator.push(c, MaterialPageRoute<void>(builder: (_) => _page('con'))),
            'Hỏi': (c) => showDialog<void>(context: c, builder: (_) => const AlertDialog(content: Text('Hộp hỏi'))),
          }),
        ),
        GoRoute(parentNavigatorKey: root, path: '/form', builder: (_, __) => const _Form()),
        GoRoute(parentNavigatorKey: root, path: '/result', builder: (_, __) => _page('kết quả')),
      ],
    );
    await t.pumpWidget(MaterialApp.router(
      routerConfig: RouterConfig<Object>(
        routerDelegate: router.routerDelegate,
        routeInformationParser: router.routeInformationParser,
        routeInformationProvider: BrowserBack(router.routeInformationProvider, root: root, open: open, browser: browser),
        backButtonDispatcher: router.backButtonDispatcher,
      ),
    ));
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, String text) async {
    await t.tap(find.text(text).hitTestable());
    await t.pumpAndSettle();
  }

  void sees(String name) => expect(find.text('Trang $name').hitTestable(), findsOneWidget);

  testWidgets('bảng nhỏ ở trang đầu tiên: Back chỉ đóng bảng, không thoát app', (t) async {
    await start(t);
    await tap(t, 'Mở bảng');
    expect(find.text('Bảng nhỏ'), findsOneWidget);
    await browser.press();
    expect(find.text('Bảng nhỏ'), findsNothing);
    expect(browser.left, isFalse);
    sees('nhà');
    await browser.press();
    expect(browser.left, isTrue, reason: 'không còn gì để đóng thì ra khỏi app');
  });

  testWidgets('đóng bảng bằng tay rồi thì một lần Back là ra khỏi app', (t) async {
    await start(t);
    for (var i = 0; i < 3; i++) {
      await tap(t, 'Mở bảng');
      await t.tapAt(const Offset(20, 20));
      await t.pumpAndSettle();
      expect(find.text('Bảng nhỏ'), findsNothing);
    }
    await browser.press();
    expect(browser.left, isTrue);
  });

  testWidgets('bảng nhỏ, hộp hỏi, trang con ở trang sau: Back đóng từng cái một', (t) async {
    await start(t);
    await tap(t, 'Tab tôi');
    await tap(t, 'Mở bảng');
    await browser.press();
    expect(find.text('Bảng nhỏ'), findsNothing);
    sees('tôi');
    await tap(t, 'Cài đặt');
    await tap(t, 'Trang con');
    sees('con');
    await browser.press();
    sees('cài đặt');
    await tap(t, 'Hỏi');
    await browser.press();
    expect(find.text('Hộp hỏi'), findsNothing);
    sees('cài đặt');
    await browser.press();
    sees('tôi');
    await browser.press();
    sees('nhà');
    expect(browser.left, isFalse);
  });

  testWidgets('đã đóng trang bằng mũi tên thì Back không mở lại trang đó', (t) async {
    await start(t);
    await tap(t, 'Tab tôi');
    for (var i = 0; i < 3; i++) {
      await tap(t, 'Cài đặt');
      await t.tap(find.byType(BackButton));
      await t.pumpAndSettle();
      sees('tôi');
    }
    expect(browser.at, 1);
    await browser.press();
    sees('nhà');
  });

  testWidgets('vừa đóng trang đã mở ngay trang khác thì không lạc', (t) async {
    await start(t);
    await tap(t, 'Tab tôi');
    await tap(t, 'Cài đặt');
    final c = t.element(find.text('Trang cài đặt'));
    final router = GoRouter.of(c);
    router.pop();
    await t.pump();
    router.push('/result');
    await t.pumpAndSettle();
    sees('kết quả');
    expect(browser.at, 2);
    await browser.press();
    sees('tôi');
  });

  testWidgets('đổi tab qua lại không làm dài lịch sử, bấm lại tab đang mở cũng vậy', (t) async {
    await start(t);
    for (var i = 0; i < 3; i++) {
      await tap(t, 'Tab tôi');
      await tap(t, 'Tab tôi');
      await tap(t, 'Tab nhà');
    }
    sees('nhà');
    expect(browser.at, 0);
  });

  testWidgets('form còn chữ chưa lưu: Back phải hỏi, chọn Ở lại thì còn nguyên', (t) async {
    await start(t);
    await tap(t, 'Tab tôi');
    await tap(t, 'Form');
    await t.enterText(find.byType(TextField), 'chữ đã gõ');
    await t.pump();
    await browser.press();
    expect(find.text('Bạn chưa bấm Lưu'), findsOneWidget);
    await tap(t, 'Ở lại');
    expect(find.text('chữ đã gõ'), findsOneWidget);
    // Bấm Back hai lần liền: lần đầu hỏi, lần sau chỉ đóng câu hỏi.
    await browser.press();
    await browser.press();
    expect(find.text('Bạn chưa bấm Lưu'), findsNothing);
    expect(find.text('chữ đã gõ'), findsOneWidget);
    await browser.press();
    await tap(t, 'Bỏ thay đổi');
    sees('tôi');
    await browser.press();
    sees('nhà');
  });

  testWidgets('form chưa gõ gì thì Back đi luôn', (t) async {
    await start(t);
    await tap(t, 'Tab tôi');
    await tap(t, 'Form');
    await browser.press();
    expect(find.text('Bạn chưa bấm Lưu'), findsNothing);
    sees('tôi');
  });

  testWidgets('lưu form xong mở trang kết quả: Back về trang trước form', (t) async {
    await start(t);
    await tap(t, 'Tab tôi');
    await tap(t, 'Form');
    await tap(t, 'Lưu');
    sees('kết quả');
    await browser.press();
    sees('tôi');
  });
}
