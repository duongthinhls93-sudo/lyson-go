import '../../../core/services/island_news.dart';
import '../../../core/services/language.dart';
import '../../../core/utils/vi_text.dart';
import 'chat_reply.dart';
import 'chat_text.dart';

const _ask =
    'tin tức|tin mới|tin mới nhất|tin gì mới|có tin gì|tin gì|tin nóng|bản tin|thời sự|có gì mới|có gì hot|báo nói|báo viết|báo đưa tin|báo chí|bài báo|tin hôm nay|tin lý sơn|tin về|đọc tin|cập nhật gì mới';
const _askEn = 'news|what s new|whats new|what is new|latest|headlines|any updates';

/// "Có tin gì mới", "báo nói gì về Lý Sơn". Hỏi tin tàu, tin trong app thì là chuyện khác.
bool asksNews(Question q) =>
    q.either(_ask, _askEn) &&
    !q.either(
        'tàu|ca nô|lịch tàu|cảng|app|ứng dụng|tin nhắn|nhắn tin|wifi|thông báo', 'ferry|ferries|boat|app|port|learn');

/// Chữ không nói lên bài báo viết về gì.
final _common = {
  ...'tin tức mới nhất có gì không báo nói viết đưa chí bài về ở trên của và là được cho thì nào sao thế bao giờ khi hôm nay vừa rồi dạo này gần đây lý sơn đảo cái chưa rồi đã đang sẽ bị '
          'với những các một mình bạn tôi em ơi ạ nhé à hả vậy đi ra vào lên xuống đâu chỗ ai mấy bao nhiêu hay như để từ này kia đó người muốn biết hỏi xem đọc hot thời sự nóng cập nhật lại còn nữa quảng ngãi '
          'năm tháng ngày giờ làm việc đến tới tại theo trong ngoài cùng phải cần nên rất quá lắm thật sự khách du lịch'
      .split(' '),
  ...'from any ve the a an is are of on in to for and what when where who how any news latest new about island ly son there do does did can i you it this that updates headlines today recently quang ngai tell me show'
      .split(' '),
};

List<String> _topics(Question q) => [
      for (final w in q.words)
        if (w.length > 1 && !_common.contains(w) && !RegExp(r'^\d+$').hasMatch(w)) w
    ];

List<String> _wordsOf(String s) => Question(s).words;

/// Bài có nhiều chữ trùng với câu hỏi nhất. Một chữ trùng dễ là tình cờ, nên cần
/// hai chữ đứng liền nhau trong cả câu hỏi lẫn tên bài.
List<NewsItem> newsAbout(Question q, List<NewsItem> items) {
  final topics = _topics(q);
  if (topics.isEmpty) return const [];
  String flat(Iterable<String> w) => ' ${(q.typedPlain ? w.map(foldVi) : w).join(' ')} ';
  final asked = flat(q.words);
  final found = <({NewsItem item, double score})>[];
  for (final item in items) {
    final title = flat(_wordsOf(item.title));
    final hit = [
      for (final w in topics)
        if (title.contains(flat([w]))) w
    ];
    if (hit.isEmpty) continue;
    var pairs = 0;
    for (var i = 0; i + 1 < q.words.length; i++) {
      final a = q.words[i], b = q.words[i + 1];
      if (!hit.contains(a) || !hit.contains(b)) continue;
      if (title.contains(flat([a, b])) && asked.contains(flat([a, b]))) pairs++;
    }
    // "Starlink ở Lý Sơn": tên riêng dài, không thể là một tiếng Việt trùng tình cờ.
    if (pairs == 0 && !(topics.length == 1 && topics.single.length > 7)) continue;
    final score = hit.toSet().length / topics.toSet().length + pairs * 0.25;
    if (hit.toSet().length / topics.toSet().length >= 0.6) found.add((item: item, score: score));
  }
  found.sort(
      (a, b) => b.score.compareTo(a.score) != 0 ? b.score.compareTo(a.score) : b.item.date.compareTo(a.item.date));
  return [for (final f in found) f.item];
}

String _day(DateTime d) => '${d.day}/${d.month}/${d.year}';

/// Đường dẫn kèm số thứ tự, để nút ghi đúng "Đọc bài 1".
List<String> _links(List<NewsItem> list) =>
    [for (final (i, n) in list.indexed) Uri.parse(n.url).replace(fragment: '${i + 1}').toString()];

String _list(List<NewsItem> list) => [
      for (final (i, n) in list.indexed)
        '• ${say('Bài ${i + 1}', 'Article ${i + 1}')}, ${_day(n.date)}: ${n.title} (${n.source})',
    ].join('\n');

String get _note => say('Mình chỉ biết tên bài, chưa đọc nội dung. Bấm nút để xem bài gốc.',
    'I only know the titles, not the articles. The pages are in Vietnamese.');

List<String> get _follow => AppLanguage.english
    ? const ['Upcoming festivals', 'Ferry times today']
    : const ['Sắp tới có lễ hội gì?', 'Lịch tàu hôm nay'];

Reply newsReply(Question q, List<NewsItem> items, DateTime now) {
  final recent = [
    for (final n in items)
      if (!n.date.isAfter(now)) n
  ];
  if (recent.isEmpty) {
    return Reply(
        say('Mình chưa tải được tin về Lý Sơn. Bạn thử lại khi có mạng.',
            'I could not load news about Lý Sơn. Try again when you are online.'),
        followUps: _follow);
  }
  final about = newsAbout(q, recent).take(3).toList();
  final asked = _topics(q).isNotEmpty;
  final list = about.isNotEmpty ? about : recent.take(3).toList();
  final lead = about.isNotEmpty
      ? say('Bài báo có nhắc tới điều bạn hỏi:', 'Articles about that:')
      : asked
          ? say('Mình chưa có bài nào đúng điều bạn hỏi. Tin mới nhất về Lý Sơn:',
              'I have no article about exactly that yet. The latest about Lý Sơn:')
          : say('Tin mới nhất về Lý Sơn:', 'The latest about Lý Sơn:');
  return Reply('$lead\n\n${_list(list)}',
      note: _note,
      route: _links(list).first,
      more: _links(list).skip(1).toList(),
      followUps: _follow,
      about: say('tin tức', 'news'));
}

/// Khi app không có câu trả lời mà có bài báo nói tới điều đó. Null khi không có bài nào đủ khớp.
Reply? newsInstead(Question q, List<NewsItem> items, DateTime now) {
  final list = newsAbout(q, [
    for (final n in items)
      if (!n.date.isAfter(now)) n
  ]).take(2).toList();
  if (list.isEmpty) return null;
  return Reply(
      '${say('Mình chưa có câu trả lời trong app, nhưng báo có bài nói tới chuyện này:', 'I do not have the answer in the app yet, but there is an article about it:')}\n\n${_list(list)}',
      note: _note,
      route: _links(list).first,
      more: _links(list).skip(1).toList(),
      followUps: _follow);
}
