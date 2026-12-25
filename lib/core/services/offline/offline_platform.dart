/// App cài trên máy đã có sẵn mọi file nên không cần tải. Bản web: offline_platform_web.dart.
library;

bool offlineSupported() => false;
Future<int> offlineMissing(String voice) async => -1;
Future<bool> offlineDownload(String voice, void Function(int bytes) onProgress) async => false;
