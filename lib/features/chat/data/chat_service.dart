import 'dart:math' show min;

import '../../../core/services/island_news.dart';
import '../../../core/services/language.dart';
import '../../../core/utils/money.dart' show moneyIn;
import '../../../core/utils/vi_text.dart';
import '../../booking/data/ferry_service.dart';
import '../../booking/data/places.dart';
import '../../home/data/weather_service.dart';
import '../../trip/data/departure.dart' show vnNow;
import '../../sights/data/sights.dart';
import '../../trip/data/trip_plan.dart' show isoDate;
import 'chat_calendar.dart';
import 'chat_compose.dart';
import 'chat_ferry.dart';
import 'chat_index.dart';
import 'chat_knowledge.dart';
import 'chat_lessons.dart';
import 'chat_news.dart';
import 'chat_places.dart';
import 'chat_reply.dart';
import 'chat_season.dart';
import 'chat_sights.dart';
import 'chat_smart.dart';
import 'chat_talk.dart';
import 'chat_text.dart';
import 'chat_urgent.dart';

export 'chat_ferry.dart' show ferryAnswer;

class ChatMessage {
  /// [body] là câu trả lời, [note] là lưu ý hiện chữ nhạt bên dưới.
  final String body;
  final String? note;
  final bool isUser;

  /// Các trang mở được từ câu trả lời, trang chính đứng đầu.
  final List<String> routes;
  final List<CallTo> calls;
  final List<String> followUps;

  /// Khách nhờ đổi thứ tiếng: true là sang tiếng Anh.
  final bool? toEnglish;

  ChatMessage.user(this.body)
      : isUser = true,
        note = null,
        routes = const [],
        calls = const [],
        followUps = const [],
        toEnglish = null;

  ChatMessage.reply(Reply r)
      : isUser = false,
        body = r.body,
        note = r.note,
        routes = {if (r.route != null) r.route!, ...r.more}.toList(),
        calls = r.calls,
        followUps = r.followUps,
        toEnglish = r.toEnglish;

  String? get route => routes.firstOrNull;
  String get text => plainText(note == null ? body : '$body\n\n$note');
}

/// Trợ lý trả lời ngay trên máy, không gửi câu hỏi đi đâu và không lưu lại.
///
/// Một câu có nhiều điều cần thì tách ra ([splitAsks]) rồi trả lời từng điều ([composeReply]).
/// Thứ tự hiểu một câu một ý: chuyện khẩn cấp, câu có con số hoặc địa điểm cụ thể, bài đã dạy
/// ([lessons]), tên nơi chốn và cơ sở, từ khóa, câu nối tiếp câu trước, lỗi gõ, rồi tra
/// mọi nội dung trong app ([ChatIndex]). Không có gì đủ khớp thì nói là chưa biết.
class ChatService {
  /// [now] là giờ Việt Nam, chỉ truyền vào khi kiểm thử.
  ChatService({Future<FerrySchedule> Function()? loadFerry, Future<WeatherNow?> Function()? loadWeather, Future<List<NewsItem>> Function()? loadNews, DateTime Function() now = vnNow})
      : _loadFerry = loadFerry ?? FerryService.load,
        _loadWeather = loadWeather ?? (() async => (await WeatherService.load()).data),
        _loadNews = loadNews ?? IslandNews.load,
        _now = now;

  final Future<FerrySchedule> Function() _loadFerry;
  final Future<WeatherNow?> Function() _loadWeather;
  final Future<List<NewsItem>> Function() _loadNews;
  final DateTime Function() _now;

  /// Câu trả lời trước nói về cái gì và khách hỏi gì về nó, để hiểu câu nối tiếp.
  /// Mọi điều nhớ ở đây chỉ nằm trong bộ nhớ khi app đang mở.
  String? _about, _asked;

  /// Điều khách đã kể về chuyến đi: mấy đêm, mấy người, ngủ đảo nào.
  TripTalk _talk = const TripTalk();
  TripTalk get talk => _talk;

  /// Cuộc trò chuyện đang nói về Đảo Bé (true) hay Đảo Lớn (false).
  bool? _focus;

  /// Các điều vừa trả lời, để khi khách nói thêm "đi 4 người" thì tính lại đúng chuyện đó.
  List<Ask> _last = const [];

  Future<ChatMessage> getResponse(String input) async {
    final r = await _withBan(await _reply(Question(input)));
    if (r.about != null) {
      _about = r.about;
      _asked = r.asked;
    }
    return ChatMessage.reply(r.withRoutes(_filled));
  }

  /// Nút "Lập lịch" mở trang đã điền sẵn những điều khách vừa kể.
  String _filled(String route) {
    final uri = Uri.parse(route);
    if (uri.path != '/trip/edit') return route;
    final query = {...uri.queryParameters, ...Uri.parse(_talk.planRoute).queryParameters};
    return Uri(path: uri.path, queryParameters: query.isEmpty ? null : query).toString();
  }

  /// Ghi nhớ điều khách kể và đảo khách đang nói tới. Trả về phần khách vừa kể.
  TripTalk _remember(Question q, List<Ask> asks) {
    final needs = {for (final a in asks) a.need};
    var told = TripTalk.of(q, _now());
    // "Sáng mai mấy giờ có tàu về" cũng không phải ngày đi.
    if (q.either('về|rời đảo', 'back|return|leave the island')) told = told.withoutDate();
    if (told.days == null && needs.intersection(const {Need.ferry, Need.plan, Need.total, Need.stay}).isEmpty) told = told.withoutDate();
    final islands = islandsIn(q);
    if (islands.small != islands.main) {
      _focus = islands.small;
    } else if (q.has('lý sơn') || geosIn(q).any((g) => g.sight != null && g.sight!.group != SightGroup.smallIsland)) {
      // Hỏi sang Chùa Hang, hay hỏi cả Lý Sơn, thì không còn nói chuyện Đảo Bé.
      _focus = null;
    }
    final stay = asks.where((a) => a.need == Need.stay).firstOrNull;
    if (placeNamed(q) case final p? when p.category == 'stay') {
      told = told.sleepingOn(small: placeOnSmallIsland(p), stayId: p.id);
    } else if (stay != null && (stay.small ?? _focus) != null) {
      told = told.sleepingOn(small: stay.small ?? _focus);
    }
    _talk = _talk.merge(told);
    return told;
  }

  /// Đường sang Đảo Bé: cảng đang cấm tàu thì nói trước.
  Future<Reply> _withBan(Reply r) async {
    if (r.about != 'Đảo Bé' || r.asked != say('đường đi thế nào', 'how do I get to')) return r;
    if (r.body.startsWith(_banText)) return r;
    return _banFirst(r, await _ferry());
  }

  static String get _banText => say('Cảng Sa Kỳ đang báo không xuất tàu. Ca nô sang Đảo Bé có thể cũng nghỉ, bạn hỏi ở bến trước.', 'Sa Kỳ port says there are no ferries now. The boat to Đảo Bé may have stopped too, so ask at the pier first.');

  Reply _banFirst(Reply r, FerrySchedule? ferry) {
    final today = isoDate(_now());
    if (ferry?.stopOn(today, today: today) != FerryStop.stopped) return r;
    return r.copyWith(
        body: '$_banText\n\n${r.body}');
  }

  Future<Reply> _reply(Question q) async {
    if (q.isEmpty) return _dontKnow;
    if (urgentReply(q) case final r?) return r;
    if (_emergency(q) case final words?) return emergencyReply(q, words: words);
    if (_language(q) case final r?) return r;
    if (asksSeaAhead(q)) {
      _last = const [];
      return weatherReply(await _weather(), q, _now());
    }
    if (await _plainAsk(q) case final r?) return r;
    q = _thereIsSmall(q);
    // "Sóng cấp mấy thì cấm tàu": hỏi quy định, không phải hỏi sóng và giờ tàu hôm nay.
    if (q.either('cấm tàu|ngưng tàu|ngừng tàu', 'ferries stop') && q.either('cấp mấy|cấp bao nhiêu|mấy mét|bao nhiêu mét|ai quyết', 'who decides')) {
      if (await _understand(q) case final r?) return r;
    }
    final split = splitAsks(q, focus: _focus);
    final told = _remember(q, split.asks);
    if (await _manyNeeds(q, split, told) case final r?) return r;
    if (split.asks.isEmpty) _last = const [];
    // "1 triệu đi được không": tính chi phí cả chuyến với số tiền khách nêu.
    if (split.asks.isEmpty && told.budget != null && q.either('đi được không|được không|đủ không|có đủ|đủ', 'enough|can i visit|can i go')) return _compose(q, [Ask(Need.total, q)]);
    // Nối với câu trước khi câu này thiếu chủ ngữ: "còn Đảo Bé?", "giá bao nhiêu?".
    if (_followUp(q, _about, _asked) case final full?) {
      if (await _understand(Question(full)) case final r?) return r;
    }
    if (await _both(q) case final r?) return r;
    if (await _understand(q) case final r?) return r;
    if (_smallTalk(q) case final r?) return r;
    if (fixTypos(q, _knownWords) case final fixed?) {
      final again = Question(fixed);
      if (_emergency(again) case final words?) return emergencyReply(again, words: words);
      if (await _understand(again) case final r?) return r;
      if (_smallTalk(again) case final r?) return r;
    }
    return _lookUp(q) ?? newsInstead(q, await _news(), _now()) ?? _dontKnow;
  }

  /// Vài câu ngắn rất hay gặp mà chữ trong câu dễ kéo sang chuyện khác.
  Future<Reply?> _plainAsk(Question q) async {
    // "May gio mat troi lan": không dấu thì "lặn" của mặt trời giống lặn biển.
    if (q.length <= 8 && q.either('mặt trời lặn|mặt trời mọc', 'sunset|sunrise') && q.either('mấy giờ|lúc nào|khi nào|bao giờ', 'what time|when')) {
      return smartAnswer(q.text, now: _now(), talk: _talk);
    }
    final day = dayIn(q, _now());
    // "Mai mưa không", "mai sóng mấy mét".
    if (q.length <= 8 &&
        day != null &&
        q.either('mưa|nắng|thời tiết|sóng|gió', 'rain|raining|sunny|weather|waves|windy') &&
        !q.either('tàu|ca nô|vé|cảng|đi đâu|làm gì|chơi gì|mặc gì|mang gì|ăn|tour|lặn|tắm|câu|đi được|có nên', 'ferry|ferries|boat|ticket|wear|do|go|swim|eat|tour')) {
      return weatherReply(await _weather(), q, _now());
    }
    // "Có vé cho 5 người ngày mai không": không có chữ tàu nhưng hỏi vé tàu.
    if (day != null && q.either('còn vé|có vé|còn bao nhiêu vé|hết vé|còn ghế|còn bao nhiêu ghế|còn bao nhiêu chỗ chuyến|còn chỗ chuyến', 'seats left|tickets left|seats available|tickets available|any seats|any tickets|sold out')) {
      return ferryReply(FerryPart.times, q, await _ferry(), _now());
    }
    return null;
  }

  // --- Hiểu một câu ---

  Future<Reply?> _understand(Question q) async {
    // "Bị sốt ở Đảo Bé thì làm sao": chuyện bệnh trước, không phải giới thiệu đảo.
    if (islandsIn(q).small && q.either('sốt|bị sốt|ốm|bị ốm|bị thương|ngộ độc|đau bụng', 'fever|sick|injured|hurt')) {
      final rest = q.text.replaceAll(RegExp(r'(?:ở |trên |on |in )?(?:đảo bé|dao be|đảo nhỏ|small island|an bình)'), ' ').trim();
      if (await _understand(Question(rest)) case final r?) return r;
    }
    if (asksNews(q)) return newsReply(q, await _news(), _now());
    if (calendarReply(q, _now(), news: q.either('sự kiện|sắp tới|hoạt động', 'event|events|upcoming') ? await _news() : const []) case final r?) return r;
    if (seasonReply(q, _now()) case final r?) return r;
    if (smartAnswer(q.text, now: _now(), talk: _talk) case final r?) {
      // "Em bé bị sốt", "trẻ em mặc áo phao không": bài đã dạy đứng trước lời khuyên chung khi đi với trẻ.
      final taught = r.route == '/trip/edit?interest=family' ? _bestEntry(q)?.entry : null;
      if (taught == null || taught.vague || taught.live != null || taught.route == '/sights') return r;
    }

    final category = _categoryIn(q);
    final aspect = aspectIn(q);
    final geos = [
      for (final g in geosIn(q))
        // "Cảng Sa Kỳ" ở đất liền, không phải cảng trên đảo.
        if (!(g.id == 'sight_cang' && q.either('sa kỳ|chu lai|đà nẵng|hội an|sân bay|quảng ngãi', 'sa ky|chu lai|da nang|hoi an|airport|quang ngai'))) g,
    ];
    if (geos.length > 1 && (aspect?.aspect == Aspect.far || q.either('từ|cách|gần hơn', 'from|between'))) {
      return distanceReply(geos[0], geos[1]);
    }
    if (placeNamed(q) case final p?) return placeReply(p, q);
    // Đang nói chuyện ngủ ở Đảo Bé thì "giá phòng bao nhiêu" là phòng ở Đảo Bé.
    final on = geos.isNotEmpty ? null : category == LiveTopic.stay ? _talk.sleepsSmall ?? _focus : category == LiveTopic.eat ? _focus : null;

    final entry = _bestEntry(q);
    final geo = geos.where((g) => category == null || !_yields(g, aspect?.aspect)).firstOrNull;
    if (geo != null) {
      final score = geo.length + 6 + (aspect == null ? 0 : aspect.length + 6);
      if (entry == null || entry.score <= score || entry.entry.live == LiveTopic.sight) {
        return geo.sight != null
            ? sightReply(geo.sight!, aspect?.aspect)
            : aspect?.aspect == Aspect.way || aspect?.aspect == Aspect.far
                ? wayReply(geo)
                : pointReply(geo);
      }
    }
    if (entry == null) return null;
    // "Tìm phòng ở Đảo Bé": tên đảo chỉ để lọc.
    if (category != null && entry.entry.live == LiveTopic.sight) return placesReply(category.name, q, on: on);
    final about = _aboutOf(entry.entry.live);
    final r = await _answer(entry.entry, q, on: on);
    return r.about == null && about != null ? r.copyWith(about: about) : r;
  }

  /// "Phòng ở Đảo Bé", "quán ăn ở Hang Câu" là hỏi phòng, hỏi quán. Còn "sự tích Hang Câu" thì không.
  static bool _yields(Geo g, Aspect? a) =>
      (g.id == 'sight_daobe' && a != Aspect.swim) || g.sight == null || a == null || const {Aspect.where, Aspect.fee, Aspect.open, Aspect.see}.contains(a);

  static const _categories = <(LiveTopic, String, String)>[
    (LiveTopic.stay, 'homestay|khách sạn|nhà nghỉ|tự nấu|nấu ăn|phòng|chỗ ở|nơi ở|chỗ nào ở|lưu trú|chỗ ngủ|ngủ|nghỉ đêm|resort|nhà trọ', 'homestay|homestays|hotel|hotels|room|rooms|places to stay|accommodation|hostel|resort'),
    (LiveTopic.eat, 'quán|quán ăn|nhà hàng|ăn gì|ăn ở|ăn uống|hải sản|ăn sáng|ăn trưa|ăn tối|quán nước|cà phê|cafe|bún|phở|cháo|lẩu|bánh xèo|cua huỳnh đế|quán nhậu|trà sữa|sinh tố|đói|đói bụng|thèm|khát|khát nước|uống nước', 'restaurant|restaurants|eat|food|cafe|coffee|lunch|dinner|seafood|bubble tea|milk tea|smoothie|drinks|hungry|thirsty'),
    (LiveTopic.tour, 'tour|lặn|san hô|câu cá|câu mực', 'tour|tours|snorkel|snorkeling|diving|fishing'),
    (LiveTopic.bike, 'thuê xe|xe máy|xe điện|thuê xe máy', 'motorbike|scooter|rent a bike|electric cart|rental'),
  ];

  static LiveTopic? _categoryIn(Question q) {
    for (final (topic, vi, en) in _categories) {
      if (q.has(vi, loose: true) || q.hasEn(en)) return topic;
    }
    return null;
  }

  static String? _aboutOf(LiveTopic? t) => switch (t) {
        LiveTopic.stay => say('chỗ ở', 'places to stay'),
        LiveTopic.eat => say('quán ăn', 'places to eat'),
        LiveTopic.bike => say('thuê xe máy', 'motorbike rental'),
        LiveTopic.tour => 'tour',
        LiveTopic.ferry => say('lịch tàu', 'ferry'),
        _ => null,
      };

  /// Mục khớp nhất với câu hỏi, null nếu không có. Hiểu cả câu hỏi bằng thứ tiếng
  /// không phải thứ tiếng của app; câu trả lời vẫn theo thứ tiếng của app.
  static KnowledgeEntry? findEntry(String input) => _bestEntry(Question(input))?.entry;

  static ({KnowledgeEntry entry, int score})? _bestEntry(Question q) {
    final inVi = _best(q, (e) => e.score(q));
    if (!AppLanguage.english) return inVi ?? _bestInEnglish(q);
    // Từ tiếng Việt không dấu dễ trùng từ tiếng Anh ("an", "do"), chỉ nhận câu có dấu.
    return _bestInEnglish(q) ?? (q.typedPlain ? null : inVi);
  }

  // "hotel on Đảo Bé" là hỏi khách sạn: tên điểm đến chỉ quyết định khi không có ý nào khác.
  static ({KnowledgeEntry entry, int score})? _bestInEnglish(Question q) => _best(q, (e) {
        final score = e.score(q, inEnglish: true);
        return e.live == LiveTopic.sight ? min(score, 2) : score;
      });

  static Iterable<KnowledgeEntry> get _entries => [...lessons, ...knowledgeBase, ...sightEntries, ...helpEntries];

  static ({KnowledgeEntry entry, int score})? _best(Question q, int Function(KnowledgeEntry) scoreOf) {
    KnowledgeEntry? best;
    var bestScore = 0;
    for (final e in _entries) {
      final score = scoreOf(e);
      // Hỏi chuyện khẩn cấp thì luôn trả lời số khẩn cấp trước.
      if (score > 0 && e.live == LiveTopic.emergency) return (entry: e, score: score);
      if (score > bestScore && !(e.vague && ChatIndex.keysOf(q, except: [...e.keywords, ...e.english.keywords]).isNotEmpty)) {
        bestScore = score;
        best = e;
      }
    }
    return best == null ? null : (entry: best, score: bestScore);
  }

  /// Các từ báo chuyện khẩn cấp, null khi câu không nói tới.
  static List<String>? _emergency(Question q) {
    // Khai báo tạm trú với công an không phải chuyện khẩn cấp.
    if (q.either('tạm trú|khai báo lưu trú', 'register|registration')) return null;
    final e = _bestEntry(q)?.entry;
    return e?.live == LiveTopic.emergency ? [...e!.keywords, ...e.english.keywords] : null;
  }

  /// Null khi không tải được, câu trả lời nói rõ là chưa có lịch.
  Future<FerrySchedule?> _ferry() async {
    try {
      return await _loadFerry();
    } catch (_) {
      return null;
    }
  }

  /// Null khi không tải được, câu trả lời tự nói là chưa có.
  Future<WeatherNow?> _weather() async {
    try {
      return await _loadWeather();
    } catch (_) {
      return null;
    }
  }

  /// Rỗng khi không tải được.
  Future<List<NewsItem>> _news() async {
    try {
      return await _loadNews();
    } catch (_) {
      return const [];
    }
  }

  Future<Reply> _answer(KnowledgeEntry e, Question q, {bool? on}) async {
    if (e.reply case final f?) return f(q);
    switch (e.live) {
      case null:
        return Reply(e.shownAnswer, note: e.note, route: e.route, calls: e.calls?.call() ?? const [], followUps: e.shownFollowUps);
      case LiveTopic.ferry:
        return ferryReply(e.part, q, await _ferry(), _now());
      case LiveTopic.weather:
        return weatherReply(await _weather(), q, _now());
      case LiveTopic.stay || LiveTopic.eat || LiveTopic.bike || LiveTopic.tour:
        return placesReply(e.live!.name, q, on: on);
      case LiveTopic.emergency:
        return emergencyReply(q);
      case LiveTopic.sight:
        return sightReply(sightOf(e), null);
    }
  }

  // --- Nhiều ý và nối tiếp ---

  /// Một câu có nhiều điều cần, hoặc kể thêm về chuyến đi. Null thì hiểu như câu một ý.
  Future<Reply?> _manyNeeds(Question q, Split split, TripTalk told) async {
    var asks = split.asks;
    if (_between(q)) return null;

    final only = asks.length == 1 ? asks.single : null;
    if (asks.isEmpty) {
      // "Đi 4 người", "còn 2 đêm thì sao": không hỏi gì mới, tính lại câu trước với điều vừa kể.
      final islands = islandsIn(q);
      final island = islands.small != islands.main && q.length <= 7 && (q.length <= 3 || _opening.hasMatch(q.text) || _ending.hasMatch(q.text));
      bool had(Need n) => _last.any((a) => a.need == n);
      final swaps = _last.length > 1 || had(Need.total) || had(Need.plan);
      // "Còn Đảo Lớn thì sao" sau khi hỏi chỗ ngủ: từ giờ tính ngủ ở Đảo Lớn.
      if (island && had(Need.stay)) _talk = _talk.sleepingOn(small: islands.small);
      if ((told.hasTrip || (island && swaps)) && split.rest.every((r) => island || !_asksElse(r.part)) && q.length <= 12) {
        if (_last.isEmpty) return told.hasTrip && !isQuestion(q) ? _noted() : null;
        asks = [
          for (final a in _last)
            // Ngủ ở Đảo Lớn thì không cần ca nô nữa.
            if (!(island && a.need == Need.boat && !islands.small)) island ? a.copyWith(small: islands.small) : a,
        ];
        if (island && asks.any((a) => a.need == Need.total || a.need == Need.plan)) _talk = _talk.sleepingOn(small: islands.small);
        return _compose(q, asks, keep: true);
      }
      return null;
    }

    final others = <({int after, Section section})>[];
    if (asks.length + split.rest.length > 1) {
      for (final (:part, :after) in split.rest) {
        if (others.length >= 2 || !_asksElse(part) || (!isQuestion(part) && TripTalk.of(part, _now()).hasTrip)) continue;
        final full = _followUp(part, others.lastOrNull?.section.about, others.lastOrNull?.section.aboutAsked);
        final r = (full == null ? null : await _understand(Question(full))) ?? await _understand(part);
        if (r == null || r.body.isEmpty) continue;
        // Đã kể đường sang Đảo Bé thì khỏi giới thiệu chung về đảo.
        if (asks.any((a) => a.need == Need.boat) && r.about == 'Đảo Bé' && aspectIn(part) == null) continue;
        others.add((after: after, section: Section(
          // Tên nơi chốn thì làm tên mục được, còn lại nhắc lại câu khách hỏi.
          _titled(r.about != null && (geosIn(Question(r.about!)).isNotEmpty || placeNamed(Question(r.about!)) != null) ? r.about! : part.raw.trim()),
          _brief(r.body),
          asked: true,
          routes: [if (r.route != null) r.route!],
          calls: r.calls.take(1).toList(),
          note: r.note,
          about: r.about,
          aboutAsked: r.asked,
          followUps: r.followUps.take(1).toList(),
        )));
      }
    }
    if (only != null && others.isEmpty) {
      switch (only.need) {
        case Need.boat when only.price || asksWay(q) || _bestEntry(q)?.entry.live != null || _bestEntry(q)?.entry.reply != null:
          // Một mình câu "vé ca nô bao nhiêu": giá vé, không phải giá tour.
          _last = asks;
          final r = daoBeReply(price: only.price);
          return _talk.hasTrip ? r.copyWith(more: [...r.more, '/trip/edit']) : r;
        case Need.total when _talk.days != null || _talk.people != null || q.either('cả chuyến|chuyến đi|tổng cộng|tổng chi phí', 'in total|total cost|whole trip|altogether'):
          return _compose(q, asks);
        case Need.stay when told.hasTrip && moneyIn(q.raw) == null:
          return _compose(q, asks);
        default:
          _last = asks;
          return null;
      }
    }
    return asks.length + others.length < 2 ? null : _compose(q, asks, others: others);
  }

  /// "Từ Chùa Hang và Hang Câu bao xa" là một câu. "Chùa Hang mở mấy giờ, từ cảng tới đó bao xa" là hai.
  static bool _between(Question q) =>
      geosIn(q).length > 1 && !_there.hasMatch(q.text) && (aspectIn(q)?.aspect == Aspect.far || q.either('từ|cách|gần hơn', 'from|between'));


  Future<Reply> _compose(Question q, List<Ask> asks, {List<({int after, Section section})> others = const [], bool keep = false}) async {
    final needs = {for (final a in asks) a.need};
    final weather = needs.contains(Need.weather) ? await _weather() : null;
    final ferry = needs.contains(Need.ferry) || needs.contains(Need.total) || needs.contains(Need.boat) ? await _ferry() : null;
    final r = composeReply(asks, _talk, (ferry: ferry, weather: weather, now: _now()), others: others);
    if (!keep) _last = asks;
    return needs.contains(Need.boat) && !needs.contains(Need.ferry) ? _banFirst(r, ferry) : r;
  }

  /// "Sang đó bằng gì", "có quán ăn ở đó không" khi đang nói chỗ ngủ ở Đảo Bé: "đó" là Đảo Bé.
  Question _thereIsSmall(Question q) {
    final named = placeNamed(q);
    if (!_yonder.hasMatch(q.text) || geosIn(q).any((g) => g.id != 'sight_cang')) return q;
    if (!(named == null ? _focus == true && geosIn(Question(_about ?? '')).isEmpty : placeOnSmallIsland(named) && asksWay(q))) return q;
    if (!q.has('ở đó|tới đó|đến đó|ra đó|qua đó|sang đó|chỗ đó|nơi đó|bên đó|ngoài đó') && !_farThere.hasMatch(q.text)) return q;
    return Question(q.raw.replaceFirst(RegExp(_yonder.pattern, caseSensitive: false), asksWay(q) ? say('sang đảo bé', 'to dao be') : say('ở đảo bé', 'on dao be')));
  }

  static final _yonder = RegExp(r'(?<![a-zà-ỹđ])(?:ở đó|tới đó|đến đó|ra đó|qua đó|sang đó|chỗ đó|nơi đó|bên đó|ngoài đó|over there|there)(?![a-zà-ỹđ])');

  /// "Is there a boat" không nói tới nơi nào.
  static final _farThere = RegExp(r'over there|(?<!is |are )(?<![a-z])there(?! is| are)(?![a-z])');

  /// Phần câu hỏi một chuyện khác hẳn, không chỉ kể thêm.
  static bool _asksElse(Question part) => part.length > 1 && (geosIn(part).isNotEmpty || placeNamed(part) != null || (_bestEntry(part)?.entry.vague == false));

  static String _titled(String s) => s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

  /// Khách chỉ kể về chuyến đi, chưa hỏi gì.
  Reply _noted() => Reply(
        say('Mình ghi nhớ rồi: ${_talk.facts.join(', ')}.\n\nBạn muốn biết gì trước: tàu, chỗ ngủ, hay để app xếp lịch luôn?',
            'Got it: ${_talk.facts.join(', ')}.\n\nWhat would you like first: ferries, a place to sleep, or a full plan?'),
        route: _talk.planRoute,
        more: [listRoute('stay', _talk.sleepsSmall), '/booking?seg=tau'],
        followUps: AppLanguage.english ? const ['Ferry times today', 'Places to stay', 'How much will it cost in total?'] : const ['Lịch tàu hôm nay', 'Chỗ ở', 'Cả chuyến hết bao nhiêu tiền?'],
        about: say('lịch trình', 'itinerary'),
      );

  /// "English please", "nói tiếng Việt": đổi thứ tiếng ngay trong cuộc trò chuyện.
  static Reply? _language(Question q) {
    if (q.length > 8 || q.either('thuyết minh|giọng|bài nghe|hướng dẫn viên', 'audio|guide|voice')) return null;
    final english = q.either('tiếng anh', 'english'), vietnamese = q.either('tiếng việt', 'vietnamese|tieng viet');
    if (english == vietnamese) return null;
    // "Do they speak English?": hỏi về người trên đảo.
    if (q.either('người dân|người đảo|dân đảo|ở đảo|trên đảo|ở đó|họ|nhân viên|chủ nhà', 'they|people|locals|local|staff|anyone|islanders|island|there')) return null;
    final asks = q.either('đổi|chuyển|nói|trả lời|dùng|sang|bằng', 'please|switch|change|speak|answer|in|use|can you|do you') || q.length <= 2;
    if (!asks) return null;
    return Reply(
      say('Từ giờ mình trả lời bằng tiếng Việt. Muốn đổi sang tiếng Anh (English), bấm nút EN ở góc trên.',
          'I will answer in English from now on. To change back to Vietnamese, tap VI at the top.'),
      toEnglish: english,
      followUps: AppLanguage.english ? const ['Ferry times today', 'What should I see on the island?'] : const ['Lịch tàu hôm nay', 'Đi đâu trên đảo?'],
    );
  }

  static final _joiners = RegExp(r'\s+(?:và|va|với lại|với|rồi|and|also)\s+|[,;?]\s*', caseSensitive: false);

  /// "Thuê xe ở đâu và quán ăn nào ngon": hai chuyện khác nhau thì trả lời cả hai.
  Future<Reply?> _both(Question q) async {
    final parts = [for (final p in q.raw.split(_joiners)) if (p.trim().isNotEmpty) Question(p)];
    if (parts.length < 2 || parts.length > 3 || smartAnswer(q.text, now: _now()) != null) return null;
    if (_between(q)) return null;
    final replies = <Reply>[];
    for (final p in parts) {
      if (p.length < 2) return null;
      // "Mua tỏi ở đâu và giá bao nhiêu": phần sau không đứng một mình được.
      if (replies.isNotEmpty && _bestEntry(p)?.entry.vague == true && _followUp(p, replies.last.about, replies.last.asked) == null) continue;
      final before = replies.lastOrNull;
      final full = _followUp(p, before?.about, before?.asked);
      final r = (full == null ? null : await _understand(Question(full))) ?? await _understand(p);
      if (r == null) continue;
      if (replies.every((o) => o.route != r.route && o.body != r.body)) replies.add(r);
    }
    if (replies.length < 2) return null;
    final [a, b, ...] = replies;
    final notes = {for (final r in replies.take(2)) if (r.note != null) r.note!};
    return Reply(
      '${_brief(a.body)}\n\n${_brief(b.body)}',
      note: notes.isEmpty ? null : notes.join(' '),
      route: a.route,
      more: {if (b.route != null) b.route!, ...a.more}.take(2).toList(),
      calls: a.calls.take(1).toList(),
      followUps: {...b.followUps.take(2), ...a.followUps.take(2)}.toList(),
      about: b.about,
      asked: b.asked,
    );
  }

  /// Hai việc trong một câu: mỗi việc chỉ kể ba dòng đầu cho dễ đọc.
  static String _brief(String body) {
    final kept = <String>[];
    var bullets = 0;
    for (final line in body.split('\n')) {
      if (line.startsWith('•')) {
        bullets++;
      } else if (!line.startsWith(' ')) {
        bullets = 0;
      }
      if (bullets <= 3) kept.add(line);
    }
    return kept.join('\n').replaceAll(RegExp(r'\n\n(?:Còn \d+ nơi|\d+ more)[^\n]*'), '');
  }

  static final _opening = RegExp(r'^(?:thế còn|vậy còn|còn|thế|vậy|and what about|what about|how about|and)\s+');
  static final _ending = RegExp(r'\s+(?:thì sao|thì thế nào|thế nào|sao|thì)$');
  static final _there = RegExp(r'(?<![a-zà-ỹđ])(?:ở đó|tới đó|đến đó|ra đó|qua đó|sang đó|vào đó|vô đó|lên đó|xuống đó|về đó|chỗ đó|nơi đó|chỗ này|nơi này|chỗ ấy|nơi ấy|ở đấy|quán đó|chùa đó|hang đó|nó|over there|there|that place|this place|it)(?![a-zà-ỹđ])');

  /// Câu đầy đủ khi khách hỏi nối tiếp, null khi câu này tự đủ nghĩa.
  /// [about] và [asked] là chuyện câu trước nói tới.
  String? _followUp(Question q, String? about, String? asked) {
    if (about == null || q.length > 9) return null;
    final text = q.text;
    final opened = _opening.hasMatch(text), points = _there.hasMatch(text) && !q.hasEn('is there|are there|there is|there are|is it');
    final own = geosIn(q).isNotEmpty || placeNamed(q) != null;
    final rest = opened ? text.replaceFirst(_opening, '').replaceFirst(_ending, '') : text;
    if (own) {
      // "Từ cảng ra đó bao xa": một đầu là nơi đang nói tới.
      if (points && q.either('từ|cách', 'from')) return text.replaceFirst(_there, about);
      if (!opened) return null;
      // "Còn hải đăng thì sao": hỏi cùng điều đó về nơi khác. "Còn ở Đảo Bé": vẫn chuyện cũ, ở đảo khác.
      if (islandIn(q) != null && _categoryIn(Question(about)) != null) return '$about $rest';
      return asked == null || aspectIn(q) != null ? null : '$rest $asked';
    }
    if (points) return '$about ${rest.replaceAll(_there, ' ').trim()}';
    // Đang nói về Đảo Bé rồi hỏi "có chỗ ngủ không": hỏi chỗ ngủ trên Đảo Bé.
    if (_categoryIn(q) != null) {
      return islandIn(Question(about)) == true && islandIn(q) == null && !q.has('lý sơn') && q.length <= 7 ? '$rest ${say('đảo bé', 'dao be')}' : null;
    }
    final entry = _bestEntry(q)?.entry;
    if (opened && (entry == null || entry.vague)) return '$about $rest';
    // Chỉ có điều muốn biết, không có chủ ngữ: "giá bao nhiêu", "đường đi thế nào", "chiều về".
    final slot = aspectIn(q) != null || dayIn(q, _now()) != null || directionIn(q) != null || q.either('số điện thoại|điện thoại|rẻ nhất|rẻ hơn|gần nhất|có giá', 'phone|phone number|cheaper|cheapest|price');
    return slot && (entry == null || entry.vague) ? '$about $rest' : null;
  }

  // --- Trò chuyện, tra nội dung, chưa biết ---

  static Reply? _smallTalk(Question q) {
    final follow = AppLanguage.english
        ? const ['Ferry times today', 'Plan 2 days', 'What should I see on the island?']
        : const ['Lịch tàu hôm nay', 'Lập lịch 2 ngày', 'Đi đâu trên đảo?'];
    if (q.either('ngu|ngu quá|dở quá|dở ẹc|tệ quá|vô dụng|trả lời sai|sai rồi|không đúng|chán quá', 'stupid|useless|wrong answer|that is wrong|you are wrong')) {
      return Reply(
          say('Xin lỗi, mình trả lời chưa đúng ý bạn. Bạn thử hỏi ngắn và rõ hơn, ví dụ "lịch tàu ngày mai" hoặc "homestay dưới 400k".',
              'Sorry, that was not what you needed. Try a short, clear question, such as "ferry times tomorrow" or "homestay under 400k".'),
          followUps: follow);
    }
    if (q.either('cảm ơn|cám ơn|cảm ơn nhiều|tks|thanks|thank', 'thanks|thank you|thank|thx')) {
      return Reply(say('Không có gì! Chúc bạn có chuyến đi vui trên đảo Lý Sơn.', 'You are welcome! Have a great trip on Lý Sơn island.'));
    }
    if (q.either('tạm biệt|bye|bai|hẹn gặp lại|chào nhé', 'bye|goodbye|see you')) {
      return Reply(say('Tạm biệt! Chúc bạn có chuyến đi vui. Trước khi ra cảng, nhớ xem lại lịch tàu.',
          'Goodbye! Have a great trip. Check the ferry times again before you go to the port.'));
    }
    if (q.either('xin chào|chào|chào bạn|hello|hi|hey|alo|hế lô', 'hello|hi|hey|good morning|good afternoon|good evening')) {
      return Reply(
          say('Chào bạn! Bạn có thể hỏi mình về lịch tàu, chỗ ở, ăn uống, điểm đến, thuê xe hoặc cách chuẩn bị chuyến đi.',
              'Hello! You can ask me about ferry times, stays, food, sights, rentals or how to prepare for your trip.'),
          followUps: follow);
    }
    if (q.length <= 4 && q.either('ok|oke|okay|okie|ừ|vâng|dạ|được rồi|hiểu rồi|hay quá|tốt quá|tuyệt|giỏi|hay|rồi', 'ok|okay|great|good|nice|cool|got it|yes')) {
      return Reply(say('Bạn cứ hỏi tiếp khi cần nhé.', 'Ask me anything else you need.'), followUps: follow);
    }
    return null;
  }

  static Reply? _lookUp(Question q) {
    final p = ChatIndex.current.find(q);
    if (p == null) return null;
    return Reply(
      '${p.title}:\n\n${p.text}',
      note: say('Mình tìm thấy đoạn này trong app. Nếu chưa đúng ý, bạn hỏi lại ngắn hơn nhé.', 'I found this in the app. If it is not what you meant, try a shorter question.'),
      route: p.route,
      followUps: AppLanguage.english ? const ['What should I see on the island?', 'Ferry times today'] : const ['Đi đâu trên đảo?', 'Lịch tàu hôm nay'],
      about: p.title,
    );
  }

  static Reply get _dontKnow => Reply(
        say('Mình chưa có thông tin về câu hỏi này. Bạn thử hỏi về lịch tàu, điểm đến, quán ăn, chỗ ở, thuê xe, tour hoặc số khẩn cấp.',
            'I do not have information about this yet. Try asking about ferry times, sights, food, stays, rentals, tours or emergency numbers.'),
        followUps: AppLanguage.english
            ? const ['Ferry times today', 'What should I see on the island?', 'Emergency numbers']
            : const ['Lịch tàu hôm nay', 'Đi đâu trên đảo?', 'Số khẩn cấp'],
      );

  /// Mọi từ trợ lý biết, để sửa lỗi gõ. Dựng một lần cho mỗi thứ tiếng.
  static Set<String> get _knownWords => AppLanguage.english ? _wordsEn ??= _collectWords() : _wordsVi ??= _collectWords();
  static Set<String>? _wordsVi, _wordsEn;
  static Set<String> _collectWords() => {
        // Từ đúng nhưng không dạy, để không bị sửa thành chữ khác.
        'stock', 'gold', 'news', 'vang', 'chung', 'khoan',
        for (final e in _entries)
          for (final k in AppLanguage.english ? [...e.english.keywords, ...e.englishNeeds] : [...e.keywords, ...e.needs])
            for (final w in foldVi(k).split(RegExp('[^a-z0-9]+')))
              if (w.length > 2) w,
        for (final p in allPlaces)
          for (final w in foldVi(p.name).split(RegExp('[^a-z0-9]+')))
            if (w.length > 2) w,
      };
}

String emergencyAnswer() => emergencyReply(Question('')).text;
