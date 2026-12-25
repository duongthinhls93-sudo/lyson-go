import 'package:flutter/foundation.dart';
import '../../../features/listen/data/audio_guides.dart';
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
/// Bài thuyết minh chỉ tải giọng khách đang chọn: ba giọng thì nặng gấp ba.
class OfflinePack extends ChangeNotifier {
  static final instance = OfflinePack();

  final bool Function() supported;
  final String Function() voice;
  final Future<int> Function(String voice) missing;
  final Future<bool> Function(String voice, void Function(int bytes)) fetch;

  OfflinePack({
    this.supported = platform.offlineSupported,
    this.voice = _chosenVoice,
    this.missing = platform.offlineMissing,
    this.fetch = platform.offlineDownload,
  });

  static String _chosenVoice() => GuideVoice.chosen.value.name;

  OfflineState state = OfflineState.checking;

  /// Số byte cần tải và đã tải trong lượt này.
  int total = 0;
  int done = 0;

  void _set(OfflineState s) {
    state = s;
    notifyListeners();
  }

  /// Xem còn thiếu bao nhiêu. Gọi mỗi khi thẻ tải hiện ra và khi khách đổi giọng.
  Future<void> check() async {
    if (state == OfflineState.downloading) return;
    if (!supported()) {
      state = OfflineState.unsupported;
      return;
    }
    final asked = voice();
    final bytes = await missing(asked);
    if (state == OfflineState.downloading || asked != voice()) return;
    total = bytes;
    done = 0;
    _set(switch (bytes) { < 0 => OfflineState.unsupported, 0 => OfflineState.ready, _ => OfflineState.missing });
  }

  Future<void> download() async {
    if (state == OfflineState.downloading) return;
    _set(OfflineState.downloading);
    // Phần còn thiếu có thể đã đổi từ lúc kiểm tra.
    final asked = voice();
    final bytes = await missing(asked);
    if (bytes >= 0) total = bytes;
    done = 0;
    notifyListeners();
    final ok = await fetch(asked, (n) {
      done = n;
      notifyListeners();
    });
    if (asked != voice()) {
      // Đổi giọng trong lúc tải: giọng mới còn thiếu bao nhiêu thì báo lại.
      state = OfflineState.checking;
      return check();
    }
    if (ok) return _set(OfflineState.ready);
    final left = await missing(asked);
    if (left >= 0) total = left;
    done = 0;
    _set(OfflineState.interrupted);
  }
}
