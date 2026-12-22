/// Gọi window.lysonOffline trong web/offline.js.
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('lysonOffline.supported')
external bool _supported();

@JS('lysonOffline.missing')
external JSPromise<JSNumber> _missing();

@JS('lysonOffline.download')
external JSPromise<JSBoolean> _download(JSFunction onProgress);

bool offlineSupported() {
  try {
    return globalContext.has('lysonOffline') && _supported();
  } catch (_) {
    return false;
  }
}

Future<int> offlineMissing() async {
  try {
    return (await _missing().toDart).toDartInt;
  } catch (_) {
    return -1;
  }
}

Future<bool> offlineDownload(void Function(int bytes) onProgress) async {
  try {
    return (await _download(((JSNumber n) => onProgress(n.toDartInt)).toJS).toDart).toDart;
  } catch (_) {
    return false;
  }
}
