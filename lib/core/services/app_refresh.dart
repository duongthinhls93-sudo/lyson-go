import 'dart:async';
import 'package:flutter/widgets.dart';

/// Nhịp làm mới chung của app: báo cho các thẻ (lịch tàu, trạng thái biển,
/// thời tiết) tải lại khi app đang mở mỗi [every], khi người dùng quay lại app,
/// và lúc qua ngày mới.
class AppRefresh with WidgetsBindingObserver {
  AppRefresh._();
  static final instance = AppRefresh._();

  static const every = Duration(minutes: 30);

  /// Tăng lên mỗi lần cần làm mới; widget lắng nghe để tải lại.
  final tick = ValueNotifier<int>(0);

  Timer? _periodic;
  Timer? _midnight;
  DateTime _lastTick = DateTime.now();
  bool _started = false;

  void start() {
    if (_started) return;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
    _periodic?.cancel();
    _periodic = Timer.periodic(every, (_) => _fire());
    _scheduleMidnight();
  }

  void _fire() {
    _lastTick = DateTime.now();
    tick.value++;
  }

  void _scheduleMidnight() {
    _midnight?.cancel();
    final vn = DateTime.now().toUtc().add(const Duration(hours: 7));
    final next = DateTime.utc(vn.year, vn.month, vn.day + 1)
        .subtract(const Duration(hours: 7))
        .add(const Duration(minutes: 1));
    _midnight = Timer(next.difference(DateTime.now().toUtc()), () {
      _fire();
      _scheduleMidnight();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Quay lại app sau một lúc (ví dụ để máy ngủ qua đêm) thì làm mới ngay.
    if (state == AppLifecycleState.resumed &&
        DateTime.now().difference(_lastTick) > const Duration(minutes: 5)) {
      _scheduleMidnight();
      _fire();
    }
  }
}
