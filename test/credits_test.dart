// Tác giả và giấy phép gom về một trang, không ghi cạnh từng ảnh.
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:lyson_go/core/data/app_address.dart';
import 'package:lyson_go/core/router/app_router.dart';
import 'package:lyson_go/core/services/language.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/features/legal/screens/credits_screen.dart';
import 'package:lyson_go/features/listen/data/stories.dart';
import 'package:lyson_go/features/map/widgets/map_credit.dart';
import 'package:lyson_go/features/sights/data/sights.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() => Future.wait(laterPages.map((g) => g.load())));
  late List<String> opened;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
    AppLanguage.useEnglish(false);
    opened = [];
  });
  tearDown(() => AppLanguage.useEnglish(false));

  Future<void> show(WidgetTester t, Widget page, {Size size = const Size(390, 30000), double scale = 1}) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      key: UniqueKey(),
      theme: AppTheme.light,
      builder: (c, child) =>
          MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
      home: page,
    ));
    await t.pump(const Duration(milliseconds: 300));
  }

  for (final english in [false, true]) {
    testWidgets('mọi ảnh trong app đều có tác giả, giấy phép và ảnh gốc (${english ? 'Anh' : 'Việt'})', (t) async {
      AppLanguage.useEnglish(english);
      await show(t, const CreditsScreen());
      final photos = [for (final s in sights) ...s.photos];
      final bundled = Directory('assets/images/sights')
          .listSync()
          .map((f) => f.path)
          .where((p) => !p.endsWith('_thumb.webp') && !p.endsWith('_360.webp'));
      expect(photos.map((p) => p.asset).toSet(), bundled.toSet(), reason: 'ảnh nào đóng trong app cũng phải ghi nguồn');
      final images = t.widgetList<Image>(find.byType(Image)).map((i) => (i.image as ResizeImage).imageProvider);
      expect(images.map((i) => (i as AssetImage).assetName).toList(), photos.map((p) => p.asset).toList());
      for (final author in photos.map((p) => p.author).toSet()) {
        expect(find.textContaining('${english ? 'By' : 'Tác giả'}: $author'),
            findsNWidgets(photos.where((p) => p.author == author).length));
      }
      for (final license in photos.map((p) => p.shownLicense).toSet()) {
        expect(find.text(license), findsNWidgets(photos.where((p) => p.shownLicense == license).length));
      }
      expect(find.text(english ? 'Original' : 'Ảnh gốc'), findsNWidgets(photos.length));
      for (final name in [
        '© OpenStreetMap contributors',
        'Overture Maps Foundation',
        'Google Open Buildings',
        'Open-Meteo',
        'VieNeu-TTS',
        'Lucide'
      ]) {
        expect(find.text(name), findsOneWidget);
      }
    });
  }

  testWidgets('bấm vào thì mở đúng trang giấy phép, ảnh gốc; bài viết gập, chạm mới hiện nguồn', (t) async {
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (c) async {
      opened.add((c.arguments as Map)['url'] as String);
      return true;
    });
    addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
    await show(t, const CreditsScreen());
    final first = sights.expand((s) => s.photos).first;
    await t.tap(find.text(first.shownLicense).first);
    await t.tap(find.text('Ảnh gốc').first);
    await t.pump();
    expect(opened, [first.licenseUrl, first.sourceUrl]);
    final closed = find.textContaining('Địa chí huyện Lý Sơn').evaluate().length;
    await t.tap(find.text(stories.last.title));
    await t.pumpAndSettle();
    expect(find.textContaining('Địa chí huyện Lý Sơn').evaluate().length, greaterThan(closed));
  });

  testWidgets('mở từ một điểm đến hay một bài nghe thì nguồn của nơi đó đứng đầu', (t) async {
    for (final sight in sights) {
      await show(t, CreditsScreen(of: sight.id), size: const Size(390, 900));
      expect(find.text(sight.shownName), findsAtLeast(1));
      expect(find.text(sight.sources.first.shownTitle), findsOneWidget, reason: sight.id);
    }
    await show(t, CreditsScreen(of: stories.first.id), size: const Size(390, 900));
    expect(find.text(stories.first.sources.first.shownTitle), findsOneWidget);
    await show(t, const CreditsScreen(of: 'khong-co'), size: const Size(390, 900));
    expect(find.text('Ảnh điểm đến'), findsOneWidget);
  });

  testWidgets('máy hẹp, chữ to, hai thứ tiếng: không tràn', (t) async {
    for (final english in [false, true]) {
      AppLanguage.useEnglish(english);
      for (final scale in [1.0, 2.0]) {
        await show(t, CreditsScreen(of: sights.first.id), size: const Size(320, 40000), scale: scale);
        expect(t.takeException(), isNull);
      }
    }
  });

  testWidgets('xem được danh sách giấy phép phần mềm', (t) async {
    await show(t, const CreditsScreen());
    await t.tap(find.text('Giấy phép phần mềm'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(LicensePage), findsOneWidget);
  });

  testWidgets('đường dẫn in trên ảnh kỷ niệm mở đúng trang này', (t) async {
    expect(creditsAddress, 'lyson-go.web.app/#/credits');
    appRouter.go(creditsAddress.split('#').last);
    await t.pumpWidget(MaterialApp.router(theme: AppTheme.light, routerConfig: appRouter));
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(CreditsScreen), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 1));
  });

  testWidgets('bản đồ: dòng nguồn hiện 5 giây hoặc tới khi chạm, rồi còn chấm nhỏ; chỗ không đổi cao', (t) async {
    for (final byHand in [false, true]) {
      final touched = ValueNotifier(false);
      await show(t, Scaffold(body: Column(children: [MapCredit(touched: touched)])), size: const Size(320, 600));
      expect(find.text('© OpenStreetMap contributors, Overture Maps'), findsOneWidget);
      final height = t.getSize(find.byType(MapCredit)).height;
      byHand ? touched.value = true : await t.pump(MapCredit.shownFor);
      await t.pump();
      expect(find.text('© OpenStreetMap contributors, Overture Maps'), findsNothing);
      expect(find.byIcon(LucideIcons.info), findsOneWidget);
      expect(t.getSize(find.byType(MapCredit)).height, height);
    }
  });

  test('không màn hình nào ghi lại tác giả hay giấy phép cạnh ảnh', () {
    for (final f
        in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      if (f.path.endsWith('credits_screen.dart') || f.path.contains('/data/')) continue;
      expect(f.readAsStringSync(), isNot(contains(RegExp(r'\.author\b|shownLicense|shownCaption\b(?! case)'))),
          reason: f.path);
    }
  });
}
