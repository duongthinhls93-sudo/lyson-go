import '../../../core/services/island_news.dart';
import '../../../core/services/language.dart';
import '../../../core/utils/lunar.dart';
import 'chat_ferry.dart' show dayIn;
import 'chat_reply.dart';
import 'chat_text.dart';

/// Các ngày lễ của đảo theo âm lịch, lấy từ sách Địa chí huyện Lý Sơn như trong Cẩm nang.
typedef Feast = ({String vi, String en, int month, int from, int to, String key, String keyEn});

const feasts = <Feast>[
  (
    vi: 'Đua thuyền tứ linh ở An Hải và An Vĩnh',
    en: 'Boat race in An Hải and An Vĩnh',
    month: 1,
    from: 4,
    to: 7,
    key: 'đua thuyền|tứ linh|đua ghe',
    keyEn: 'boat race|boat racing|dragon boat'
  ),
  (
    vi: 'Hội dồi bòng ở An Hải, buổi chiều',
    en: 'Pomelo game in An Hải, in the afternoon',
    month: 1,
    from: 7,
    to: 7,
    key: 'dồi bòng',
    keyEn: 'pomelo game|pomelo'
  ),
  (
    vi: 'Hai làng đua thuyền chung',
    en: 'Joint boat race of the two villages',
    month: 1,
    from: 8,
    to: 8,
    key: 'đua thuyền|tứ linh|đua ghe',
    keyEn: 'boat race|boat racing|dragon boat'
  ),
  (
    vi: 'Khao lề thế lính Hoàng Sa ở đình An Hải',
    en: 'Khao lề thế lính ceremony in An Hải',
    month: 2,
    from: 19,
    to: 20,
    key: 'khao lề|khao lề thế lính|lễ khao lề|lễ hoàng sa|lính hoàng sa',
    keyEn: 'khao le|hoang sa ceremony|hoang sa festival|hoang sa soldiers'
  ),
  (
    vi: 'Lễ chính ở Lân Vĩnh Hòa',
    en: 'Main ceremony at Lân Vĩnh Hòa',
    month: 2,
    from: 25,
    to: 25,
    key: 'lân vĩnh hòa|vĩnh hòa',
    keyEn: 'vinh hoa'
  ),
  (
    vi: 'Khao lề thế lính Hoàng Sa ở đình An Vĩnh',
    en: 'Khao lề thế lính ceremony in An Vĩnh',
    month: 3,
    from: 15,
    to: 16,
    key: 'khao lề|khao lề thế lính|lễ khao lề|lễ hoàng sa|lính hoàng sa',
    keyEn: 'khao le|hoang sa ceremony|hoang sa festival|hoang sa soldiers'
  ),
];

const _weekVi = ['thứ Hai', 'thứ Ba', 'thứ Tư', 'thứ Năm', 'thứ Sáu', 'thứ Bảy', 'Chủ nhật'];
const _weekEn = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
const _monthsEn = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December'
];

String _full(DateTime d) => say('${_weekVi[d.weekday - 1]}, ${d.day}/${d.month}/${d.year}',
    '${_weekEn[d.weekday - 1]}, ${d.day} ${_monthsEn[d.month - 1]} ${d.year}');
String _short(DateTime d) => say('${d.day}/${d.month}', '${d.day} ${_monthsEn[d.month - 1]}');

/// "ngày 4/4 đến 5/4/2027". Tháng thiếu không có ngày cuối thì lùi một ngày.
String _span(Feast f, int year) {
  final a = fromLunar(f.from, f.month, year)!, b = fromLunar(f.to, f.month, year) ?? a;
  return a == b ? _full(a) : say('${_short(a)} đến ${_short(b)}/${b.year}', '${_short(a)} to ${_short(b)} ${b.year}');
}

String _lunarDay(int day, int month) => say(
    month == 1 && day <= 10
        ? 'mùng $day Tết'
        : 'ngày $day tháng ${month == 1 ? 'Giêng' : month == 12 ? 'Chạp' : '$month'} âm lịch',
    month == 1 && day <= 10 ? 'day $day of Tết' : 'day $day of lunar month $month');
String _lunarOf(Feast f) => f.from == f.to
    ? _lunarDay(f.from, f.month)
    : f.month == 1
        ? say('mùng ${f.from} đến mùng ${f.to} Tết', 'days ${f.from} to ${f.to} of Tết')
        : say('${f.from} và ${f.to} tháng ${f.month} âm lịch', 'days ${f.from} and ${f.to} of lunar month ${f.month}');

/// Các lễ từ hôm nay trở đi, gần nhất trước.
List<({Feast feast, int year, DateTime at})> upcomingFeasts(DateTime now) {
  final today = DateTime(now.year, now.month, now.day), year = toLunar(today).year;
  return [
    for (final y in [year, year + 1])
      for (final f in feasts)
        if (fromLunar(f.to, f.month, y) case final end? when !end.isBefore(today))
          (feast: f, year: y, at: fromLunar(f.from, f.month, y)!),
  ]..sort((a, b) => a.at.compareTo(b.at));
}

const _when =
    'khi nào|ngày nào|ngày mấy|ngày bao nhiêu|bao giờ|mấy hôm nữa|mấy ngày nữa|bao nhiêu ngày nữa|còn bao nhiêu ngày|còn mấy ngày|bao lâu nữa|rơi vào|tháng mấy|tháng nào|hôm nào|ngày dương|dương lịch|là ngày|mùng mấy|lúc nào|thứ mấy|mấy dương';
const _whenEn =
    'when|what day|what date|which day|which date|which month|date|dates|how many days|how long until|january|february|solar';
const _ferryVi = 'tàu|vé|ca nô|phòng|giá', _ferryEn = 'ferry|ferries|ticket|tickets|room|price';

String get _changes => say('Có năm ngày lễ dời vài hôm, nên hỏi trước khi đặt vé.',
    'Some years the dates move by a few days, so ask before you buy tickets.');
List<String> get _follow =>
    AppLanguage.english ? const ['Festivals', 'Ferry times today'] : const ['Lễ hội trên đảo', 'Lịch tàu hôm nay'];

/// Năm khách nói tới: "2027", "năm sau". Null thì lấy lần sắp tới.
int? _yearIn(Question q, DateTime now) {
  final m = RegExp(r'(?<!\d)(20\d\d)(?!\d)').firstMatch(q.text);
  if (m != null) return int.parse(m[1]!);
  return q.either('năm sau|sang năm|năm tới', 'next year') ? now.year + 1 : null;
}

/// Câu hỏi về ngày âm, ngày Tết, ngày lễ. Null khi câu không hỏi chuyện đó.
Reply? calendarReply(Question q, DateTime now, {List<NewsItem> news = const []}) {
  if (q.either(_ferryVi, _ferryEn)) return null;
  return _known(q, now) ??
      _convert(q, now) ??
      _tet(q, now) ??
      _feast(q, now) ??
      _inMonth(q, now) ??
      _upcoming(q, now, news);
}

Reply _dated(String body, {String? note, String? about}) =>
    Reply(body, note: note, route: '/handbook', followUps: _follow, about: about);

/// Các ngày lễ chung của cả nước, tính theo âm lịch.
const _national = <(String, String, String, String, int, int)>[
  ('Giỗ Tổ Hùng Vương', 'Hùng Kings Day', 'giỗ tổ|hùng vương', 'hung kings|hung king', 10, 3),
  ('Tết Đoan Ngọ', 'Đoan Ngọ festival', 'đoan ngọ|giết sâu bọ', 'doan ngo', 5, 5),
  ('Lễ Vu Lan', 'Vu Lan', 'vu lan|xá tội vong nhân', 'vu lan', 15, 7),
  ('Trung thu', 'Mid-Autumn Festival', 'trung thu', 'mid autumn|moon festival', 15, 8),
  ('Ông Công ông Táo', 'Kitchen Gods Day', 'ông táo|ông công|đưa ông táo', 'kitchen gods|kitchen god', 23, 12),
];

/// "Trung thu năm sau ngày mấy".
Reply? _known(Question q, DateTime now) {
  for (final (vi, en, key, keyEn, d, m) in _national) {
    if (!q.either(key, keyEn)) continue;
    if (q.length > 7 && !q.either('$_when|mấy|ngày', _whenEn)) return null;
    final today = DateTime(now.year, now.month, now.day), asked = _yearIn(q, now);
    var at = fromLunar(d, m, asked ?? now.year - 1);
    for (var y = now.year; asked == null && (at == null || at.isBefore(today)); y++) {
      at = fromLunar(d, m, y);
    }
    if (at == null) return null;
    return _dated(say('$vi, ngày $d tháng ${m == 12 ? 'Chạp' : '$m'} âm lịch, là ${_full(at)}.',
        '$en, day $d of lunar month $m, is ${_full(at)}.'));
  }
  return null;
}

/// Đổi ngày âm sang dương và ngược lại.
Reply? _convert(Question q, DateTime now) {
  final text = q.text;
  const months = {'giêng': 1, 'chạp': 12, 'gieng': 1, 'chap': 12, 'tư': 4};
  final lunar = q.either('âm lịch|âm|ngày âm|lịch âm', 'lunar|lunar calendar');
  final full = RegExp(r'rằm|ram ').hasMatch(text);
  final day = RegExp(
          r'(?:ngày |mùng |mồng |ngay |mung )?(\d{1,2}|rằm|ram)(?: tháng| thang|) (\d{1,2}|giêng|chạp|gieng|chap|tư)(?= |$)')
      .firstMatch(text);
  if (day != null && (lunar || full || months.containsKey(day[2])) && !q.has('dương lịch là|dương là')) {
    final d = int.tryParse(day[1]!) ?? 15, m = int.tryParse(day[2]!) ?? months[day[2]]!;
    if (d >= 1 && d <= 30 && m >= 1 && m <= 12 && q.either('$_when|dương', _whenEn)) {
      final today = DateTime(now.year, now.month, now.day), year = toLunar(today).year;
      final asked = _yearIn(q, now);
      var at = fromLunar(d, m, asked ?? year);
      if (asked == null && (at == null || at.isBefore(today))) at = fromLunar(d, m, year + 1);
      if (at == null) return null;
      return _dated(say(
          '${d == 15 ? 'Rằm' : 'Ngày $d'} tháng ${m == 1 ? 'Giêng' : m == 12 ? 'Chạp' : '$m'} âm lịch là ${_full(at)}.',
          'Day $d of lunar month $m is ${_full(at)}.'));
    }
  }
  if (!lunar || !q.either('hôm nay|mai|ngày mai|mấy|ngày mấy|bao nhiêu|là ngày', 'today|tomorrow|what|date')) {
    return null;
  }
  if (q.either('lễ|hội|lễ hội|khao lề|đua thuyền|tỏi|tết', 'festival|festivals|garlic|ceremony|race|new year|tet')) {
    return null;
  }
  final at = dayIn(q, now) ?? DateTime(now.year, now.month, now.day), l = toLunar(at);
  return _dated(say(
      '${_full(at)[0].toUpperCase()}${_full(at).substring(1)} là ngày ${l.day} tháng ${l.month == 1 ? 'Giêng' : l.month == 12 ? 'Chạp' : '${l.month}'}${l.leap ? ' nhuận' : ''} năm ${lunarYearName(l.year)}.',
      '${_full(at)} is day ${l.day} of lunar month ${l.month}${l.leap ? ' (leap)' : ''}, year ${lunarYearName(l.year)}.'));
}

/// "Tết năm nay ngày nào", "mùng 4 Tết là thứ mấy", "mấy hôm nữa Tết".
Reply? _tet(Question q, DateTime now) {
  if (!q.either('tết|tết nguyên đán|tết âm|mùng|mồng', 'tet|lunar new year') ||
      q.either('tết dương|tết tây|trung thu|đoan ngọ|đua thuyền|dồi bòng|khao lề', 'mid autumn|boat race')) {
    return null;
  }
  final today = DateTime(now.year, now.month, now.day);
  final nth = RegExp(r'(?:mùng|mồng|mung|mong|day) (\d{1,2})').firstMatch(q.text);
  // "Mùng 4 Tết có gì": cũng nói ngày, kèm các lễ.
  final whatOn = nth != null && q.either('có gì|chơi gì|lễ gì|làm gì', 'what is on|what to do|what happens');
  if (!whatOn && !q.either(_when, _whenEn)) return null;
  final n = nth == null ? 1 : int.parse(nth[1]!);
  if (n < 1 || n > 15) return null;
  var year = _yearIn(q, now) ?? today.year;
  var at = fromLunar(n, 1, year)!;
  if (_yearIn(q, now) == null && at.isBefore(today)) at = fromLunar(n, 1, ++year)!;
  final left = at.difference(today).inDays;
  final first = [
    for (final f in feasts)
      if (f.month == 1) f
  ];
  return _dated(
    '${say('Mùng $n Tết ${lunarYearName(year)} là ${_full(at)}.', 'Day $n of Tết ${lunarYearName(year)} is ${_full(at)}.')}'
    '${left > 0 && left < 400 ? say(' Còn $left ngày nữa.', ' That is $left days from now.') : ''}'
    '${n != 1 && !whatOn ? '' : '\n\n${say('Dịp này đảo có', 'On the island at Tết')}:\n\n${[
        for (final f in first) '• ${say(f.vi, f.en)}: ${_span(f, year)}'
      ].join('\n')}'}',
    note: say('Tết rơi vào mùa biển động, tàu có thể dừng nhiều ngày. Nên để dư ngày về.',
        'Tết falls in the rough sea season and ferries may stop for days. Leave spare days for the trip back.'),
    about: say('dịp Tết', 'Tet'),
  );
}

/// "Lễ khao lề 2027 ngày nào".
Reply? _feast(Question q, DateTime now) {
  if (!q.either(_when, _whenEn)) return null;
  final list = [
    for (final f in feasts)
      if (q.either(f.key, f.keyEn)) f
  ];
  if (list.isEmpty) return null;
  final today = DateTime(now.year, now.month, now.day), last = list.last;
  var year = _yearIn(q, now) ?? toLunar(today).year;
  if (_yearIn(q, now) == null && fromLunar(last.to, last.month, year)!.isBefore(today)) year++;
  return _dated(
      say('Ngày lễ năm $year, tính theo âm lịch:\n\n', 'Dates in $year, set by the lunar calendar:\n\n') +
          [for (final f in list) '• ${say(f.vi, f.en)}: ${_span(f, year)}, ${say('tức', 'which is')} ${_lunarOf(f)}']
              .join('\n'),
      note: _changes,
      about: say('lễ hội', 'festivals'));
}

const _feastVi = 'lễ|lễ hội|lễ gì|ngày lễ|hội|sự kiện|lễ nào',
    _feastEn = 'festival|festivals|event|events|ceremony|ceremonies';

/// "Tháng 3 có lễ gì": tháng dương, trừ khi khách nói âm lịch.
Reply? _inMonth(Question q, DateTime now) {
  if (!q.either(_feastVi, _feastEn)) return null;
  final m = RegExp(r'(?:tháng|thang) (\d{1,2})(?! ?\d)').firstMatch(q.text);
  var month = m == null
      ? (q.either('tháng này', 'this month')
          ? now.month
          : q.either('tháng sau|tháng tới', 'next month')
              ? now.month % 12 + 1
              : 0)
      : int.parse(m[1]!);
  if (month == 0) {
    month =
        _monthsEn.indexWhere((n) => q.hasEn(n == 'May' || n == 'March' ? 'in ${n.toLowerCase()}' : n.toLowerCase())) +
            1;
  }
  if (month < 1 || month > 12) return null;
  final lunar = q.either('âm lịch|âm', 'lunar');
  final list = upcomingFeasts(now).where((e) => lunar ? e.feast.month == month : e.at.month == month).toList();
  final seen = <String>{};
  final rows = [
    for (final e in list)
      if (seen.add(e.feast.vi)) '• ${say(e.feast.vi, e.feast.en)}: ${_span(e.feast, e.year)} (${_lunarOf(e.feast)})'
  ];
  final name = say('Tháng $month${lunar ? ' âm lịch' : ''}', lunar ? 'Lunar month $month' : _monthsEn[month - 1]);
  if (rows.isNotEmpty) {
    return _dated('$name ${say('có', 'has')}:\n\n${rows.join('\n')}',
        note: _changes, about: say('lễ hội', 'festivals'));
  }
  return _dated(
      '${say('$name mình chưa thấy lễ hội lớn nào của đảo.', 'I know of no big island festival in $name.')}\n\n${say('Sắp tới có', 'Coming up')}:\n\n${_next(now)}',
      note: _changes,
      about: say('lễ hội', 'festivals'));
}

String _next(DateTime now) =>
    upcomingFeasts(now).take(4).map((e) => '• ${say(e.feast.vi, e.feast.en)}: ${_span(e.feast, e.year)}').join('\n');

/// "Sắp tới có sự kiện gì": lễ của đảo, kèm bài báo mới về sự kiện.
Reply? _upcoming(Question q, DateTime now, List<NewsItem> news) {
  if (!q.either('$_feastVi|hoạt động gì', _feastEn) ||
      !q.either(
          'sắp tới|sắp|tới đây|sắp diễn ra|gần nhất|dịp tới|sự kiện|thời gian tới|đang có|hôm nay|tuần này|cuối tuần',
          'upcoming|next|coming|soon|event|events|today|this week')) {
    return null;
  }
  final fresh = [
    for (final n in news)
      if (n.topic == 'event' && !n.date.isAfter(now) && now.difference(n.date).inDays <= 45) n
  ].take(2).toList();
  return Reply(
      '${say('Lễ hội sắp tới trên đảo', 'Coming up on the island')}:\n\n${_next(now)}'
      '${fresh.isEmpty ? '' : '\n\n${say('Báo vừa đưa', 'In the news')}:\n\n${[
          for (final n in fresh) '• ${n.title} (${n.source})'
        ].join('\n')}'}',
      note: _changes,
      route: '/handbook',
      more: [for (final n in fresh) n.url],
      followUps: _follow,
      about: say('lễ hội', 'festivals'));
}
