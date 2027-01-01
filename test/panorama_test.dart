import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lyson_go/core/router/app_router.dart';
import 'package:lyson_go/core/services/language.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/features/sights/data/sights.dart';
import 'package:lyson_go/features/sights/screens/sight_panorama_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() => Future.wait(laterPages.map((g) => g.load())));
  test('ảnh 360° ghi rõ chụp từ đâu, và khung xem mở được', () {
    final page = File('web/pano/index.html').readAsStringSync();
    final allowed = RegExp(RegExp(r'if \(/(.+)/\.test\(src\)\)').firstMatch(page)![1]!.replaceAll(r'\/', '/'));
    for (final s in sights) {
      final p = s.panorama;
      if (p == null) continue;
      expect(File(p.asset).existsSync(), isTrue, reason: p.asset);
      expect(allowed.hasMatch('assets/${p.asset}'), isTrue, reason: p.asset);
      expect(p.from.$1.trim(), isNotEmpty, reason: s.id);
      expect(p.from.$2.trim(), isNotEmpty, reason: s.id);
      expect(p.wide, inInclusiveRange(120, 360), reason: s.id);
      expect(p.tall, inInclusiveRange(30, 180), reason: s.id);
    }
    // Chỉ mở ảnh trong app.
    for (final bad in ['https://example.com/a.webp', '../a.webp', 'assets/../../a.webp', '//x/a.webp', 'assets/a.svg']) {
      expect(allowed.hasMatch(bad), isFalse, reason: bad);
    }
  });

  testWidgets('nơi chưa có ảnh 360° thì mở trang của nơi đó', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
    final id = sights.firstWhere((s) => s.panorama == null).id;
    appRouter.go('/sight/$id/360');
    await tester.pumpWidget(MaterialApp.router(routerConfig: appRouter));
    await tester.pump(const Duration(seconds: 1));
    expect(appRouter.routerDelegate.currentConfiguration.uri.path, '/sight/$id');
    expect(find.text('Xem ảnh 360°'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
  });

  for (final english in [false, true]) {
    testWidgets('trang ảnh 360° không có chữ chú thích ảnh, máy nhỏ chữ to không tràn (${english ? 'Anh' : 'Việt'})', (tester) async {
      AppLanguage.useEnglish(english);
      addTearDown(() => AppLanguage.useEnglish(false));
      final sight = sights.firstWhere((s) => s.panorama != null);
      addTearDown(tester.view.reset);
      tester.view.devicePixelRatio = 1;
      for (final size in const [Size(320, 568), Size(390, 844)]) {
        tester.view.physicalSize = size;
        await tester.pumpWidget(MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(size: size, textScaler: const TextScaler.linear(2)),
            child: SightPanoramaScreen(id: sight.id),
          ),
        ));
        expect(tester.takeException(), isNull);
        expect(find.text(sight.panorama!.shownFrom), findsNothing);
        expect(find.textContaining(sight.panorama!.author), findsNothing);
        expect(find.byTooltip(english ? 'Back' : 'Quay lại'), findsOneWidget);
      }
    });
  }
}
