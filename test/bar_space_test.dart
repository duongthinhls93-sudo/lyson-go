// Dòng cuối của năm tab không được nằm dưới thanh năm mục.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lyson_go/core/router/app_router.dart';
import 'package:lyson_go/core/services/language.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 4; i++) {
    await t.pump(const Duration(milliseconds: 400));
  }
}

void main() {
  setUpAll(() => Future.wait(laterPages.map((g) => g.load())));
  setUpAll(() async {
    final loader = FontLoader(AppTheme.fontFamily);
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      loader.addFont(Future.value(ByteData.sublistView(File('assets/fonts/BeVietnamPro-$w.ttf').readAsBytesSync())));
    }
    await loader.load();
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
    AppLanguage.useEnglish(false);
  });

  // (cỡ máy, phóng chữ, vạch vuốt ở đáy)
  for (final (size, scale, home) in [
    (const Size(320, 568), 1.0, 0.0),
    (const Size(411, 900), 1.0, 0.0),
    (const Size(393, 852), 1.0, 34.0),
    (const Size(360, 740), 2.0, 34.0),
  ]) {
    testWidgets('cuộn hết trang thì dòng cuối nằm trên thanh dưới: ${size.width}, chữ $scale, vạch $home', (t) async {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      t.view.padding = FakeViewPadding(bottom: home);
      t.view.viewPadding = FakeViewPadding(bottom: home);
      t.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await t.pumpWidget(const LySonGoApp());
      await _settle(t);
      Future<void> check(String name) async {
        final list = find.byWidgetPredicate((w) => w is ListView && w.scrollDirection == Axis.vertical).hitTestable().first;
        final scroll = t.state<ScrollableState>(find.descendant(of: list, matching: find.byType(Scrollable)).first).position;
        for (var i = 0; i < 6; i++) {
          scroll.jumpTo(scroll.maxScrollExtent);
          await t.pump(const Duration(milliseconds: 100));
        }
        final bar = t.getRect(find.ancestor(of: find.text('Trang chủ').last, matching: find.byType(SafeArea)).first).top;
        final texts = find.descendant(of: list, matching: find.byType(Text));
        final last = [for (var i = 0; i < texts.evaluate().length; i++) t.getRect(texts.at(i)).bottom].reduce((a, b) => a > b ? a : b);
        expect(last, lessThan(bar - 16), reason: name);
        if (scroll.maxScrollExtent > 0) expect(last, greaterThan(bar - 90), reason: '$name: chừa trống quá nhiều');
      }

      for (final path in ['/home', '/booking', '/itinerary', '/account']) {
        appRouter.go(path);
        await _settle(t);
        await check(path);
        if (path == '/itinerary') {
          await t.tap(find.text('Hành trình').hitTestable().first);
          await _settle(t);
          await check('Hành trình');
        }
      }
      appRouter.go('/home');
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(minutes: 1));
    });
  }
}
