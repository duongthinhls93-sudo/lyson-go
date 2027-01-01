import '../../../features/chat/screens/chat_screen.dart';
import '../later_pages.dart';

/// Trợ lý.
/// Chỉ app_router.dart nhập file này, và nhập kiểu "deferred": nhập ở nơi khác thì phần này quay lại gói đầu.
final pages = <String, PageMaker>{'/chat': (_) => const ChatScreen()};
