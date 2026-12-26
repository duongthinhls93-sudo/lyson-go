import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lyson_go/core/services/offline/offline_card.dart';
import 'package:lyson_go/core/services/offline/offline_pack.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/features/listen/data/audio_guides.dart';

Widget _host(OfflinePack pack, {double scale = 1}) => MaterialApp(
      theme: AppTheme.light,
      builder: (context, c) =>
          MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: c!),
      home: Scaffold(body: ListView(children: [OfflineCard(pack: pack)])),
    );

void main() {
  testWidgets('tải, đứt mạng, tải tiếp, xong', (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var left = 7900000;
    late void Function(int) progress;
    late Completer<bool> result;
    final pack = OfflinePack(
      supported: () => true,
      missing: (voice) async => voice == 'male' ? 5000000 : left,
      fetch: (voice, p) {
        expect(voice, 'female');
        progress = p;
        return (result = Completer()).future;
      },
    );
    await tester.pumpWidget(_host(pack, scale: 1.5));
    await tester.pump();
    expect(find.textContaining('khoảng 7,9 MB'), findsOneWidget);
    expect(find.textContaining('thuyết minh giọng nữ'), findsOneWidget);

    await tester.tap(find.text('Tải về máy'));
    await tester.pump();
    progress(3000000);
    await tester.pump();
    expect(find.text('Đã tải 3,0/7,9 MB'), findsOneWidget);
    expect(find.byType(OutlinedButton), findsNothing, reason: 'đang tải thì không bấm thêm được');

    left = 4900000;
    result.complete(false);
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('còn 4,9 MB'), findsOneWidget);

    await tester.tap(find.text('Tải tiếp'));
    await tester.pump();
    left = 0;
    result.complete(true);
    await tester.pump();
    await tester.pump();
    expect(find.text('Đã sẵn sàng khi mất mạng'), findsOneWidget);
    expect(find.byType(OutlinedButton), findsNothing);

    // Đổi giọng: bài của giọng mới chưa có trên máy.
    addTearDown(() => GuideVoice.chosen.value = GuideVoice.female);
    GuideVoice.chosen.value = GuideVoice.male;
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('thuyết minh giọng nam, ảnh và bản đồ đảo về máy, khoảng 5,0 MB'), findsOneWidget);
    GuideVoice.chosen.value = GuideVoice.female;
    await tester.pump();
    await tester.pump();
    expect(find.text('Đã sẵn sàng khi mất mạng'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('không hỗ trợ thì không hiện thẻ', (tester) async {
    for (final pack in [
      OfflinePack(supported: () => false),
      OfflinePack(supported: () => true, missing: (_) async => -1),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_host(pack));
      await tester.pump();
      expect(find.text('Dùng khi mất mạng'), findsNothing);
    }
  });
}
