import 'dart:async';
import 'package:flutter/widgets.dart';
import 'browser_port.dart' if (dart.library.js_interop) 'browser_port_web.dart';

/// Những bảng nhỏ, hộp hỏi, danh sách chọn và trang con đang mở mà địa chỉ trang không ghi.
class OpenRoutes {
  final _routes = <Route<dynamic>>[];
  VoidCallback? onOpen;

  /// Mỗi Navigator cần một bộ theo dõi riêng.
  NavigatorObserver observer() => _Watcher(this);

  void _add(Route<dynamic>? r) {
    if (r == null || r.settings is Page) return;
    _routes.add(r);
    onOpen?.call();
  }

  /// Cái đang nằm trên cùng, bỏ qua những cái ở tab đang ẩn. Null khi không có gì mở.
  Route<dynamic>? get top => _routes.reversed.where((r) {
        final n = r.navigator;
        return n != null && r.isCurrent && TickerMode.getNotifier(n.context).value;
      }).firstOrNull;
}

class _Watcher extends NavigatorObserver {
  final OpenRoutes owner;
  _Watcher(this.owner);

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => owner._add(route);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => owner._routes.remove(route);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) => owner._routes.remove(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    owner._routes.remove(oldRoute);
    owner._add(newRoute);
  }
}

/// Đứng giữa bộ chia trang và trình duyệt, để nút Back trên bản web làm đúng như trong app thường.
/// (Trên điện thoại Android, nút quay lại của máy chính là nút Back của trình duyệt.)
///
/// - Đang mở bảng nhỏ hay trang con thì Back chỉ đóng cái đó.
/// - Trang còn chỗ chưa lưu thì Back phải qua câu hỏi của trang đó.
/// - Đã đóng một trang bằng mũi tên trong app thì Back không mở lại trang ấy.
class BrowserBack extends RouteInformationProvider with WidgetsBindingObserver {
  final RouteInformationProvider inner;
  final GlobalKey<NavigatorState> root;
  final OpenRoutes open;
  final BrowserPort? _browser;

  BrowserBack(this.inner, {required this.root, required this.open, BrowserPort? browser})
      : _browser = browser ?? browserPort {
    if (_browser != null) open.onOpen = _keepOneBehind;
  }

  /// Trang ghi ở từng số thứ tự, chỉ gồm những trang mở từ lúc app chạy.
  final _entries = <int, RouteInformation>{};
  int? _at;

  /// Lần ghi tới sẽ thay chỗ trang đang đứng: lúc app vừa mở, hoặc khách tự sửa địa chỉ.
  bool _blank = true;

  /// Đang nhờ trình duyệt lùi một bước. [_held] là trang mở thêm trong lúc chờ.
  Timer? _returning;
  RouteInformation? _held;

  @override
  RouteInformation get value => inner.value;

  int _listeners = 0;

  @override
  void addListener(VoidCallback listener) {
    // Ghi danh trước [inner], vì ai ghi danh trước được hỏi trước.
    if (_browser != null && _listeners == 0) WidgetsBinding.instance.addObserver(this);
    _listeners++;
    inner.addListener(listener);
  }

  @override
  void removeListener(VoidCallback listener) {
    inner.removeListener(listener);
    _listeners--;
    if (_browser != null && _listeners == 0) WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void routerReportsNewRouteInformation(RouteInformation routeInformation,
      {RouteInformationReportingType type = RouteInformationReportingType.none}) {
    final browser = _browser, info = routeInformation;
    if (browser == null) return inner.routerReportsNewRouteInformation(info, type: type);
    if (_returning != null) {
      _held = info;
      return;
    }
    final at = _at ??= browser.serial ?? 0;
    final quiet = type == RouteInformationReportingType.none;
    if (type == RouteInformationReportingType.neglect || (quiet && _blank)) return _replace(info, type);
    // Vẫn trang đang đứng, ví dụ bấm lại tab đang mở: không ghi thêm lượt.
    if (quiet && _same(info, _entries[at])) return _replace(info, RouteInformationReportingType.neglect);
    if (quiet && _same(info, _entries[at - 1])) {
      _returning = Timer(const Duration(milliseconds: 800), () => _returned(info, arrived: false));
      return browser.back();
    }
    if (quiet && _swapsTop(_entries[at], info)) return _replace(info, RouteInformationReportingType.neglect);
    _push(info);
  }

  void _replace(RouteInformation info, RouteInformationReportingType type) {
    _blank = false;
    inner.routerReportsNewRouteInformation(info, type: type);
    _entries[_at!] = info;
  }

  void _push(RouteInformation info) {
    _blank = false;
    inner.routerReportsNewRouteInformation(info, type: RouteInformationReportingType.navigate);
    final at = _at = _at! + 1;
    _entries
      ..removeWhere((k, _) => k > at)
      ..[at] = info;
  }

  /// Trình duyệt đã lùi về đúng trang app đang hiện. Không báo cho bộ chia trang, vì nó tự về rồi.
  void _returned(RouteInformation info, {required bool arrived}) {
    _returning?.cancel();
    _returning = null;
    arrived ? _replace(info, RouteInformationReportingType.neglect) : _push(info);
    final held = _held;
    _held = null;
    if (held != null) routerReportsNewRouteInformation(held);
  }

  /// Bảng nhỏ mở ngay ở trang đầu tiên: phía sau không còn trang nào để lùi, bấm Back là thoát app.
  /// Ghi thêm một lượt của chính trang này để Back có chỗ lùi.
  void _keepOneBehind() {
    if (_entries[0] case final first? when _at == 0 && !_blank && _returning == null) _push(first);
  }

  @override
  Future<bool> didPushRouteInformation(RouteInformation routeInformation) async {
    final before = _at, now = _browser!.serial ?? 0, shown = _entries[_at] ?? inner.value;
    _at = now;
    if (_returning != null) {
      _returned(_entries[now] ?? routeInformation, arrived: true);
      return true;
    }
    final back = before != null && now < before;
    if (back) {
      final blocked = open.top?.navigator ?? _guarded;
      if (blocked != null) {
        // Trình duyệt đã lùi rồi, ghi lại trang đang hiện.
        if (!_same(routeInformation, shown)) _push(shown);
        unawaited(blocked.maybePop());
        return true;
      }
      // Lượt ghi thêm của trang đầu tiên: lùi tiếp cho khách.
      if (_same(routeInformation, shown)) {
        _browser.back();
        return true;
      }
    }
    _blank = routeInformation.state == null;
    _entries[now] = routeInformation;
    return false;
  }

  /// Trang trên cùng đang giữ khách lại để hỏi.
  NavigatorState? get _guarded {
    Route<dynamic>? top;
    root.currentState?.popUntil((r) {
      top = r;
      return true;
    });
    final r = top;
    return r is ModalRoute && r.popDisposition == RoutePopDisposition.doNotPop ? root.currentState : null;
  }

  static bool _same(RouteInformation? a, RouteInformation? b) =>
      a != null && b != null && a.uri.toString() == b.uri.toString() && _equal(a.state, b.state);

  static bool _equal(Object? a, Object? b) => switch ((a, b)) {
        (final Map<dynamic, dynamic> x, final Map<dynamic, dynamic> y) =>
          {...x.keys, ...y.keys}.every((k) => _equal(x[k], y[k])),
        (final List<dynamic> x, final List<dynamic> y) =>
          x.length == y.length && [for (var i = 0; i < x.length; i++) _equal(x[i], y[i])].every((same) => same),
        _ => a == b,
      };

  /// Trang trên cùng được thay bằng trang khác, các trang bên dưới giữ nguyên: lưu xong form thì mở
  /// trang kết quả, Back không được quay lại form.
  static bool _swapsTop(RouteInformation? a, RouteInformation b) {
    List<dynamic> over(RouteInformation r) => switch (r.state) {
          {'imperativeMatches': final List<dynamic> pages} => pages,
          _ => const [],
        };
    if (a == null) return false;
    final x = over(a), y = over(b);
    return x.isNotEmpty &&
        x.length == y.length &&
        a.uri.toString() == b.uri.toString() &&
        _equal(x.sublist(0, x.length - 1), y.sublist(0, y.length - 1));
  }
}
