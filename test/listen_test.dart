import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/features/listen/data/guide_texts.dart';
import 'package:lyson_go/features/listen/data/audio_guides.dart';
import 'package:lyson_go/features/listen/data/stories.dart';
import 'package:lyson_go/features/listen/screens/listen_list_screen.dart';
import 'package:lyson_go/features/listen/screens/listen_screen.dart';
import 'package:lyson_go/features/listen/services/guide_audio.dart';
import 'package:lyson_go/features/listen/widgets/scan_frame.dart';
import 'package:lyson_go/features/passport/data/passport.dart';
import 'package:lyson_go/features/sights/data/sights.dart';
import 'package:go_router/go_router.dart';

import 'sight_names.dart';

class _FakeAudio extends GuideAudio {
  final calls = <String>[];
  bool fail = false;
  @override
  void play() {
    calls.add('play');
    state.value = state.value.copyWith(status: fail ? GuideStatus.error : GuideStatus.playing);
  }

  @override
  void pause() {
    calls.add('pause');
    state.value = state.value.copyWith(status: GuideStatus.paused);
  }

  @override
  void seek(Duration to) {
    calls.add('seek ${to.inSeconds}');
    state.value = state.value.copyWith(position: to);
  }

  @override
  void setSpeed(double speed) => calls.add('speed $speed');
}

/// Mở một trong hai nút chọn dưới trình phát rồi bấm một dòng.
Future<void> _pick(WidgetTester t, String menu, String item) async {
  await t.tap(find.byTooltip(menu));
  await t.pumpAndSettle();
  await t.tap(find.ancestor(of: find.text(item), matching: find.byWidgetPredicate((w) => w is PopupMenuItem)).last);
  await t.pumpAndSettle();
}

Widget _app(String start, {double scale = 1, bool fromApp = true}) => MaterialApp.router(
      theme: AppTheme.light,
      builder: (context, c) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
        child: c!,
      ),
      routerConfig: GoRouter(initialLocation: start, routes: [
        GoRoute(path: '/listen', builder: (_, __) => const ListenListScreen()),
        GoRoute(
            path: '/listen/:id', builder: (_, s) => ListenScreen(sightId: s.pathParameters['id']!, fromApp: fromApp)),
      ]),
    );

void main() {
  test('mỗi bài nghe có điểm đến, file âm thanh và lời đọc khớp nguồn', () {
    final scripts = jsonDecode(File('tools/audio/scripts.json').readAsStringSync()) as Map<String, dynamic>;
    final english = jsonDecode(File('tools/audio/scripts_en.json').readAsStringSync()) as Map<String, dynamic>;
    expect(audioGuides.map((g) => g.sightId), scripts.keys);
    expect(audioGuides.map((g) => g.sightId), [for (final s in sights) s.id, for (final s in stories) s.id],
        reason: 'điểm nào cũng có bài nghe');
    expect(english.keys, scripts.keys);
    for (final g in audioGuides) {
      final sources = sightById(g.sightId)?.sources ?? storyById(g.sightId)?.sources;
      expect(sources, isNotEmpty, reason: g.sightId);
      for (final v in GuideVoice.values) {
        expect(File(g.assetFor(v)).lengthSync(), greaterThan(100000), reason: g.assetFor(v));
        expect(g.durationFor(v).inSeconds, inInclusiveRange(20, 120));
      }
      expect(g.transcript, scripts[g.sightId]);
      final en = english[g.sightId] as Map<String, dynamic>;
      expect([g.english.title, g.english.sub, g.englishTranscript], [en['title'], en['sub'], en['text']]);
      expect(g.englishTranscript.length, g.transcript.length, reason: 'bản dịch phải đủ đoạn: ${g.sightId}');
    }
  });

  test('mỗi câu chuyện có bài nghe, ảnh và điểm đến có thật', () {
    for (final s in stories) {
      expect(audioGuideFor(s.id), isNotNull, reason: s.id);
      expect(sightById(s.id), isNull, reason: 'mã chuyện không được trùng mã điểm');
      if (s.photoOf != null) expect(File(s.photo!.asset).existsSync(), isTrue);
      for (final id in s.places) {
        expect(sightById(id), isNotNull, reason: id);
      }
      for (final x in s.sources) {
        if (!x.isBook) expect(Uri.parse(x.url).scheme, 'https');
      }
    }
  });

  test('mã QR: nhận mã của app, từ chối mã lạ', () {
    // Địa chỉ đã in ra bảng: nếu dòng này hỏng thì các bảng đã in sẽ hỏng theo.
    expect(listenUrl('sight_tovo'), 'https://lyson-go.web.app/#/listen/sight_tovo');
    // Mã đã in trước khi đổi địa chỉ vẫn quét được.
    expect(sightIdFromQr('https://duongthinhls93-sudo.github.io/lyson-go/#/listen/sight_tovo'), 'sight_tovo');
    for (final g in audioGuides) {
      expect(sightIdFromQr(listenUrl(g.sightId)), g.sightId);
    }
    expect(sightIdFromQr(' ${listenUrl('sight_tovo')}/?a=1 '), 'sight_tovo');
    for (final bad in [
      null,
      '',
      'xin chào',
      'sight_tovo',
      'https://example.com/lyson-go/#/listen/sight_tovo',
      'https://duongthinhls93-sudo.github.io.example.com/lyson-go/#/listen/sight_tovo',
      'https://duongthinhls93-sudo.github.io/lyson-go/#/admin',
      'https://lyson-go.web.app.example.com/#/listen/sight_tovo',
      'https://lyson-go.web.app/#/admin',
      listenUrl('khong_co'),
      '$listenBaseUrl../admin',
    ]) {
      expect(sightIdFromQr(bad), isNull, reason: '$bad');
    }
  });

  group('trang nghe', () {
    late _FakeAudio audio;
    setUp(() => GuideAudio.create = (_, __) => audio = _FakeAudio());

    testWidgets('nghe, dừng, tua, đổi tốc độ', (tester) async {
      tester.view.physicalSize = const Size(390, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app('/listen/sight_tovo'));
      await tester.pumpAndSettle();
      expect(audio.calls, isEmpty, reason: 'không tự phát');
      await tester.tap(find.byTooltip('Nghe'));
      await tester.pump();
      await tester.tap(find.byTooltip('Tới 10 giây'));
      await tester.pump();
      await tester.tap(find.byTooltip('Lùi 10 giây'));
      await tester.pump();
      await tester.tap(find.byTooltip('Lùi 10 giây'));
      await tester.pump();
      await _pick(tester, 'Đổi tốc độ đọc', '1,25× · Nhanh');
      expect(find.text('1,25×'), findsOneWidget, reason: 'nút ghi tốc độ đang dùng');
      await tester.tap(find.byTooltip('Tạm dừng'));
      await tester.pump();
      expect(audio.calls, ['play', 'seek 10', 'seek 0', 'seek 0', 'speed 1.25', 'pause']);
    });

    testWidgets('đổi giọng: nghe tiếp bằng file mới, giữ tốc độ, nhớ lựa chọn', (tester) async {
      final opened = <String>[];
      final players = <_FakeAudio>[];
      GuideAudio.create = (asset, _) {
        opened.add(asset);
        players.add(_FakeAudio());
        return players.last;
      };
      addTearDown(() => GuideVoice.chosen.value = GuideVoice.female);
      tester.view.physicalSize = const Size(390, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app('/listen/sight_tovo'));
      await tester.pumpAndSettle();
      await _pick(tester, 'Đổi giọng đọc', 'Giọng nam');
      expect(players[1].calls, isEmpty, reason: 'chưa bấm nghe thì không tự phát');
      await _pick(tester, 'Đổi tốc độ đọc', '1,25× · Nhanh');
      await tester.tap(find.byTooltip('Nghe'));
      await tester.pump();
      await _pick(tester, 'Đổi giọng đọc', 'Giọng nữ');
      expect(players[1].calls, ['speed 1.25', 'play', 'pause']);
      expect(players[2].calls, ['speed 1.25', 'play']);
      await _pick(tester, 'Đổi giọng đọc', 'Giọng nam');
      expect(opened, [
        for (final v in ['female', 'male', 'female', 'male']) 'assets/audio/sight_tovo_$v.mp3',
      ]);
      expect(GuideVoice.chosen.value, GuideVoice.male);
      expect(tester.takeException(), isNull);
    });

    testWidgets('chọn English: cả trang nghe và danh sách sang tiếng Anh', (tester) async {
      final opened = <(String, String)>[];
      GuideAudio.create = (asset, title) {
        opened.add((asset, title));
        return _FakeAudio();
      };
      addTearDown(() => GuideVoice.chosen.value = GuideVoice.female);
      tester.view.physicalSize = const Size(390, 9000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app('/listen/story_nuilua'));
      await tester.pumpAndSettle();
      await _pick(tester, 'Đổi giọng đọc', 'English');
      expect(opened.last, ('assets/audio/story_nuilua_english.mp3', 'An Island Born of Fire'));
      expect(find.text(audioGuideFor('story_nuilua')!.englishTranscript.last), findsOneWidget);
      expect(find.byTooltip('Play'), findsOneWidget);
      expect(find.textContaining('This is a computer voice'), findsOneWidget);
      expect(find.textContaining('Apache'), findsNothing, reason: 'giấy phép nằm ở trang /credits');
      // Không sót chữ Việt nào ngoài tên riêng, tên nguồn và nút đổi giọng.
      const keep = ['Lý Sơn', 'LÝ SƠN', 'Đảo Bé', 'Hoàng Sa', 'Thới Lới', 'Tò Vò', 'Giếng Tiền', 'Hòn Sỏi', 'Hòn Tai', 'Hòn Vung', 'Giọng', 'tò vò'];
      final viet = RegExp('[àáảãạăằắẳẵặâầấẩẫậèéẻẽẹêềếểễệìíỉĩịòóỏõọôồốổỗộơờớởỡợùúủũụưừứửữựỳýỷỹỵđ]', caseSensitive: false);
      Iterable<String> left() => tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data ?? '')
          .where((t) => viet.hasMatch(t) && !keep.any(t.contains));
      expect(left(), isEmpty);
      await tester.ensureVisible(find.text('More guides'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('More guides'));
      await tester.pumpAndSettle();
      expect(find.text('The Sailors of Hoàng Sa'), findsOneWidget);
      expect(
          left()
              .where((t) => t != 'Tiếng Việt' && !audioGuides.any((g) => t.contains(g.english.title)))
              .where((t) => viet.hasMatch(t.replaceAll(RegExp('$sightNames|Đảo Bé'), ''))),
          isEmpty);
      await tester.tap(find.text('Tiếng Việt'));
      await tester.pumpAndSettle();
      expect(find.text('Những người lính Hoàng Sa'), findsOneWidget);
      expect(GuideVoice.chosen.value, GuideVoice.female);
    });

    testWidgets('không phát được thì báo rõ và cho bấm lại', (tester) async {
      tester.view.physicalSize = const Size(390, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app('/listen/sight_tovo'));
      await tester.pumpAndSettle();
      audio.fail = true;
      await tester.tap(find.byTooltip('Nghe'));
      await tester.pump();
      expect(find.textContaining('Chưa phát được'), findsOneWidget);
      audio.fail = false;
      await tester.tap(find.byTooltip('Nghe'));
      await tester.pump();
      expect(find.textContaining('Chưa phát được'), findsNothing);
    });

    testWidgets('danh sách: xếp theo nhóm, lọc được, ghi bài đã nghe, có cảnh báo của điểm', (tester) async {
      tester.view.physicalSize = const Size(390, 9000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      addTearDown(() => Passport.instance.replace(stamps: {}, heard: {}));
      await tester.pumpWidget(_app('/listen'));
      await tester.pumpAndSettle();
      expect(find.text('Tất cả (${sights.length + stories.length})'), findsOneWidget);
      for (final s in sights) {
        expect(find.text(s.name), findsWidgets, reason: s.name);
      }
      Future<void> pick(String chip) async {
        await tester.ensureVisible(find.textContaining(chip));
        await tester.pumpAndSettle();
        await tester.tap(find.textContaining(chip));
        await tester.pumpAndSettle();
      }

      await pick('Dấu tích Hoàng Sa (');
      expect(find.text('Âm Linh Tự và mộ lính Hoàng Sa'), findsOneWidget);
      expect(find.text('Cổng Tò Vò'), findsNothing);
      await pick('Tất cả (');
      expect(find.textContaining('đã nghe'), findsNothing);
      await tester.tap(find.text('Giếng Tiền'));
      await tester.pumpAndSettle();
      expect(find.text(sightById('sight_giengtien')!.notice!), findsOneWidget, reason: 'lời đọc dặn xem thông báo trong app');
      await tester.tap(find.byTooltip('Nghe'));
      audio.state.value = audio.state.value.copyWith(status: GuideStatus.ended);
      await tester.pump();
      await tester.tap(find.byTooltip('Quay lại'));
      await tester.pumpAndSettle();
      expect(find.textContaining('đã nghe'), findsOneWidget);
    });

    testWidgets('câu chuyện: mở từ danh sách, có trình phát, nguồn và lối tới điểm', (tester) async {
      tester.view.physicalSize = const Size(390, 9000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app('/listen'));
      await tester.pumpAndSettle();
      expect(find.text('Câu chuyện của đảo'), findsOneWidget);
      await tester.tap(find.text('Hòn đảo sinh ra từ lửa'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Nghe'), findsOneWidget);
      expect(find.text('Lời kể'), findsOneWidget);
      expect(find.text('Xem Cổng Tò Vò'), findsOneWidget);
      expect(find.textContaining('Địa chí huyện Lý Sơn'), findsNothing);
      expect(find.text('Nguồn ảnh và thông tin'), findsOneWidget);
      expect(find.text('Xem ảnh, lưu ý và nguồn thông tin'), findsNothing);
      await tester.tap(find.byTooltip('Nghe'));
      await tester.pump();
      expect(Passport.instance.heard, isEmpty, reason: 'mới nghe dở');
      audio.state.value = audio.state.value.copyWith(status: GuideStatus.ended);
      await tester.pump();
      expect(Passport.instance.heard, {'story_nuilua'});
    });

    testWidgets('mã của điểm chưa có bài nghe thì báo rõ', (tester) async {
      await tester.pumpWidget(_app('/listen/sight_khongco'));
      await tester.pumpAndSettle();
      expect(find.text('Điểm này chưa có bài nghe'), findsOneWidget);
    });

    testWidgets('mở từ ngoài app: không có trình phát, chỉ mời quét trong app', (tester) async {
      var created = 0;
      GuideAudio.create = (_, __) {
        created++;
        return _FakeAudio();
      };
      tester.view.physicalSize = const Size(320, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app('/listen/sight_tovo', scale: 1.5, fromApp: false));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.textContaining('Quét mã để nghe'), findsOneWidget);
      expect(find.byTooltip('Nghe'), findsNothing);
      expect(created, 0);
    });

    testWidgets('khung quét vừa mọi cỡ màn hình', (tester) async {
      for (final size in const [Size(320, 300), Size(390, 640), Size(800, 360)]) {
        await tester
            .pumpWidget(MaterialApp(home: Center(child: SizedBox.fromSize(size: size, child: const ScanFrame()))));
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
        expect(ScanFrame.sizeFor(size), lessThanOrEqualTo(size.shortestSide));
      }
    });

    for (final path in ['/listen', '/listen/sight_toi', '/listen/story_nuilua', '/listen/story_hoangsa']) {
      for (final scale in [1.0, 1.5]) {
        testWidgets('$path không tràn trên máy rộng 320, chữ ${scale}x', (tester) async {
          tester.view.physicalSize = const Size(320, 4000);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(_app(path, scale: scale));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          GuideVoice.chosen.value = GuideVoice.english;
          addTearDown(() => GuideVoice.chosen.value = GuideVoice.female);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
