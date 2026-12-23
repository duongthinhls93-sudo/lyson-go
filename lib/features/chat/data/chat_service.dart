import '../../../core/data/contacts.dart';
import '../../../core/utils/vi_text.dart';
import '../../booking/data/ferry_service.dart';
import '../../booking/data/sample_places.dart';
import '../../sights/data/sights.dart';
import 'chat_knowledge.dart';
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
  ChatService({Future<FerrySchedule> Function()? loadFerry})
      : _loadFerry = loadFerry ?? FerryService.load;

  final Future<FerrySchedule> Function() _loadFerry;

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
        followUps: entry.followUps,
      );
    }

    if (_score(input, _thanks) > 0) {
      return ChatMessage(
        text: 'Không có gì! Chúc bạn có chuyến đi vui trên đảo Lý Sơn.',
        isUser: false,
      );
    }

    if (_score(input, _greetings) > 0) {
      return ChatMessage(
        text: 'Chào bạn! Bạn có thể hỏi mình về lịch tàu, chỗ ở, ăn uống, '
            'điểm đến, thuê xe hoặc cách chuẩn bị chuyến đi.',
        isUser: false,
        followUps: ['Lịch tàu hôm nay', 'Lập lịch 2 ngày', 'Đi đâu trên đảo?'],
      );
    }

    return ChatMessage(
      text: 'Mình chưa có thông tin về câu hỏi này. Bạn thử hỏi về lịch tàu, '
          'điểm đến, quán ăn, chỗ ở, thuê xe, tour hoặc số khẩn cấp.',
      isUser: false,
      followUps: ['Lịch tàu hôm nay', 'Đi đâu trên đảo?', 'Số khẩn cấp'],
    );
  }

  /// Mục khớp nhất với câu hỏi, null nếu không có.
  static KnowledgeEntry? findEntry(String input) {
    KnowledgeEntry? best;
    var bestScore = 0;
    for (final entry in [...knowledgeBase, ...helpEntries]) {
      final score = _score(input, entry.keywords);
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
        return e.answer;
      case LiveTopic.ferry:
        try {
          return ferryAnswer(await _loadFerry());
        } catch (_) {
          return ferryAnswer(null);
        }
      case LiveTopic.stay:
        return placesAnswer('stay', 'Nơi ở có số liên hệ trong app:');
      case LiveTopic.eat:
        return placesAnswer('eat', 'Quán ăn có số liên hệ trong app:');
      case LiveTopic.bike:
        return placesAnswer('bike', 'Nơi thuê xe có số liên hệ trong app:');
      case LiveTopic.tour:
        return placesAnswer('tour', 'Tour có số liên hệ trong app:');
      case LiveTopic.emergency:
        return emergencyAnswer();
      case LiveTopic.sight:
        final s = sightById(e.sightId!)!;
        return [
          s.intro,
          if (s.tips.isNotEmpty) s.tips.map((t) => '• $t').join('\n'),
        ].join('\n\n');
    }
  }
}

const _checkPort = 'Cần kiểm tra lại với cảng Sa Kỳ trước khi đi: ${PortInfo.saKyPhoneLabel}.';

/// Câu trả lời về tàu, tạo từ lịch thật của cảng.
String ferryAnswer(FerrySchedule? schedule) {
  if (schedule == null || schedule.days.isEmpty) {
    return 'Mình chưa tải được lịch tàu mới nhất, nên không dám trả lời giờ tàu.\n\n$_checkPort';
  }
  final parts = <String>[];
  final sea = schedule.seaStatus;
  if (!sea.isOk) {
    parts.add([sea.message, sea.detail].where((t) => t.isNotEmpty).join('.\n'));
  }
  // Đang tạm dừng thì không đưa giờ tàu, tránh khách tưởng vẫn có chuyến.
  if (!sea.isSuspended) {
    for (final day in schedule.days) {
      if (day.suspended) {
        parts.add('${day.display}: cảng báo không xuất tàu.');
      } else if (day.ferries.isEmpty) {
        parts.add('${day.display}: cảng chưa đăng chuyến.');
      } else {
        parts.add('${day.display}:\n${_times(day, 'Sa Kỳ')}${_times(day, 'Lý Sơn')}'.trimRight());
      }
    }
  }
  parts.add(parts.join().contains('kiểm tra lại với cảng')
      ? 'Số cảng Sa Kỳ: ${PortInfo.saKyPhoneLabel}.'
      : _checkPort);
  return parts.join('\n\n');
}

String _times(FerryDay day, String from) {
  final t = day.ferries.where((f) => f.from == from).map((f) => f.depart).toList()..sort();
  return t.isEmpty ? '' : '• Từ $from: ${t.join(', ')}\n';
}

String placesAnswer(String category, String title) {
  final list = samplePlaces.where((p) => p.category == category && p.hasPhone).toList();
  if (list.isEmpty) {
    return 'Mình chưa có số liên hệ đã xác nhận cho mục này. '
        'Bạn xem danh sách trong app, hoặc hỏi nơi bạn ở để được giới thiệu.';
  }
  final lines = list.map((p) => '• ${p.name} (${p.area})\n'
      '  ${p.hasPrice ? '${p.priceRange}, ' : ''}ĐT ${p.phone}');
  return '$title\n\n${lines.join('\n')}\n\nGiá để tham khảo, nên gọi hỏi lại trước.';
}

String emergencyAnswer() => 'Gọi ngay:\n\n'
    '${nationalEmergency.map((c) => '• ${c.phone}: ${c.name}').join('\n')}\n\n'
    'Nói rõ bạn đang ở đảo Lý Sơn, tỉnh Quảng Ngãi, và mốc dễ nhận ra gần đó.';
