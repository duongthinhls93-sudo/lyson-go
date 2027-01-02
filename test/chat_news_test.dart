import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lyson_go/core/services/island_news.dart';
import 'package:lyson_go/core/services/language.dart';
import 'package:lyson_go/features/chat/data/chat_calendar.dart';
import 'package:lyson_go/features/chat/data/chat_reply.dart';
import 'package:lyson_go/features/chat/data/chat_service.dart';

final _now = DateTime(2027, 1, 2, 9);

ChatService _chat(Future<List<NewsItem>> Function() load) => ChatService(
    loadFerry: () async => throw 'mất mạng', loadWeather: () async => null, loadNews: load, now: () => _now);

List<NewsItem> _items(String raw) => IslandNews.parse(raw)?.items ?? const [];

void main() {
  setUp(() => AppLanguage.useEnglish(false));
  tearDown(() => AppLanguage.useEnglish(false));

  test('tệp tin kèm app đọc được, chỉ có trang đã cho phép', () {
    final raw = File('assets/data/news.json').readAsStringSync();
    final items = _items(raw);
    expect(items, isNotEmpty);
    expect(items.length, (jsonDecode(raw)['items'] as List).length);
  });

  test('bỏ bài ở trang lạ, đường dẫn hỏng, thiếu ngày', () {
    String one(String url, [String date = '2026-12-01']) => jsonEncode({
          'items': [
            {'title': 'Lý Sơn', 'url': url, 'date': date, 'source': 'X', 'topic': 'visit'}
          ],
          'checked_at': '2027-01-01T00:00:00Z'
        });
    expect(_items(one('https://baovanhoa.vn/a.html')), hasLength(1));
    expect(_items(one('https://trang-la.example/a.html')), isEmpty);
    expect(_items(one('http://baovanhoa.vn/a.html')), isEmpty);
    expect(_items(one('javascript:alert(1)')), isEmpty);
    expect(_items(one('https://baovanhoa.vn/a.html', 'hôm qua')), isEmpty);
    expect(_items('không phải json'), isEmpty);
  });

  test('không tải được tin thì trợ lý vẫn trả lời, không bịa tin', () async {
    for (final load in <Future<List<NewsItem>> Function()>[() async => throw 'mất mạng', () async => const []]) {
      final r = await _chat(load).getResponse('có tin gì mới ở lý sơn không');
      expect(r.text, contains('chưa'));
      expect(r.text, isNot(contains('Bài 1')));
    }
  });

  test('nút đọc bài ghi rõ bài nào, trang nào', () {
    expect(routeLabel('https://baovanhoa.vn/a.html#2'), 'Đọc bài 2');
    expect(routeLabel('https://vnexpress.net/a.html'), 'Đọc trên VnExpress');
    AppLanguage.useEnglish(true);
    expect(routeLabel('https://baovanhoa.vn/a.html#2'), 'Read article 2');
  });

  test('lễ sắp tới xếp theo ngày và không có lễ đã qua', () {
    for (final now in [_now, DateTime(2027, 3, 27), DateTime(2027, 12, 31), DateTime(2028, 2, 29)]) {
      final list = upcomingFeasts(now);
      expect(list.length, greaterThanOrEqualTo(feasts.length));
      for (var i = 1; i < list.length; i++) {
        expect(list[i].at.isBefore(list[i - 1].at), isFalse);
      }
    }
    expect(upcomingFeasts(_now).first.at, DateTime(2027, 2, 9));
  });
}
