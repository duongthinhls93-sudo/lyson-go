import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../data/chat_service.dart';
import '../data/chat_knowledge.dart';
import '../data/chat_session.dart';
import '../../../core/widgets/language_switch.dart';
import '../../../core/widgets/pressable.dart';
import '../widgets/reply_bubble.dart';

class ChatScreen extends StatefulWidget {
  /// Cuộc trò chuyện để hiện, mặc định là cuộc đang diễn ra trong app.
  final ChatSession? session;
  const ChatScreen({super.key, this.session});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _focusNode = FocusNode();
  late final ChatSession _session = widget.session ?? ChatSession.current;
  List<ChatMessage> get _messages => _session.messages;

  /// Câu hỏi mới nhất, để câu trả lời dài vẫn hiện từ dòng đầu.
  final _lastAsked = GlobalKey();
  bool get _isTyping => _session.typing;
  List<String> get _currentSuggestions => _session.suggestions ?? defaultSuggestions;

  @override
  void initState() {
    super.initState();
    _session.addListener(_changed);
    // Quay lại sau khi xem bản đồ: hiện ngay câu vừa hỏi, không cuộn từ đầu.
    if (_messages.isNotEmpty) _showFromQuestion(jump: true);
  }

  void _changed() {
    if (!mounted) return;
    setState(() {});
    // Đổi thứ tiếng giữa chừng: giữ nguyên chỗ khách đang đọc.
    if (_session.translating) return;
    _isTyping || _messages.isEmpty ? _scrollToBottom() : _showFromQuestion();
  }

  @override
  void dispose() {
    _session.removeListener(_changed);
    _controller.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _sendMessage(String text) {
    if (text.trim().isEmpty || _isTyping) return;
    _controller.clear();
    _session.ask(text);
  }

  void _newChat() {
    final undo = _session.clear();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(say('Đã xoá cuộc trò chuyện', 'Chat cleared')),
        action: SnackBarAction(label: say('Lấy lại', 'Undo'), onPressed: undo),
      ));
  }

  void _showFromQuestion({bool jump = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final asked = _lastAsked.currentContext;
      if (!mounted) return;
      if (asked == null || !asked.mounted) return _scrollToBottom();
      Scrollable.ensureVisible(asked,
          duration: jump || (MediaQuery.maybeDisableAnimationsOf(context) ?? false) ? Duration.zero : const Duration(milliseconds: 300), curve: Curves.easeOut);
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ground,
      appBar: AppBar(
        leading: IconButton(
          tooltip: context.canPop() ? say('Quay lại', 'Back') : say('Về Trang chủ', 'Go to Home'),
          onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
          icon: Icon(context.canPop() ? LucideIcons.arrowLeft : LucideIcons.house),
        ),
        title: Row(
          children: [
            const AssistantBadge(size: 32),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(say('Trợ lý Lý Sơn', 'Lý Sơn assistant'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  // Chữ to: thu lại cho đủ câu, không cắt mất chữ "trợ lý".
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _isTyping
                          ? say('Đang trả lời...', 'Typing...')
                          : say('Trợ lý tự động của Lý Sơn Go', 'Lý Sơn Go automated assistant'),
                      style: TextStyle(fontSize: 12.5, color: _isTyping ? AppColors.green : AppColors.muted),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          const LanguageSwitch(short: true),
          if (_messages.isNotEmpty)
            IconButton(
              tooltip: say('Trò chuyện mới, xoá nội dung hiện tại', 'New chat, clears this conversation'),
              onPressed: _newChat,
              icon: const Icon(LucideIcons.messageSquarePlus, size: 21),
            )
          else
            const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            // Dựng hết các câu, vì phải cuộn tới đúng câu hỏi mới nhất dù nó ở đâu.
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_messages.isEmpty) _buildWelcome(),
                  for (final (i, m) in _messages.indexed)
                    m.isUser ? _buildQuestion(m, last: i == _messages.lastIndexWhere((e) => e.isUser)) : ReplyBubble(m),
                  if (_isTyping) _buildTypingIndicator(),
                ],
              ),
            ),
          ),
          if (_messages.isNotEmpty && _currentSuggestions.isNotEmpty) _buildSuggestions(),
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildWelcome() {
    return Column(
      children: [
        const SizedBox(height: 24),
        const AssistantBadge(size: 64),
        const SizedBox(height: 16),
        Text(
          say('Trợ lý Lý Sơn', 'Lý Sơn assistant'),
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          say('Hỏi mình về chuyến đi Lý Sơn: lịch tàu, chỗ ở, ăn uống, điểm đến, thời tiết, số khẩn cấp.',
              'Ask me about your trip to Lý Sơn: ferries, stays, food, sights, weather, emergency numbers.'),
          style: TextStyle(fontSize: 14, color: AppColors.muted, height: 1.5),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        // Ba câu hỏi thử, xếp xuống hàng để thấy đủ cả ba.
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [for (final s in _currentSuggestions) _suggestion(s)],
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.tealLight,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(LucideIcons.lightbulb, size: 18, color: AppColors.teal),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  say('Đây là trả lời tự động từ dữ liệu trong app, không phải người thật. Câu bạn hỏi chỉ xử lý trên máy này, không gửi đi.\n\nLịch tàu lấy từ cảng Sa Kỳ, cần kiểm tra lại với cảng trước khi đi.',
                      'These are automatic answers from the data in the app, not from a real person. Your questions stay on this device.\n\nFerry times come from Sa Kỳ port, please check with the port before you travel.'),
                  style: const TextStyle(fontSize: 13, color: AppColors.tealDark, height: 1.45),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildQuestion(ChatMessage msg, {required bool last}) => Padding(
        key: last ? _lastAsked : null,
        padding: const EdgeInsets.only(bottom: 12, left: 40),
        child: Align(
          alignment: Alignment.centerRight,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: AppColors.teal,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(18),
                bottomRight: Radius.circular(4),
              ),
            ),
            child: Text(msg.text, style: const TextStyle(fontSize: 15, color: Colors.white, height: 1.4)),
          ),
        ),
      );

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          const AssistantBadge(),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: AppColors.border),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(18),
                bottomRight: Radius.circular(18),
              ),
            ),
            child: const _TypingDots(),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestions() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: 8,
          children: [for (final s in _currentSuggestions) _suggestion(s)],
        ),
      ),
    );
  }

  Widget _suggestion(String s) => Pressable(
        onTap: () => _sendMessage(s),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(s, style: const TextStyle(fontSize: 14, color: AppColors.teal, fontWeight: FontWeight.w600)),
          ),
        ),
      );

  Widget _buildInputBar() {
    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              textInputAction: TextInputAction.send,
              onSubmitted: _sendMessage,
              style: const TextStyle(fontSize: 15),
              decoration: InputDecoration(
                hintText: say('Hỏi gì về Lý Sơn…', 'Ask about Lý Sơn…'),
                hintStyle: TextStyle(fontSize: 15, color: AppColors.muted),
                filled: true,
                fillColor: AppColors.ground,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Pressable(
            onTap: () => _sendMessage(_controller.text),
            label: say('Gửi câu hỏi', 'Send'),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.teal,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(LucideIcons.sendHorizontal, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

class _TypingDots extends StatefulWidget {
  const _TypingDots();

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots> with SingleTickerProviderStateMixin {
  late final AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final delay = i * 0.2;
            final t = ((_anim.value - delay) % 1.0).clamp(0.0, 1.0);
            final opacity = 0.3 + 0.7 * (t < 0.5 ? t * 2 : (1 - t) * 2).clamp(0.0, 1.0);
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Opacity(
                opacity: opacity,
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: AppColors.muted,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
