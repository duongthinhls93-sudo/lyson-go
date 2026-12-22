/// App cài trên máy đã có sẵn mọi file nên không cần tải. Bản web: offline_platform_web.dart.
library;

bool offlineSupported() => false;
Future<int> offlineMissing() async => -1;
Future<bool> offlineDownload(void Function(int bytes) onProgress) async => false;
