// Ảnh đầu Trang chủ tự đổi lần lượt.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lyson_go/core/services/language.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/core/widgets/calm_motion.dart';
import 'package:lyson_go/core/widgets/pressable.dart';
import 'package:lyson_go/features/home/widgets/hero_photos.dart';
import 'package:lyson_go/features/home/widgets/home_hero.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _show(WidgetTester t,
    {double width = 390, double scale = 1, bool still = false, bool reader = false, bool hidden = false}) async {
  t.view.physicalSize = Size(width, 800);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final router = GoRouter(routes: [
    GoRoute(
      path: '/',
      builder: (_, __) => TickerMode(
        enabled: !hidden,
        child: Scaffold(
            body: ListView(children: [const HomeHero(), for (var i = 0; i < 30; i++) SizedBox(height: 100, child: Text('dòng $i'))])),
      ),
    ),
    GoRoute(path: '/sight/:id', builder: (_, s) => Scaffold(body: Text('trang ${s.pathParameters['id']}'))),
  ]);
  await t.pumpWidget(MaterialApp.router(
    key: UniqueKey(),
    theme: AppTheme.light,
    routerConfig: router,
    builder: (c, child) => MediaQuery(
        data: MediaQuery.of(c).copyWith(
            textScaler: TextScaler.linear(scale), disableAnimations: still, accessibleNavigation: reader),
        child: child!),
  ));
  await t.pump();
}

/// Để thời gian trôi, rồi đợi ảnh kế đọc xong từ máy.
Future<void> _wait(WidgetTester t, [Duration time = HeroSlides.every]) async {
  await t.pump(time);
  for (var i = 0; i < 20; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await t.pump();
  }
  await t.pump(HeroSlides.fade);
  await t.pump();
}

String _shown(WidgetTester t) =>
    heroPhotos.firstWhere((p) => _label(t).contains(' ${p.sight.shownName}. ')).sightId;

String _label(WidgetTester t) => t
    .widgetList<Pressable>(find.byType(Pressable))
    .map((w) => w.label ?? '')
    .firstWhere((l) => l.contains('Khám phá Lý Sơn') || l.contains('Explore Lý Sơn'));

void main() {
  setUpAll(() async {
    for (final (family, prefix) in [(AppTheme.fontFamily, 'BeVietnamPro'), ('LySonSerif', 'LySonSerif')]) {
      final loader = FontLoader(family);
      for (final f in Directory('assets/fonts').listSync().whereType<File>()) {
        if (f.path.split('/').last.startsWith(prefix) && f.path.endsWith('.ttf')) {
          loader.addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
        }
      }
      await loader.load();
    }
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
    AppLanguage.useEnglish(false);
  });
  tearDown(() => AppLanguage.useEnglish(false));

  test('ảnh nào cũng có file, có tên người chụp và giấy phép, thuộc đúng điểm đến', () {
    expect(heroPhotos.length, greaterThan(3));
    expect(heroPhotos.map((p) => p.asset).toSet().length, heroPhotos.length);
    for (final p in heroPhotos) {
      expect(File(p.asset).existsSync(), isTrue, reason: p.asset);
      expect(p.photo.author, isNotEmpty);
      expect(p.photo.license, isNotEmpty);
    }
  });

  testWidgets('tự đổi lần lượt hết các ảnh rồi quay lại ảnh đầu; trên ảnh không có chữ chú thích; trang không nhảy', (t) async {
    await _show(t);
    final height = t.getSize(find.byType(HomeHero)).height;
    for (var i = 0; i <= heroPhotos.length; i++) {
      final p = heroPhotos[i % heroPhotos.length];
      expect(_shown(t), p.sightId);
      expect(find.textContaining(p.photo.author), findsNothing);
      expect(find.textContaining(p.photo.license), findsNothing);
      expect(find.textContaining(RegExp(p.sight.name.split(' (').first, caseSensitive: false)), findsNothing);
      expect(t.getSize(find.byType(HomeHero)).height, height);
      await _wait(t);
    }
  });

  testWidgets('chạm vào thì mở đúng nơi đang hiện', (t) async {
    await _show(t);
    await _wait(t);
    await t.tap(find.text('Khám phá Lý Sơn'));
    await t.pumpAndSettle();
    expect(find.text('trang ${heroPhotos[1].sightId}'), findsOneWidget);
  });

  testWidgets('bấm dừng thì đứng yên, bấm lại thì chạy tiếp; vuốt ngang để tự đổi', (t) async {
    await _show(t);
    await t.tap(find.bySemanticsLabel('Dừng đổi ảnh'));
    await t.pump();
    await _wait(t, const Duration(minutes: 2));
    expect(_shown(t), heroPhotos[0].sightId);
    await t.fling(find.text('Khám phá Lý Sơn'), const Offset(200, 0), 800);
    await _wait(t, Duration.zero);
    expect(_shown(t), heroPhotos.last.sightId);
    await t.fling(find.text('Khám phá Lý Sơn'), const Offset(-200, 0), 800);
    await _wait(t, Duration.zero);
    expect(_shown(t), heroPhotos[0].sightId);
    await t.tap(find.bySemanticsLabel('Tự đổi ảnh'));
    await _wait(t, Duration.zero);
    expect(_shown(t), heroPhotos[1].sightId);
    await _wait(t);
    expect(_shown(t), heroPhotos[2].sightId);
  });

  testWidgets('máy đặt giảm chuyển động, dùng trình đọc màn hình, hoặc đang ở tab khác thì không tự đổi', (t) async {
    await _show(t, still: true);
    await _wait(t, const Duration(minutes: 1));
    expect(_shown(t), heroPhotos[0].sightId);
    await _show(t, reader: true);
    await _wait(t, const Duration(minutes: 1));
    expect(_shown(t), heroPhotos[0].sightId);
    await _show(t, hidden: true);
    await _wait(t, const Duration(minutes: 1));
    expect(_shown(t), heroPhotos[0].sightId);
  });

  testWidgets('cài đặt giảm chuyển động đọc từ trình duyệt được báo cho mọi màn hình; của máy vẫn giữ', (t) async {
    for (final (device, browser, want) in [(false, false, false), (false, true, true), (true, false, true)]) {
      late bool got;
      await t.pumpWidget(MediaQuery(
        data: MediaQueryData(disableAnimations: device),
        child: CalmMotion(less: browser, child: Builder(builder: (c) {
          got = MediaQuery.disableAnimationsOf(c);
          return const SizedBox();
        })),
      ));
      expect(got, want);
    }
  });

  testWidgets('cuộn xuống rồi cuộn lên thì vẫn ở ảnh đang xem', (t) async {
    await _show(t);
    await _wait(t);
    await t.drag(find.byType(ListView), const Offset(0, -2500));
    await t.pumpAndSettle();
    expect(find.byType(HomeHero), findsNothing);
    await t.drag(find.byType(ListView), const Offset(0, 2500));
    await t.pumpAndSettle();
    expect(_shown(t), heroPhotos[1].sightId);
  });

  testWidgets('máy hẹp, chữ to, tiếng Anh: không tràn, dấu chấm không đè chữ và ô tìm', (t) async {
    for (final english in [false, true]) {
      AppLanguage.useEnglish(english);
      for (final (width, scale) in [(320.0, 1.0), (320.0, 2.0), (390.0, 1.0)]) {
        await _show(t, width: width, scale: scale);
        final height = t.getSize(find.byType(HomeHero)).height;
        for (final p in heroPhotos) {
          expect(t.takeException(), isNull, reason: '${p.sightId} $width $scale');
          final dots = t.getRect(find.bySemanticsLabel(RegExp('Dừng đổi ảnh|Pause')));
          final title = t.getRect(find.text(english ? 'Explore Lý Sơn' : 'Khám phá Lý Sơn'));
          // Ô bấm cao 44 nhưng hình chỉ cao 13, nằm giữa ô.
          expect(title.bottom <= dots.center.dy - 6.5, isTrue, reason: '${p.sightId} $width $scale $title $dots');
          expect(t.getSize(find.byType(HomeHero)).height, height, reason: 'trang bên dưới bị nhích: ${p.sightId} $width $scale');
          expect(dots.width >= 44 && dots.height >= 44, isTrue);
          await _wait(t);
        }
      }
    }
  });
}
