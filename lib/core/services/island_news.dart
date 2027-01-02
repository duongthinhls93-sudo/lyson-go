import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;

import 'storage_service.dart';

/// Một bài báo về Lý Sơn: chỉ có tên bài, ngày, nguồn và đường dẫn.
class NewsItem {
  final String title, url, source, topic;
  final DateTime date;
  const NewsItem(
      {required this.title, required this.url, required this.source, required this.date, this.topic = 'visit'});

  /// Chỉ nhận trang của các nguồn đã chọn, giống tools/learn_daily.js.
  static const hosts = {'lyson.quangngai.gov.vn', 'baovanhoa.vn', 'vnexpress.net'};

  static NewsItem? parse(Object? json) {
    if (json
        case {
          'title': final String title,
          'url': final String url,
          'date': final String date,
          'source': final String source
        }) {
      final uri = Uri.tryParse(url), at = DateTime.tryParse(date);
      if (uri == null || at == null || uri.scheme != 'https' || !hosts.contains(uri.host) || title.isEmpty) return null;
      return NewsItem(title: title, url: url, source: source, date: at, topic: json['topic'] as String? ?? 'visit');
    }
    return null;
  }
}

/// Tin về Lý Sơn do máy chủ gom mỗi sáng (tools/learn_daily.js), để trợ lý có điều mới mà trả lời.
/// App chỉ tải danh sách về máy, không gửi câu hỏi của khách đi đâu.
class IslandNews {
  static const _url = 'https://raw.githubusercontent.com/duongthinhls93-sudo/lyson-go/main/assets/data/news.json';
  static const _key = 'island_news_cache';
  static const refreshEvery = Duration(hours: 3);

  /// Không tải được thì nghỉ một lúc, để khách sóng yếu không phải chờ ở từng câu hỏi.
  static const retryAfter = Duration(minutes: 5);

  static List<NewsItem>? _items;
  static DateTime? _nextTry;
  static Future<List<NewsItem>>? _inflight;

  static Future<List<NewsItem>> load() {
    final next = _nextTry;
    if (_items != null && next != null && DateTime.now().isBefore(next)) return Future.value(_items);
    return _inflight ??= _load().whenComplete(() => _inflight = null);
  }

  static Future<List<NewsItem>> _load() async {
    String? fresh;
    try {
      final r = await http.get(Uri.parse(_url)).timeout(const Duration(seconds: 5));
      if (r.statusCode == 200) fresh = utf8.decode(r.bodyBytes);
    } catch (_) {
      // Mất mạng: dùng bản đã lưu hoặc bản kèm theo app.
    }
    final ok = fresh != null && parse(fresh) != null;
    if (ok) StorageService.setString(_key, fresh);
    _nextTry = DateTime.now().add(ok ? refreshEvery : retryAfter);
    String? packed;
    try {
      packed = await rootBundle.loadString('assets/data/news.json');
    } catch (_) {}
    return _items = newest([fresh, StorageService.getString(_key), packed]);
  }

  /// Bản được kiểm tra gần đây nhất trong các bản đang có.
  static List<NewsItem> newest(List<String?> raws) {
    ({String at, List<NewsItem> items})? best;
    for (final raw in raws) {
      final p = raw == null ? null : parse(raw);
      if (p != null && (best == null || p.at.compareTo(best.at) > 0)) best = p;
    }
    return best?.items ?? const [];
  }

  static ({String at, List<NewsItem> items})? parse(String raw) {
    try {
      final json = jsonDecode(raw);
      if (json case {'checked_at': final String at, 'items': final List<Object?> items}) {
        return (
          at: at,
          items: [
            for (final i in items)
              if (NewsItem.parse(i) case final n?) n
          ]
        );
      }
    } catch (_) {}
    return null;
  }
}
