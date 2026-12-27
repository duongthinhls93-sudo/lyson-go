import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lyson_go/core/router/app_router.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/features/sights/data/sights.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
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
}
