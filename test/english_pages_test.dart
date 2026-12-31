import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lyson_go/core/data/contacts.dart';
import 'package:lyson_go/core/l10n/english.dart';
import 'package:lyson_go/core/services/language.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/core/utils/money.dart';
import 'package:lyson_go/core/widgets/language_switch.dart';
import 'package:lyson_go/features/account/screens/account_screen.dart';
import 'package:lyson_go/features/account/screens/profile_screen.dart';
import 'package:lyson_go/features/auth/screens/login_screen.dart';
import 'package:lyson_go/features/booking/data/ferry_service.dart';
import 'package:lyson_go/features/booking/data/sample_places.dart';
import 'package:lyson_go/features/booking/screens/booking_screen.dart';
import 'package:lyson_go/features/booking/screens/place_detail_screen.dart';
import 'package:lyson_go/features/chat/data/chat_knowledge.dart';
import 'package:lyson_go/features/chat/data/chat_reply.dart';
import 'package:lyson_go/features/chat/data/chat_service.dart';
import 'package:lyson_go/features/chat/screens/chat_screen.dart';
import 'package:lyson_go/features/handbook/data/handbook_data.dart';
import 'package:lyson_go/features/handbook/screens/handbook_screen.dart';
import 'package:lyson_go/features/help/data/help_topics.dart';
import 'package:lyson_go/features/help/screens/help_screen.dart';
import 'package:lyson_go/core/data/spots.dart';
import 'package:lyson_go/features/home/screens/home_screen.dart';
import 'package:lyson_go/features/home/screens/search_screen.dart';
import 'package:lyson_go/features/itinerary/data/itinerary_data.dart';
import 'package:lyson_go/features/itinerary/screens/itinerary_detail_screen.dart';
import 'package:lyson_go/features/itinerary/screens/itinerary_screen.dart';
import 'package:lyson_go/features/listen/data/audio_guides.dart';
import 'package:lyson_go/features/listen/screens/listen_list_screen.dart';
import 'package:lyson_go/features/listen/screens/listen_screen.dart';
import 'package:lyson_go/features/listen/screens/scan_screen.dart';
import 'package:lyson_go/features/legal/data/policy.dart';
import 'package:lyson_go/features/legal/screens/policy_screen.dart';
import 'package:lyson_go/features/map/data/map_data.dart';
import 'package:lyson_go/features/passport/data/keepsake.dart';
import 'package:lyson_go/features/passport/data/passport.dart';
import 'package:lyson_go/features/passport/screens/keepsake_screen.dart';
import 'package:lyson_go/features/passport/screens/passport_screen.dart';
import 'package:lyson_go/features/reviews/data/reviews.dart';
import 'package:lyson_go/features/reviews/data/visits.dart';
import 'package:lyson_go/features/reviews/screens/review_screen.dart';
import 'package:lyson_go/features/sights/data/sights.dart';
import 'package:lyson_go/features/sights/screens/sight_detail_screen.dart';
import 'package:lyson_go/features/sights/screens/sight_list_screen.dart';
import 'package:lyson_go/features/specialty/data/specialties.dart';
import 'package:lyson_go/features/specialty/screens/specialty_screen.dart';
import 'package:lyson_go/features/trip/data/trip_money.dart';
import 'package:lyson_go/features/trip/data/trip_plan.dart';
import 'package:lyson_go/features/trip/data/trip_share.dart';
import 'package:lyson_go/features/trip/screens/trip_edit_screen.dart';
import 'package:lyson_go/features/account/screens/alerts_screen.dart';
import 'package:lyson_go/features/account/screens/settings_screen.dart';
import 'package:lyson_go/features/account/widgets/sos.dart';
import 'package:lyson_go/features/trip/screens/trip_ferries_screen.dart';
import 'package:lyson_go/features/trip/screens/trip_money_screen.dart';
import 'package:lyson_go/features/trip/screens/trip_screen.dart';
import 'package:lyson_go/features/trip/screens/trip_share_screen.dart';
import 'package:lyson_go/main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'chat_bank.dart';
import 'chat_bank_test.dart' show newChat;
import 'sight_names.dart';

/// Tên riêng, địa chỉ và tên báo giữ đúng như trên biển hiệu.
final _names = RegExp(
    // Chữ Việt được giải nghĩa ngay trong lời thuyết minh, ví dụ "sỏi means pebble".
    '(sỏi|Đục|Tân|Yàng|Bà|Ông|Chánh|Thứ|cồn) means|xó is|a vạn,|Bình Hải|Nguyễn Văn Tuất|'
    'Tiếng Việt|Chuyển sang tiếng Việt|Cảng Bến Đình, An Vĩnh|Lê Quý Đôn|Phú Xuân|Âm Linh Temple|Sa Kỳ|Lý Sơn|LÝ SƠN|Bến Đình|Quảng Ngãi|Đảo Bé|ĐẢO BÉ|Tò Vò|Thới Lới|Chùa Hang|Hang Câu|Hoàng Sa|HOÀNG SA|Bãi Sau|'
    'Đôi Ta Đi|Bờ Bãi|Bắc An Bình|Giếng Tiền|tò vò|Thiên Khổng Thạch Tự|Tết|Chùa Đục|Hòn Vung|An Vĩnh|An Hải|An Bình|'
    'Chợ Huyện|Mường Thanh|Đại Dương|Hiệp Sĩ|Thôn [^,]+, [^,]+, tỉnh|Âm Linh Tự|Khao lề thế lính|Siêu Tốc Hòa Bình|'
    'Nguyễn Thị Thu Hương|Bình|Trần Văn Quốc Cường|Đảo Lớn|Nguyễn|Tân Vinh|Bình Châu|Bình Sơn|Tịnh Kỳ|Võ Văn Kiệt|Thôn (Tân An|Tây|Đông)|Đình làng|tỏi cô đơn|Ninh Hiển|Khánh Hoà|Phú Sinh|[Rr]au câu|rau đông|[Rr]ong mơ|'
    'rong câu chân vịt|Đại biểu Nhân dân|Nhân Dân|Pháp luật|Tạp chí [^:,]+|Nông nghiệp Môi trường|Tuổi Trẻ|Tiền Phong|Văn Hóa|'
    'Phủ biên tạp lục|Phở|Cafés|$sightNames');
final _viet = RegExp('[ăâđêôơưàáảãạằắẳẵặầấẩẫậèéẻẽẹềếểễệìíỉĩịòóỏõọồốổỗộờớởỡợùúủũụừứửữựỳýỷỹỵ]', caseSensitive: false);

/// Tên tàu trong lịch đóng gói, cảng đổi tàu lúc nào thì theo lúc đó.
final _boats = {
  for (final m in RegExp(r'"boat":\s*"([^"]+)"').allMatches(File('assets/data/ferries.json').readAsStringSync())) m[1]!,
};

String _strip(String s) {
  for (final b in _boats) {
    s = s.replaceAll(b, '');
  }
  for (final p in samplePlaces) {
    s = s.replaceAll(p.name, '');
  }
  return s.replaceAll(_names, '');
}

/// Chữ và nhãn đọc màn hình còn tiếng Việt.
List<String> _leftover(WidgetTester tester) => {
      for (final t in tester.widgetList<Text>(find.byType(Text))) t.data ?? t.textSpan!.toPlainText(),
      for (final s in tester.widgetList<Semantics>(find.byType(Semantics))) ...[s.properties.label ?? '', s.properties.hint ?? ''],
      for (final t in tester.widgetList<Tooltip>(find.byType(Tooltip))) t.message ?? '',
    }.where((t) => _viet.hasMatch(_strip(t))).toList();

/// Nút khó bấm: nhỏ hơn 44 px, hoặc không có tên cho trình đọc màn hình.
/// Bỏ qua dòng chữ dẫn nguồn và thẻ bị mép màn hình che một phần.
List<String> _hardToTap(WidgetTester tester) {
  final found = <String>[];
  void walk(SemanticsNode node, Matrix4 parent) {
    final at = node.transform == null ? parent : parent.multiplied(node.transform!);
    final data = node.getSemanticsData();
    final r = MatrixUtils.transformRect(at, node.rect);
    final cut = r.left < 1 || r.right > tester.view.physicalSize.width / tester.view.devicePixelRatio - 1;
    if (data.hasAction(SemanticsAction.tap) && !node.isMergedIntoParent && !data.hasFlag(SemanticsFlag.isLink)) {
      final name = [data.label, data.tooltip, data.value, data.hint].firstWhere((t) => t.isNotEmpty, orElse: () => '');
      if (name.isEmpty) found.add('không có tên, ${r.width.round()}x${r.height.round()}');
      if (r.height < 43.5 || (r.width < 43.5 && !cut)) found.add('$name ${r.width.round()}x${r.height.round()}');
    }
    node.visitChildren((c) {
      walk(c, at);
      return true;
    });
  }

  var root = tester.getSemantics(find.byType(Material).first);
  while (root.parent != null) {
    root = root.parent!;
  }
  walk(root, Matrix4.identity());
  return found;
}

FerrySchedule _schedule({bool stopped = false}) => FerrySchedule(
      source: 'cangsaky.com.vn',
      scrapedAt: '2026-12-22T04:30:00Z',
      seaStatus: stopped
          ? const SeaStatus(level: SeaLevel.suspended, message: 'Không xuất tàu', detail: 'Biển động.', updatedAt: '', messageEn: 'Ferries are not running', detailEn: 'Rough sea.')
          : const SeaStatus(level: SeaLevel.ok, message: 'Tàu chạy', detail: '', updatedAt: '', messageEn: 'Ferries are running to schedule', detailEn: ''),
      days: [
        FerryDay(
          date: '2026-12-22',
          display: '22/12/2026',
          suspended: stopped,
          ferries: stopped
              ? const []
              : [
                  for (final (d, a, from, to) in [('09:00', '09:45', 'Sa Kỳ', 'Lý Sơn'), ('15:00', '15:45', 'Lý Sơn', 'Sa Kỳ')])
                    FerryTrip(depart: d, arrive: a, from: from, to: to, boat: 'Siêu Tốc Hòa Bình', duration: '45 phút', price: '180.000đ', seats: 9),
                ],
        ),
      ],
    );

Widget _app(Widget child, {double scale = 1}) => MaterialApp.router(
      theme: AppTheme.light,
      builder: (context, c) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
        child: c!,
      ),
      routerConfig: GoRouter(routes: [GoRoute(path: '/', builder: (_, __) => Material(child: child))]),
    );

void _size(WidgetTester tester, Size s) {
  tester.view.physicalSize = s;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

const _late = FerryLeg(depart: '15:00', arrive: '15:45', boat: 'Siêu Tốc Hòa Bình', price: '180.000đ');

void _trip() {
  const leg = FerryLeg(depart: '09:00', arrive: '09:45', boat: 'Siêu Tốc Hòa Bình', price: '180.000đ');
  TripStore.instance.save(TripPlan(
    start: DateTime(2026, 12, 22), days: 3, people: 5, budget: 2000000, foodPerDay: 200000,
    interests: Interest.values.toSet(), out: leg, back: leg, skipped: const {'toi'}, //
  ));
}

void main() {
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
    GuideVoice.chosen.value = GuideVoice.english;
    Visits.instance.debugClear();
    Reviews.instance.debugSet({}, ready: false);
  });
  tearDown(() => GuideVoice.chosen.value = GuideVoice.female);

  final pages = <String, Widget Function()>{
    'Dịch vụ': () => const BookingScreen(),
    for (final p in samplePlaces) 'Cơ sở ${p.id}': () => PlaceDetailScreen(placeId: p.id),
    'Cơ sở không có': () => const PlaceDetailScreen(placeId: 'x'),
    'Cơ sở có đánh giá': () {
      Reviews.instance.debugSet({
        for (final how in ['gps', 'code'])
          'h1_$how': {
            'place': 'h1', 'stars': 4, 'text': 'Quiet and clean.', 'name': 'Anna', 'how': how, //
            'created_at': '2026-12-20T03:00:00Z', 'updated_at': '2026-12-20T03:00:00Z',
          },
      });
      return const PlaceDetailScreen(placeId: 'h1');
    },
    'Viết đánh giá, chưa mở': () => const ReviewScreen(placeId: 'h1'),
    'Viết đánh giá, hỏi đã đến chưa': () {
      Reviews.instance.debugSet({});
      return const ReviewScreen(placeId: 'h3');
    },
    'Viết đánh giá, chưa đăng nhập': () {
      Reviews.instance.debugSet({});
      Visits.instance.add('h3', VisitHow.gps);
      return const ReviewScreen(placeId: 'h3');
    },
    'Viết đánh giá, cơ sở không có': () => const ReviewScreen(placeId: 'x'),
    'Chuyến đi': () => const ItineraryScreen(),
    'Hành trình': () => const ItineraryScreen(journey: true),
    for (final it in sampleItineraries) 'Lịch trình ${it.id}': () => ItineraryDetailScreen(itineraryId: it.id),
    'Lập chuyến đi': () => const TripEditScreen(),
    'Chuyến đi của tôi': () {
      _trip();
      return TripScreen(schedule: _schedule(), now: () => DateTime(2026, 12, 22, 9));
    },
    'Chuyến đi lúc tàu ngừng': () {
      _trip();
      return TripScreen(schedule: _schedule(stopped: true), now: () => DateTime(2026, 12, 22, 9));
    },
    'Chuyến đi trống': () => const TripScreen(),
    'Gửi lịch': () {
      _trip();
      return TripShareScreen(schedule: _schedule(), now: () => DateTime(2026, 12, 22, 7));
    },
    'Gửi lịch bị chặn': () {
      _trip();
      TripStore.instance.save(TripStore.instance.plan!.withDays(1).withLegs(_late, _late));
      return const TripShareScreen();
    },
    'Chuyến đi không đủ giờ': () {
      _trip();
      TripStore.instance.save(TripStore.instance.plan!.withDays(1).withLegs(_late, _late));
      return TripScreen(schedule: _schedule(), now: () => DateTime(2026, 12, 22, 7));
    },
    'Nhận lịch không đủ giờ': () {
      _trip();
      return TripJoinScreen(code: tripCodeFromQr(tripShareUrl(TripStore.instance.plan!.withDays(1).withLegs(_late, _late)))!);
    },
    'Chia tiền': () {
      final book = TripMoney.instance..clear();
      const names = ['Nguyễn Thị Thu Hương', 'Bình', 'Trần Văn Quốc Cường'];
      names.forEach(book.addMember);
      book.addExpense(Expense(what: 'Lunch', amount: 100000000, payer: names[0], sharers: {...names}));
      book.addExpense(Expense(what: 'Gas', amount: 50000, payer: names[1], sharers: {names[1], names[2]}));
      return const TripMoneyScreen();
    },
    'Chia tiền trống': () {
      TripMoney.instance.clear();
      return const TripMoneyScreen();
    },
    'Ghi khoản chi': () => const ExpenseForm(),
    'Đặc sản': () => const SpecialtyScreen(),
    'Hộ chiếu': () {
      Passport.instance.stamp('sight_tovo', at: DateTime(2026, 12, 22));
      return const PassportScreen();
    },
    for (final k in KeepsakeKind.values) 'Kỷ niệm ${k.name}': () => KeepsakeScreen(kind: k),
    'Cẩm nang': () => const HandbookScreen(),
    'Trợ giúp': () => const HelpScreen(),
    'Quyền riêng tư': () => const PolicyScreen(),
    'Điều khoản': () => const PolicyScreen(terms: true),
    'Tàu của chuyến đi': () {
      _trip();
      return TripFerriesScreen(schedule: _schedule(), now: () => DateTime(2026, 12, 22, 7));
    },
    'Tàu của chuyến đi lúc tàu ngừng': () {
      _trip();
      return TripFerriesScreen(schedule: _schedule(stopped: true), now: () => DateTime(2026, 12, 22, 7));
    },
    'Tàu của chuyến đi trống': () => const TripFerriesScreen(),
    'Chuyến đi đã xong': () {
      _trip();
      return TripScreen(schedule: _schedule(), now: () => DateTime(2026, 12, 30));
    },
    'Cá nhân': () => const AccountScreen(),
    'Cài đặt': () => const SettingsScreen(),
    'Thông báo lịch tàu': () => const AlertsScreen(),
    'Tài khoản': () => const ProfileScreen(),
    'Đăng nhập': () => const LoginScreen(),
    'Tìm kiếm': () => const SearchScreen(),
    'Trợ lý': () => const ChatScreen(),
    'Danh sách nghe': () => const ListenListScreen(),
    'Quét mã': () => const ScanScreen(),
    for (final g in [...audioGuides.map((g) => g.sightId), for (final s in sights) if (audioGuideFor(s.id) == null) s.id, 'x']) 'Nghe $g': () => ListenScreen(sightId: g, fromApp: true),
    'Nghe từ mã QR': () => ListenScreen(sightId: audioGuides.first.sightId, fromApp: false),
  };
  for (final MapEntry(key: name, value: build) in pages.entries) {
    for (final scale in [1.0, 1.5]) {
      testWidgets('$name bằng tiếng Anh, chữ ${scale}x: đủ bản dịch, không tràn', (tester) async {
        _size(tester, const Size(320, 7000));
        await tester.pumpWidget(_app(build(), scale: scale));
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
        expect(_leftover(tester), isEmpty);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(minutes: 1));
      });
    }
  }

  final tapPages = {
    ...pages,
    'Trang chủ': () => const HomeScreen(),
    'Điểm tham quan': () => const SightListScreen(),
    'Chi tiết điểm': () => const SightDetailScreen(id: 'sight_tovo'),
  };
  for (final MapEntry(key: name, value: build) in tapPages.entries) {
    testWidgets('$name: nút nào cũng đủ to và có tên', (tester) async {
      AppLanguage.useEnglish(false);
      final semantics = tester.ensureSemantics();
      _size(tester, const Size(390, 7000));
      await tester.pumpWidget(_app(build()));
      await tester.pump(const Duration(seconds: 1));
      expect(_hardToTap(tester), isEmpty);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(minutes: 1));
      semantics.dispose();
    });
  }

  test('mọi câu của trang Quyền riêng tư và điều khoản đều có tiếng Anh', () {
    for (final p in [...privacyParts, ...termsParts]) {
      expect([p.title, ...p.lines].where((t) => _viet.hasMatch(_strip(t).replaceAll('Địa chí huyện Lý Sơn', ''))), isEmpty);
    }
  });

  testWidgets('mở hết các mục Trợ giúp, Cẩm nang', (tester) async {
    _size(tester, const Size(320, 16000));
    await tester.pumpWidget(_app(const HelpScreen(), scale: 1.5));
    for (final t in [...troubleTopics, ...howToTopics]) {
      final title = find.text(tr(t.title));
      expect(title, findsOneWidget, reason: t.title);
      await tester.tap(title);
      await tester.pumpAndSettle();
      expect(_leftover(tester), isEmpty, reason: t.title);
    }
    for (final s in handbookSections) {
      await tester.pumpWidget(_app(HandbookScreen(key: ValueKey(s.title))));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text(tr(s.title)).first);
      await tester.pumpAndSettle();
      expect(find.text(tr(s.items.first.content)), findsOneWidget, reason: s.title);
      expect(_leftover(tester), isEmpty, reason: s.title);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }
  });

  for (final english in [true, false]) {
    testWidgets('hộp SOS trên máy nhỏ, chữ to: cuộn được, đủ số trên đảo, tiếng Anh: $english', (tester) async {
      AppLanguage.useEnglish(english);
      _size(tester, const Size(320, 568));
      await tester.pumpWidget(_app(const AccountScreen(), scale: 1.5));
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.byType(SosButton));
      await tester.pump(const Duration(seconds: 1));
      for (final c in [...nationalEmergency, ...islandEmergency]) {
        expect(find.descendant(of: find.byType(AlertDialog), matching: find.text(c.phone, skipOffstage: false)), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(minutes: 1));
    });
  }

  test('số trên đảo: đúng dạng, có trong câu trả lời khẩn cấp và trên bản đồ', () {
    expect(islandEmergency.map((c) => c.dial), ['02553867211', '02553867231', '02553867233']);
    final points = {for (final p in builtInPoints) p.id: p.phone};
    expect([points['health_center'], points['util_police']], ['0255 3867 211', '0255 3867 231']);
    final a = emergencyAnswer();
    for (final c in [...nationalEmergency, ...islandEmergency]) {
      expect(a, contains(c.phone));
    }
    expect(a.indexOf('• 115'), lessThan(a.indexOf('0255 3867 211')));
  });

  test('mọi chữ trong các tệp dữ liệu đều có bản dịch', () {
    final all = <String>{
      for (final p in samplePlaces) ...[p.description, p.area, p.hours, p.tags],
      for (final s in handbookSections) ...[s.title, for (final i in s.items) ...[i.title, i.content, if (i.warning != null) i.warning!]],
      for (final t in [...troubleTopics, ...howToTopics]) ...[t.title, ...t.steps, for (final a in t.actions) a.label],
      for (final it in sampleItineraries) ...[
        it.name, it.subtitle, it.themeLabel, it.bestFor, ...it.includes, ...it.tips,
        for (final d in it.dayStops)
          for (final x in d) ...[x.name, x.description, if (x.tip != null) x.tip!], //
      ],
      for (final e in lySonEvents) ...[e.name, e.time, e.description],
      for (final x in specialties) ...[x.name, x.sub, x.season, ...x.about, ...x.buying],
      ...avoidBuying,
      ocopNote,
      for (final t in passportLevels) t.$2,
      for (final c in [...nationalEmergency, ...islandEmergency, ...portContacts]) ...[c.name, c.description],
    }..removeWhere((s) => !_viet.hasMatch(_strip(s)));
    expect(all.where((s) => !englishTexts.containsKey(s)), isEmpty);
  });

  test('số trong bản dịch khớp bản tiếng Việt, không còn chữ Việt', () {
    // "10.000" và "10,000" là một số; "1,5m" và "1.5 m" cũng vậy.
    List<String> numbers(String t) => RegExp(r'\d+(?:[.,]\d+)*').allMatches(t).map((m) => m[0]!.replaceAll(RegExp('[.,]'), '')).toList()..sort();
    final bad = <String>[];
    englishTexts.forEach((vi, en) {
      if (_viet.hasMatch(_strip(en))) bad.add('còn chữ Việt: $en');
      // Tháng viết bằng chữ ở bản tiếng Anh; "triệu" viết đủ số không.
      if (RegExp(r'tháng|triệu|/|\dh', caseSensitive: false).hasMatch(vi)) return;
      if (numbers(vi).join(' ') != numbers(en).join(' ')) bad.add('$vi\n   -> $en');
    });
    expect(bad, isEmpty, reason: bad.join('\n'));
  });

  test('giá tiền viết theo kiểu tiếng Anh', () {
    expect(vnd(1410000), '1,410,000 VND');
    for (final p in samplePlaces) {
      expect(p.shownPrice, isNot(matches(_viet)), reason: p.priceRange);
    }
    expect(shownPrice('400.000 – 600.000đ / đêm'), '400,000 – 600,000 VND / night');
    AppLanguage.useEnglish(false);
    expect(vnd(1410000), '1.410.000đ');
  });

  testWidgets('đổi thứ tiếng trong Cài đặt: trang đổi ngay, quay lại Cá nhân cũng đã đổi', (tester) async {
    _size(tester, const Size(390, 5000));
    AppLanguage.useEnglish(false);
    await tester.pumpWidget(const LySonGoApp());
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Cá nhân'), findsWidgets);
    await tester.tap(find.text('Cá nhân').last);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(AccountScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Cài đặt'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.descendant(of: find.byType(SettingsScreen), matching: find.byType(LanguageSwitch)));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Settings'), findsOneWidget);
    expect(_leftover(tester), isEmpty);
    await tester.tap(find.byTooltip('Back'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(AccountScreen), findsOneWidget);
    expect(_leftover(tester), isEmpty);
    expect(find.text('Cá nhân'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
  });

  test('gợi ý tìm kiếm tiếng Anh nào cũng có kết quả', () {
    for (final q in SearchScreen.suggestions) {
      expect(searchSpots(q), isNotEmpty, reason: q);
    }
    expect(searchSpots('hải sản'), isNotEmpty);
  });

  group('trợ lý', () {
    test('trả lời tiếng Anh cho cả bộ câu mẫu: không lẫn tiếng Việt', () async {
      final bad = <String>[];
      for (final a in [...taughtEnglish, ...examEnglish, ...exam2English]) {
        final chat = newChat();
        for (final q in a.before) {
          await chat.getResponse(q);
        }
        final r = await chat.getResponse(a.q);
        final shown = [r.text, for (final c in r.calls) c.label, if (r.route case final route?) routeLabel(route), ...r.followUps].join('\n');
        if (_viet.hasMatch(_strip(shown))) bad.add('${a.q}: ${[for (final l in shown.split('\n')) if (_viet.hasMatch(_strip(l))) _strip(l)].join(' | ')}');
      }
      expect(bad, isEmpty, reason: bad.join('\n'));
    });

    final clock = RegExp(r'\d{1,2}[:h]\d{2}');
    Future<String> ask(String q, {bool stopped = false}) async =>
        (await ChatService(loadFerry: () async => _schedule(stopped: stopped), now: () => DateTime(2026, 12, 22, 5)).getResponse(q)).text;

    test('mọi câu gợi ý tiếng Anh đều có câu trả lời, không cứng giờ hay số điện thoại', () {
      final all = [...knowledgeBase, ...helpEntries];
      for (final e in all) {
        expect(e.answer.isEmpty && e.live != null, e.english.answer.isEmpty && e.live != null, reason: e.answer);
        expect(e.english.answer, isNot(matches(clock)));
        expect(e.english.answer, isNot(contains('null')));
        expect(e.english.answer, isNot(matches(RegExp(r'0\d{2,3}[ .]?\d{3}'))));
        expect(_viet.hasMatch(_strip(e.english.answer)), isFalse, reason: e.english.answer);
      }
      expect(defaultSuggestions, englishSuggestions);
      for (final q in {...englishSuggestions, for (final e in all) ...e.english.followUps}) {
        expect(ChatService.findEntry(q), isNotNull, reason: q);
      }
    });

    test('hiểu đúng ý câu hỏi tiếng Anh', () {
      LiveTopic? topic(String q) => ChatService.findEntry(q)?.live;
      String? route(String q) => ChatService.findEntry(q)?.route;
      expect(topic('What time is the ferry tomorrow?'), LiveTopic.ferry);
      expect(topic('I want to rent a motorbike'), LiveTopic.bike);
      expect(topic('Any good seafood restaurants?'), LiveTopic.eat);
      expect(topic('hotel on Dao Be'), LiveTopic.stay);
      expect(topic('Someone is drowning!'), LiveTopic.emergency);
      expect(topic('snorkeling'), LiveTopic.tour);
      expect(route('I lost my wallet'), '/map?point=util_police');
      expect(route('can I use the map with no internet'), '/settings');
      expect(route('How to use the app'), '/help');
      expect(route('where can i get gas'), '/map?point=util_fuel');
      expect(route('Hoang Sa fleet'), '/listen/story_hoangsa');
      expect(topic('Tôi muốn thuê xe máy'), LiveTopic.bike, reason: 'câu có dấu vẫn hiểu');
      expect(ChatService.findEntry('asdf'), isNull);
    });

    test('câu trả lời hoàn toàn bằng tiếng Anh', () async {
      for (final q in {
        ...englishSuggestions, 'hello', 'thanks', 'asdf', 'Plan 2 days for 3 million', 'homestay under 400k', 'hotel under 10k',
        'restaurants near Chua Hang', 'what is near To Vo gate', 'what is near me', 'sunset', 'sunrise', 'with kids', 'places to stay',
        'Emergency numbers', 'Thới Lới Peak', 'Hang Câu', 'snorkeling', 'I lost my passport', 'Đảo Bé', 'price', //
      }) {
        final a = await ask(q);
        expect(_viet.hasMatch(_strip(a)), isFalse, reason: '$q\n$a');
      }
      expect(await ask('ferry times'), allOf(contains('From Sa Kỳ: 09:00'), contains('check with Sa Kỳ port')));
      expect(await ask('ferry times', stopped: true), contains('not running'));
      expect(await ask('Plan 2 days for 3 million'), allOf(contains('2 days'), contains('3,000,000 VND')));
      expect(await ask('homestay under 400k'), contains('400,000 VND or less'));
      expect(await ask('sunset'), contains('Tò Vò Gate'));
      expect(await ask('what is near To Vo gate'), startsWith('Near Tò Vò Gate'));
      expect(await ask('restaurants near Chua Hang'), contains('Places with a phone number'));
      expect(await ask('hello'), startsWith('Hello!'));
    });
  });

  test('đặc sản và hộ chiếu có tên tiếng Anh', () {
    for (final s in specialties) {
      expect(_viet.hasMatch(_strip(tr(s.name))), isFalse, reason: s.name);
    }
    expect(jsonEncode(englishTexts).length, greaterThan(1000));
  });
}
