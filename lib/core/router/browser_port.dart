/// Lịch sử trang của trình duyệt. Ngoài trình duyệt thì không có.
abstract class BrowserPort {
  /// Số thứ tự Flutter ghi cho trang đang đứng: trang đầu tiên của app là 0.
  int? get serial;

  /// Như bấm nút Back.
  void back();
}

BrowserPort? get browserPort => null;
