import 'dart:math' as math;

import '../../../core/services/language.dart';
import '../../../core/utils/vi_text.dart';
import '../../booking/data/places.dart';
import '../../ferry/data/port_tips.dart';
import '../../handbook/data/handbook_data.dart';
import '../../listen/data/audio_guides.dart' show audioGuideFor;
import '../../listen/data/guide_texts.dart';
import '../../listen/data/stories.dart';
import '../../map/data/map_data.dart';
import '../../sights/data/sight_sections.dart';
import '../../sights/data/sights.dart';
import '../../specialty/data/specialties.dart';
import 'chat_text.dart';

/// Một đoạn nội dung có trong app, để trợ lý tra khi không có câu trả lời soạn sẵn.
class Passage {
  /// Tên mục: "Chùa Hang", "An toàn biển đảo"...
  final String title;
  final String text;
  final String route;
  final List<String> _words, _plain;
  Passage(String title, String text, String route) : this._(title, text, route, Question('$title $text'));
  Passage._(this.title, this.text, this.route, Question q)
      : _words = q.words,
        _plain = q.plain;
}

/// Mọi đoạn chữ khách đọc được trong app: điểm đến, câu chuyện, cẩm nang, lễ hội, đặc sản,
/// cơ sở, điểm trên bản đồ, mẹo đi tàu. Thêm nội dung vào app là trợ lý tra được ngay.
Iterable<Passage> _collect() sync* {
  for (final s in sights) {
    final route = '/sight/${s.id}', name = s.shownName.split(' (').first;
    yield Passage(name, s.shownIntro, route);
    for (final t in [...s.shownFacts, ...s.shownTips, if (s.shownNotice case final n?) n]) {
      yield Passage(name, t, route);
    }
    for (final part in s.sections) {
      for (final p in part.shownParagraphs) {
        yield Passage(name, p, route);
      }
    }
  }
  for (final s in stories) {
    final guide = audioGuideFor(s.id);
    if (guide == null) continue;
    for (final p in (AppLanguage.english ? guide.englishTranscript : guide.transcript).skip(1)) {
      yield Passage(tr(s.title), p, '/listen/${s.id}');
    }
  }
  for (final section in handbookSections) {
    for (final i in section.items) {
      yield Passage(tr(i.title), [tr(i.content), if (i.warning case final w?) tr(w)].join('\n\n'), '/handbook');
    }
  }
  for (final e in lySonEvents) {
    yield Passage(tr(e.name), '${tr(e.time)}. ${tr(e.description)}', '/handbook');
  }
  for (final s in specialties) {
    yield Passage(tr(s.name), [if (s.season.isNotEmpty) tr(s.season), ...s.about.map(tr)].join(' '), '/specialties');
    yield Passage(tr(s.name), s.buying.map(tr).join(' '), '/specialties');
  }
  for (final p in allPlaces) {
    if (p.description.isNotEmpty) yield Passage(p.shownName, '${p.shownDescription} ${p.shownTags}', '/place/${p.id}');
  }
  for (final p in mapPoints) {
    if (sightById(p.id) == null && placeOf(p) == null) {
      yield Passage(p.shownName, p.shownDescription, '/map?point=${p.id}');
    }
  }
  for (final t in PortTip.values) {
    yield Passage(t.title, t.text, '/booking?seg=tau');
  }
}

/// Từ có trong hầu hết câu hỏi, không nói lên khách hỏi chuyện gì.
final _common = Question('là gì có không ở đâu bao nhiêu thế nào cho tôi mình hỏi được và hay với của các những một cái này kia đó '
        'thì mà nào sao vậy ạ nhé nha bạn em anh chị ơi muốn cần xin biết nên hôm nay bây giờ khi lúc đi đến tới ra vào lên trên trong '
        'từ về người ta đang sẽ đã rồi còn nữa nhất rất quá lắm lý sơn đảo chỗ nơi điểm giùm giúp hả à ừ vì tại do như làm')
    .words
    .toSet();
final _commonPlain = {for (final w in _common) foldVi(w)};
const _commonEn = {
  'the', 'a', 'an', 'is', 'are', 'was', 'were', 'do', 'does', 'did', 'can', 'i', 'you', 'we', 'it', 'they', 'there', 'to', 'of', 'in', //
  'on', 'at', 'for', 'with', 'and', 'or', 'what', 'where', 'when', 'who', 'why', 'how', 'which', 'any', 'some', 'my', 'me', 'your',
  'have', 'has', 'be', 'about', 'tell', 'please', 'much', 'many', 'ly', 'son', 'island', 'this', 'that', 'from', 'get', 'go', 'will',
  'should', 'would', 'could', 'if', 'not', 'no', 'so', 'as', 'by', 'up', 'out', 'very', 'good', 'place', 'near',
};

class ChatIndex {
  final List<Passage> passages;
  final Map<String, int> _count = {}, _plainCount = {};

  ChatIndex(Iterable<Passage> all) : passages = all.toList() {
    for (final p in passages) {
      for (final w in p._words.toSet()) {
        _count[w] = (_count[w] ?? 0) + 1;
      }
      for (final w in p._plain.toSet()) {
        _plainCount[w] = (_plainCount[w] ?? 0) + 1;
      }
    }
  }

  static ChatIndex? _vi, _en;
  static int _size = 0;

  /// Dựng một lần cho mỗi thứ tiếng, dựng lại khi danh sách cơ sở hoặc bản đồ đổi.
  static ChatIndex get current {
    final size = allPlaces.length * 1000 + mapPoints.length;
    if (size != _size) _vi = _en = null;
    _size = size;
    return AppLanguage.english ? _en ??= ChatIndex(_collect()) : _vi ??= ChatIndex(_collect());
  }

  /// Các từ nói lên khách hỏi chuyện gì, sau khi bỏ từ chung và các từ trong [except].
  static List<String> keysOf(Question q, {List<String> except = const []}) {
    final known = {for (final e in except) ...Question(e).words, for (final e in except) ...Question(e).plain};
    final seen = <String>{};
    return [
      for (final (i, w) in q.words.indexed)
        if (!_common.contains(w) &&
            !_commonPlain.contains(w) &&
            !_commonEn.contains(w) &&
            !known.contains(w) &&
            !known.contains(q.plain[i]) &&
            !RegExp(r'^\d+[a-z]?$').hasMatch(w) &&
            seen.add(w))
          w,
    ];
  }

  double _rare(int count) => math.log((passages.length + 1) / (count + 0.5));

  /// Đoạn hợp nhất với câu hỏi. Null khi các từ chính trong câu không cùng có trong một đoạn
  /// nào: thà nói chưa biết còn hơn trả lời lạc đề.
  Passage? find(Question q) {
    // Mỗi từ chính: chữ, có dấu hay không, và độ hiếm.
    final keys = <({String word, bool plain, double weight})>[];
    final seen = <String>{};
    for (final (i, w) in q.words.indexed) {
      final english = AppLanguage.english;
      if ((english ? _commonEn : q.typedPlain ? _commonPlain : _common).contains(w) || !seen.add(w) || RegExp(r'^\d+$').hasMatch(w)) continue;
      final plain = english || q.typedPlain;
      final word = english ? q.plain[i] : w;
      if (q.typedPlain && !english && word.length < 3) continue;
      keys.add((word: word, plain: plain, weight: _rare((plain ? _plainCount : _count)[word] ?? 0)));
    }
    if (keys.isEmpty) return null;
    final total = keys.fold(0.0, (s, k) => s + k.weight);
    Passage? best;
    var bestScore = 0.0;
    for (final p in passages) {
      var sum = 0.0;
      var hits = 0;
      int? last;
      for (final k in keys) {
        final at = (k.plain ? p._plain : p._words).indexOf(k.word);
        if (at < 0) {
          last = null;
          continue;
        }
        hits++;
        sum += k.weight;
        // Hai từ đi liền nhau như trong câu hỏi thì chắc chắn hơn.
        if (last != null && at == last + 1) sum += 1.5;
        last = at;
      }
      final enough = keys.length == 1 ? hits == 1 && keys.single.weight > 4 : hits >= 2 && sum / total >= 0.7 && sum >= 6.5;
      if (!enough) continue;
      final score = sum - p._words.length / 120;
      if (score > bestScore) {
        bestScore = score;
        best = p;
      }
    }
    return best;
  }
}
