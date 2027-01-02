import 'package:flutter_test/flutter_test.dart';
import 'package:lyson_go/core/services/island_news.dart';
import 'package:lyson_go/core/services/language.dart';
import 'package:lyson_go/features/booking/data/ferry_service.dart';
import 'package:lyson_go/features/chat/data/chat_service.dart';
import 'package:lyson_go/features/home/data/weather_service.dart';

import 'chat_bank.dart';

final _schedule = FerrySchedule.fromJson({
  'scraped_at': '2026-12-21T21:30:00Z',
  'sea_status': {'level': 'ok', 'message': 'Biển êm', 'detail': '', 'updated_at': '2026-12-21T21:30:00Z'},
  'days': [
    for (final (date, display, out, back) in [
      ('2026-12-22', '22/12/2026', ['10:30', '07:15'], ['13:30']),
      ('2026-12-23', '23/12/2026', ['09:00'], ['14:30']),
    ])
      {
        'date': date,
        'display': display,
        'ferries': [
          for (final t in out) {'depart': t, 'from': 'Sa Kỳ', 'to': 'Lý Sơn', 'duration': '35 phút', 'price': '180.000đ'},
          for (final t in back) {'depart': t, 'from': 'Lý Sơn', 'to': 'Sa Kỳ', 'duration': '35 phút', 'price': '180.000đ'},
        ],
      },
  ],
});

/// Cảng đang cấm tàu.
final stopped = FerrySchedule.fromJson({
  'scraped_at': '2026-12-21T21:30:00Z',
  'sea_status': {
    'level': 'suspended',
    'message': 'Không xuất tàu',
    'detail': 'Cảng thông báo không xuất tàu từ ngày 22/12/2026 cho đến khi có thông báo mới.',
    'updated_at': '2026-12-21T21:30:00Z',
  },
  'days': <Object>[],
});

final _weather = WeatherNow(
  temp: 27, tempMin: 24, tempMax: 29, windSpeed: 4, windDirection: 45, weatherCode: 1, isDay: true, //
  waveHeight: 1.2, waveMax: 1.5, fetchedAt: DateTime.now(),
);

final news = [
  for (final (title, date, topic, url) in [
    ('Công bố quyết định công nhận đặc khu Lý Sơn đạt đô thị loại III', '2026-12-20', 'visit', 'https://lyson.quangngai.gov.vn/a.html'),
    ('Viettel Quảng Ngãi đề xuất giải pháp ứng dụng Internet vệ tinh Starlink tại Lý Sơn', '2026-12-10', 'visit', 'https://lyson.quangngai.gov.vn/b.html'),
    ('Lý Sơn tổ chức giải chạy quanh đảo', '2026-12-09', 'event', 'https://baovanhoa.vn/c.html'),
    ('Nông dân Lý Sơn tất bật khôi phục vụ tỏi sau mưa lũ', '2026-12-04', 'alert', 'https://baovanhoa.vn/d.html'),
  ])
    NewsItem(title: title, url: url, source: url.contains('baovanhoa') ? 'Báo Văn Hóa' : 'Trang thông tin đặc khu Lý Sơn', date: DateTime.parse(date), topic: topic),
];

ChatService newChat({FerrySchedule? ferry}) =>
    ChatService(loadFerry: () async => ferry ?? _schedule, loadWeather: () async => _weather, loadNews: () async => news, now: () => DateTime(2026, 12, 22, 5));

/// Null khi trả lời đúng, ngược lại là lý do sai.
Future<String?> check(Ask a) async {
  final chat = newChat();
  for (final q in a.before) {
    await chat.getResponse(q);
  }
  final r = await chat.getResponse(a.q);
  bool match(String p) => RegExp(p, caseSensitive: false).hasMatch(r.text);
  final why = [
    if (a.to case final to? when !(r.route ?? '').startsWith(to)) 'mở ${r.route}, cần $to',
    for (final p in a.has)
      if (!match(p)) 'thiếu "$p"',
    for (final p in a.no)
      if (match(p)) 'thừa "$p"',
  ];
  if (why.isEmpty) return null;
  final text = r.text.replaceAll('\n', ' ');
  return '${[...a.before, a.q].join(' → ')}\n    ${why.join('; ')}\n    ${text.length > 150 ? '${text.substring(0, 150)}…' : text}';
}

Future<List<String>> wrong(List<Ask> bank) async => [
      for (final a in bank)
        if (await check(a) case final w?) w,
    ];

void main() {
  setUp(() => AppLanguage.useEnglish(false));
  tearDown(() => AppLanguage.useEnglish(false));

  for (final (name, english, bank) in [
    ('dạy', false, taught),
    ('thi', false, exam),
    ('dạy, tiếng Anh', true, taughtEnglish),
    ('thi, tiếng Anh', true, examEnglish),
    ('thi 2', false, exam2),
    ('thi 2, tiếng Anh', true, exam2English),
    ('nhiều ý', false, complex),
    ('nhiều ý, tiếng Anh', true, complexEnglish),
    ('bài mới', false, webTaught),
    ('bài mới, tiếng Anh', true, webTaughtEnglish),
  ]) {
    test('Bộ câu $name', () async {
      AppLanguage.useEnglish(english);
      final bad = await wrong(bank);
      // ignore: avoid_print
      print('KẾT QUẢ $name: đúng ${bank.length - bad.length}/${bank.length}');
      expect(bad, isEmpty, reason: '\n${bad.join('\n')}');
    });
  }
}
