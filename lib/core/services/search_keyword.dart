import 'package:flutter/widgets.dart';

/// Từ khoá tìm kiếm dùng chung cho Bản đồ, Dịch vụ và trang Tìm kiếm.
///
/// Gõ ở một nơi thì nơi khác có sẵn. Mở một địa điểm thì xoá, để kết quả cũ
/// không còn nằm lại; câu vừa tìm vẫn gọi lại được bằng một lần bấm.
class SearchKeyword {
  SearchKeyword._();
  static final text = ValueNotifier('');

  /// Câu vừa bị xoá khi khách mở một địa điểm.
  static String last = '';

  static bool get isEmpty => text.value.trim().isEmpty;

  /// Gọi khi khách mở một địa điểm.
  static void clear() {
    if (!isEmpty) last = text.value.trim();
    text.value = '';
  }
}

/// Ô nhập luôn khớp với [SearchKeyword.text].
class KeywordController extends TextEditingController {
  KeywordController() : super(text: SearchKeyword.text.value) {
    addListener(_push);
    SearchKeyword.text.addListener(_pull);
  }

  void _push() => SearchKeyword.text.value = text;

  void _pull() {
    final shared = SearchKeyword.text.value;
    if (shared == text) return;
    value = TextEditingValue(text: shared, selection: TextSelection.collapsed(offset: shared.length));
  }

  @override
  void dispose() {
    SearchKeyword.text.removeListener(_pull);
    super.dispose();
  }
}
