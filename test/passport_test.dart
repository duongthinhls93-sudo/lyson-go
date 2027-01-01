import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lyson_go/core/data/app_address.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/features/listen/data/stories.dart';
import 'package:lyson_go/features/passport/data/keepsake.dart';
import 'package:lyson_go/features/passport/data/passport.dart';
import 'package:lyson_go/features/passport/screens/keepsake_screen.dart';
import 'package:lyson_go/features/passport/screens/passport_screen.dart';
import 'package:lyson_go/features/sights/data/sights.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lyson_go/core/services/storage_service.dart';

final _day = DateTime(2026, 12, 22);
List<String> _earned() => [for (final t in Passport.instance.earnedTitles) t.name];

Future<void> _font(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    loader.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
  }
  await loader.load();
}

void main() {
  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
    await StorageService.remove('passport_v1');
    await StorageService.remove('stories_heard_v1');
    await StorageService.remove('keepsake_name');
    Passport.instance.reload();
  });

  test('danh hiệu: đạt đúng lúc, báo một lần, nhớ sau khi mở lại', () async {
    final p = Passport.instance;
    String? go(int i) => p.titleGainedBy(() => p.stamp(sights[i].id, at: _day));
    expect([go(0), go(1), go(2), go(3)], [null, null, 'Người khám phá', null]);
    p.hear('sight_tovo');
    p.hear('khong_co');
    expect(p.heard, {'sight_tovo'});
    expect(p.storiesHeard, 0, reason: 'danh hiệu chỉ tính câu chuyện của đảo');
    String? hear(int i) => p.titleGainedBy(() => p.hear(stories[i].id));
    expect([hear(0), hear(0), hear(1), hear(2)], [null, null, null, 'Sứ giả biển đảo']);
    expect(_earned(), ['Người khám phá', 'Sứ giả biển đảo']);
    expect(go(4), isNull);
    expect(go(5), 'Đại sứ Lý Sơn');
    expect(_earned(), [for (final t in passportTitles) t.name]);
    await pumpEventQueue();
    p.reload();
    expect(_earned(), hasLength(passportTitles.length));
  });

  test('chỉ nghe ở nhà thì chưa có danh hiệu nào', () {
    for (final s in stories) {
      Passport.instance.hear(s.id);
    }
    expect(_earned(), isEmpty);
    final sage = passportTitles.firstWhere((t) => t.name == 'Sứ giả biển đảo');
    expect(sage.progress(Passport.instance), (3, 6));
  });

  test('ngày đi ghi gọn', () {
    expect(visitDates([_day, _day]), '22/12/2026');
    expect(visitDates([DateTime(2026, 12, 24), _day]), '22/12 – 24/12/2026');
    expect(visitDates([DateTime(2027, 1, 2), _day]), '22/12/2026 – 2/1/2027');
  });

  testWidgets('vẽ được ảnh và chứng nhận đúng khổ', (tester) async {
    await tester.runAsync(() async {
      await _font(AppTheme.fontFamily, [
        for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) 'assets/fonts/BeVietnamPro-$w.ttf'
      ]);
      await _font(AppTheme.displayFamily, ['assets/fonts/LySonSerif-Bold.ttf']);
      // Đặt KEEPSAKE_OUT để lưu ảnh ra xem.
      final out = Platform.environment['KEEPSAKE_OUT'];
      final photo = File(sights.first.photos.first.asset).readAsBytesSync();
      for (final kind in KeepsakeKind.values) {
        for (final (n, name) in [
          (kind.need, ''),
          (4, 'Nguyễn Thị Thu Hương'),
          (6, 'Công Tằng Tôn Nữ Nguyễn Hoàng Phương Khánh'),
        ]) {
          final png = await drawKeepsake(
            kind: kind,
            stamps: {for (final (i, s) in sights.take(n).indexed) s.id: _day.add(Duration(days: i))},
            name: name,
            title: n < 3 ? null : 'Nhà thám hiểm',
            photo: kind == KeepsakeKind.photo ? photo : null,
            credit: kind == KeepsakeKind.photo ? creditsAddress : null,
          );
          final image = (await (await ui.instantiateImageCodec(png)).getNextFrame()).image;
          expect(Size(image.width.toDouble(), image.height.toDouble()), keepsakeSize);
          if (out != null) File('$out/${kind.name}_$n.png').writeAsBytesSync(png);
        }
      }
    });
  });

  group('màn hình', () {
    late List<({KeepsakeKind kind, String name, String? credit})> drawn;
    setUp(() {
      drawn = [];
      final pixel = File('assets/images/sights/tovo_thumb.webp').readAsBytesSync();
      KeepsakeScreen.draw = ({required kind, required stamps, name = '', title, photo, credit}) async {
        drawn.add((kind: kind, name: name, credit: credit));
        return pixel;
      };
      addTearDown(() => KeepsakeScreen.draw = drawKeepsake);
    });

    Future<void> open(WidgetTester tester, Widget screen, {double scale = 1}) async {
      tester.view.physicalSize = const Size(320, 5000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light,
        builder: (context, c) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
          child: c!,
        ),
        home: screen,
      ));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump(const Duration(milliseconds: 600));
    }

    testWidgets('chưa đủ con dấu thì khoá và ghi còn thiếu', (tester) async {
      Passport.instance.stamp('sight_tovo', at: _day);
      await open(tester, const PassportScreen());
      expect(find.text('Cần thêm 2 con dấu'), findsOneWidget);
      expect(find.text('1/3'), findsOneWidget);
      await open(tester, const KeepsakeScreen(kind: KeepsakeKind.certificate));
      expect(find.text('Cần 3 con dấu để tạo chứng nhận khám phá'), findsOneWidget);
      expect(drawn, isEmpty);
    });

    testWidgets('đổi tên và ảnh nền thì vẽ lại, ảnh cần ghi tác giả thì có lối tới trang nguồn', (tester) async {
      Passport.instance.stamp('sight_toi', at: _day);
      final photos = sightById('sight_toi')!.photos;
      await open(tester, const KeepsakeScreen(kind: KeepsakeKind.photo));
      expect(drawn.last.credit, photos[0].license == publicDomain ? isNull : creditsAddress);
      await tester.enterText(find.byType(TextField), 'An');
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget, reason: 'không để ảnh còn tên cũ');
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      expect(drawn.last.name, 'An');
      await tester.tap(find.bySemanticsLabel(RegExp('Ảnh đảo số 2')));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      expect(drawn.last.credit, photos[1].license == publicDomain ? isNull : creditsAddress);
      expect({photos[0].license == publicDomain, photos[1].license == publicDomain}, {true, false}, reason: 'hai ảnh thử phải khác loại');
      expect(StorageService.getString('keepsake_name'), 'An');
    });

    for (final scale in [1.0, 1.5]) {
      for (final kind in KeepsakeKind.values) {
        testWidgets('${kind.label} không tràn, chữ ${scale}x', (tester) async {
          for (final s in sights) {
            Passport.instance.stamp(s.id, at: _day);
          }
          await open(tester, KeepsakeScreen(kind: kind), scale: scale);
          expect(tester.takeException(), isNull);
          await open(tester, const PassportScreen(), scale: scale);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
