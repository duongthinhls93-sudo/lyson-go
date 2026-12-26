import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lyson_go/core/data/spots.dart';
import 'package:lyson_go/core/services/language.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/features/chat/data/chat_service.dart';
import 'package:lyson_go/features/map/data/map_data.dart';
import 'package:lyson_go/features/map/data/map_points.dart';
import 'package:lyson_go/features/passport/data/passport.dart';
import 'package:lyson_go/features/sights/data/nearby_sights.dart';
import 'package:lyson_go/features/sights/data/sight_sections.dart';
import 'package:lyson_go/features/sights/data/sights.dart';
import 'package:lyson_go/features/sights/screens/sight_detail_screen.dart';
import 'package:lyson_go/features/sights/screens/sight_list_screen.dart';
import 'package:lyson_go/features/sights/widgets/featured_sights.dart';
import 'package:lyson_go/features/sights/widgets/sight_card.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lyson_go/core/services/storage_service.dart';

Widget _app(Widget child) => MaterialApp.router(
      theme: AppTheme.light,
      routerConfig: GoRouter(routes: [
        GoRoute(path: '/', builder: (_, __) => child),
        GoRoute(path: '/sight/:id', builder: (_, s) => SightDetailScreen(id: s.pathParameters['id']!)),
        GoRoute(path: '/map', builder: (_, __) => const Text('trang bản đồ')),
        GoRoute(path: '/listen/:id', builder: (_, s) => Text('nghe ${s.pathParameters['id']}')),
      ]),
    );

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
    AppLanguage.useEnglish(false);
    MapPoints.instance.debugSet({});
  });

  test('mỗi ảnh điểm đến có file, tác giả, giấy phép và link nguồn', () {
    for (final s in sights) {
      expect(s.thumb == null, s.photos.isEmpty, reason: '${s.id}: có ảnh lớn thì phải có ảnh nhỏ');
      for (final p in [...s.photos.map((p) => p.asset), if (s.thumb != null) s.thumb!]) {
        expect(File(p).existsSync(), isTrue, reason: '${s.id}: thiếu file $p');
        expect(File(p).lengthSync(), lessThan(260 * 1024), reason: '$p quá nặng cho mạng trên đảo');
      }
      for (final p in s.photos) {
        expect(p.author.trim(), isNotEmpty, reason: '${s.id}: thiếu tác giả');
        expect(p.license.trim(), isNotEmpty, reason: '${s.id}: thiếu giấy phép');
        expect(p.licenseUrl, startsWith('https://creativecommons.org/'));
        expect(p.sourceUrl, startsWith('https://commons.wikimedia.org/wiki/File:'));
      }
    }
  });

  test('điểm đến có thông tin thì phải ghi nguồn', () {
    for (final s in sights) {
      expect(s.facts, isNotEmpty, reason: s.id);
      expect(s.tips, isNotEmpty, reason: s.id);
      expect(s.sources, isNotEmpty, reason: '${s.id}: có thông tin nhưng không ghi nguồn');
      for (final x in s.sources.where((x) => !x.isBook)) {
        expect(Uri.parse(x.url).scheme, 'https', reason: x.url);
      }
    }
  });

  test('sách Địa chí huyện Lý Sơn là nguồn đầu tiên, trừ nơi sách không viết', () {
    const notInBook = {'sight_bichhoa', 'sight_cangca'};
    for (final s in sights) {
      if (notInBook.contains(s.id)) continue;
      expect(s.sources.first.isBook, isTrue, reason: s.id);
      expect(s.sources.first.title, matches(RegExp(r'trang \d+(–\d+)?(, \d+(–\d+)?)*$')), reason: s.id);
    }
  });

  test('phần đọc thêm: điểm nào cũng có, đủ hai thứ tiếng, cùng số liệu, đúng thứ tự', () {
    const months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    // "7:00" và "7h" là một; "April 2026" và "tháng 4/2026" là một.
    List<String> numbers(String t) {
      var x = t.replaceAll(':00', '');
      for (final (i, m) in months.indexed) {
        x = x.replaceAll(RegExp('\\b$m\\b'), '${i + 1}');
      }
      return RegExp(r'\d+').allMatches(x).map((m) => m[0]!).toList()..sort();
    }

    expect(sightMore.keys.toSet(), sights.map((s) => s.id).toSet());
    for (final s in sights) {
      expect(s.sections.length, greaterThanOrEqualTo(2), reason: s.id);
      final order = s.sections.map((x) => x.topic.index).toList();
      expect(order, [...order]..sort(), reason: s.id);
      expect(order.toSet().length, order.length, reason: '${s.id}: trùng mục');
      for (final x in s.sections) {
        expect(numbers(x.english), numbers(x.text), reason: '${s.id} ${x.topic.name}');
        expect(x.english.split('\n').length, x.text.split('\n').length, reason: '${s.id} ${x.topic.name}');
        for (final p in [...x.text.split('\n'), ...x.english.split('\n')]) {
          expect(p, p.trim(), reason: s.id);
          expect(p, matches(RegExp(r'[.?!]$')), reason: p);
          expect(p.length, lessThan(560), reason: 'đoạn quá dài trên điện thoại: $p');
          expect(p, isNot(contains('  ')), reason: p);
        }
      }
      expect(s.allSources.map((x) => x.isBook ? x.title : x.url).toSet().length, s.allSources.length, reason: s.id);
      for (final x in s.allSources.where((x) => !x.isBook)) {
        expect(Uri.parse(x.url).scheme, 'https', reason: x.url);
        if (!x.title.startsWith('OpenStreetMap')) expect(x.english, isNotNull, reason: '${s.id}: ${x.title}');
      }
    }
  });

  test('id điểm đến không trùng nhau, nhóm nào cũng có điểm', () {
    final ids = sights.map((s) => s.id).toList();
    expect(ids.toSet().length, ids.length);
    expect(sights.length, 49);
    for (final g in SightGroup.values) {
      expect(sights.where((s) => s.group == g).length, greaterThan(3), reason: g.name);
    }
  });

  test('xếp hạng có năm; giờ nên đến và cảnh báo đủ hai thứ tiếng, cùng số', () {
    List<String> numbers(String t) => RegExp(r'\d+').allMatches(t).map((m) => m[0]!).toList()..sort();
    for (final s in sights) {
      expect(s.heritage == null, s.listedIn == null, reason: s.id);
      if (s.listedIn case final y?) expect(y, inInclusiveRange(1990, 2026), reason: s.id);
      expect(s.english.bestTime == null, s.bestTime == null, reason: s.id);
      expect(s.english.notice == null, s.notice == null, reason: s.id);
      // Cảnh báo phải ghi rõ thời điểm, vì tình hình có thể đã đổi.
      if (s.notice case final n?) {
        expect(n, contains('2026'), reason: s.id);
        expect(s.english.notice, contains('2026'), reason: s.id);
      }
      for (final (vi, en) in [for (final (i, t) in s.tips.indexed) (t, s.english.tips[i])]) {
        expect(numbers(en), numbers(vi), reason: vi);
      }
    }
  });

  test('điểm đến có ghim: đúng nhóm Tham quan, đúng đảo', () {
    for (final s in sights) {
      final p = sightPoint(s);
      if (p == null) continue;
      expect(p.category, 'sight', reason: s.id);
      expect(p.needsBoat, s.group == SightGroup.smallIsland, reason: s.id);
      expect(MapConfig.onSmallIsland(p.position), s.group == SightGroup.smallIsland, reason: s.id);
    }
  });

  test('hộ chiếu vẫn sáu con dấu, điểm mới chưa có dấu', () {
    expect(passportSights.length, 6);
    expect(passportSights.map((s) => s.id).toSet(), stampIcons.keys.toSet());
    expect(passportLevels.last.$1, passportSights.length);
    Passport.instance.reload();
    expect(Passport.instance.stamp('sight_haidang'), isFalse);
    expect(Passport.instance.stamps, isEmpty);
  });

  test('hàng ở Trang chủ: đúng mã, hai điểm đầu có sẵn ảnh', () {
    for (final id in FeaturedSights.ids) {
      expect(sightById(id), isNotNull, reason: id);
    }
    // Hang Câu chờ chủ app chụp ảnh, có ảnh thì tự hiện ra.
    expect(FeaturedSights.ids.where((id) => !sightById(id)!.hasPhoto), ['sight_hangcau']);
    expect(FeaturedSights.ids.take(2).every((id) => sightById(id)!.hasPhoto), isTrue);
    expect(FeaturedSights.ids.toSet().length, FeaturedSights.ids.length);
  });

  test('gợi ý gần đây: có ghim thì xếp theo mét, chưa có ghim thì cùng nhóm', () {
    final tovo = nearbySights(sightById('sight_tovo')!);
    expect(tovo.first.$1.id, 'sight_chuaduc');
    expect(tovo.map((e) => e.$2!).toList(), orderedEquals([...tovo.map((e) => e.$2!)]..sort()));
    expect(tovo.any((e) => e.$1.group == SightGroup.smallIsland), isFalse);
    for (final s in sights) {
      final near = nearbySights(s);
      expect(near, isNotEmpty, reason: s.id);
      expect(near.any((e) => e.$1.id == s.id), isFalse);
      if (sightPoint(s) == null) {
        expect(near.every((e) => e.$2 == null && e.$1.group == s.group), isTrue, reason: s.id);
      }
    }
    expect(nearbySights(sightById('sight_daobe')!).first.$1.group, SightGroup.smallIsland);
  });

  test('admin ghim điểm chưa có vị trí: trang, tìm kiếm và bản đồ nhận ra cùng một nơi', () {
    final well = sightById('sight_xola')!;
    expect(needsPosition(well), isTrue);
    expect(needsPosition(sightById('sight_toi')!), isFalse);
    MapPoints.instance.debugSet({
      'sight_xola': {'name': well.name, 'category': 'sight', 'lat': 15.3712, 'lng': 109.113, 'description': ''},
    });
    expect(needsPosition(well), isFalse);
    final spot = allSpots.where((s) => s.id == 'sight_xola').single;
    expect([spot.sight?.id, spot.point?.id], ['sight_xola', 'sight_xola']);
    AppLanguage.useEnglish(true);
    expect(spot.point!.shownName, well.english.name);
  });

  test('tìm kiếm và trợ lý chat nhận ra tên gọi khác', () async {
    for (final (text, id) in [
      ('hải đăng', 'sight_haidang'),
      ('giếng vua', 'sight_xola'),
      ('xương cá ông', 'sight_langtan'),
      ('mu cu', 'sight_mucu'),
      ('phạm quang ảnh', 'sight_phamquanganh'),
      ('bích họa', 'sight_bichhoa'),
    ]) {
      expect(searchSpots(text).first.sight?.id, id, reason: text);
      final answer = await ChatService().getResponse(text);
      expect(answer.route, '/sight/$id', reason: text);
      expect(answer.text, contains(sightById(id)!.intro));
    }
    // Hỏi tàu vẫn ra lịch tàu, hỏi chuyện mộ gió vẫn ra câu chuyện.
    expect(ChatService.findEntry('giờ tàu ra đảo')?.route, '/booking?seg=tau');
    expect(ChatService.findEntry('mộ gió là gì')?.route, '/listen/story_hoangsa');
    AppLanguage.useEnglish(true);
    expect(ChatService.findEntry('where is the lighthouse')?.sightId, 'sight_haidang');
  });

  testWidgets('danh sách: lọc theo nhóm, nơi chưa có ảnh hiện một dòng', (tester) async {
    tester.view.physicalSize = const Size(390, 9000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(const SightListScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Tất cả (49)'), findsOneWidget);
    expect(find.byType(SightCard), findsNWidgets(sights.where((s) => s.hasPhoto).length));
    for (final s in sights) {
      // "Đảo Bé" vừa là tên nhóm vừa là tên điểm.
      expect(find.text(s.name), s.id == 'sight_daobe' ? findsNWidgets(2) : findsOneWidget, reason: s.id);
    }
    final count = sights.where((s) => s.group == SightGroup.temple).length;
    await tester.ensureVisible(find.text('Đình, chùa, lăng ($count)'));
    await tester.tap(find.text('Đình, chùa, lăng ($count)'));
    await tester.pumpAndSettle();
    expect(find.text('Dinh Tam Tòa'), findsOneWidget);
    expect(find.text('Hòn Mù Cu'), findsNothing);
    await tester.tap(find.text('Dinh Tam Tòa'));
    await tester.pumpAndSettle();
    expect(find.text(sightById('sight_tamtoa')!.intro), findsOneWidget);
    expect(find.text('Di tích cấp tỉnh · 2006'), findsOneWidget);
    expect(find.textContaining('Vị trí chính xác đang được xác minh'), findsOneWidget);
    expect(find.text('Xem trên bản đồ'), findsNothing);
  });

  testWidgets('trang Giếng Tiền: cảnh báo đứng trước phần giới thiệu, có đường sang bản đồ', (tester) async {
    tester.view.physicalSize = const Size(390, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final s = sightById('sight_giengtien')!;
    await tester.pumpWidget(_app(const SightDetailScreen(id: 'sight_giengtien')));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text(s.notice!)).dy, lessThan(tester.getTopLeft(find.text(s.intro)).dy));
    expect(find.text('Điểm gần đây'), findsOneWidget);
    expect(find.text('Khoảng cách tính theo đường chim bay'), findsOneWidget);
    expect(find.textContaining(RegExp(r'^\d+ m · ')), findsWidgets);
    await tester.tap(find.text('Xem trên bản đồ'));
    await tester.pumpAndSettle();
    expect(find.text('trang bản đồ'), findsOneWidget);
  });
}
