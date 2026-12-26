/// Gọi window.lysonOffline trong web/offline.js.
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('lysonOffline.supported')
external bool _supported();

@JS('lysonOffline.missing')
external JSPromise<JSNumber> _missing(String voice);

@JS('lysonOffline.download')
external JSPromise<JSBoolean> _download(String voice, JSFunction onProgress);

bool offlineSupported() {
  try {
    return globalContext.has('lysonOffline') && _supported();
  } catch (_) {
    return false;
  }
}

Future<int> offlineMissing(String voice) async {
  try {
    return (await _missing(voice).toDart).toDartInt;
  } catch (_) {
    return -1;
  }
}

Future<bool> offlineDownload(String voice, void Function(int bytes) onProgress) async {
  try {
    return (await _download(voice, ((JSNumber n) => onProgress(n.toDartInt)).toJS).toDart).toDart;
  } catch (_) {
    return false;
  }
}
