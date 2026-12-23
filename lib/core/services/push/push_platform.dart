/// Phần dùng chung cho các nền tảng (bản không phải web: chưa hỗ trợ).
library;

String pushStatus() => 'unsupported';
Future<String> pushEnable() async => 'error:unsupported';
Future<String> pushRefresh() async => '';
Future<String> pushDisable() async => 'ok';
void pushOnMessage(void Function() callback) {}

void pushLanguage(String lang) {}
