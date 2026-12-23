import 'package:flutter/foundation.dart';

/// Yêu cầu tab Bản đồ mở sẵn một điểm (ví dụ từ trang chi tiết điểm đến).
///
/// Màn hình bản đồ nghe giá trị này, chọn điểm có id tương ứng rồi đặt lại
/// về null.
class MapFocus {
  MapFocus._();
  static final pointId = ValueNotifier<String?>(null);

  /// Đặt true trước khi đặt [pointId] để chỉ đường luôn, khỏi bấm thêm lần nữa.
  static bool directions = false;

  /// Yêu cầu mở sẵn một lớp, ví dụ 'util' (Tiện ích).
  static final layer = ValueNotifier<String?>(null);

  /// Yêu cầu đưa mọi nơi khớp với từ khoá đang tìm vào khung nhìn.
  static final results = ValueNotifier<bool>(false);
}
