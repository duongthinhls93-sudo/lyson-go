import 'dart:math' show min;

import '../../../core/services/language.dart';
import '../../../core/utils/vi_text.dart';
import '../../booking/data/ferry_service.dart';
import '../../booking/data/places.dart';
import '../../home/data/weather_service.dart';
import '../../trip/data/departure.dart' show vnNow;
import '../../trip/data/trip_plan.dart' show isoDate;
import 'chat_ferry.dart';
import 'chat_index.dart';
import 'chat_knowledge.dart';
import 'chat_lessons.dart';
import 'chat_places.dart';
import 'chat_reply.dart';
import 'chat_season.dart';
import 'chat_sights.dart';
import 'chat_smart.dart';
import 'chat_text.dart';

export 'chat_ferry.dart' show ferryAnswer;

class ChatMessage {
  /// [body] là câu trả lời, [note] là lưu ý hiện chữ nhạt bên dưới.
  final String body;
  final String? note;
  final bool isUser;
  final String? route;
  final List<CallTo> calls;
  final List<String> followUps;

  ChatMessage.user(this.body)
      : isUser = true,
        note = null,
        route = null,
        calls = const [],
        followUps = const [];

  ChatMessage.reply(Reply r)
      : isUser = false,
        body = r.body,
        note = r.note,
        route = r.route,
        calls = r.calls,
        followUps = r.followUps;

  String get text => note == null ? body : '$body\n\n$note';
}

/// Trợ lý trả lời ngay trên máy, không gửi câu hỏi đi đâu và không lưu lại.
///
/// Thứ tự hiểu một câu: chuyện khẩn cấp, câu có con số hoặc địa điểm cụ thể, bài đã dạy
/// ([lessons]), tên nơi chốn và cơ sở, từ khóa, câu nối tiếp câu trước, lỗi gõ, rồi tra
/// mọi nội dung trong app ([ChatIndex]). Không có gì đủ khớp thì nói là chưa biết.
class ChatService {
  /// [now] là giờ Việt Nam, chỉ truyền vào khi kiểm thử.
  ChatService({Future<FerrySchedule> Function()? loadFerry, Future<WeatherNow?> Function()? loadWeather, DateTime Function() now = vnNow})
      : _loadFerry = loadFerry ?? FerryService.load,
        _loadWeather = loadWeather ?? (() async => (await WeatherService.load()).data),
        _now = now;

  final Future<FerrySchedule> Function() _loadFerry;
  final Future<WeatherNow?> Function() _loadWeather;
  final DateTime Function() _now;

  /// Câu trả lời trước nói về cái gì và khách hỏi gì về nó, để hiểu câu nối tiếp.
  /// Chỉ giữ trong lúc mở màn hình trò chuyện.
  String? _about, _asked;

  Future<ChatMessage> getResponse(String input) async {
    final r = await _withBan(await _reply(Question(input)));
    if (r.about != null) {
      _about = r.about;
      _asked = r.asked;
    }
    return ChatMessage.reply(r);
  }

  /// Đường sang Đảo Bé: cảng đang cấm tàu thì nói trước.
  Future<Reply> _withBan(Reply r) async {
    if (r.about != 'Đảo Bé' || r.asked != say('đường đi thế nào', 'how do I get to')) return r;
    final today = isoDate(_now());
    if ((await _ferry())?.stopOn(today, today: today) != FerryStop.stopped) return r;
    return r.copyWith(
        body: '${say('Cảng Sa Kỳ đang báo không xuất tàu. Ca nô sang Đảo Bé có thể cũng nghỉ, bạn hỏi ở bến trước.', 'Sa Kỳ port says there are no ferries now. The boat to Đảo Bé may have stopped too, so ask at the pier first.')}\n\n${r.body}');
  }

  Future<Reply> _reply(Question q) async {
    if (q.isEmpty) return _dontKnow;
    if (_emergency(q) case final words?) return emergencyReply(q, words: words);
    // Nối với câu trước khi câu này thiếu chủ ngữ: "còn Đảo Bé?", "giá bao nhiêu?".
    if (_followUp(q) case final full?) {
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
    return _lookUp(q) ?? _dontKnow;
  }

  // --- Hiểu một câu ---

  Future<Reply?> _understand(Question q) async {
    if (seasonReply(q, _now()) case final r?) return r;
    if (smartAnswer(q.text, now: _now()) case final r?) {
      // "Em bé bị sốt", "trẻ em mặc áo phao không": bài đã dạy đứng trước lời khuyên chung khi đi với trẻ.
      final taught = r.route == '/trip/edit?interest=family' ? _bestEntry(q)?.entry : null;
      if (taught == null || taught.vague || taught.live != null || taught.route == '/sights') return r;
    }

    final category = _categoryIn(q);
    final aspect = aspectIn(q);
    final geos = [
      for (final g in geosIn(q))
        // "Cảng Sa Kỳ" ở đất liền, không phải cảng trên đảo.
        if (!(g.id == 'sight_cang' && q.either('sa kỳ', 'sa ky'))) g,
    ];
    if (geos.length > 1 && (aspect?.aspect == Aspect.far || q.either('từ|cách|gần hơn', 'from|between'))) {
      return distanceReply(geos[0], geos[1]);
    }
    if (placeNamed(q) case final p?) return placeReply(p, q);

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
    if (category != null && entry.entry.live == LiveTopic.sight) return placesReply(category.name, q);
    final about = _aboutOf(entry.entry.live);
    final r = await _answer(entry.entry, q);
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

  Future<Reply> _answer(KnowledgeEntry e, Question q) async {
    if (e.reply case final f?) return f(q);
    switch (e.live) {
      case null:
        return Reply(e.shownAnswer, note: e.note, route: e.route, calls: e.calls?.call() ?? const [], followUps: e.shownFollowUps);
      case LiveTopic.ferry:
        return ferryReply(e.part, q, await _ferry(), _now());
      case LiveTopic.weather:
        WeatherNow? weather;
        try {
          weather = await _loadWeather();
        } catch (_) {
          // Như trên.
        }
        return weatherReply(weather, q, _now());
      case LiveTopic.stay || LiveTopic.eat || LiveTopic.bike || LiveTopic.tour:
        return placesReply(e.live!.name, q);
      case LiveTopic.emergency:
        return emergencyReply(q);
      case LiveTopic.sight:
        return sightReply(sightOf(e), null);
    }
  }

  // --- Nhiều ý và nối tiếp ---

  static final _joiners = RegExp(r'\s+(?:và|va|với lại|với|rồi|and|also)\s+|[,;?]\s*', caseSensitive: false);

  /// "Thuê xe ở đâu và quán ăn nào ngon": hai chuyện khác nhau thì trả lời cả hai.
  Future<Reply?> _both(Question q) async {
    final parts = [for (final p in q.raw.split(_joiners)) if (p.trim().isNotEmpty) Question(p)];
    if (parts.length < 2 || parts.length > 3 || smartAnswer(q.text, now: _now()) != null) return null;
    // "Từ Chùa Hang và Hang Câu bao xa" là một câu.
    if (geosIn(q).length > 1 && (aspectIn(q)?.aspect == Aspect.far || q.either('từ|cách|gần hơn', 'from|between'))) return null;
    final replies = <Reply>[];
    for (final p in parts) {
      if (p.length < 2) return null;
      final r = await _understand(p);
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
  String? _followUp(Question q) {
    final about = _about;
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
      return _asked == null || aspectIn(q) != null ? null : '$rest $_asked';
    }
    if (points) return '$about ${rest.replaceAll(_there, ' ').trim()}';
    // Đang nói về Đảo Bé rồi hỏi "có chỗ ngủ không": hỏi chỗ ngủ trên Đảo Bé.
    if (_categoryIn(q) != null) {
      return islandIn(Question(about)) == true && islandIn(q) == null && q.length <= 7 ? '$rest ${say('đảo bé', 'dao be')}' : null;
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
