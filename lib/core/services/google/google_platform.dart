/// Phần dùng chung cho các nền tảng (bản không phải web: chưa có đăng nhập Google).
library;

/// Địa chỉ gốc của app, nơi Google đưa khách quay về. Null: không hỗ trợ.
String? googleHome() => null;
void googleOpen(String url) {}
String? googleReturn() => null;
String googleBrowser() => '';
