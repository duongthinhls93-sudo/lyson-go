import '../../../core/services/language.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/vi_text.dart';
import '../../trip/data/trip_plan.dart' show TripPlan;
import 'chat_ferry.dart' show dayIn;
import 'chat_places.dart' show geosIn, placeNamed, wantsOf;
import 'chat_text.dart';

/// Điều khách kể về chuyến đi của mình: mấy đêm, mấy người, ngủ đảo nào. Gom dần qua các câu
/// trong một cuộc trò chuyện, chỉ nằm trong bộ nhớ khi app đang mở.
class TripTalk {
  final int? days, people, budget;

  /// Khách nói số đêm, hoặc nói sẽ ngủ lại. Có [days] thì số đêm là days - 1.
  final bool overnight;
  final bool kids;
  final DateTime? date;

  /// Đảo khách ngủ lại: true là Đảo Bé. Null khi chưa nói.
  final bool? sleepsSmall;

  /// Nơi ở khách gọi tên.
  final String? stayId;

  const TripTalk({this.days, this.people, this.budget, this.overnight = false, this.kids = false, this.date, this.sleepsSmall, this.stayId});

  int? get nights => days == null ? null : days! - 1;

  /// Có điều đủ để tính chuyến đi: số ngày, số người hoặc ngân sách.
  bool get hasTrip => days != null || people != null || budget != null;
  bool get isEmpty => !hasTrip && !overnight && !kids && date == null && sleepsSmall == null && stayId == null;

  /// Câu sau nói khác câu trước thì theo câu sau.
  TripTalk merge(TripTalk next) => TripTalk(
        days: next.days ?? days,
        people: next.people ?? people,
        budget: next.budget ?? budget,
        overnight: next.overnight || overnight,
        kids: next.kids || kids,
        date: next.date ?? date,
        sleepsSmall: next.sleepsSmall ?? sleepsSmall,
        // Đổi sang đảo khác thì nơi ở đã chọn không còn đúng.
        stayId: next.stayId ?? (next.sleepsSmall != null && next.sleepsSmall != sleepsSmall ? null : stayId),
      );

  TripTalk sleepingOn({bool? small, String? stayId}) => merge(TripTalk(sleepsSmall: small, stayId: stayId));

  /// Ngày trong câu "hôm nay sóng thế nào" không phải ngày đi.
  TripTalk withoutDate() =>
      TripTalk(days: days, people: people, budget: budget, overnight: overnight, kids: kids, sleepsSmall: sleepsSmall, stayId: stayId);

  static const _numbers = {
    'mot': 1, 'hai': 2, 'ba': 3, 'bon': 4, 'nam': 5, 'sau': 6, 'bay': 7, 'tam': 8, 'chin': 9, 'muoi': 10, //
    'one': 1, 'a': 1, 'two': 2, 'three': 3, 'four': 4, 'five': 5, 'six': 6, 'seven': 7, 'eight': 8, 'nine': 9, 'ten': 10,
  };
  static final _n = '(\\d{1,2}|${_numbers.keys.join('|')})';
  static int _number(String s) => int.tryParse(s) ?? _numbers[s]!;

  static final _short = RegExp(r' (\d) ?n ?(\d) ?d ');
  static final _nights = RegExp(' $_n (?:dem|nights?) ');
  static final _days = RegExp(' $_n (?:ngay|days?) (?!nua |sau |truoc |ago |later )');
  static final _people = RegExp(' $_n (?:nguoi lon|nguoi|khach|adults|people|persons|guests|pax|of us) ');
  static final _groupOf = RegExp(' (?:family|group|party) of $_n ');
  static final _children = RegExp(' $_n (?:tre em|tre nho|tre|em be|be|dua nho|dua be|kids?|child|children) ');

  /// "Bao nhiêu một đêm", "thuê xe một ngày": chỉ là đơn vị giá.
  static final _unitBefore = RegExp(r'(?:gia|tien|nhieu|phong|moi|xe|may|dien|price|cost|much|per|a|is) $');

  factory TripTalk.of(Question q, DateTime now) {
    final t = ' ${foldVi(q.text)} ';
    RegExpMatch? first(RegExp r) {
      for (var from = 0; from < t.length;) {
        final m = r.allMatches(t, from).firstOrNull;
        if (m == null) return null;
        if (!(_number(m[1]!) == 1 && _unitBefore.hasMatch(t.substring(0, m.start + 1)))) return m;
        from = m.start + 1;
      }
      return null;
    }

    final short = _short.firstMatch(t);
    final nights = short == null ? first(_nights) : null, days = short == null ? first(_days) : null;
    var d = short != null
        ? int.parse(short[1]!)
        : days != null
            ? _number(days[1]!)
            : nights != null
                ? _number(nights[1]!) + 1
                : null;
    if (d != null && (d < 1 || d > 30)) d = null;

    var people = 0;
    for (final r in [_people, _groupOf]) {
      if (people > 0) break;
      final m = r.firstMatch(t);
      final n = m == null ? 0 : _number(m[1]!);
      // "Bao nhiêu một người" là hỏi giá, "đi một người" mới là số người.
      if (n > 1 || (n == 1 && RegExp(r' (?:di|cho|for) (?:1|mot|one) (?:nguoi|person) ').hasMatch(t))) people = n;
    }
    // "Hai vợ chồng với một bé": ba người.
    if (people == 0 && RegExp(' (?:vo chong|cap doi|hai dua|2 dua|couple|my wife|my husband|my girlfriend|my boyfriend) ').hasMatch(t)) people = 2;
    if (people == 0 && RegExp(' (?:mot minh|di minh ho|alone|solo|by myself) ').hasMatch(t)) people = 1;
    final kids = _children.firstMatch(t);
    if (kids != null && (people > 0 || _number(kids[1]!) > 0) && !t.contains(' tuoi ')) people += _number(kids[1]!);

    return TripTalk(
      days: d,
      people: people < 1 || people > 60 ? null : people,
      budget: _budgetIn(q),
      overnight: nights != null || short != null || RegExp(' (?:ngu lai|qua dem|o lai|nghi lai|nghi dem|overnight|sleep|spend the night|stay the night) ').hasMatch(t),
      kids: kids != null || RegExp(' (?:tre nho|tre em|em be|con nho|kids?|children|child|baby|toddler) ').hasMatch(t),
      date: dayIn(q, now),
    );
  }

  /// "Homestay dưới 400k" là giá một phòng, không phải tiền cho cả chuyến.
  static int? _budgetIn(Question q) {
    final money = moneyIn(q.raw);
    if (money == null || q.either('một người|mỗi người|một đêm|mỗi đêm|một ngày|mỗi ngày', 'per person|per night|a night|a day|per day|each')) return null;
    if (q.either('ngân sách|kinh phí|budget', 'budget')) return money;
    if (money < 1000000 || q.either('phòng|homestay|khách sạn|nhà nghỉ', 'room|hotel|homestay')) return null;
    return money;
  }

  /// "2 ngày 1 đêm", null khi chưa biết số ngày.
  String? get length => days == null
      ? null
      : nights == 0
          ? say('đi trong ngày', 'a day trip')
          : say('$days ngày $nights đêm', '$days days, $nights ${nights == 1 ? 'night' : 'nights'}');

  /// Những điều trợ lý đang nhớ, để khách thấy và sửa: ["2 ngày 1 đêm", "ngủ Đảo Bé", "4 người"].
  List<String> get facts => [
        if (length case final l?) l,
        if (sleepsSmall case final s?) s ? say('ngủ ở Đảo Bé', 'sleeping on Đảo Bé') : say('ngủ ở Đảo Lớn', 'sleeping on the main island'),
        if (people case final p?) say('$p người', '$p ${p == 1 ? 'person' : 'people'}'),
        if (kids) say('có trẻ nhỏ', 'with children'),
        if (budget case final b?) say('ngân sách ${vnd(b)}', '${vnd(b)} budget'),
      ];

  /// Trang lập chuyến đi, điền sẵn những điều đã biết.
  String get planRoute {
    final query = {
      if (days ?? (overnight ? 2 : null) case final d?) 'days': '${d.clamp(1, TripPlan.maxDays)}',
      if (people case final p?) 'people': '${p.clamp(1, TripPlan.maxPeople)}',
      if (budget case final b?) 'budget': '$b',
      if (kids) 'interest': 'family',
      if (date case final d?) 'date': '${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}',
      if (stayId case final id?) 'stay': id else if (sleepsSmall == true) 'stay': 'small',
    };
    return Uri(path: '/trip/edit', queryParameters: query.isEmpty ? null : query).toString();
  }
}

// ---------------------------------------------------------------------------
// Tách một câu thành từng điều khách cần

enum Need { ferry, boat, stay, eat, tour, bike, see, weather, plan, total }

/// Một điều khách cần trong câu.
class Ask {
  final Need need;

  /// Phần câu nói về điều này.
  final Question part;

  /// Hỏi giá, hoặc có từ để hỏi. Không có thì chỉ là lời kể ("tôi muốn ở Đảo Bé 1 đêm").
  final bool price, asked;

  /// Hỏi đi mất bao lâu.
  final bool time;

  /// Đảo nói tới trong phần câu này.
  final bool? small;
  const Ask(this.need, this.part, {this.price = false, this.asked = false, this.time = false, this.small});

  /// Tàu hoặc ca nô.
  bool get travels => need == Need.boat || need == Need.ferry;

  /// Khách nói thêm về cùng một điều: "thuê xe ở đâu, có giao tận cảng không".
  Ask plus(Question more) => Ask(need, Question('${part.raw}, ${more.raw}'), price: price, asked: asked, time: time, small: small);

  Ask copyWith({bool? price, bool? asked, bool? time, bool? small}) =>
      Ask(need, part, price: price ?? this.price, asked: asked ?? this.asked, time: time ?? this.time, small: small ?? this.small);
}

/// Một câu đã tách: các điều cần ([asks]) và những phần khác ([rest]), theo thứ tự khách nói.
typedef Split = ({List<Ask> asks, List<({Question part, int after})> rest});

const _topics = <(Need, String, String)>[
  (Need.tour, 'tour|lặn|câu cá|câu mực|ngắm san hô', 'tour|tours|snorkel|snorkeling|snorkelling|diving|dive|fishing'),
  (
    Need.stay,
    'homestay|khách sạn|nhà nghỉ|phòng|chỗ ở|nơi ở|chỗ ngủ|chỗ nghỉ|nơi ngủ|lưu trú|resort|nhà trọ|bungalow|ngủ|ngủ lại|qua đêm|ở lại|nghỉ lại|nghỉ đêm|nên ở đâu|ở đâu tốt|ở khu nào|ở chỗ nào',
    'homestay|homestays|hotel|hotels|hostel|room|rooms|accommodation|place to stay|places to stay|sleep|overnight|stay|stays|spend the night|where to stay'
  ),
  (Need.bike, 'thuê xe|xe máy|xe điện|thuê xe máy', 'motorbike|motorbikes|scooter|scooters|rent a bike|electric cart|rental'),
  (
    Need.eat,
    'quán|quán ăn|nhà hàng|ăn gì|ăn ở|ăn uống|chỗ ăn|hải sản|ăn sáng|ăn trưa|ăn tối|quán nước|cà phê|cafe|đồ ăn|món ngon|quán nhậu',
    'restaurant|restaurants|eat|food|cafe|coffee|lunch|dinner|seafood'
  ),
  (
    Need.see,
    'đi chơi|chơi gì|chơi đâu|chơi những đâu|đi đâu|đi những đâu|tham quan|điểm đến|cảnh đẹp|check in|có gì chơi|có gì đẹp|chỗ chơi|địa điểm|chỗ nào đẹp|ngắm cảnh',
    'what to see|what to do|things to do|places to visit|places to see|sights|sightseeing|visit|what can i see|what should i see|what can i do|what should i do|what can we see|what should we see|what can we do|what should we do|should we visit|where should we go|where should i go'
  ),
  (Need.weather, 'thời tiết|mưa|nắng|sóng|gió|nhiệt độ|biển êm|biển có êm', 'weather|rain|waves|wind|sea calm'),
  (Need.plan, 'lịch trình|lập lịch|xếp lịch|lên lịch|kế hoạch|lên kế hoạch|lập kế hoạch', 'itinerary|plan'),
];

const _wayVi = 'bằng gì|cách nào|kiểu gì|đi kiểu gì|đi thế nào|đi như thế nào|đi sao|làm sao|đường đi|phương tiện|phương tiện gì|di chuyển|từ đâu|bến nào|cảng nào|đi từ';
const _wayEn = 'how do i get|how to get|how can i get|get to|get there|how do we get|leave from|where from|from where|which pier';
const _priceVi = 'giá|giá vé|bao nhiêu tiền|nhiêu tiền|mấy tiền|bao nhiêu|chi phí|tiền vé|tốn|hết bao nhiêu|giá cả|nhiêu';
const _priceEn = 'how much|price|prices|cost|costs|fare|fares|rate|rates';

/// "Bao nhiêu người", "bao nhiêu km" không phải hỏi giá.
final _notPrice = RegExp(r' bao nhieu (?:nguoi|km|met|phong|tieng|kg|phut|lau|chuyen|ngay|tuoi|nam|cay|dem|gio|noi|quan|cho|ghe) | how much (?:time|luggage) ');
const _totalVi = 'hết bao nhiêu|hết khoảng|hết tầm|hết mấy|tốn bao nhiêu|tốn khoảng|tốn cỡ nào|tốn kém|tổng cộng|tổng chi phí|tổng tiền|chi phí|cả chuyến|trọn gói|cần bao nhiêu tiền|bao nhiêu là đủ|mang bao nhiêu';
const _totalEn = 'total|in total|altogether|how much will it cost|how much would it cost|how much money|total cost|whole trip|will it cost|would it cost|does it cost|cost';
const _askVi = 'không|được không|bao nhiêu|đâu|từ đâu|ở đâu|mấy giờ|mấy|thế nào|như thế nào|ra sao|bao lâu|bao xa|bằng gì|cách nào|kiểu gì|gì|nào|sao|khi nào|có nên|nên|chỉ|hỏi|gợi ý|tìm';
const _askEn = 'how|what|when|where|which|can|could|is|are|do|does|should|find|recommend|any';

/// Hỏi đi bằng gì, từ đâu.
bool asksWay(Question q) => q.either('$_wayVi|ở đâu', '$_wayEn|where');

final _long = ('bao lâu|mấy tiếng|mấy phút|bao nhiêu phút|bao nhiêu tiếng', 'how long|how many minutes|how many hours');

bool asksPrice(Question q) => q.either(_priceVi, _priceEn) && !(_notPrice.hasMatch(' ${foldVi(q.text)} ') && !q.either('giá|giá vé|bao nhiêu tiền', 'price|cost|fare'));

/// Khách nhắc Đảo Bé, Đảo Lớn hay cả hai.
({bool small, bool main}) islandsIn(Question q) => (
      small: q.either('đảo bé|đảo nhỏ|an bình', 'dao be|small island|an binh'),
      main: q.either('đảo lớn', 'dao lon|main island|big island'),
    );

final _joiners = RegExp(
    r'\s+(?:và|va|với lại|với|rồi|nhưng|xong|sau đó|thì|and|also|then|but)\s+|[;?!\n]+\s*|,(?!\d)\s*|\.(?=\s|$)\s*',
    caseSensitive: false);

/// Chỗ một ý vừa trọn trong câu viết liền không dấu phẩy: "ở đảo bé 1 đêm | đi ca nô từ đâu | giá bao nhiêu".
final _ends = RegExp(r' (?:khong|bao nhieu|tu dau|o dau|dau|may gio|the nao|ra sao|bao lau|bao xa|bang gi|cach nao|kieu gi|gi|(?:\d+|mot|hai|ba) dem|(?:\d+|one|two|three) nights?) ');

List<Question> _partsOf(Question q) => [
      for (final p in q.raw.split(_joiners))
        if (p.trim().isNotEmpty) ..._cut(Question(p)),
    ];

List<Question> _cut(Question p) {
  if (p.length < 5) return [if (!p.isEmpty) p];
  final plain = ' ${p.plain.join(' ')} ';
  for (final m in _ends.allMatches(plain)) {
    final n = plain.substring(0, m.end).trim().split(' ').length;
    if (n >= p.length) break;
    final left = Question(p.words.take(n).join(' ')), right = Question(p.words.skip(n).join(' '));
    final a = _topicOf(left, null), b = _topicOf(right, null);
    if (a == null || right.length < 2) continue;
    if ((b != null && b != a) || (b == null && asksPrice(right) && !asksPrice(left))) return [left, ..._cut(right)];
  }
  return [p];
}

/// Hỏi chuyện an toàn, say sóng, ốm đau: có bài dạy riêng, không phải hỏi giá hay giờ.
bool _aboutSafety(Question p) => p.either('an toàn|say sóng|áo phao|nguy hiểm|sốt|bị ốm|bị đau|đau bụng|đau đầu|bị thương|ngộ độc', 'safe|safety|seasick|life jacket|dangerous|fever|sick|hurt|injured');

/// Điều chính của một phần câu: việc được nhắc tới trước. [small] là đảo cả câu đang nói tới.
Need? _topicOf(Question part, bool? small) {
  if (_aboutSafety(part)) return null;
  final noTour = part.either('không đi tour|không tour|không mua tour|không cần tour|không theo tour|khỏi tour', 'no tour|without a tour|not a tour');
  final here = islandsIn(part).small;
  final boat = _boatIn(part, here: here, small: small);
  final hits = <(int, Need)>[
    for (final (need, vi, en) in _topics)
      if (!(need == Need.tour && noTour))
        if (part.find(vi, loose: true) ?? part.find(en, english: true) case final h?) (h.at, need),
    if (!boat)
      if (_ferryIn(part) case final h?) (h.at, Need.ferry),
  ]..sort((a, b) => a.$1 - b.$1);
  if (hits.any((h) => h.$2 == Need.tour)) return hits.first.$2;
  if (boat) return Need.boat;
  // "Ở Đảo Bé 1 đêm": không có chữ "ngủ" nhưng là tìm chỗ ngủ.
  if (hits.isEmpty && RegExp(r' (?:\d+|mot|hai|ba|bon|one|two|three) (?:dem|nights?) ').hasMatch(' ${foldVi(part.text)} ') && part.either('ở', 'on|in|at')) return Need.stay;
  return hits.firstOrNull?.$2;
}

Hit? _ferryIn(Question p) {
  if (p.either('bến tàu|cảng tàu|cầu tàu|tàu cá', 'fishing boat')) return null;
  return p.find('tàu|tàu cao tốc|cao tốc|vé tàu|lịch tàu', loose: true) ??
      p.find('ferry|ferries|ferry ticket|boat|boats|speedboat', english: true) ??
      (p.either('$_wayVi|$_priceVi|bao lâu|mấy giờ', '$_wayEn|$_priceEn|how long|what time') ? p.find('từ sa kỳ|sa kỳ ra|từ đất liền|từ quảng ngãi', loose: true) ?? p.find('from sa ky|from the mainland|from quang ngai', english: true) : null);
}

/// Đi lại giữa hai đảo: ca nô. Khác với tour có gồm ca nô, và khác tàu Sa Kỳ – Lý Sơn.
bool _boatIn(Question p, {required bool here, bool? small}) {
  if (p.either('thuê ca nô|bao ca nô|tàu cá|thuyền thúng|ghe|vượt biển|đất liền', 'fishing boat|basket boat|mainland')) return false;
  if (p.has('ca nô|cano')) return true;
  final mainland = p.either('sa kỳ|cao tốc|quảng ngãi|đất liền', 'sa ky|mainland|quang ngai');
  if (p.hasEn('boat|boats|speedboat|speedboats')) return !mainland && !p.hasEn('fishing|tour') && (here || small == true);
  if (!here) return false;
  if (p.either('tàu|thuyền|vé', 'ticket') && !mainland) return true;
  if (p.either('có gì|chơi gì|ở đâu|đẹp|quán|ăn', 'what to|where is')) return false;
  if (p.either(_wayVi, _wayEn)) return true;
  return p.either('đi|ra|qua|sang|tới', 'to') && asksPrice(p) && !p.either('phòng|homestay|tour|quán', 'room|hotel|tour');
}

/// Phần câu không nhắc tới nơi chốn nào khác Đảo Bé và cảng.
bool geoless(Question part) => !part.either('chùa|hang|núi|đỉnh|cổng|hải đăng|bãi|đình', 'temple|cave|mountain|gate|lighthouse|beach');

/// Tách câu thành từng điều cần. [focus] là đảo cuộc trò chuyện đang nói tới.
Split splitAsks(Question q, {bool? focus}) {
  final islands = islandsIn(q);
  final small = islands.small == islands.main ? (islands.small ? null : focus) : islands.small;
  final asks = <Ask>[];
  final rest = <({Question part, int after})>[];
  var waitingPrice = false;
  void add(Need need, Question part, {required bool price, required bool asked, bool? on}) {
    final i = asks.indexWhere((a) => a.need == need);
    if (i >= 0) {
      asks[i] = asks[i].plus(part).copyWith(price: asks[i].price || price, asked: asks[i].asked || asked, small: asks[i].small ?? on);
    } else {
      asks.add(Ask(need, part, price: price || waitingPrice, asked: asked || waitingPrice, small: on));
      waitingPrice = false;
    }
  }

  final parts = _partsOf(q);
  for (final part in parts) {
    final own = islandsIn(part);
    final on = own.small == own.main ? small : own.small;
    final price = asksPrice(part), asked = price || part.either(_askVi, _askEn), time = part.either(_long.$1, _long.$2);
    // "... mất bao lâu": của chuyến tàu, chuyến ca nô vừa nói.
    if (time && part.length <= 6 && _topicOf(part, null) == null && geoless(part) && asks.any((a) => a.travels)) {
      for (final (i, a) in asks.indexed) {
        if (a.travels) asks[i] = a.copyWith(time: true, asked: true);
      }
      continue;
    }
    // "Giá đi lại", "phương tiện đi lại": mọi thứ chở khách, không phải tour.
    if (part.either('đi lại|phương tiện|giá xe|di chuyển', 'getting around|transport|transportation|get around') && _topicOf(part, small) == null && !own.small) {
      for (final need in [if (!part.has('trên đảo|quanh đảo')) Need.ferry, Need.bike, Need.boat]) {
        add(need, part, price: price, asked: true, on: on);
      }
      continue;
    }
    final need = _topicOf(part, small);
    if (need != null) {
      final topicPrice = price && need != Need.see && need != Need.weather && need != Need.plan;
      // "Từ Sa Kỳ ra Đảo Bé đi thế nào": hai chặng.
      if ((need == Need.boat || need == Need.ferry) && own.small && part.either('từ sa kỳ|sa kỳ|từ đất liền|từ quảng ngãi|từ đà nẵng', 'sa ky|mainland|quang ngai|da nang')) {
        add(Need.ferry, part, price: price, asked: asked);
        add(Need.boat, part, price: price, asked: asked, on: true);
        continue;
      }
      // "Đi tàu từ đâu" khi sẽ ngủ ở Đảo Bé: cũng là hai chặng.
      if (need == Need.ferry && small == true && part.either('từ đâu|bến nào|cảng nào', 'leave from|where from|which pier')) {
        add(Need.ferry, part, price: price, asked: true);
        add(Need.boat, part, price: price, asked: true, on: true);
        continue;
      }
      add(need, part, price: topicPrice, asked: asked, on: on);
      // "Ngủ Đảo Bé đi ca nô từ đâu" viết liền: có cả chuyện ngủ lại.
      if (need == Need.boat && part.either('ngủ|ngủ lại|qua đêm|ở lại|homestay|khách sạn', 'stay|sleep|overnight|homestay|hotel')) {
        add(Need.stay, part, price: false, asked: false, on: true);
      }
      continue;
    }
    // "Phòng ở Đảo Lớn, có bể bơi, gần biển": thêm điều kiện cho chuyện vừa hỏi.
    if (asks.isNotEmpty && wantsOf(asks.last.need.name, part)) {
      asks.last = asks.last.plus(part);
      continue;
    }
    // "Ca nô mấy giờ chạy, chuyến cuối mấy giờ về": vẫn là ca nô.
    if (asks.isNotEmpty && asks.last.travels && part.length <= 7 && !own.main && part.either('chuyến|mấy giờ|giờ nào|giờ về|khứ hồi', 'what time|last one|first one|return')) {
      asks.last = asks.last.plus(part).copyWith(asked: true, price: asks.last.price || price);
      continue;
    }
    // "Hay tự đi được": không theo tour thì đi ca nô.
    if (part.either('tự đi|tự túc|đi tự túc|tự qua|tự sang', 'on my own|by myself|by ourselves|on our own|independently') && (small == true || q.either('đảo bé', 'dao be'))) {
      add(Need.boat, part, price: true, asked: true, on: true);
      continue;
    }
    // "Sang Đảo Bé rồi ngủ lại": có cả chuyện đi ca nô.
    if (own.small && parts.length > 1 && part.length <= 6 && !_aboutSafety(part) && !isLongStay(part) && part.either('đi|sang|qua|ra|tới', 'go to|going to|to')) {
      add(Need.boat, part, price: price, asked: false, on: true);
      continue;
    }
    // "3 triệu đủ không" là hỏi tiền, "3 ngày đủ không" thì không phải.
    final enough = part.either('đủ', 'enough') && (moneyIn(q.raw) != null || part.either('tiền', 'money'));
    final total = enough || part.either(_totalVi, _totalEn), hasTrip = TripTalk.of(part, DateTime(2026)).hasTrip;
    // "Từ Sa Kỳ ra Đảo Bé đi thế nào, tốn bao nhiêu": tiền của từng chặng.
    if (price && !hasTrip && part.length <= 7 && asks.length > 1 && asks.every((a) => a.travels)) {
      for (final (i, a) in asks.indexed) {
        asks[i] = a.copyWith(price: true, asked: true);
      }
      continue;
    }
    if (total && !part.either('giá', 'price|fare') && (asks.length != 1 || asks.single.need == Need.see || asks.single.need == Need.plan || hasTrip)) {
      add(Need.total, part, price: true, asked: true);
      continue;
    }
    // "Chùa Hang giá vé bao nhiêu", "BeEcolodge giá bao nhiêu": giá của nơi có tên đó.
    if (price && part.length <= 7 && placeNamed(part) == null && geosIn(part).every((g) => g.id == 'sight_daobe' || g.id == 'sight_cang')) {
      // "... và giá bao nhiêu": giá của điều vừa nói.
      final i = asks.lastIndexWhere((a) => a.need != Need.see && a.need != Need.weather && a.need != Need.plan);
      if (i >= 0) {
        asks[i] = asks[i].copyWith(price: true, asked: true);
      } else {
        waitingPrice = true;
      }
      continue;
    }
    rest.add((part: part, after: asks.length));
  }
  return (asks: asks, rest: rest);
}

/// "Đi Đảo Bé trong ngày có kịp không": có bài dạy riêng.
bool isLongStay(Question part) => part.either('trong ngày|nửa ngày|kịp|đủ', 'day trip|half a day|enough');

/// Phần câu có hỏi điều gì đó, không chỉ là lời kể.
bool isQuestion(Question q) => q.either(_askVi, _askEn) || asksPrice(q);
