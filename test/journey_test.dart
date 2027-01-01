import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:lyson_go/core/router/app_router.dart';
import 'package:lyson_go/core/services/language.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/features/booking/data/ferry_service.dart';
import 'package:lyson_go/features/journey/data/trip_stage.dart';
import 'package:lyson_go/features/journey/data/trip_notes.dart';
import 'package:lyson_go/features/home/screens/home_screen.dart';
import 'package:lyson_go/features/itinerary/screens/itinerary_screen.dart';
import 'package:lyson_go/features/journey/widgets/journey_view.dart';
import 'package:lyson_go/features/journey/widgets/checklist_card.dart';
import 'package:lyson_go/features/journey/widgets/diary_card.dart';
import 'package:lyson_go/features/home/widgets/ferry_home_card.dart';
import 'package:lyson_go/features/journey/widgets/island_cards.dart';
import 'package:lyson_go/features/journey/widgets/stage_strip.dart';
import 'package:lyson_go/features/passport/data/passport.dart';
import 'package:lyson_go/features/trip/data/trip_plan.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _out = FerryLeg(depart: '08:00', arrive: '08:45', boat: 'An Vĩnh Express', price: '180.000đ');
const _back = FerryLeg(depart: '15:00', arrive: '15:45', boat: 'Siêu Tốc Hòa Bình', price: '180.000đ');

/// 24 đến 26/12/2026.
TripPlan _plan({int days = 3, FerryLeg? out = _out, FerryLeg? back = _back}) =>
    TripPlan(start: DateTime(2026, 12, 24), days: days, out: out, back: back);

DateTime _t(int day, int hour, [int minute = 0]) => DateTime(2026, 12, day, hour, minute);

FerryTrip _trip(String from, FerryLeg l, {int seats = 20}) => FerryTrip(
      from: from, to: from == 'Sa Kỳ' ? 'Lý Sơn' : 'Sa Kỳ', depart: l.depart, arrive: l.arrive, boat: l.boat, //
      price: l.price, seats: seats, duration: '45 phút',
    );

void main() {
  setUpAll(() => Future.wait(laterPages.map((g) => g.load())));
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final loader = FontLoader(AppTheme.fontFamily);
    for (final f in Directory('assets').listSync(recursive: true).whereType<File>()) {
      if (f.path.contains('BeVietnamPro') && f.path.endsWith('.ttf')) {
        loader.addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
      }
    }
    await loader.load();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
    for (final k in ['home_stage_v1', 'trip_checks_v1', 'trip_diary_v1', 'passport_v1']) {
      await StorageService.remove(k);
    }
    AppLanguage.useEnglish(false);
    TripStageStore.instance.reload();
    TripNotes.instance.reload();
    TripStore.instance.clear();
    Passport.instance.reload();
  });

  test('chặng theo lịch chuyến đi', () {
    expect(stageFor(null, _t(24, 9)), TripStage.explore);
    final p = _plan();
    for (final (at, stage) in [
      (_t(20, 9), TripStage.planned),
      (_t(24, 8, 30), TripStage.planned),
      (_t(24, 8, 45), TripStage.onIsland),
      (_t(25, 23), TripStage.onIsland),
      (_t(26, 10, 59), TripStage.onIsland),
      (_t(26, 11), TripStage.leaving),
      (_t(26, 15, 30), TripStage.leaving),
      (_t(26, 15, 45), TripStage.done),
      (DateTime(2027, 1, 8, 9), TripStage.done),
      (DateTime(2027, 1, 9, 9), TripStage.explore),
    ]) {
      expect(stageFor(p, at), stage, reason: '$at');
    }
    // Đi trong ngày; và chưa chọn tàu về thì chờ tới hết ngày cuối.
    expect(stageFor(_plan(days: 1), _t(24, 10)), TripStage.onIsland);
    expect(stageFor(_plan(days: 1), _t(24, 12)), TripStage.leaving);
    expect(stageFor(_plan(back: null), _t(26, 20)), TripStage.leaving);
    expect(stageFor(_plan(back: null), _t(27, 0)), TripStage.done);
  });

  test('vị trí chỉnh lại chặng: ra trễ, về sớm, kẹt lại vì hoãn tàu', () {
    final p = _plan();
    expect(stageFor(null, _t(24, 9), onIsland: true), TripStage.onIsland);
    expect(stageFor(null, _t(24, 9), onIsland: false), TripStage.explore);
    expect(stageFor(p, _t(24, 11), onIsland: false), TripStage.planned);
    expect(stageFor(p, _t(25, 11), onIsland: false), TripStage.done);
    expect(stageFor(p, _t(26, 17), onIsland: true), TripStage.leaving);
    expect(stageFor(p, _t(27, 9), onIsland: true), TripStage.onIsland);
  });

  test('khách tự chọn: nhớ lại, hết hiệu lực khi chuyến đi sang chặng mới', () {
    final store = TripStageStore.instance, p = _plan();
    store.choose(TripStage.onIsland, p, _t(22, 9));
    store.reload();
    expect(store.current(p, _t(22, 10)), TripStage.onIsland);
    expect(store.current(p, _t(26, 12)), TripStage.leaving);
    store.choose(TripStage.done, null, _t(1, 9));
    expect(store.current(null, _t(5, 9)), TripStage.done);
    expect(store.current(null, _t(7, 9)), TripStage.explore);
    store.choose(null, null, _t(1, 9));
    expect(store.current(null, _t(1, 9)), TripStage.explore);
  });

  test('vị trí: chỉ dùng khi khách bật, không lưu lại toạ độ', () async {
    final store = TripStageStore.instance;
    var asked = 0;
    Future<LatLng?> island() async {
      asked++;
      return const LatLng(15.38, 109.11);
    }

    await store.refresh(locate: island);
    expect(asked, 0);
    expect(await store.useLocation(locate: () async => null), isFalse);
    expect(store.byLocation, isFalse);
    expect(await store.useLocation(locate: island), isTrue);
    expect(store.current(null, _t(1, 9)), TripStage.onIsland);
    expect(StorageService.getString('home_stage_v1'), isNot(contains('15.38')));
    // Mở lại app mà không lấy được vị trí thì theo lịch.
    store.reload();
    await store.refresh(locate: () async => null);
    expect(store.current(null, _t(1, 9)), TripStage.explore);
    store.forgetLocation();
    expect(store.byLocation, isFalse);
  });

  test('danh sách và nhật ký: nhớ sau khi mở lại, mỗi chuyến một trang', () {
    final notes = TripNotes.instance, p = _plan();
    final cash = packingList(p).firstWhere((i) => i.id == 'cash');
    notes.toggle(cash);
    notes.write(p, 'Hoàng hôn ở Tò Vò');
    notes.reload();
    expect(notes.isDone(cash), isTrue);
    expect(notes.diaryOf(p), 'Hoàng hôn ở Tò Vò');
    expect(notes.diaryOf(null), '');
    expect(notes.isDone(packingList(p).first), isTrue, reason: 'đã chọn đủ hai chuyến tàu');
    expect(notes.isDone(packingList(_plan(back: null)).first), isFalse);
    expect(packingList(_plan(days: 1)).map((i) => i.id), isNot(contains('room')));
    expect(leavingList(TripPlan(start: p.start, vehicle: Vehicle.electric)).map((i) => i.id), isNot(contains('return_bike')));
  });

  test('chuyến mới thì danh sách chuẩn bị bắt đầu lại', () {
    final notes = TripNotes.instance, cash = packingList(null).firstWhere((i) => i.id == 'cash');
    notes.toggle(cash);
    TripStore.instance.save(TripPlan(start: DateTime(2020, 1, 5)));
    expect(notes.isDone(cash), isTrue, reason: 'đánh dấu trước rồi mới lập chuyến');
    notes.toggle(cash);
    notes.toggle(cash);
    notes.reload();
    expect(notes.isDone(cash), isTrue);
    TripStore.instance.save(TripPlan(start: DateTime(2020, 3, 5)));
    expect(notes.isDone(cash), isFalse);
  });

  group('màn hình', () {
    final schedule = FerrySchedule(
      source: '',
      scrapedAt: '2026-12-24T06:00:00+07:00',
      seaStatus: const SeaStatus(level: SeaLevel.ok, message: '', detail: '', updatedAt: ''),
      days: [
        FerryDay(date: '2026-12-24', display: '24/12/2026', ferries: [_trip('Sa Kỳ', _out)]),
      ],
    );

    Future<void> show(WidgetTester tester, DateTime now, {double scale = 1, Size size = const Size(390, 6000)}) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light,
        builder: (c, w) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
        home: Scaffold(body: JourneyView(key: UniqueKey(), now: () => now, schedule: schedule)),
      ));
      await tester.pump(const Duration(seconds: 1));
    }

    Future<void> close(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(minutes: 1));
    }

    testWidgets('mỗi chặng đúng nội dung ưu tiên', (tester) async {
      await http.runWithClient(() async {
        await show(tester, _t(20, 9));
        expect(find.text('Lên kế hoạch ra đảo'), findsOneWidget);
        expect(find.text('Lập chuyến đi của bạn'), findsOneWidget);
        expect(find.byType(ChecklistCard), findsNothing);

        TripStore.instance.save(_plan());
        await show(tester, _t(20, 9));
        expect(find.text('Còn 4 ngày nữa'), findsOneWidget);
        expect(find.text('Có trong lịch cảng'), findsOneWidget);
        expect(find.text('Cảng chưa đăng chuyến ngày này'), findsOneWidget);
        expect(find.text('Danh sách chuẩn bị'), findsOneWidget);
        expect(find.text('1/8'), findsOneWidget);
        await tester.tap(find.text('Giấy tờ tuỳ thân'));
        await tester.pump();
        expect(find.text('2/8'), findsOneWidget);
        await show(tester, _t(23, 9));
        expect(find.text('Có mặt ở cảng Sa Kỳ lúc 07:00.'), findsOneWidget);

        await show(tester, _t(25, 8));
        expect(find.text('Ngày 2 ở Lý Sơn'), findsOneWidget);
        expect(find.text('Lịch trình hôm nay'), findsOneWidget);
        expect(find.textContaining('Đang tới giờ này'), findsOneWidget);
        expect(find.byType(NearbyCard), findsOneWidget);
        expect(find.byType(EatCard), findsOneWidget);
        expect(tester.widget<FerryHomeCard>(find.byType(FerryHomeCard)).outbound, isFalse);

        await show(tester, _t(26, 12));
        expect(find.text('Có mặt ở cảng lúc 14:00'), findsOneWidget);
        expect(find.text('Trả xe'), findsOneWidget);
        expect(find.text('Mua đặc sản'), findsOneWidget);

        Passport.instance.stamp('sight_tovo', at: _t(25, 17));
        Passport.instance.stamp('sight_toi', at: _t(1, 9));
        await show(tester, _t(27, 9));
        expect(find.byType(DiaryCard), findsOneWidget);
        expect(find.text('Đã đóng dấu: Cổng Tò Vò'), findsOneWidget, reason: 'không lẫn con dấu của chuyến khác');
        await tester.enterText(find.byType(TextField), 'Rất vui');
        expect(TripNotes.instance.diaryOf(_plan()), 'Rất vui');
        await close(tester);
      }, () => MockClient((_) async => http.Response('', 503)));
    });

    testWidgets('bấm thanh chặng để đổi, rồi trả lại tự động', (tester) async {
      await http.runWithClient(() async {
        await show(tester, _t(20, 9), size: const Size(390, 900));
        await tester.tap(find.byType(StageStrip));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await tester.tap(find.text('Lịch hôm nay, chỗ gần bạn, ăn uống'));
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('Hôm nay chưa có lịch'), findsOneWidget);
        await tester.tap(find.byType(StageStrip));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await tester.tap(find.text('App tự nhận biết'));
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('Lên kế hoạch ra đảo'), findsOneWidget);
        await close(tester);
      }, () => MockClient((_) async => http.Response('', 503)));
    });

    testWidgets('gần bạn: nơi gần nhất đứng đầu; chưa tới đảo thì nói rõ', (tester) async {
      Future<void> at(LatLng? here) async {
        await tester.pumpWidget(MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(body: SingleChildScrollView(child: NearbyCard(key: UniqueKey(), locate: () async => here))),
        ));
        await tester.tap(find.text('Tìm quanh tôi'));
        await tester.pump();
        await tester.pump();
      }

      await at(const LatLng(15.3716, 109.1146));
      expect(find.text('Cảng Bến Đình'), findsOneWidget);
      expect(find.text('Đảo Bé'), findsNothing);
      expect(find.text('Lưu trú'), findsNothing);
      await at(const LatLng(15.12, 108.8));
      expect(find.textContaining('Bạn chưa ở trên đảo'), findsOneWidget);
      await at(null);
      expect(find.textContaining('Chưa lấy được vị trí'), findsOneWidget);
    });

    testWidgets('máy nhỏ, chữ to, tiếng Anh: không tràn, không sót tiếng Việt', (tester) async {
      await http.runWithClient(() async {
        final leftover = RegExp('(Chưa|Đang|Lịch|chuyến|của bạn|Danh sách|Nhật ký|trước khi)');
        for (final english in [false, true]) {
          for (final scale in [1.0, 1.6]) {
            for (final (day, hour) in [(20, 9), (24, 6), (25, 8), (26, 12), (27, 9)]) {
              AppLanguage.useEnglish(english);
              TripStore.instance.save(_plan());
              await show(tester, _t(day, hour), scale: scale, size: const Size(320, 9000));
              expect(tester.takeException(), isNull, reason: '$english $scale $day');
              if (!english) continue;
              final texts = tester.widgetList<Text>(find.byType(Text)).map((t) => t.data ?? '');
              expect(texts.where(leftover.hasMatch), isEmpty, reason: '$day');
            }
          }
        }
        for (final english in [false, true]) {
          AppLanguage.useEnglish(english);
          await show(tester, _t(20, 9), scale: 1.6, size: const Size(320, 640));
          await tester.tap(find.byType(StageStrip));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
          expect(tester.takeException(), isNull);
          await tester.tapAt(const Offset(10, 10));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
          await tester.pumpWidget(const SizedBox());
        }
        AppLanguage.useEnglish(false);
        await close(tester);
      }, () => MockClient((_) async => http.Response('', 503)));
    });

    testWidgets('tab Chuyến đi có hai tab con, Trang chủ không còn hành trình', (tester) async {
      await http.runWithClient(() async {
        tester.view.physicalSize = const Size(390, 4000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        TripStageStore.instance.choose(TripStage.leaving, null, DateTime.now());
        appRouter.go('/home');
        await tester.pumpWidget(MaterialApp.router(theme: AppTheme.light, routerConfig: appRouter));
        await tester.pump(const Duration(seconds: 1));
        expect(find.byType(HomeScreen), findsOneWidget);
        expect(find.byType(StageStrip), findsNothing);
        expect(find.text('Khám phá Lý Sơn'), findsOneWidget);

        appRouter.go('/itinerary');
        await tester.pump(const Duration(seconds: 1));
        expect(find.byType(ItineraryScreen), findsOneWidget);
        expect(find.text('Lịch trình mẫu'), findsOneWidget);
        expect(find.byType(StageStrip), findsNothing);
        await tester.tap(find.text('Hành trình'));
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('Lịch trình mẫu'), findsNothing);
        expect(find.byType(StageStrip), findsOneWidget);
        await tester.tap(find.byTooltip('Mở: Mua đặc sản'));
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
        expect(appRouter.routerDelegate.currentConfiguration.last.matchedLocation, '/specialties');
        // Đóng trang con: vẫn ở tab Hành trình.
        appRouter.pop();
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
        expect(find.byType(StageStrip), findsOneWidget);
        appRouter.go('/home');
        await close(tester);
      }, () => MockClient((_) async => http.Response('', 503)));
    });
  });
}
