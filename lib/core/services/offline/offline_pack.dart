import 'package:flutter/foundation.dart';
import 'offline_platform.dart' if (dart.library.js_interop) 'offline_platform_web.dart' as platform;

enum OfflineState {
  /// App cài trên máy, hoặc trình duyệt không lưu được: không hiện gì.
  unsupported,
  checking,
  missing,
  downloading,

  /// Đang tải thì đứt mạng. Phần đã tải vẫn giữ.
  interrupted,
  ready,
}

/// Tải bài thuyết minh, ảnh và bản đồ về máy để dùng khi mất mạng (bản web).
class OfflinePack extends ChangeNotifier {
  static final instance = OfflinePack();

  final bool Function() supported;
  final Future<int> Function() missing;
  final Future<bool> Function(void Function(int bytes)) fetch;

  OfflinePack({
    this.supported = platform.offlineSupported,
    this.missing = platform.offlineMissing,
    this.fetch = platform.offlineDownload,
  });

  OfflineState state = OfflineState.checking;

  /// Số byte cần tải và đã tải trong lượt này.
  int total = 0;
  int done = 0;

  void _set(OfflineState s) {
    state = s;
    notifyListeners();
  }

  /// Xem còn thiếu bao nhiêu. Gọi mỗi khi thẻ tải hiện ra.
  Future<void> check() async {
    if (state == OfflineState.downloading) return;
    if (!supported()) {
      state = OfflineState.unsupported;
      return;
    }
    final bytes = await missing();
    if (state == OfflineState.downloading) return;
    total = bytes;
    done = 0;
    _set(switch (bytes) { < 0 => OfflineState.unsupported, 0 => OfflineState.ready, _ => OfflineState.missing });
  }

  Future<void> download() async {
    if (state == OfflineState.downloading) return;
    _set(OfflineState.downloading);
    // Phần còn thiếu có thể đã đổi từ lúc kiểm tra.
    final bytes = await missing();
    if (bytes >= 0) total = bytes;
    done = 0;
    notifyListeners();
    final ok = await fetch((n) {
      done = n;
      notifyListeners();
    });
    if (ok) return _set(OfflineState.ready);
    final left = await missing();
    if (left >= 0) total = left;
    done = 0;
    _set(OfflineState.interrupted);
  }
}
