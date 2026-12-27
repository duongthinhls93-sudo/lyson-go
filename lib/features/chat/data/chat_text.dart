import '../../../core/services/language.dart';
import '../../../core/utils/vi_text.dart';

/// Cách viết tắt và viết trại khách hay gõ. Đổi ra chữ đủ trước khi hiểu câu.
const _short = {
  'k': 'không', 'ko': 'không', 'kh': 'không', 'hok': 'không', 'hong': 'không', 'hông': 'không', 'hem': 'không', 'khum': 'không', //
  'dc': 'được', 'đc': 'được', 'đk': 'được', 'dk': 'được', 'đươc': 'được',
  'bn': 'bao nhiêu', 'bnh': 'bao nhiêu', 'bnhiu': 'bao nhiêu', 'nhiu': 'bao nhiêu', 'nhiêu': 'bao nhiêu', 'nhiêo': 'bao nhiêu',
  'j': 'gì', 'r': 'rồi', 'mik': 'mình', 'mk': 'mình', 'mjk': 'mình', 'vs': 'với', 'cx': 'cũng', 'ng': 'người', 'nc': 'nước',
  'ntn': 'như thế nào', 'tn': 'thế nào', 'bh': 'bao giờ', 'trc': 'trước', 'lm': 'làm', 'hnay': 'hôm nay', 'hn': 'hôm nay',
  'đt': 'điện thoại', 'dt': 'điện thoại', 'sđt': 'số điện thoại', 'sdt': 'số điện thoại', 'phone': 'điện thoại', 'ks': 'khách sạn',
  'hsty': 'homestay', 'ls': 'lý sơn', 'canô': 'ca nô', 'cano': 'ca nô',
  'mướn': 'thuê', 'bự': 'to', 'zậy': 'vậy',
};

final _words = RegExp(r'[0-9]+(?:[.,][0-9]+)*[a-zà-ỹđ]*|[a-zà-ỹđ]+');

List<String> _split(String s) => [for (final m in _words.allMatches(tidyVi(s))) m[0]!];

/// Cụm từ khoá đã tách chữ, giữ lại để không phải tách nhiều lần.
final _phrases = <String, List<({List<String> words, List<String> plain, int length})>>{};

List<({List<String> words, List<String> plain, int length})> _parse(String alternatives) =>
    _phrases[alternatives] ??= [
      for (final p in alternatives.split('|'))
        if (_split(p) case final w when w.isNotEmpty) (words: w, plain: [for (final x in w) foldVi(x)], length: w.join(' ').length),
    ];

/// Từ ngắn dễ nhầm khi gõ không dấu (tôi/tỏi, mua/mưa, cho/chợ), chỉ nhận khi có dấu.
const _needAccent = {
  'tỏi', 'mưa', 'gió', 'giá', 'quà', 'ăn', 'chợ', 'lễ', 'hội', 'tết', 'mai', 'về', 'chùa', 'lăng', 'đền', 'ngủ', 'rẻ', 'ốc', 'cơm', 'bé', //
  'mẹo', 'cứu', 'quán', 'phòng', 'bơi', 'sét', 'đói', 'chó', 'mèo', 'cũ', 'leo', 'nó', 'đó',
};

/// Từ ghép mà một chữ trong đó mang nghĩa khác: "hành lý" không phải củ hành.
final _compounds = RegExp(r'^(hành (lý|lí|trình|khách|chính)|phòng (vé|khám|chống))$');
final _compoundsBefore = RegExp(r'^(khởi hành|đồng hành|biên phòng|đề phòng|vỏ ốc|nấu ăn|stock market)$');

/// Vị trí một cụm từ trong câu.
typedef Hit = ({int at, int count, int length});

/// Một câu khách hỏi, đã đưa về chữ đủ và cùng một kiểu dấu.
class Question {
  final String raw;
  final List<String> words;
  final List<String> plain;
  Question._(this.raw, this.words) : plain = [for (final w in words) foldVi(w)];

  factory Question(String input) {
    final typed = _split(input);
    if (AppLanguage.english && !typed.any((w) => foldVi(w) != w)) return Question._(input, typed);
    final out = <String>[];
    for (final (i, w) in typed.indexed) {
      final before = i == 0 ? '' : typed[i - 1];
      final afterNumber = RegExp(r'^\d+([.,]\d+)*$').hasMatch(before);
      if (w == 'k' && afterNumber) {
        out.last = '${out.last}k'; // "300 k" là 300 nghìn.
      } else if (w == 'h' && (before == 'mấy' || before == 'may' || afterNumber)) {
        out.add('giờ');
      } else if ((w == 'nhiêu' || w == 'nhiu') && (before == 'bao')) {
        out.add('nhiêu');
      } else {
        out.addAll((_short[w] ?? w).split(' '));
      }
    }
    return Question._(input, out);
  }

  /// Cả câu không có dấu nào.
  late final bool typedPlain = !words.indexed.any((e) => e.$2 != plain[e.$1]);

  bool get isEmpty => words.isEmpty;
  int get length => words.length;

  /// Cụm dài nhất trong [alternatives] (ngăn bằng "|") có mặt trong câu.
  /// [loose]: nhận cả từ ngắn gõ không dấu, dùng khi câu còn điều kiện khác.
  Hit? find(String alternatives, {bool loose = false, bool english = false}) {
    Hit? best;
    for (final p in _parse(alternatives)) {
      if (best != null && p.length <= best.length) continue;
      final n = p.words.length;
      final single = n == 1;
      for (var i = 0; i + n <= words.length; i++) {
        var ok = true;
        for (var k = 0; ok && k < n; k++) {
          final typed = words[i + k];
          if (english) {
            // "cát" không phải "cat": từ đứng một mình phải gõ đúng như tiếng Anh.
            ok = (single ? typed : plain[i + k]) == p.plain[k];
          } else if (typed != p.words[k]) {
            // Chữ gõ không dấu nhận mọi dấu; câu đã có dấu thì từ đứng một mình phải đúng dấu.
            // Khách dùng tiếng Anh thì "so" là "so", không phải "số".
            ok = typed == p.plain[k] && (!single || (typedPlain && !AppLanguage.english && (loose || !_needAccent.contains(p.words[k]))));
          }
        }
        if (ok && single) {
          final next = i + 1 < words.length ? '${words[i]} ${words[i + 1]}' : '', before = i > 0 ? '${words[i - 1]} ${words[i]}' : '';
          ok = !_compounds.hasMatch(next) && !_compoundsBefore.hasMatch(before);
        }
        if (ok) {
          best = (at: i, count: n, length: p.length);
          break;
        }
      }
    }
    return best;
  }

  bool has(String alternatives, {bool loose = false}) =>
      find(alternatives, loose: loose) != null;

  bool hasEn(String alternatives) => find(alternatives, english: true) != null;

  /// Có chữ tiếng Việt, hoặc chữ tiếng Anh khi khách dùng tiếng Anh.
  bool either(String vi, String en) => has(vi, loose: true) || hasEn(en);

  /// Câu viết lại bằng chữ đủ, để ghép với câu trước.
  String get text => words.join(' ');
}

/// Số lần sửa ít nhất để đổi [a] thành [b]: thêm, bớt, thay một chữ, hoặc đảo hai chữ cạnh nhau.
int editDistance(String a, String b) {
  final d = [for (var i = 0; i <= a.length; i++) List.filled(b.length + 1, 0)..[0] = i];
  for (var j = 0; j <= b.length; j++) {
    d[0][j] = j;
  }
  for (var i = 1; i <= a.length; i++) {
    for (var j = 1; j <= b.length; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      var v = [d[i - 1][j] + 1, d[i][j - 1] + 1, d[i - 1][j - 1] + cost].reduce((x, y) => x < y ? x : y);
      if (i > 1 && j > 1 && a[i - 1] == b[j - 2] && a[i - 2] == b[j - 1] && d[i - 2][j - 2] + 1 < v) v = d[i - 2][j - 2] + 1;
      d[i][j] = v;
    }
  }
  return d[a.length][b.length];
}

/// Sửa lỗi gõ: từ không có trong [known] mà rất gần một từ quen thì đổi thành từ đó.
/// Null khi không có gì để sửa. Chỉ dùng khi câu gốc không hiểu được.
String? fixTypos(Question q, Set<String> known) {
  var changed = false;
  final out = [
    for (final (i, w) in q.words.indexed)
      if (_nearest(q.plain[i], known) case final fixed?)
        (() {
          changed = true;
          return fixed;
        })()
      else
        w,
  ];
  return changed ? out.join(' ') : null;
}

String? _nearest(String word, Set<String> known) {
  if (word.length < 3 || known.contains(word) || RegExp(r'\d').hasMatch(word)) return null;
  // Từ ngắn chỉ sửa khi gõ đảo hai chữ ("tua" thay cho "tau").
  final allowed = word.length >= 8 ? 2 : 1;
  String? best;
  var bestDistance = allowed + 1;
  for (final k in known) {
    if ((k.length - word.length).abs() > allowed || k[0] != word[0]) continue;
    if (word.length < 5 && !(k.length == word.length && _sameLetters(k, word))) continue;
    final d = editDistance(word, k);
    if (d < bestDistance) {
      bestDistance = d;
      best = k;
    }
  }
  return best;
}

bool _sameLetters(String a, String b) => (a.split('')..sort()).join() == (b.split('')..sort()).join();
