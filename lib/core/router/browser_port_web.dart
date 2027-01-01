import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'package:web/web.dart' as web;
import 'browser_port.dart' show BrowserPort;

export 'browser_port.dart' show BrowserPort;

class _WebPort implements BrowserPort {
  const _WebPort();

  @override
  int? get serial {
    final state = web.window.history.state;
    if (state == null || !state.isA<JSObject>()) return null;
    final n = (state as JSObject).getProperty<JSAny?>('serialCount'.toJS);
    return n != null && n.isA<JSNumber>() ? (n as JSNumber).toDartDouble.toInt() : null;
  }

  @override
  void back() => web.window.history.back();
}

BrowserPort? get browserPort => const _WebPort();
