/// Gọi window.lysonPush trong web/push.js (Firebase Cloud Messaging cho web).
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('lysonPush.status')
external JSString? _status();

@JS('lysonPush.enable')
external JSPromise<JSString> _enable();

@JS('lysonPush.refresh')
external JSPromise<JSString> _refresh();

@JS('lysonPush.disable')
external JSPromise<JSString> _disable();

@JS('lysonPush.language')
external void _language(JSString lang);

@JS('lysonPush.noticeStatus')
external JSString _noticeStatus();

@JS('lysonPush.noticeEnable')
external JSPromise<JSString> _noticeEnable();

@JS('lysonPush.notice')
external void _notice(JSString title, JSString body, JSString hash);

/// Máy có cho hiện thông báo không: 'unsupported' | 'default' | 'granted' | 'denied'.
String noticeStatus() {
  try {
    return globalContext.has('lysonPush') ? _noticeStatus().toDart : 'unsupported';
  } catch (_) {
    return 'unsupported';
  }
}

Future<String> noticeEnable() async {
  try {
    return (await _noticeEnable().toDart).toDart;
  } catch (_) {
    return noticeStatus();
  }
}

/// Thông báo do chính máy này hiện, không qua máy chủ. Bấm vào thì mở trang [hash].
void notice(String title, String body, String hash) {
  try {
    _notice(title.toJS, body.toJS, hash.toJS);
  } catch (_) {}
}

/// Thứ tiếng của thông báo đẩy: 'vi' hoặc 'en'.
void pushLanguage(String lang) {
  try {
    if (globalContext.has('lysonPush')) _language(lang.toJS);
  } catch (_) {}
}

String pushStatus() {
  try {
    if (!globalContext.has('lysonPush')) return 'unsupported';
    return _status()?.toDart ?? 'unsupported';
  } catch (_) {
    return 'unsupported';
  }
}

Future<String> pushEnable() async {
  try {
    return (await _enable().toDart).toDart;
  } catch (e) {
    return 'error:$e';
  }
}

Future<String> pushRefresh() async {
  try {
    return (await _refresh().toDart).toDart;
  } catch (_) {
    return '';
  }
}

Future<String> pushDisable() async {
  try {
    return (await _disable().toDart).toDart;
  } catch (e) {
    return 'error:$e';
  }
}

void pushOnMessage(void Function() callback) {
  globalContext.setProperty('lysonOnPush'.toJS, callback.toJS);
}
