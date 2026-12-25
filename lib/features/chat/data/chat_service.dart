import 'dart:math' show min;

import '../../../core/data/contacts.dart';
import '../../../core/services/language.dart';
import '../../../core/utils/vi_text.dart';
import '../../booking/data/ferry_service.dart';
import '../../booking/data/places.dart';
import '../../booking/data/sample_places.dart' show Availability;
import '../../booking/widgets/availability_badge.dart' show availabilityText;
import '../../ferry/widgets/ferry_section.dart' show hasDeparted;
import '../../sights/data/sights.dart';
import '../../trip/data/departure.dart' show vnNow;
import '../../trip/data/trip_plan.dart' show isoDate;
import 'chat_knowledge.dart';
import 'chat_sights.dart';
import 'chat_smart.dart';

class ChatMessage {
  final String text;
  final bool isUser;
  final String? route;
  final List<String> followUps;
  final DateTime time;

  ChatMessage({
    required this.text,
    required this.isUser,
    this.route,
    this.followUps = const [],
    DateTime? time,
  }) : time = time ?? DateTime.now();
}

class ChatService {
  /// [now] là giờ Việt Nam, chỉ truyền vào khi kiểm thử.
  ChatService({Future<FerrySchedule> Function()? loadFerry, DateTime Function() now = vnNow})
      : _loadFerry = loadFerry ?? FerryService.load,
        _now = now;

  final Future<FerrySchedule> Function() _loadFerry;
  final DateTime Function() _now;

  static const _greetings = ['xin chào', 'chào', 'chào bạn', 'hello', 'hi', 'hey', 'alo'];
  static const _thanks = ['cảm ơn', 'cám ơn', 'thanks', 'thank you', 'tks'];

  Future<ChatMessage> getResponse(String input) async {
    final entry = findEntry(input);
    // Câu có số tiền, địa điểm hoặc số ngày cụ thể thì tính từ dữ liệu, trừ chuyện khẩn cấp.
    if (entry?.live != LiveTopic.emergency) {
      if (smartAnswer(input) case final s?) {
        return ChatMessage(text: s.text, isUser: false, route: s.route, followUps: s.followUps);
      }
    }
    if (entry != null) {
      return ChatMessage(
        text: await _answer(entry),
        isUser: false,
        route: entry.route,
        followUps: entry.shownFollowUps,
      );
    }

    if (_score(input, _thanks) > 0) {
      return ChatMessage(
        text: say('Không có gì! Chúc bạn có chuyến đi vui trên đảo Lý Sơn.',
            'You are welcome! Have a great trip on Lý Sơn island.'),
        isUser: false,
      );
    }

    if (_score(input, _greetings) > 0) {
      return ChatMessage(
        text: say(
            'Chào bạn! Bạn có thể hỏi mình về lịch tàu, chỗ ở, ăn uống, '
                'điểm đến, thuê xe hoặc cách chuẩn bị chuyến đi.',
            'Hello! You can ask me about ferry times, stays, food, sights, '
                'rentals or how to prepare for your trip.'),
        isUser: false,
        followUps: AppLanguage.english
            ? ['Ferry times today', 'Plan 2 days', 'What should I see on the island?']
            : ['Lịch tàu hôm nay', 'Lập lịch 2 ngày', 'Đi đâu trên đảo?'],
      );
    }

    return ChatMessage(
      text: say(
          'Mình chưa có thông tin về câu hỏi này. Bạn thử hỏi về lịch tàu, '
              'điểm đến, quán ăn, chỗ ở, thuê xe, tour hoặc số khẩn cấp.',
          'I do not have information about this yet. Try asking about ferry times, '
              'sights, food, stays, rentals, tours or emergency numbers.'),
      isUser: false,
      followUps: AppLanguage.english
          ? ['Ferry times today', 'What should I see on the island?', 'Emergency numbers']
          : ['Lịch tàu hôm nay', 'Đi đâu trên đảo?', 'Số khẩn cấp'],
    );
  }

  /// Mục khớp nhất với câu hỏi, null nếu không có. Hiểu cả câu hỏi bằng thứ tiếng
  /// không phải thứ tiếng của app; câu trả lời vẫn theo thứ tiếng của app.
  static KnowledgeEntry? findEntry(String input) {
    KnowledgeEntry? vietnamese() => _best((e) => _score(input, e.keywords));
    // "hotel on Đảo Bé" là hỏi khách sạn: tên điểm đến chỉ quyết định khi không có ý nào khác.
    KnowledgeEntry? english() => _best((e) {
          final score = _score(foldVi(input), e.english.keywords);
          return e.live == LiveTopic.sight ? min(score, 2) : score;
        });
    if (!AppLanguage.english) return vietnamese() ?? english();
    // Từ tiếng Việt không dấu dễ trùng từ tiếng Anh ("an", "do"), chỉ nhận câu có dấu.
    return english() ?? (foldVi(input) == input.toLowerCase() ? null : vietnamese());
  }

  static KnowledgeEntry? _best(int Function(KnowledgeEntry) scoreOf) {
    KnowledgeEntry? best;
    var bestScore = 0;
    for (final entry in [...knowledgeBase, ...sightEntries, ...helpEntries]) {
      final score = scoreOf(entry);
      // Hỏi chuyện khẩn cấp thì luôn trả lời số khẩn cấp trước.
      if (score > 0 && entry.live == LiveTopic.emergency) return entry;
      if (score > bestScore) {
        bestScore = score;
        best = entry;
      }
    }
    return best;
  }

  /// Từ ngắn dễ nhầm khi gõ không dấu (tôi/tỏi, mua/mưa), chỉ nhận khi có dấu.
  static const _needAccent = {'tỏi', 'mưa', 'gió', 'giá', 'quà', 'ăn'};

  /// So theo cả từ, nên "ăn" không khớp với "khăn".
  /// Câu gõ không dấu được so với từ khóa đã bỏ dấu.
  static int _score(String input, List<String> keywords) {
    final words = wordsOf(input);
    final noAccent = foldVi(words) == words;
    var score = 0;
    for (final kw in keywords) {
      if (noAccent && _needAccent.contains(kw)) continue;
      final k = wordsOf(kw);
      if (words.contains(noAccent ? foldVi(k) : k)) score += k.length - 2;
    }
    return score;
  }

  Future<String> _answer(KnowledgeEntry e) async {
    switch (e.live) {
      case null:
        return e.shownAnswer;
      case LiveTopic.ferry:
        try {
          return ferryAnswer(await _loadFerry(), now: _now());
        } catch (_) {
          return ferryAnswer(null);
        }
      case LiveTopic.stay:
        return placesAnswer('stay', say('Nơi ở có số liên hệ trong app:', 'Stays with a phone number in the app:'));
      case LiveTopic.eat:
        return placesAnswer('eat', say('Quán ăn có số liên hệ trong app:',
            'Places to eat with a phone number in the app:'));
      case LiveTopic.bike:
        return placesAnswer('bike', say('Nơi thuê xe có số liên hệ trong app:',
            'Rentals with a phone number in the app:'));
      case LiveTopic.tour:
        return placesAnswer('tour', say('Tour có số liên hệ trong app:', 'Tours with a phone number in the app:'));
      case LiveTopic.emergency:
        return emergencyAnswer();
      case LiveTopic.sight:
        final s = sightById(e.sightId!)!;
        return [
          s.shownIntro,
          if (s.shownNotice case final n?) n,
          if (s.shownBestTime case final t?) say('Nên đến: $t.', 'Best time: $t.'),
          if (s.shownTips.isNotEmpty) s.shownTips.map((t) => '• $t').join('\n'),
        ].join('\n\n');
    }
  }
}

String get _checkPort => say('Cần kiểm tra lại với cảng Sa Kỳ trước khi đi: ${PortInfo.saKyPhoneLabel}.',
    'Please check with Sa Kỳ port before you travel: ${PortInfo.saKyPhoneLabel}.');

/// Câu trả lời về tàu, tạo từ lịch thật của cảng. [now] là giờ Việt Nam, chỉ truyền vào khi kiểm thử.
String ferryAnswer(FerrySchedule? schedule, {DateTime? now}) {
  final vn = now ?? vnNow();
  // Lịch lưu từ hôm trước: ngày đã qua thì không kể nữa.
  final days = [
    for (final d in schedule?.days ?? const <FerryDay>[])
      if (d.date.compareTo(isoDate(vn)) >= 0) d,
  ];
  if (schedule == null || (days.isEmpty && !schedule.seaStatus.isSuspended)) {
    return '${say('Mình chưa tải được lịch tàu mới nhất, nên không dám trả lời giờ tàu.', 'I could not load the latest ferry times, so I will not guess.')}\n\n$_checkPort';
  }
  final parts = <String>[];
  final sea = schedule.seaStatus;
  if (!sea.isOk) {
    parts.add([sea.title, sea.body].where((t) => t.isNotEmpty).join('.\n'));
  }
  // Đang tạm dừng thì không đưa giờ tàu, tránh khách tưởng vẫn có chuyến.
  if (!sea.isSuspended) {
    if (schedule.oldSince(vn) case final old?) {
      parts.add(say('Lịch này lấy lúc $old, có thể đã thay đổi.', 'These times are from $old and may have changed.'));
    }
    for (final day in days) {
      if (day.suspended) {
        parts.add(say('${day.display}: cảng báo không xuất tàu.',
            '${day.shownDate}: the port says no ferries are running.'));
      } else if (day.ferries.isEmpty) {
        parts.add(say('${day.display}: cảng chưa đăng chuyến.',
            '${day.shownDate}: the port has not posted any ferries yet.'));
      } else {
        parts.add('${day.shownDate}:\n${_times(day, 'Sa Kỳ', vn)}${_times(day, 'Lý Sơn', vn)}'.trimRight());
      }
    }
  }
  parts.add(parts.join().contains(say('kiểm tra lại với cảng', 'check with Sa Kỳ port'))
      ? say('Số cảng Sa Kỳ: ${PortInfo.saKyPhoneLabel}.', 'Sa Kỳ port: ${PortInfo.saKyPhoneLabel}.')
      : _checkPort);
  return parts.join('\n\n');
}

/// Các chuyến còn đi được, "10:30 (hết chỗ)" khi cảng ghi hết vé.
String _times(FerryDay day, String from, DateTime vnNow) {
  final trips = day.ferries.where((f) => f.from == from).toList()
    ..sort((a, b) => a.depart.padLeft(5, '0').compareTo(b.depart.padLeft(5, '0')));
  if (trips.isEmpty) return '• ${say('Từ', 'From')} $from: ${say('cảng chưa đăng chuyến', 'not posted yet')}\n';
  final left = [
    for (final f in trips)
      if (!hasDeparted(f, day, vnNow)) f.seats == 0 ? '${f.depart} (${say('hết chỗ', 'sold out')})' : f.depart,
  ];
  return '• ${say('Từ', 'From')} $from: ${left.isEmpty ? say('đã hết chuyến', 'no more ferries') : left.join(', ')}\n';
}

String placesAnswer(String category, String title) {
  final list = allPlaces.where((p) => p.category == category && p.hasPhone && p.availability != Availability.closed).toList();
  if (list.isEmpty) {
    return say(
        'Mình chưa có số liên hệ đã xác nhận cho mục này. '
            'Bạn xem danh sách trong app, hoặc hỏi nơi bạn ở để được giới thiệu.',
        'I do not have a confirmed phone number for this yet. '
            'See the list in the app, or ask the place where you are staying.');
  }
  final lines = list.map((p) => '• ${p.shownName} (${p.shownArea})\n'
      '  ${p.hasPrice ? '${p.shownPrice}, ' : ''}${say('ĐT', 'phone')} ${p.phone}'
      '${p.availability == Availability.full ? '. ${availabilityText(p.availability!, category)}' : ''}');
  return '$title\n\n${lines.join('\n')}\n\n${say('Giá để tham khảo, nên gọi hỏi lại trước.', 'Prices are a guide, please call to check first.')}';
}

String emergencyAnswer() => '${say('Gọi ngay', 'Call now')}:\n\n'
    '${nationalEmergency.map((c) => '• ${c.phone}: ${c.shownName}').join('\n')}\n\n'
    '${say('Số trên đảo', 'Numbers on the island')}:\n\n'
    '${islandEmergency.map((c) => '• ${c.phone}: ${c.shownName}').join('\n')}\n\n'
    '${say('Nói rõ bạn đang ở đảo Lý Sơn, tỉnh Quảng Ngãi, và mốc dễ nhận ra gần đó.', 'Say that you are on Lý Sơn island, Quảng Ngãi province, and name a landmark near you.')}';
