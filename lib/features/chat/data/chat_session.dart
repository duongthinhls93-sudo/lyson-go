import 'package:flutter/foundation.dart';

import '../../../core/services/language.dart';
import 'chat_service.dart';

/// Cuộc trò chuyện đang diễn ra. Giữ khi khách bấm nút sang Bản đồ, Dịch vụ rồi quay lại.
/// Chỉ nằm trong bộ nhớ: đóng app là hết, không lưu vào máy và không gửi đi.
class ChatSession extends ChangeNotifier {
  ChatSession({ChatService Function()? newService}) : _newService = newService ?? ChatService.new {
    _service = _newService();
    _english = AppLanguage.english;
    AppLanguage.changes.addListener(_languageChanged);
  }

  /// Dùng chung cho cả app.
  static ChatSession get current => _current ??= ChatSession();
  static ChatSession? _current;

  /// Quên hẳn cuộc trò chuyện. Chỉ các bài kiểm tra cần, trong app thì dùng [clear].
  @visibleForTesting
  static void reset() => _current?.dispose();

  final ChatService Function() _newService;
  late ChatService _service;
  late bool _english;

  final List<ChatMessage> messages = [];
  bool get isEmpty => messages.isEmpty;

  /// Đang tìm câu trả lời.
  bool typing = false;

  /// Null là chưa hỏi gì: hiện gợi ý mặc định theo thứ tiếng đang chọn.
  List<String>? suggestions;

  /// Đang đổi cả cuộc trò chuyện sang thứ tiếng khác. Khách đang đọc ở đâu thì để yên ở đó.
  bool translating = false;

  /// Tăng lên mỗi lần bắt đầu lại, để câu trả lời của cuộc trò chuyện cũ không chen vào.
  int _round = 0;

  @override
  void dispose() {
    AppLanguage.changes.removeListener(_languageChanged);
    if (identical(this, _current)) _current = null;
    super.dispose();
  }

  Future<void> ask(String input) async {
    final text = input.trim();
    if (text.isEmpty || typing) return;
    messages.add(ChatMessage.user(text));
    typing = true;
    suggestions = const [];
    notifyListeners();
    final round = _round;
    final reply = await _service.getResponse(text);
    if (round != _round) return;
    if (reply.toEnglish case final english? when english != AppLanguage.english) {
      // Đổi thứ tiếng thì cả cuộc trò chuyện được trả lời lại, kể cả câu này.
      typing = false;
      AppLanguage.useEnglish(english);
      return;
    }
    messages.add(reply);
    typing = false;
    suggestions = _suggestionsAfter(text, reply);
    notifyListeners();
  }

  /// Bắt đầu cuộc trò chuyện mới, quên những điều khách đã kể.
  /// Trả về cách lấy lại cuộc vừa xoá, chừng nào khách chưa hỏi câu mới hay đổi thứ tiếng.
  VoidCallback clear() {
    final kept = [...messages], service = _service, next = suggestions, english = _english;
    _round++;
    _service = _newService();
    messages.clear();
    typing = translating = false;
    suggestions = null;
    notifyListeners();
    final round = _round;
    return () {
      // Câu cuối chưa kịp trả lời thì bỏ, để không còn câu hỏi nằm chờ mãi.
      if (kept.isNotEmpty && kept.last.isUser) kept.removeLast();
      if (round != _round || messages.isNotEmpty || english != _english) return;
      _service = service;
      messages.addAll(kept);
      suggestions = next == null || next.isEmpty ? null : next;
      notifyListeners();
    };
  }

  /// Đổi thứ tiếng: trả lời lại từng câu bằng thứ tiếng mới, theo đúng thứ tự để vẫn nhớ chuyện trước.
  Future<void> _languageChanged() async {
    if (AppLanguage.english == _english) return;
    _english = AppLanguage.english;
    final asked = [for (final m in messages) if (m.isUser) m.body];
    final round = ++_round;
    _service = _newService();
    suggestions = asked.isEmpty ? null : const [];
    typing = translating = asked.isNotEmpty;
    notifyListeners();
    if (asked.isEmpty) return;
    final again = <ChatMessage>[];
    for (final q in asked) {
      final reply = await _service.getResponse(q);
      if (round != _round) return;
      again.addAll([ChatMessage.user(q), reply]);
    }
    messages
      ..clear()
      ..addAll(again);
    typing = false;
    suggestions = _suggestionsAfter(asked.last, again.last);
    notifyListeners();
    translating = false;
  }

  static List<String>? _suggestionsAfter(String asked, ChatMessage reply) {
    final offer = !AppLanguage.english && looksEnglish(asked)
        ? const ['Answer in English']
        : AppLanguage.english && hasVietnameseMarks(asked)
            ? const ['Trả lời bằng tiếng Việt']
            : const <String>[];
    final next = [...offer, ...reply.followUps];
    return next.isEmpty ? null : next;
  }
}

/// Câu gõ bằng tiếng Anh, dù app đang để tiếng Việt.
bool looksEnglish(String s) {
  if (hasVietnameseMarks(s)) return false;
  final words = s.toLowerCase().split(RegExp('[^a-z]+'));
  const common = {
    'what', 'where', 'when', 'how', 'which', 'is', 'are', 'the', 'can', 'i', 'much', 'many', 'does', 'from', 'want', 'there', 'please', //
    'should', 'price', 'ferry', 'boat', 'hotel', 'restaurant', 'weather', 'tomorrow', 'today', 'rent', 'stay', 'night', 'people',
  };
  return {...words}.intersection(common).length >= 2;
}

/// Có chữ mang dấu tiếng Việt. Không tính tên riêng khách nước ngoài hay chép lại.
bool hasVietnameseMarks(String s) =>
    RegExp('[à-ỹđ]').hasMatch(s.toLowerCase().replaceAll(RegExp('lý sơn|đảo bé|sa kỳ|chùa hang|hang câu|tò vò|thới lới|bến đình'), ''));
