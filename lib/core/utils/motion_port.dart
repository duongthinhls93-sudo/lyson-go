/// Khách có bật "giảm chuyển động" trong máy không, với bản chạy trong trình duyệt.
/// Ngoài trình duyệt thì Flutter đã tự đọc cài đặt này.
bool get lessMotion => false;

/// Gọi [changed] khi khách bật hoặc tắt trong lúc app đang mở. Null để thôi theo dõi.
void watchMotion(void Function()? changed) {}
