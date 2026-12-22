import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/features/listen/data/audio_guides.dart';
import 'package:lyson_go/features/listen/screens/listen_list_screen.dart';
import 'package:lyson_go/features/listen/screens/listen_screen.dart';
import 'package:lyson_go/features/listen/services/guide_audio.dart';
import 'package:lyson_go/features/listen/widgets/scan_frame.dart';
import 'package:lyson_go/features/sights/data/sights.dart';
import 'package:go_router/go_router.dart';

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
    expect(audioGuides.map((g) => g.sightId), scripts.keys);
    for (final g in audioGuides) {
      expect(sightById(g.sightId), isNotNull, reason: g.sightId);
      expect(sightById(g.sightId)!.sources, isNotEmpty);
      for (final v in GuideVoice.values) {
        expect(File(g.assetFor(v)).lengthSync(), greaterThan(100000), reason: g.assetFor(v));
        expect(g.durationFor(v).inSeconds, inInclusiveRange(20, 120));
      }
      expect(g.transcript, scripts[g.sightId]);
    }
  });

  test('mã QR: nhận mã của app, từ chối mã lạ', () {
    // Địa chỉ đã in ra bảng: nếu dòng này hỏng thì các bảng đã in sẽ hỏng theo.
    expect(listenUrl('sight_tovo'), 'https://duongthinhls93-sudo.github.io/lyson-go/#/listen/sight_tovo');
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
      listenUrl('khong_co'),
      '${listenBaseUrl}../admin',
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
      await tester.tap(find.text('Nhanh'));
      await tester.pump();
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
      await tester.tap(find.text('Giọng nam'));
      await tester.pumpAndSettle();
      expect(players[1].calls, isEmpty, reason: 'chưa bấm nghe thì không tự phát');
      await tester.tap(find.text('Nhanh'));
      await tester.tap(find.byTooltip('Nghe'));
      await tester.pump();
      await tester.tap(find.text('Giọng nữ'));
      await tester.pumpAndSettle();
      expect(players[1].calls, ['speed 1.25', 'play', 'pause']);
      expect(players[2].calls, ['speed 1.25', 'play']);
      await tester.tap(find.text('Giọng nam'));
      await tester.pumpAndSettle();
      expect(opened, [
        for (final v in ['female', 'male', 'female', 'male']) 'assets/audio/sight_tovo_$v.mp3',
      ]);
      expect(GuideVoice.chosen.value, GuideVoice.male);
      expect(tester.takeException(), isNull);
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

    testWidgets('mã của điểm chưa có bài nghe thì báo rõ', (tester) async {
      await tester.pumpWidget(_app('/listen/sight_hangcau'));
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
      expect(find.text('Quét mã để nghe'), findsOneWidget);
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

    for (final path in ['/listen', '/listen/sight_toi']) {
      for (final scale in [1.0, 1.5]) {
        testWidgets('$path không tràn trên máy rộng 320, chữ ${scale}x', (tester) async {
          tester.view.physicalSize = const Size(320, 4000);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(_app(path, scale: scale));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
