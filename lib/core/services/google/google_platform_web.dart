/// Mở trang Google trong cùng cửa sổ và nhận địa chỉ quay về (web/index.html cất giúp).
library;

import 'package:web/web.dart' as web;

String? googleHome() => Uri.parse(web.document.baseURI).removeFragment().toString();

void googleOpen(String url) => web.window.location.assign(url);

/// Địa chỉ Google vừa đưa về, chỉ lấy được một lần.
String? googleReturn() {
  try {
    final url = web.window.sessionStorage.getItem('lyson-google');
    if (url != null) web.window.sessionStorage.removeItem('lyson-google');
    return url;
  } catch (_) {
    return null;
  }
}

String googleBrowser() => web.window.navigator.userAgent;
