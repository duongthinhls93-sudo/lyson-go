import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lyson_go/core/router/open_route.dart';
import 'package:lyson_go/core/services/language.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/features/booking/data/places.dart';
import 'package:lyson_go/features/booking/screens/booking_screen.dart';
import 'package:lyson_go/features/chat/data/chat_places.dart';
import 'package:lyson_go/features/chat/data/chat_reply.dart';
import 'package:lyson_go/features/chat/data/chat_session.dart';
import 'package:lyson_go/features/chat/data/chat_talk.dart';
import 'package:lyson_go/features/chat/data/chat_text.dart';
import 'package:lyson_go/features/chat/screens/chat_screen.dart';
import 'package:lyson_go/features/chat/widgets/reply_bubble.dart';
import 'package:lyson_go/features/map/data/map_focus.dart';
import 'package:lyson_go/features/trip/data/trip_plan.dart';
import 'package:lyson_go/features/trip/data/trip_stay.dart';
import 'package:lyson_go/features/trip/screens/trip_edit_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'chat_bank_test.dart' show newChat, stopped;

const _first = 'Tôi muốn ở Đảo Bé 1 đêm, đi ca nô từ đâu và giá bao nhiêu?';
final _now = DateTime(2026, 12, 22, 5);

TripTalk _talk(String q) => TripTalk.of(Question(q), _now);
List<Need> _needs(String q) => [for (final a in splitAsks(Question(q)).asks) a.need];

ChatSession _session() {
  final s = ChatSession(newService: newChat);
  addTearDown(s.dispose);
  return s;
}

GoRouter _router(Widget chat, {List<String>? opened}) => GoRouter(routes: [
      GoRoute(path: '/', builder: (_, __) => chat),
      for (final p in ['/map', '/booking', '/home'])
        GoRoute(
            path: p,
            builder: (c, __) => Scaffold(body: TextButton(onPressed: () => c.go('/'), child: Text('trang $p')))),
      GoRoute(
          path: '/trip/edit',
          builder: (_, s) {
            opened?.add('${s.uri}');
            return Text('lập lịch ${s.uri.query}');
          }),
    ]);

Widget _app(GoRouter router, {double scale = 1}) => MaterialApp.router(
      theme: AppTheme.light,
      routerConfig: router,
      builder: (c, child) => MediaQuery(
        data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true),
        child: ValueListenableBuilder(valueListenable: AppLanguage.changes, builder: (_, __, ___) => child!),
      ),
    );

Future<void> _say(WidgetTester t, String q) async {
  await t.enterText(find.byType(TextField), q);
  await t.testTextInput.receiveAction(TextInputAction.send);
  await _settle(t);
}

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 60));
  }
}

void _size(WidgetTester t, Size size) {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppLanguage.useEnglish(false);
    ChatSession.reset();
    MapFocus.picked.value = null;
    MapFocus.pointId.value = null;
  });
  tearDown(() => AppLanguage.useEnglish(false));

  group('Đọc điều khách kể', () {
    test('số ngày, số đêm', () {
      for (final (q, days) in [
        ('ở 1 đêm', 2), ('đi hai đêm', 3), ('2 ngày 1 đêm', 2), ('3n2d', 3), ('3 ngày', 3), ('đi trong 1 ngày', 1), //
        ('stay one night', 2), ('3 days 2 nights', 3),
      ]) {
        expect(_talk(q).days, days, reason: q);
      }
    });

    test('đơn vị giá không phải số ngày hay số người', () {
      for (final q in ['giá phòng bao nhiêu một đêm', 'thuê xe máy 1 ngày bao nhiêu', 'vé bao nhiêu một người', 'how much is a night', 'price per person']) {
        final t = _talk(q);
        expect((t.days, t.people), (null, null), reason: q);
      }
    });

    test('số người', () {
      for (final (q, people) in [
        ('đi 4 người', 4), ('nhà mình bốn người', 4), ('2 vợ chồng với 1 bé', 3), ('2 người lớn 2 trẻ em', 4), ('đi một mình', 1), //
        ('family of 4', 4), ('we are 3 people', 3), ('bé 3 tuổi', null),
      ]) {
        expect(_talk(q).people, people, reason: q);
      }
    });

    test('ngân sách cả chuyến khác giá phòng', () {
      expect(_talk('có 3 triệu đi 2 ngày').budget, 3000000);
      expect(_talk('homestay dưới 400k').budget, isNull);
      expect(_talk('phòng dưới 1 triệu').budget, isNull);
      expect(_talk('ngân sách 900k').budget, 900000);
    });
  });

  test('tách đúng từng điều cần, có hay không có dấu phẩy', () {
    expect(_needs(_first), [Need.stay, Need.boat]);
    expect(_needs('ở đảo bé 1 đêm đi ca nô từ đâu giá bao nhiêu'), [Need.stay, Need.boat]);
    expect(_needs('mai có tàu không, thuê xe ở đâu, quán nào ngon'), [Need.ferry, Need.bike, Need.eat]);
    expect(_needs('Chùa Hang ở đâu'), isEmpty);
    final asks = splitAsks(Question(_first)).asks;
    expect(asks.first.price, isFalse, reason: '"giá bao nhiêu" là hỏi ca nô, không phải phòng');
    expect(asks.last.price, isTrue);
  });

  group('Giá ca nô và giá tour', () {
    test('không câu nào lấy giá tour làm giá vé ca nô', () async {
      for (final q in ['ca nô bao nhiêu tiền', 'vé ca nô giá bao nhiêu', 'đi đảo bé hết bao nhiêu', 'tiền ca nô sang đảo bé', 'vé tàu qua đảo bé bao nhiêu', 'giá vé đi đảo bé']) {
        final r = await newChat().getResponse(q);
        expect(r.body, contains('chưa có giá vé ca nô đi lẻ'), reason: q);
        expect(r.body, contains('là giá tour'), reason: q);
        expect(r.body, isNot(contains('Lặn bình hơi')), reason: q);
      }
    });

    test('hỏi tour thì trả giá tour', () async {
      final r = await newChat().getResponse('tour đảo bé giá bao nhiêu');
      expect(r.route, '/booking?seg=tour');
      expect(r.body, contains('60.000 – 300.000đ'));
    });

    test('app chưa có giá ca nô nên không câu trả lời nào được ghi số tiền ca nô', () {
      expect(boatFare, isEmpty);
      expect(boatFareText(), isNot(matches(RegExp(r'\d'))));
    });
  });

  test('cảng cấm tàu: nói trước khi chỉ đường ca nô', () async {
    final r = await newChat(ferry: stopped).getResponse(_first);
    expect(r.body, startsWith('Cảng Sa Kỳ đang báo không xuất tàu'));
    expect(r.body, contains('BeEcolodge'));
  });

  group('Nút mở trang', () {
    test('câu mẫu có đủ nút bản đồ, chỗ ở, lập lịch', () async {
      final r = await newChat().getResponse(_first);
      expect(r.routes.map(routeLabel), ['Đường ra cảng Bến Đình', 'Nơi ở trên Đảo Bé', 'Bản đồ chỗ ở Đảo Bé', 'Lập lịch 2 ngày 1 đêm']);
      expect(r.calls.single.label, 'Gọi cảng Bến Đình');
    });

    test('hỏi chỗ ở, điểm tham quan cũng có nút bản đồ', () async {
      expect((await newChat().getResponse('chỗ ở')).routes, ['/booking?seg=stay', '/map?list=stay', '/trip/edit']);
      expect((await newChat().getResponse('Chùa Hang')).routes, ['/sight/sight_chuahang', '/map?point=sight_chuahang']);
    });

    testWidgets('nút mở đúng nơi: bản đồ lọc Đảo Bé, tab Dịch vụ lọc Đảo Bé', (t) async {
      late BuildContext context;
      final router = _router(Builder(builder: (c) {
        context = c;
        return const SizedBox();
      }));
      await t.pumpWidget(_app(router));
      openAppRoute(context, '/map?list=stay&island=small');
      final picked = MapFocus.picked.value!;
      expect(picked.label, 'Chỗ ở · Đảo Bé');
      expect(picked.placeIds, containsAll(['h2', 'h5']));
      expect(picked.placeIds.every((id) => placeOnSmallIsland(placeById(id)!)), isTrue);
      openAppRoute(context, '/booking?seg=stay&island=small');
      expect(BookingScreen.requestedSegment.value, 'stay');
      _size(t, const Size(360, 3000));
      await t.pumpWidget(_app(_router(const Scaffold(body: BookingScreen()))));
      await t.pump();
      expect(find.text('BeEcolodge'), findsOneWidget);
      expect(find.text('Homestay Cô Thuần'), findsNothing);
      // Lần sau mở không kèm đảo thì hiện tất cả.
      BookingScreen.requestedSegment.value = 'stay';
      await t.pump();
      expect(find.text('Homestay Cô Thuần'), findsOneWidget);
    });

    testWidgets('trang lập chuyến điền sẵn điều đã kể, lưu xong có chặng ngủ Đảo Bé', (t) async {
      _size(t, const Size(360, 2400));
      final chat = newChat();
      await chat.getResponse(_first);
      final route = (await chat.getResponse('đi 4 người')).routes.last;
      expect(route, '/trip/edit?days=2&people=4&stay=small');
      TripStore.instance.clear();
      final router = GoRouter(routes: [
        GoRoute(path: '/', builder: (_, __) => TripEditScreen(query: Uri.parse(route).queryParameters, now: () => _now)),
        GoRoute(path: '/trip', builder: (_, __) => const Text('chuyến đi')),
      ]);
      await t.pumpWidget(_app(router));
      await t.pump();
      expect(find.text('2 ngày 1 đêm'), findsOneWidget);
      expect(find.text('4 người'), findsOneWidget);
      expect(find.text('Chỗ ngủ trên Đảo Bé'), findsOneWidget);
      await t.tap(find.text('Xếp lịch cho tôi'));
      await t.pumpAndSettle();
      final plan = TripStore.instance.plan!;
      expect((plan.days, plan.people), (2, 4));
      expect(plan.places, {'h2'});
      expect(nightsOnSmallIsland(plan), [true]);
      TripStore.instance.clear();
    });

    test('giá trị lạ trên đường dẫn không làm hỏng trang', () {
      for (final q in [{'days': 'x', 'people': '-3', 'stay': 'abc', 'date': 'hôm qua'}, {'days': '99', 'people': '999', 'date': '2020-01-01'}]) {
        expect(() => TripEditScreen(query: q, now: () => _now), returnsNormally);
      }
    });
  });

  group('Giữ cuộc trò chuyện', () {
    testWidgets('bấm sang bản đồ rồi quay lại vẫn còn, và vẫn nhớ chuyện đã kể', (t) async {
      _size(t, const Size(360, 640));
      final session = _session();
      final router = _router(ChatScreen(session: session));
      await t.pumpWidget(_app(router));
      await _say(t, _first);
      expect(find.text('Chỗ ngủ trên Đảo Bé'), findsOneWidget);
      await t.ensureVisible(find.text('Bản đồ chỗ ở Đảo Bé'));
      await t.tap(find.text('Bản đồ chỗ ở Đảo Bé'));
      await _settle(t);
      expect(find.text('trang /map'), findsOneWidget);
      expect(MapFocus.picked.value?.smallIsland, isTrue);
      await t.tap(find.text('trang /map'));
      await _settle(t);
      expect(find.text(_first), findsOneWidget);
      await _say(t, 'giá phòng bao nhiêu');
      expect(find.textContaining('Giá nơi ở trên Đảo Bé'), findsOneWidget);
    });

    testWidgets('nút trò chuyện mới xoá hết và quên chuyện cũ', (t) async {
      final session = _session();
      await t.pumpWidget(_app(_router(ChatScreen(session: session))));
      expect(find.byTooltip('Trò chuyện mới, xoá nội dung hiện tại'), findsNothing);
      await _say(t, _first);
      await t.tap(find.byTooltip('Trò chuyện mới, xoá nội dung hiện tại'));
      await _settle(t);
      expect(find.text(_first), findsNothing);
      expect(session.isEmpty, isTrue);
      await _say(t, 'chỗ ở');
      expect(find.textContaining('Cô Thuần'), findsOneWidget);
    });

    test('không lưu gì vào máy', () async {
      final session = _session();
      await session.ask(_first);
      await session.ask('đi 4 người');
      final kept = await SharedPreferences.getInstance();
      expect(kept.getKeys().where((k) => k.contains('chat') || '${kept.get(k)}'.contains('Đảo Bé')), isEmpty);
    });
  });

  group('Đổi ngôn ngữ trong cửa sổ trò chuyện', () {
    testWidgets('bấm EN: các câu cũ được trả lời lại bằng tiếng Anh, vẫn nhớ chuyện đã kể', (t) async {
      final session = _session();
      await t.pumpWidget(_app(_router(ChatScreen(session: session))));
      await _say(t, _first);
      await _say(t, 'đi 4 người');
      await t.tap(find.text('EN'));
      await _settle(t);
      expect(AppLanguage.english, isTrue);
      expect(session.messages.length, 4);
      expect(session.messages[1].body, contains('Boat fare, not the tour price'));
      expect(session.messages[3].body, contains('sleeping on Đảo Bé, 4 people'));
      expect(find.text('Lý Sơn assistant'), findsOneWidget);
      await t.tap(find.text('VI'));
      await _settle(t);
      expect(session.messages[1].body, contains('Giá vé ca nô'));
    });

    test('gõ "English please" cũng đổi, gõ "nói tiếng Việt" thì đổi lại', () async {
      final session = _session();
      await session.ask('Chùa Hang');
      await session.ask('English please');
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(AppLanguage.english, isTrue);
      expect(session.typing, isFalse);
      expect(session.messages.length, 4);
      expect(session.messages[1].body, contains('cave'));
      expect(session.messages.last.body, contains('I will answer in English'));
      await session.ask('nói tiếng Việt đi');
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(AppLanguage.english, isFalse);
      expect(session.messages.last.body, contains('trả lời bằng tiếng Việt'));
    });

    test('hỏi bằng tiếng Anh khi app để tiếng Việt: có gợi ý đổi', () async {
      final session = _session();
      await session.ask('Where can I rent a motorbike?');
      expect(session.suggestions!.first, 'Answer in English');
      await session.ask(session.suggestions!.first);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(session.messages[1].body, contains('Rentals'));
      expect(session.suggestions, isNot(contains('Answer in English')));
      for (final q in ['homestay', 'tour', 'Pearl Hotel', 'lich tau hom nay']) {
        expect(looksEnglish(q), isFalse, reason: q);
      }
    });

    test('đang trả lời mà đổi thứ tiếng: không lẫn câu cũ, không bị treo', () async {
      final session = _session();
      final asking = session.ask(_first);
      AppLanguage.useEnglish(true);
      await asking;
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(session.typing, isFalse);
      expect(session.messages.length, 2);
      expect(session.messages.last.body, contains('Boat to Đảo Bé'));
    });
  });

  testWidgets('máy hẹp, chữ lớn: câu nhiều mục, bốn nút và thanh trên cùng vẫn vừa', (t) async {
    _size(t, const Size(320, 700));
    final r = await newChat().getResponse(_first);
    for (final english in [false, true]) {
      AppLanguage.useEnglish(english);
      await t.pumpWidget(_app(_router(Scaffold(body: SingleChildScrollView(child: ReplyBubble(r)))), scale: 2));
      expect(t.takeException(), isNull);
      final session = _session();
      await t.pumpWidget(_app(_router(ChatScreen(key: UniqueKey(), session: session)), scale: 2));
      await _say(t, _first);
      expect(t.takeException(), isNull);
    }
  });

  testWidgets('tên mục đọc là tiêu đề, không hiện dấu #', (t) async {
    final r = await newChat().getResponse(_first);
    await t.pumpWidget(_app(_router(Scaffold(body: SingleChildScrollView(child: ReplyBubble(r))))));
    expect(find.textContaining('#'), findsNothing);
    final title = t.widget<Text>(find.text('Ca nô sang Đảo Bé'));
    expect(title.style!.fontWeight, FontWeight.w700);
  });
}
