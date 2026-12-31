import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lyson_go/core/services/language.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/core/utils/vi_text.dart';
import 'package:lyson_go/features/chat/data/chat_reply.dart';
import 'package:lyson_go/features/chat/data/chat_service.dart';
import 'package:lyson_go/features/chat/data/chat_session.dart';
import 'package:lyson_go/features/chat/data/chat_text.dart';
import 'package:lyson_go/features/chat/screens/chat_screen.dart';
import 'package:lyson_go/features/chat/widgets/reply_bubble.dart';

import 'chat_bank.dart';
import 'chat_bank_test.dart' show newChat, stopped;

/// Hỏi lần lượt trong cùng một cuộc trò chuyện, trả về câu trả lời cuối.
Future<ChatMessage> _ask(List<String> questions, {bool ban = false}) async {
  final chat = newChat(ferry: ban ? stopped : null);
  late ChatMessage last;
  for (final q in questions) {
    last = await chat.getResponse(q);
  }
  return last;
}

Widget _screen(Widget child, {double scale = 1}) => MaterialApp.router(
      theme: AppTheme.light,
      builder: (c, child) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
      routerConfig: GoRouter(routes: [GoRoute(path: '/', builder: (_, __) => child)]),
    );

void main() {
  setUp(() {
    AppLanguage.useEnglish(false);
    ChatSession.reset();
  });
  tearDown(() => AppLanguage.useEnglish(false));

  group('Cách viết câu hỏi', () {
    test('kiểu đặt dấu và chữ rời dấu đều về một kiểu', () {
      expect(tidyVi('Hoà Thuỷ'), 'hòa thủy');
      expect(tidyVi('quý khách, thuyền, khoẻ'), 'quý khách, thuyền, khỏe');
      expect(tidyVi('Ly\u0301 So\u031bn'), 'lý sơn');
    });

    test('viết tắt, gõ không dấu, gõ sai một chữ vẫn ra cùng câu trả lời', () async {
      final want = (await _ask(['lịch tàu ngày mai'])).body;
      for (final q in ['lich tau ngay mai', 'LỊCH TÀU NGÀY MAI?', 'lịch tàu mai ntn', 'lịhc tàu ngày mai', 'mai có tàu ko z']) {
        expect((await _ask([q])).body, want, reason: q);
      }
    });

    test('câu đúng thì không tự sửa chữ', () {
      expect(fixTypos(Question('lịch tàu'), {'lich', 'tau'}), isNull);
    });
  });

  group('Nhớ câu trước', () {
    test('hỏi nối tiếp vẫn hiểu đang nói về đâu', () async {
      expect((await _ask(['Chùa Hang', 'đường đi thế nào'])).body, allOf(contains('Chùa Hang'), contains('km')));
      expect((await _ask(['Chùa Hang ở đâu', 'còn Hang Câu'])).body, contains('Hang Câu'));
      expect((await _ask(['đảo bé', 'có chỗ ngủ không'])).body, allOf(contains('BeEcolodge'), isNot(contains('Cô Thuần'))));
      expect((await _ask(['tàu hôm nay', 'còn ngày mai'])).body, allOf(contains('09:00'), isNot(contains('07:15'))));
    });

    test('câu đủ ý thì không bị ghép với câu trước', () async {
      for (final q in ['lịch tàu hôm nay', 'quán ăn', 'thời tiết hôm nay', 'số công an']) {
        expect((await _ask(['Chùa Hang', q])).body, (await _ask([q])).body, reason: q);
      }
    });

    test('khẩn cấp luôn đứng đầu, đang nói chuyện gì cũng vậy', () async {
      for (final q in ['cấp cứu', 'có người đuối nước', 'cháy nhà']) {
        final r = await _ask(['tour đảo bé', q]);
        expect(r.body, startsWith('Gọi ngay 11'), reason: q);
        expect(r.calls.first.phone, matches(r'^11\d$'), reason: q);
      }
    });
  });

  test('hai việc trong một câu: trả lời cả hai, mỗi việc nhiều nhất ba nơi', () async {
    final r = await _ask(['quán ăn và chỗ ở']);
    expect(r.body, allOf(contains('Long Hiền'), contains('Cô Thuần')));
    expect('•'.allMatches(r.body).length, lessThanOrEqualTo(6));
  });

  group('Cảng cấm tàu', () {
    test('mọi câu về tàu đều báo ngừng trước và không kể giờ tàu', () async {
      for (final q in ['lịch tàu hôm nay', 'giá vé tàu', 'đi tàu mất bao lâu', 'hành lý lên tàu', 'mua vé ở đâu', 'bao giờ tàu chạy lại']) {
        final r = await _ask([q], ban: true);
        expect(r.body.toLowerCase(), matches('không xuất tàu|ngừng|chưa báo ngày tàu chạy lại'), reason: q);
        expect(r.text, isNot(matches(RegExp(r'\d\d:\d\d'))), reason: q);
      }
    });

    test('đường sang Đảo Bé cũng nhắc', () async {
      expect((await _ask(['đi đảo bé bằng gì'], ban: true)).body, startsWith('Cảng Sa Kỳ đang báo không xuất tàu'));
      expect((await _ask(['đi đảo bé bằng gì'])).body, isNot(contains('không xuất tàu')));
    });
  });

  test('không biết thì nói không biết, không đoán', () async {
    for (final q in ['giá vàng hôm nay', 'ai là tổng thống mỹ', '1+1 bằng mấy', 'asdf qwer', 'bitcoin']) {
      final r = await _ask([q]);
      expect(r.body, contains('chưa có thông tin'), reason: q);
      expect(r.route, isNull, reason: q);
    }
  });

  for (final (name, english, bank) in [
    ('tiếng Việt', false, [...taught, ...exam, ...exam2, ...complex]),
    ('tiếng Anh', true, [...taughtEnglish, ...examEnglish, ...exam2English, ...complexEnglish]),
  ]) {
    test('Mọi câu trả lời $name theo một khuôn', () async {
      AppLanguage.useEnglish(english);
      final bad = <String>[];
      final followUps = <String>{};
      final generic = say('Xem chi tiết', 'See details');
      for (final a in bank) {
        final chat = newChat();
        for (final q in a.before) {
          await chat.getResponse(q);
        }
        final r = await chat.getResponse(a.q);
        void need(bool ok, String why) => ok ? null : bad.add('${a.q}: $why\n    ${r.text.replaceAll('\n', ' ')}');
        final first = r.body.split('\n').first;
        need(r.body.trim() == r.body && r.body.isNotEmpty, 'trống hoặc thừa khoảng trắng');
        need(!first.startsWith('•') && !first.startsWith(' '), 'phải mở đầu bằng một câu');
        need(r.text.length <= 1150, 'dài ${r.text.length} chữ');
        need(!RegExp(r'null|\[|\]|\n\n\n').hasMatch(r.text), 'lẫn chữ của máy');
        need(!RegExp(r'\d\d:\d\d').hasMatch(r.body) || r.route != '/booking?seg=tau' || r.text.contains(say('kiểm tra lại với cảng', 'check with Sa Kỳ port')),
            'có giờ tàu mà không nhắc hỏi lại cảng');
        need(!RegExp(say(r'đ / (?:đêm|món|ngày)', r'VND / (?:night|dish|day)')).hasMatch(r.body) || r.text.contains(say('gọi hỏi', 'call')), 'có giá mà không nhắc gọi hỏi lại');
        need(r.route == null || routeLabel(r.route!) != generic || r.route!.startsWith('/sight/') || r.route!.startsWith('/place/'), 'nút "$generic" cho ${r.route}');
        need(r.routes.length <= 4 && r.routes.toSet().length == r.routes.length, 'nút thừa hoặc trùng: ${r.routes}');
        need({for (final x in r.routes) routeLabel(x)}.length == r.routes.length, 'hai nút cùng tên: ${r.routes.map(routeLabel)}');
        // Tên mục phải có nội dung bên dưới.
        need(!RegExp(r'^# [^\n]*(?:\n\n|\n# |$(?![\s\S]))', multiLine: true).hasMatch(r.body), 'mục trống');
        need(!r.text.contains('# '), 'lẫn dấu #');
        need(r.calls.every((c) => RegExp(r'^[\d. ]{3,}$').hasMatch(c.phone)), 'số gọi sai');
        followUps.addAll(r.followUps);
      }
      expect(bad, isEmpty, reason: bad.join('\n'));
      // Câu gợi ý nào trợ lý đưa ra thì chính nó phải trả lời được.
      for (final f in followUps) {
        expect((await _ask([f])).body, isNot(contains(say('chưa có thông tin về câu hỏi này', 'do not have information about this yet'))), reason: 'gợi ý "$f"');
      }
    });
  }

  group('Màn hình', () {
    testWidgets('gạch đầu dòng thẳng hàng, nút ghi rõ nơi tới, nút gọi', (t) async {
      await t.pumpWidget(_screen(Scaffold(
        body: SingleChildScrollView(
          child: ReplyBubble(ChatMessage.reply(Reply('Chỗ ở:\n\n• Cô Thuần\n  250.000đ / đêm\n• BeEcolodge',
              note: 'Nên gọi hỏi lại trước.', route: '/booking?seg=stay', calls: [(label: 'Gọi 0379 647 871', phone: '0379 647 871')]))),
        ),
      )));
      expect(find.text('Cô Thuần'), findsOneWidget);
      expect(t.getTopLeft(find.text('250.000đ\u00a0/\u00a0đêm')).dx, t.getTopLeft(find.text('Cô Thuần')).dx);
      expect(find.text('Xem nơi ở'), findsOneWidget);
      expect(find.text('Gọi 0379 647 871'), findsOneWidget);
      expect(t.getSize(find.ancestor(of: find.text('Xem nơi ở'), matching: find.byType(Container)).first).height, greaterThanOrEqualTo(44));
    });

    testWidgets('khẩn cấp: nút gọi đứng trước nút bản đồ', (t) async {
      final r = await _ask(['cấp cứu']);
      await t.pumpWidget(_screen(Scaffold(body: SingleChildScrollView(child: ReplyBubble(r)))));
      expect(t.getTopLeft(find.text('Gọi 115')).dy, lessThan(t.getTopLeft(find.text('Chỉ đường trên bản đồ')).dy + 1));
      expect(t.getTopLeft(find.text('Gọi 115')).dx, lessThanOrEqualTo(t.getTopLeft(find.text('Chỉ đường trên bản đồ')).dx));
    });

    testWidgets('máy hẹp, chữ lớn: câu trả lời dài vẫn vừa', (t) async {
      t.view.physicalSize = const Size(320, 700);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      for (final q in ['chỗ ở', 'cấp cứu', 'lịch tàu hôm nay', 'đảo bé']) {
        final r = await _ask([q]);
        await t.pumpWidget(_screen(Scaffold(body: SingleChildScrollView(child: ReplyBubble(r))), scale: 2));
        expect(t.takeException(), isNull, reason: q);
      }
    });

    testWidgets('hỏi xong thì thấy câu trả lời từ dòng đầu', (t) async {
      t.view.physicalSize = const Size(360, 640);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(_screen(const ChatScreen()));
      for (final q in ['cách dùng app', 'chỗ ở', 'cấp cứu']) {
        await t.enterText(find.byType(TextField), q);
        await t.testTextInput.receiveAction(TextInputAction.send);
        await t.pump();
        await t.pump(const Duration(milliseconds: 50));
        await t.pump(const Duration(milliseconds: 500));
        await t.pump(const Duration(milliseconds: 500));
        final asked = find.text(q).last;
        expect(t.getTopLeft(asked).dy, greaterThanOrEqualTo(56), reason: q);
        expect(t.getTopLeft(asked).dy, lessThan(520), reason: q);
      }
    });
  });
}
