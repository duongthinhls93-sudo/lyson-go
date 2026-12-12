import 'chat_knowledge.dart';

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
  static const _greetings = ['xin chào', 'chào', 'xin chao', 'chao', 'hello', 'hi', 'hey'];
  static const _thanks = ['cảm ơn', 'cam on', 'thanks', 'thank', 'tks', 'ok cam on'];

  ChatMessage getResponse(String input) {
    final lower = input.toLowerCase().trim();

    if (_matchAny(lower, _greetings)) {
      return ChatMessage(
        text: 'Chào bạn! Mình là trợ lý du lịch Lý Sơn. '
            'Hỏi mình bất cứ gì về đảo — lịch tàu, chỗ ở, ăn uống, '
            'tham quan, thuê xe, hay mẹo du lịch.',
        isUser: false,
        followUps: ['Lần đầu đến Lý Sơn', 'Đi đâu hôm nay?', 'Lịch tàu'],
      );
    }

    if (_matchAny(lower, _thanks)) {
      return ChatMessage(
        text: 'Không có gì! Chúc bạn có chuyến đi vui trên đảo Lý Sơn. '
            'Cần gì cứ hỏi mình nhé.',
        isUser: false,
      );
    }

    KnowledgeEntry? best;
    double bestScore = 0;

    for (final entry in knowledgeBase) {
      final score = _score(lower, entry.keywords);
      if (score > bestScore) {
        bestScore = score;
        best = entry;
      }
    }

    if (best != null && bestScore >= 2) {
      return ChatMessage(
        text: best.answer,
        isUser: false,
        route: best.route,
        followUps: best.followUps,
      );
    }

    return ChatMessage(
      text: 'Mình chưa có thông tin chính xác về câu hỏi này. '
          'Bạn thử hỏi về:\n\n'
          '• Lịch tàu Sa Kỳ – Lý Sơn\n'
          '• Địa điểm tham quan\n'
          '• Quán ăn, hải sản\n'
          '• Homestay, lưu trú\n'
          '• Thuê xe máy\n'
          '• Tour Đảo Bé\n'
          '• Mẹo du lịch\n\n'
          'Hoặc dùng các gợi ý phía dưới.',
      isUser: false,
      followUps: ['Đi đâu trên đảo?', 'Lịch tàu hôm nay', 'Mẹo lần đầu'],
    );
  }

  bool _matchAny(String input, List<String> phrases) {
    return phrases.any((p) => input.contains(p));
  }

  double _score(String input, List<String> keywords) {
    double score = 0;
    for (final kw in keywords) {
      if (input.contains(kw.toLowerCase())) {
        score += kw.length;
      }
    }
    return score;
  }
}
