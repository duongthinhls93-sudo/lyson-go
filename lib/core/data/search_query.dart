import '../../features/booking/data/places.dart' show allPlaces;
import '../../features/map/data/map_data.dart';
import '../services/language.dart';
import '../utils/money.dart';
import '../utils/vi_text.dart';

/// Một từ hoặc cụm từ phải có trong phần chữ của địa điểm, ví dụ ["hải", "sản"].
/// [open]: từ cuối có thể còn gõ dở, nên chỉ cần khớp phần đầu.
typedef Term = ({List<String> words, bool open});

enum _Means {
  stay, hotel, homestay, eat, bike, motorbike, tour, sight, health, pharmacy, fuel, //
  smallIsland, mainIsland, cheap, kids,

  /// Từ đệm: chỗ, nơi, cho, ở... Bỏ qua khi còn từ khác để tìm.
  filler,

  /// Giữ nguyên làm từ cần tìm, để không bị hiểu nhầm.
  words,
}

/// Cách nói của khách và ý nghĩa. Gõ không dấu cũng hiểu.
const _phrases = <_Means, List<String>>{
  _Means.hotel: ['khách sạn', 'hotel', 'hotels'],
  _Means.homestay: ['homestay', 'homestays'],
  _Means.stay: [
    'lưu trú', 'chỗ ở', 'nơi ở', 'chỗ nghỉ', 'nơi nghỉ', 'chỗ ngủ', 'nhà nghỉ', 'phòng nghỉ', 'phòng', 'thuê phòng', //
    'stay', 'stays', 'accommodation', 'room', 'rooms', 'places to stay', 'place to stay',
  ],
  _Means.eat: [
    'quán ăn', 'nhà hàng', 'ăn uống', 'chỗ ăn', 'nơi ăn', 'quán', 'món ăn', 'đồ ăn', //
    'restaurant', 'restaurants', 'eatery', 'food', 'places to eat', 'place to eat', 'where to eat', 'dining',
  ],
  _Means.motorbike: ['xe máy', 'thuê xe máy', 'mướn xe máy', 'motorbike', 'motorbikes', 'scooter', 'motorbike rental'],
  _Means.bike: ['thuê xe', 'mướn xe', 'di chuyển', 'đi lại', 'rent', 'rental', 'rentals', 'transport'],
  _Means.tour: ['tour', 'tours'],
  _Means.sight: ['tham quan', 'điểm tham quan', 'điểm đến', 'chỗ chơi', 'nơi chơi', 'sight', 'sights', 'attractions'],
  _Means.health: ['bệnh viện', 'trạm y tế', 'phòng khám', 'bác sĩ', 'cấp cứu', 'hospital', 'clinic', 'doctor'],
  _Means.pharmacy: [
    'tiệm thuốc tây', 'tiệm thuốc', 'nhà thuốc tây', 'nhà thuốc', 'hiệu thuốc', 'quầy thuốc', 'mua thuốc', 'thuốc tây', //
    'pharmacy', 'pharmacies', 'drugstore', 'chemist',
  ],
  _Means.fuel: [
    'cây xăng', 'trạm xăng', 'cửa hàng xăng dầu', 'xăng dầu', 'đổ xăng', 'hết xăng', 'xăng', //
    'gas station', 'gas stations', 'fuel station', 'fuel stations', 'petrol station', 'gas', 'petrol', 'fuel',
  ],
  _Means.smallIsland: ['đảo bé', 'đảo nhỏ', 'small island'],
  _Means.mainIsland: ['đảo lớn', 'main island', 'big island'],
  _Means.cheap: ['giá rẻ', 'rẻ nhất', 'giá thấp', 'giá tốt', 'tiết kiệm', 'phải chăng', 'cheap', 'cheapest', 'budget'],
  _Means.kids: [
    'trẻ em', 'trẻ nhỏ', 'trẻ con', 'em bé', 'con nhỏ', 'gia đình', //
    'kid', 'kids', 'child', 'children', 'family', 'families', 'kid friendly', 'family friendly',
  ],
  _Means.filler: [
    'địa điểm', 'chỗ', 'nơi', 'điểm', 'những', 'các', 'một', 'nào', 'đâu', 'gì', 'cho', 'với', 'và', 'của', 'có', 'là', 'ở', //
    'tại', 'trên', 'tìm', 'muốn', 'cần', 'đi', 'xem', 'ngắm', 'phù hợp', 'thích hợp', 'hợp', 'gần đây', 'gần nhất', 'gần tôi',
    'gần', 'ngon', 'đẹp', 'tốt', 'nhất', 'giá', 'đồng', 'mỗi', 'một đêm', 'một ngày',
  ],
  _Means.words: ['biên phòng', 'văn phòng', 'tò vò'],
};

/// Chữ dễ lẫn khi bỏ dấu ("ăn" với "An Vĩnh", "rẻ" với "re") nên chỉ hiểu khi gõ đủ dấu.
const _exactPhrases = <String, _Means>{
  'ăn': _Means.eat, 'ăn gì': _Means.eat, 'ăn sáng': _Means.eat, 'ăn trưa': _Means.eat, 'ăn tối': _Means.eat, //
  'rẻ': _Means.cheap, 'tôi': _Means.filler, 'mình': _Means.filler,
};

/// Từ đệm tiếng Anh, chỉ dùng khi khách chọn English để "to vo" vẫn ra Tò Vò.
const _englishFillers = [
  'the', 'a', 'to', 'for', 'with', 'in', 'on', 'at', 'of', 'and', 'near', 'near me', 'nearby', 'place', 'places', //
  'spot', 'spots', 'best', 'good', 'find', 'where', 'is', 'can', 'i', 'me', 'suitable', 'watch', 'see', 'do', 'what',
];

/// Nhiều cách gọi một thứ, đổi về chữ có trong dữ liệu.
const _synonyms = {
  'mặt trời lặn': 'hoàng hôn',
  'đồ biển': 'hải sản',
  'hồ bơi': 'bể bơi',
  'view đẹp': 'view',
  'cà phê': 'cafe',
};

/// Tên gọi khác của các mốc khách hay nói sau chữ "gần".
const _landmarks = {
  'cảng': 'sight_cang', 'bến cảng': 'sight_cang', 'bến tàu': 'sight_cang', 'bến đình': 'sight_cang', //
  'cảng bến đình': 'sight_cang', 'port': 'sight_cang', 'ferry port': 'sight_cang',
  'chợ': 'shop_market', 'market': 'shop_market',
  'bệnh viện': 'health_center', 'hospital': 'health_center',
};

/// Tách chữ thành từng từ. Dấu câu và dấu "·" thành "|", để không ghép nhầm hai ý cạnh nhau.
List<String> searchTokens(String s) => [
      for (final m in RegExp(r'[0-9a-zà-ỹđ]+|[^\s0-9a-zà-ỹđ]').allMatches(s.toLowerCase()))
        RegExp(r'^[0-9a-zà-ỹđ]').hasMatch(m[0]!) ? m[0]! : '|',
    ];

/// So từng chữ cái: gõ có dấu thì phải đúng dấu, gõ không dấu thì khớp mọi dấu.
bool _same(String typed, String text) {
  if (typed.length != text.length) return false;
  if (typed == text) return true;
  final plain = foldVi(text);
  for (var i = 0; i < typed.length; i++) {
    if (typed[i] != text[i] && typed[i] != plain[i]) return false;
  }
  return true;
}

bool _starts(String typed, String text) => typed.length <= text.length && _same(typed, text.substring(0, typed.length));

bool _inside(String typed, String text) {
  for (var i = 0; i + typed.length <= text.length; i++) {
    if (_same(typed, text.substring(i, i + typed.length))) return true;
  }
  return false;
}

/// Cụm từ có nằm liền nhau trong [text] không.
bool hasWords(List<String> text, List<String> words, {bool open = false}) {
  for (var i = 0; i + words.length <= text.length; i++) {
    var ok = true;
    for (var k = 0; ok && k < words.length; k++) {
      ok = open && k == words.length - 1 ? _starts(words[k], text[i + k]) : _same(words[k], text[i + k]);
    }
    if (ok) return true;
  }
  return false;
}

/// "ecolodge" cũng tìm ra "BeEcolodge".
bool hasTerm(List<String> text, Term t) =>
    hasWords(text, t.words, open: t.open) ||
    (t.words.length == 1 && t.words.single.length >= 4 && text.any((w) => _inside(t.words.single, w)));

final _table = [
  for (final e in _phrases.entries)
    for (final p in e.value) (words: p.split(' '), means: e.key, exact: false, englishOnly: false),
  for (final e in _exactPhrases.entries) (words: e.key.split(' '), means: e.value, exact: true, englishOnly: false),
  for (final p in _englishFillers) (words: p.split(' '), means: _Means.filler, exact: true, englishOnly: true),
]..sort((a, b) => b.words.length.compareTo(a.words.length));

final _money = RegExp(
  r'(?:(dưới|duoi|không quá|khong qua|tối đa|toi da|đến|den|tới|under|below|less than|up to|max|trên|tren|từ|over|above|more than|from)\s+)?'
  r'(\d+(?:[.,]\d+)*)\s*(triệu|trieu|tr|million|mil|thousand|nghìn|nghin|ngàn|ngan|k|đồng|dong|đ|d|vnd)?(?![\p{L}\d])'
  r'(?!\s*(?:km|m|người|nguoi|ngày|ngay|đêm|dem|giờ|gio|phút|phut|people|days?|nights?)(?![\p{L}]))',
  unicode: true,
);

/// Câu tìm kiếm sau khi hiểu ý: loại nơi, đảo nào, gần đâu, giá bao nhiêu, và các từ còn lại.
class SearchQuery {
  /// Từng từ khách gõ, để so với tên.
  final List<String> typed;

  /// Nhóm địa điểm: stay, eat, bike, tour, sight, health, pharmacy, fuel. Null là mọi nhóm.
  final String? category;
  final bool hotelOnly, homestayOnly, motorbikeOnly;

  /// true: chỉ Đảo Bé, false: chỉ Đảo Lớn.
  final bool? smallIsland;
  final MapPoint? near;
  final int? minPrice, maxPrice;
  final bool cheap, kids;
  final List<Term> terms;

  const SearchQuery._({
    required this.typed,
    this.category,
    this.hotelOnly = false,
    this.homestayOnly = false,
    this.motorbikeOnly = false,
    this.smallIsland,
    this.near,
    this.minPrice,
    this.maxPrice,
    this.cheap = false,
    this.kids = false,
    this.terms = const [],
  });

  bool get hasPrice => minPrice != null || maxPrice != null;

  /// Có ý nào ngoài các từ khớp thẳng không.
  bool get understood => category != null || smallIsland != null || near != null || hasPrice || cheap || kids;

  /// [phraseCount]: bao nhiêu nơi có hai từ này đi liền nhau, như "hải sản". Có thì phải khớp cả cụm.
  factory SearchQuery.parse(String input, {required int Function(List<String>) phraseCount}) {
    // "100 - 200k" là từ 100k đến 200k.
    var text = fullMoney(input.toLowerCase()).replaceAllMapped(
        RegExp(r'(\d+)\s*[-–]\s*(\d+)\s*(k|nghìn|nghin|ngàn|ngan|triệu|trieu|tr)(?![\p{L}])', unicode: true),
        (m) => 'từ ${m[1]}${m[3]} đến ${m[2]}${m[3]}');
    int? low, high;
    text = text.replaceAllMapped(_money, (m) {
      final prefix = m[1], unit = m[3];
      final digits = m[2]!;
      final grouped = RegExp(r'^\d{1,3}([.,]\d{3})+$').hasMatch(digits);
      var value = grouped
          ? double.parse(digits.replaceAll(RegExp('[.,]'), ''))
          : double.tryParse(digits.replaceAll(',', '.')) ?? 0;
      if (unit != null && RegExp('^(tr|mil)').hasMatch(unit)) {
        value *= 1000000;
      } else if (unit != null && RegExp('^(ng|k|thou)').hasMatch(unit)) {
        value *= 1000;
      } else if (value < 1000 && prefix != null) {
        value *= 1000; // "dưới 150" là 150 nghìn.
      } else if (value < 10000) {
        return m[0]!; // Số thường, ví dụ 115.
      }
      if (prefix != null && RegExp('^(tr|từ|over|above|more|from)').hasMatch(prefix)) {
        low = value.round();
      } else {
        high = value.round();
      }
      return ' | ';
    });

    final tokens = searchTokens(text);
    String? category;
    var hotel = false, homestay = false, motorbike = false, cheap = false, kids = false;
    bool? small;
    MapPoint? near;
    // Từ còn lại, kèm chỗ đứng trong câu để biết từ nào liền nhau.
    final words = <(int, String)>[], fillers = <(int, String)>[];

    bool matches(int at, List<String> phrase, {bool exact = false}) {
      if (at + phrase.length > tokens.length) return false;
      for (var k = 0; k < phrase.length; k++) {
        final t = tokens[at + k];
        if (exact ? t != phrase[k] : !_same(t, phrase[k])) return false;
      }
      return true;
    }

    /// Mốc đứng ngay sau chữ "gần": tên riêng trên bản đồ hoặc "cảng", "chợ".
    (MapPoint, int)? landmark(int at) {
      final from = at < tokens.length && tokens[at] == 'the' ? at + 1 : at;
      final names = <(List<String>, String)>[
        for (final e in _landmarks.entries) (e.key.split(' '), e.value),
        for (final p in mapPoints)
          if (p.category != 'stay' && p.category != 'eat' && p.category != 'bike')
            for (final name in {p.name, p.name.replaceFirst(RegExp('^(Đỉnh|Cổng) '), ''), p.mapLabel})
              (searchTokens(name), p.id),
      ]..sort((a, b) => b.$1.length.compareTo(a.$1.length));
      for (final (name, id) in names) {
        if (!matches(from, name)) continue;
        final point = mapPoints.where((p) => p.id == id).firstOrNull;
        if (point != null) return (point, from + name.length);
      }
      return null;
    }

    for (var i = 0; i < tokens.length;) {
      if (tokens[i] == '|') {
        i++;
        continue;
      }
      if (matches(i, const ['gần']) || matches(i, const ['cạnh']) || matches(i, const ['near'])) {
        if (landmark(i + 1) case (final point, final next)) {
          near = point;
          i = next;
          continue;
        }
      }
      final alias = _synonyms.entries.where((e) => matches(i, e.key.split(' '))).firstOrNull;
      if (alias != null) {
        for (final (k, w) in alias.value.split(' ').indexed) {
          words.add((i * 10 + k, w));
        }
        i += alias.key.split(' ').length;
        continue;
      }
      final hit = _table
          .where((e) => (!e.englishOnly || AppLanguage.english) && matches(i, e.words, exact: e.exact))
          .firstOrNull;
      final length = hit?.words.length ?? 1;
      final own = [for (var k = 0; k < length; k++) ((i + k) * 10, tokens[i + k])];
      switch (hit?.means) {
        case _Means.hotel:
          category = 'stay';
          hotel = true;
        case _Means.homestay:
          category = 'stay';
          homestay = true;
        case _Means.motorbike:
          category = 'bike';
          motorbike = true;
        // Tour đứng trước nơi ở, chỗ ăn: "tour Đảo Bé có phòng" vẫn là tìm tour.
        case _Means.stay || _Means.eat || _Means.bike || _Means.tour || _Means.sight || _Means.health:
          if (category != 'tour') category = hit!.means.name;
        case _Means.pharmacy || _Means.fuel:
          // App chưa có tiệm thuốc nào thì chỉ tới Trung tâm Y tế, nơi có thuốc.
          final kind = hit!.means.name;
          category = mapPoints.any((p) => p.category == kind) || allPlaces.any((p) => p.category == kind) ? kind : 'health';
        case _Means.smallIsland:
          small = true;
        case _Means.mainIsland:
          small = false;
        case _Means.cheap:
          cheap = true;
        case _Means.kids:
          kids = true;
        case _Means.filler:
          fillers.addAll(own);
        case _Means.words || null:
          words.addAll(own);
      }
      i += length;
    }

    // "Gần cảng Đảo Bé" là cầu tàu bên đó.
    if (small == true && near?.id == 'sight_cang') {
      near = mapPoints.where((p) => p.id == 'port_daobe').firstOrNull ?? near;
    }
    final nothing = category == null && small == null && near == null && !cheap && !kids && low == null && high == null;
    final rest = words.isEmpty && nothing ? fillers : words;
    bool beside(int i) {
      if (i < 0 || i + 1 >= rest.length) return false;
      final gap = rest[i + 1].$1 - rest[i].$1;
      return gap == 10 || gap == 1;
    }

    int pair(int i) => beside(i) ? phraseCount([rest[i].$2, rest[i + 1].$2]) : 0;
    final last = (tokens.length - 1) * 10;
    final terms = <Term>[];
    for (var i = 0; i < rest.length; i++) {
      // "lặn san hô": "san hô" hay đi với nhau hơn "lặn san".
      final joined = pair(i) > 0 && pair(i) >= pair(i + 1);
      final from = i;
      if (joined) i++;
      final word = rest[i].$2;
      terms.add((
        words: [for (var k = from; k <= i; k++) rest[k].$2],
        open: rest[i].$1 >= last || (AppLanguage.english && word.length >= 3),
      ));
    }
    return SearchQuery._(
      typed: searchTokens(input).where((t) => t != '|').toList(),
      category: category, hotelOnly: hotel && !homestay && category == 'stay',
      homestayOnly: homestay && !hotel && category == 'stay', motorbikeOnly: motorbike && category == 'bike', //
      smallIsland: small, near: near, minPrice: low, maxPrice: high, cheap: cheap, kids: kids, terms: terms,
    );
  }

  /// Khách hỏi nhiều ý cùng lúc, nên cho họ biết app hiểu thế nào.
  bool get detailed =>
      near != null || hasPrice || cheap || kids || (understood && (terms.isNotEmpty || (category != null && smallIsland != null)));

  /// App đang hiểu câu tìm thế nào, để khách biết vì sao ra kết quả này.
  String get summary => [
        if (hotelOnly)
          say('Khách sạn', 'Hotels')
        else if (homestayOnly)
          'Homestay'
        else if (motorbikeOnly)
          say('Xe máy', 'Motorbikes')
        else if (category case final c?)
          c == 'tour' ? 'Tour' : c == 'bike' ? say('Thuê xe', 'Rentals') : layerTitle(c),
        if (smallIsland case final s?) s ? 'Đảo Bé' : say('Đảo Lớn', 'Main island'),
        for (final t in terms) '"${t.words.join(' ')}"',
        if (kids) say('hợp với trẻ nhỏ', 'good for children'),
        if (near case final p?) say('gần ${p.name}', 'near ${p.mapLabel}'),
        if (minPrice case final v?) say('từ ${vnd(v)}', 'from ${vnd(v)}'),
        if (maxPrice case final v?) say('từ ${vnd(v)} trở xuống', '${vnd(v)} or less'),
        if (cheap) say('giá thấp xếp trước', 'lowest price first'),
      ].join(' · ');
}
