import 'dart:async';
import 'dart:js_interop';
import 'package:web/web.dart' as web;

const calendarFileSupported = true;

/// Tải file lịch về máy. Mở file này thì điện thoại hỏi thêm vào lịch.
void openCalendarFile(String content, String name) {
  final blob = web.Blob([content.toJS].toJS, web.BlobPropertyBag(type: 'text/calendar;charset=utf-8'));
  final url = web.URL.createObjectURL(blob);
  final a = web.HTMLAnchorElement()
    ..href = url
    ..download = name;
  web.document.body!.append(a);
  a.click();
  a.remove();
  Timer(const Duration(minutes: 1), () => web.URL.revokeObjectURL(url));
}
