/// Phần dùng chung cho các nền tảng (bản không phải web: chưa hỗ trợ).
library;

import 'package:flutter/foundation.dart';

/// Chỉ dùng khi thử: giả làm điện thoại đã cho phép thông báo và có mã này.
@visibleForTesting
String? debugPushToken;

/// Chỉ dùng khi thử: máy không bỏ được mã, ví dụ vì mất mạng.
@visibleForTesting
bool debugPushStuck = false;

String pushStatus() => debugPushToken == null ? 'unsupported' : 'granted';
Future<String> pushEnable() async => debugPushToken ?? 'error:unsupported';
Future<String> pushRefresh() async => debugPushToken ?? '';
Future<String> pushDisable() async {
  if (debugPushStuck) return 'error:network';
  debugPushToken = null;
  return 'ok';
}

void pushOnMessage(void Function() callback) {}

void pushLanguage(String lang) {}
