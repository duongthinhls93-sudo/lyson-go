// Ba trang làm theo ảnh mẫu: Thuyết minh, Cá nhân, Chuyến đi.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lyson_go/core/services/favorites.dart';
import 'package:lyson_go/core/services/language.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/core/widgets/favorite_button.dart';
import 'package:lyson_go/core/widgets/line_tabs.dart';
import 'package:lyson_go/features/account/screens/account_screen.dart';
import 'package:lyson_go/features/account/widgets/collection.dart';
import 'package:lyson_go/features/booking/data/ferry_service.dart';
import 'package:lyson_go/features/itinerary/screens/itinerary_screen.dart';
import 'package:lyson_go/features/listen/data/audio_guides.dart';
import 'package:lyson_go/features/listen/data/guide_waves.g.dart';
import 'package:lyson_go/features/listen/screens/listen_screen.dart';
import 'package:lyson_go/features/listen/services/guide_audio.dart';
import 'package:lyson_go/features/listen/widgets/wave_seek.dart';
import 'package:lyson_go/features/passport/data/passport.dart';
import 'package:lyson_go/features/sights/data/sights.dart';
import 'package:lyson_go/features/trip/data/planner.dart';
import 'package:lyson_go/features/trip/data/trip_plan.dart';
import 'package:lyson_go/features/trip/data/trip_status.dart';
import 'package:lyson_go/features/trip/screens/trip_screen.dart';
import 'package:lyson_go/features/trip/widgets/day_timeline.dart';
import 'package:lyson_go/features/trip/widgets/trip_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAudio extends GuideAudio {
  final seeks = <int>[];
  @override
  void play() {}
  @override
  void pause() {}
  @override
  void seek(Duration to) {
    seeks.add(to.inSeconds);
    state.value = state.value.copyWith(position: to);
  }

  @override
  void setSpeed(double speed) {}
}

const _am = FerryLeg(depart: '08:00', arrive: '08:45', boat: 'Tàu mẫu', price: '180.000đ');
const _pm = FerryLeg(depart: '15:00', arrive: '15:45', boat: 'Tàu mẫu', price: '180.000đ');
final _now = DateTime(2026, 12, 23, 17);

FerrySchedule _schedule({int seats = 90, List<String> days = const ['2026-12-24', '2026-12-25']}) => FerrySchedule.fromJson({
      'sea_status': {'level': 'ok'},
      'days': [
        for (final d in days)
          {
            'date': d, 'display': d, 'suspended': false, //
            'ferries': [
              for (final (from, to) in [('Sa Kỳ', 'Lý Sơn'), ('Lý Sơn', 'Sa Kỳ')])
                for (final t in ['08:00', '15:00'])
                  {'depart': t, 'arrive': '${t.substring(0, 3)}45', 'from': from, 'to': to, 'boat': 'Tàu mẫu', 'price': '180.000đ', 'seats': seats},
            ],
          },
      ],
    });

TripPlan _plan({int days = 2, FerryLeg? out = _am, FerryLeg? back = _pm, int people = 2}) =>
    TripPlan(start: DateTime(2026, 12, 24), days: days, people: people, out: out, back: back);

Future<GoRouter> _show(WidgetTester t, Widget page, {Size size = const Size(390, 5000), double scale = 1}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, __) => Scaffold(body: page)),
    for (final p in ['/trip/ferries', '/trip/edit', '/trip/share', '/trip/money', '/passport', '/saved', '/settings', '/alerts'])
      GoRoute(path: p, builder: (_, __) => Text('trang $p')),
    GoRoute(path: '/sight/:id', builder: (_, s) => Text('trang ${s.pathParameters['id']}')),
  ]);
  await t.pumpWidget(MaterialApp.router(
    key: UniqueKey(),
    theme: AppTheme.light,
    routerConfig: router,
    builder: (c, child) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
  ));
  await t.pump(const Duration(milliseconds: 300));
  return router;
}

void main() {
  setUpAll(() async {
    for (final (family, prefix) in [(AppTheme.fontFamily, 'BeVietnamPro'), ('LySonSerif', 'LySonSerif')]) {
      final loader = FontLoader(family);
      for (final f in Directory('assets/fonts').listSync().whereType<File>()) {
        if (f.path.split('/').last.startsWith(prefix) && f.path.endsWith('.ttf')) loader.addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
      }
      await loader.load();
    }
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
    AppLanguage.useEnglish(false);
    TripStore.instance.clear();
    Passport.instance.replace(stamps: {}, heard: {});
  });
  tearDown(() => AppLanguage.useEnglish(false));

  group('Thuyết minh', () {
    test('bài nào cũng có hình sóng riêng, đo từ đúng file', () {
      final files = {for (final g in audioGuides) for (final v in GuideVoice.values) g.assetFor(v).split('/').last.split('.').first};
      expect(guideWaves.keys.toSet(), files);
      for (final g in audioGuides) {
        final bars = WaveSeek.barsOf(g.assetFor(GuideVoice.female));
        expect(bars.length, 70);
        expect(bars.every((b) => b >= 0 && b <= 1), isTrue);
        expect(bars.toSet().length, greaterThan(4), reason: 'sóng phẳng lì là đo hỏng: ${g.sightId}');
      }
      expect(WaveSeek.barsOf('assets/audio/bai_moi_female.mp3'), List.filled(70, 0.3));
    });

    testWidgets('chạm vào giữa hình sóng thì tua tới giữa bài', (t) async {
      late _FakeAudio audio;
      final original = GuideAudio.create;
      GuideAudio.create = (_, __) => audio = _FakeAudio();
      addTearDown(() => GuideAudio.create = original);
      await _show(t, ListenScreen(sightId: 'sight_tovo', fromApp: true), size: const Size(390, 844));
      final total = audioGuideFor('sight_tovo')!.durationFor(GuideVoice.chosen.value).inSeconds;
      await t.tapAt(t.getCenter(find.byType(WaveSeek)));
      await t.pump();
      expect(audio.seeks.last, closeTo(total / 2, 2));
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('nút nghe nằm trong màn hình đầu, không phải cuộn', (t) async {
      final original = GuideAudio.create;
      GuideAudio.create = (_, __) => _FakeAudio();
      addTearDown(() => GuideAudio.create = original);
      for (final (size, scale) in [(const Size(390, 760), 1.0), (const Size(360, 640), 1.0), (const Size(320, 568), 1.0), (const Size(390, 760), 1.3)]) {
        // Giếng Tiền có lời báo an toàn, tên hai dòng là bài dài chữ nhất.
        for (final id in ['sight_tovo', 'sight_giengtien', 'sight_amlinhtu']) {
          await _show(t, ListenScreen(sightId: id, fromApp: true), size: size, scale: scale);
          expect(t.getRect(find.byTooltip('Nghe')).bottom, lessThanOrEqualTo(size.height), reason: '$id $size $scale');
          expect(t.takeException(), isNull);
        }
      }
      // Mở từ mã QR: nút quét cũng phải thấy ngay trên máy cỡ thường.
      for (final id in ['sight_tovo', 'sight_giengtien']) {
        await _show(t, ListenScreen(sightId: id, fromApp: false), size: const Size(390, 780));
        expect(t.getRect(find.textContaining('Quét mã để nghe')).bottom, lessThan(780), reason: id);
      }
      await t.pumpWidget(const SizedBox());
    });
  });

  group('Cá nhân', () {
    test('Bộ sưu tập: nơi vừa lưu đứng trước, đủ ba ô, không lặp, mã lạ thì bỏ', () {
      List<String> ids(Set<String> saved) => [for (final s in collectionOf(saved)) s.id];
      expect(ids({}), ['sight_tovo', 'sight_daobe', 'sight_thoiloi']);
      expect(ids({'sight_thoiloi'}), ['sight_tovo', 'sight_daobe', 'sight_thoiloi'], reason: 'ô đứng yên khi chạm tim');
      expect(ids({'sight_chuahang', 'sight_hangcau'}), ['sight_hangcau', 'sight_chuahang', 'sight_tovo']);
      expect(ids({'h1', 'khong_co', 'sight_tovo'}), hasLength(3));
      expect(ids({for (final s in sights) s.id}), hasLength(3));
    });

    testWidgets('chạm tim thì lưu ngay, thẻ Hộ chiếu mở được, bốn lối vào đúng thứ tự', (t) async {
      final router = await _show(t, const AccountScreen());
      expect(find.textContaining('Bạn chưa lưu nơi nào'), findsOneWidget);
      expect(find.text('0 trong 6 con dấu'), findsOneWidget);
      await t.tap(find.descendant(of: find.byType(Collection), matching: find.byType(FavoriteButton)).first);
      await t.pump();
      expect(Favorites.instance.contains('sight_tovo'), isTrue);
      expect(find.textContaining('Bạn chưa lưu nơi nào'), findsNothing);
      Favorites.instance.toggle('sight_tovo');
      final rows = ['Chuyến đi của tôi', 'Bài nghe thuyết minh', 'Thông báo lịch tàu', 'Quyền riêng tư và điều khoản'];
      final tops = [for (final r in rows) t.getTopLeft(find.text(r)).dy];
      expect(tops, [...tops]..sort());
      await t.tap(find.text('Thông báo lịch tàu'));
      await t.pumpAndSettle();
      expect(find.text('trang /alerts'), findsOneWidget);
      router.pop();
      await t.pumpAndSettle();
      await t.tap(find.text('0 trong 6 con dấu'));
      await t.pumpAndSettle();
      expect(find.text('trang /passport'), findsOneWidget);
    });
  });

  group('Chuyến đi', () {
    test('tên, độ dài, tình trạng và ngày của chuyến', () {
      final two = _plan();
      expect([tripName(two), tripDates(two), tripLength(two)], ['Hai ngày ở Lý Sơn', '24/12 – 25/12', '2 ngày 1 đêm']);
      final one = _plan(days: 1);
      expect([tripName(one), tripDates(one), tripLength(one)], ['Một ngày ở Lý Sơn', '24/12', 'Đi về trong ngày']);
      expect(tripSummary(two).replaceAll('\u00A0', ' '), '24/12 – 25/12 · 2 ngày 1 đêm · 2 người');
      expect([for (final d in [23, 24, 25, 26]) tripRunning(two, DateTime(2026, 12, d, 23, 59))], [false, true, true, false]);
      expect([for (final d in [25, 26]) tripOver(two, DateTime(2026, 12, d))], [false, true]);
      expect(tripStatus(two, _schedule(), _now), ('Đã chọn tàu đi và về', false));
      expect(tripStatus(two, _schedule(), DateTime(2026, 12, 30)), ('Đã đi xong', false));
      AppLanguage.useEnglish(true);
      expect([tripName(two), tripName(one), tripLength(two)], ['Two days on Lý Sơn', 'One day on Lý Sơn', '2 days, 1 night']);
    });

    test('dòng lịch nào cũng có tên ngắn và dòng phụ, không quá dài', () {
      for (final english in [false, true]) {
        AppLanguage.useEnglish(english);
        final p = _plan(days: 5).withLegs(_am, _pm);
        final items = [for (final d in scheduleFor(p, _schedule(), _now)) ...d];
        expect(items, isNotEmpty);
        for (final i in items) {
          final b = briefOf(i);
          expect(b.title, isNotEmpty);
          expect(b.title.length, lessThan(42), reason: b.title);
          expect(b.sub, isNotEmpty, reason: b.title);
          expect(b.sub.length, lessThan(80), reason: b.sub);
          expect('${b.title}${b.sub}${i.title}${i.note}', isNot(contains('→')), reason: 'phông của app không có mũi tên');
        }
      }
    });

    testWidgets('thẻ báo tàu: thiếu tàu nào nói tàu đó, chưa có lịch, hết chỗ, đủ cả hai', (t) async {
      Future<void> expectCard(TripPlan p, String title, {FerrySchedule? s, String? text}) async {
        await _show(t, FerryStatusCard(plan: p, schedule: s ?? _schedule(), now: _now));
        expect(find.text(title), findsOneWidget);
        if (text != null) expect(find.text(text), findsOneWidget);
        expect(t.takeException(), isNull);
      }

      const complete = 'Xem lịch để hoàn tất chuyến đi';
      await expectCard(_plan(back: null), 'Chưa chọn tàu về', text: complete);
      await expectCard(_plan(out: null), 'Chưa chọn tàu đi', text: complete);
      await expectCard(_plan(out: null, back: null), 'Chưa chọn tàu đi và về', text: complete);
      await expectCard(_plan(out: null, back: null), 'Chưa chọn tàu đi và về',
          s: _schedule(days: ['2026-12-23']), text: 'Cảng chưa đăng lịch. App thường có lịch trước 2 ngày.');
      await expectCard(_plan(), 'Chuyến bạn chọn đã hết chỗ', s: _schedule(seats: 0));
      await expectCard(_plan(), 'Đã chọn tàu đi và về', text: 'Đi 08:00, 24/12 · Về 15:00, 25/12');
      await t.tap(find.text('Đã chọn tàu đi và về'));
      await t.pumpAndSettle();
      expect(find.text('trang /trip/ferries'), findsOneWidget);
    });

    testWidgets('tab ngày và chi phí, bỏ một nơi khỏi lịch rồi thêm lại', (t) async {
      TripStore.instance.save(_plan(back: null));
      await _show(t, TripScreen(schedule: _schedule(), now: () => _now));
      expect(find.text('Bản nháp'), findsOneWidget);
      expect(find.text('Hai ngày ở Lý Sơn'), findsOneWidget);
      expect(find.text('Cảng Bến Đình'), findsOneWidget);
      expect(find.text('Tổng dự tính'), findsNothing);

      await t.tap(find.text('Cổng Tò Vò'));
      await t.pumpAndSettle();
      expect(find.text('Ngắm hoàng hôn ở Cổng Tò Vò'), findsOneWidget);
      await t.tap(find.text('Bỏ khỏi lịch'));
      await t.pumpAndSettle();
      expect(find.text('Cổng Tò Vò'), findsNothing);
      expect(TripStore.instance.plan!.skipped, {'tovo'});
      await t.tap(find.text('Thêm lại 1 nơi đã bỏ'));
      await t.pumpAndSettle();
      await t.tap(find.text('Cổng Tò Vò'));
      await t.pumpAndSettle();
      await t.tap(find.text('Xem điểm đến'));
      await t.pumpAndSettle();
      expect(find.text('trang sight_tovo'), findsOneWidget);

      await _show(t, TripScreen(schedule: _schedule(), now: () => _now));
      await t.tap(find.text('Chi phí'));
      await t.pump();
      expect(find.text('Tổng dự tính'), findsOneWidget);
      expect(find.byType(DayTimeline), findsNothing);
      // Việc cảng, ăn uống thì không có nút bỏ.
      await t.tap(find.text('Ngày 1'));
      await t.pump();
      await t.tap(find.text('Cảng Bến Đình'));
      await t.pumpAndSettle();
      expect(find.text('Bỏ khỏi lịch'), findsNothing);
      expect(find.text('Đóng'), findsOneWidget);
    });

    testWidgets('đang đi thì mở đúng ngày hôm nay; đi xong thì mời lập chuyến mới', (t) async {
      TripStore.instance.save(_plan());
      await _show(t, TripScreen(schedule: _schedule(), now: () => DateTime(2026, 12, 25, 7)));
      expect(find.text('Đang đi'), findsOneWidget);
      expect(t.widget<LineTabs>(find.byType(LineTabs)).index, 1);
      expect(find.text('Thứ Sáu, 25/12/2026'), findsOneWidget);
      await _show(t, TripScreen(schedule: _schedule(), now: () => DateTime(2026, 12, 30)));
      expect(find.text('Đã đi xong'), findsOneWidget);
      expect(find.byType(FerryStatusCard), findsNothing);
      await t.tap(find.text('Lập chuyến đi mới'));
      await t.pumpAndSettle();
      expect(find.text('trang /trip/edit'), findsOneWidget);
    });

    testWidgets('ghi chú đổi ở nơi khác thì ô ghi chú đổi theo', (t) async {
      TripStore.instance.save(_plan().withNote('Vé A1'));
      await _show(t, TripScreen(schedule: _schedule(), now: () => _now));
      expect(find.text('Vé A1'), findsOneWidget);
      await t.enterText(find.byType(TextField), 'Vé B2');
      expect(TripStore.instance.plan!.note, 'Vé B2');
      TripStore.instance.save(_plan(days: 3).withNote('Vé nhóm'));
      await t.pump();
      expect(find.text('Vé nhóm'), findsOneWidget);
    });

    testWidgets('nút ba chấm: xoá phải hỏi lại, chưa có chuyến thì chỉ còn hai việc', (t) async {
      TripStore.instance.save(_plan());
      await _show(t, ItineraryScreen(schedule: _schedule(), now: () => _now));
      final menu = find.byTooltip('Thêm việc với chuyến đi');
      await t.tap(menu);
      await t.pumpAndSettle();
      expect(find.byWidgetPredicate((w) => w is PopupMenuItem), findsNWidgets(5));
      await t.tap(find.text('Xoá chuyến đi'));
      await t.pumpAndSettle();
      await t.tap(find.text('Giữ lại'));
      await t.pumpAndSettle();
      expect(TripStore.instance.plan, isNotNull);
      await t.tap(menu);
      await t.pumpAndSettle();
      await t.tap(find.text('Xoá chuyến đi'));
      await t.pumpAndSettle();
      await t.tap(find.text('Xoá'));
      await t.pumpAndSettle();
      expect(TripStore.instance.plan, isNull);
      expect(find.text('Lập chuyến đi của bạn'), findsOneWidget);
      await t.tap(menu);
      await t.pumpAndSettle();
      expect(find.byWidgetPredicate((w) => w is PopupMenuItem), findsNWidgets(2));
    });

    testWidgets('hai tab con giữ nguyên, tên đủ chữ trên máy hẹp chữ to', (t) async {
      for (final english in [false, true]) {
        AppLanguage.useEnglish(english);
        for (final (width, scale) in [(390.0, 1.0), (320.0, 1.0), (320.0, 1.5), (320.0, 2.0)]) {
          TripStore.instance.save(_plan());
          await _show(t, ItineraryScreen(schedule: _schedule(), now: () => _now), size: Size(width, 6000), scale: scale);
          expect(t.takeException(), isNull, reason: '$english $width $scale');
          final names = [say('Chuyến đi', 'My trip'), say('Hành trình', 'Journey')];
          for (final n in names) {
            final r = t.renderObject<RenderBox>(find.text(n));
            expect(r.localToGlobal(Offset(r.size.width, 0)).dx, lessThan(width - 60), reason: '$n $width $scale');
          }
          await t.tap(find.text(names[1]));
          await t.pump(const Duration(milliseconds: 300));
          expect(find.byType(TripView), findsNothing);
          expect(t.takeException(), isNull, reason: 'Hành trình $english $width $scale');
          await t.pumpWidget(const SizedBox());
          await t.pump(const Duration(minutes: 1));
        }
      }
    });

    testWidgets('nhiều ngày: kéo ngang được, tab đang mở luôn nằm trong khung', (t) async {
      final seen = <int>[];
      await _show(
        t,
        LineTabs(tabs: [for (var i = 1; i <= 7; i++) 'Ngày $i', 'Chi phí'], index: 5, onChanged: seen.add),
        size: const Size(320, 400),
        scale: 1.5,
      );
      await t.pumpAndSettle();
      final r = t.getRect(find.text('Ngày 6'));
      expect((r.left >= 0, r.right <= 320), (true, true));
      await t.tap(find.text('Ngày 6'));
      expect(seen, [5]);
      expect(t.takeException(), isNull);
    });
  });
}
