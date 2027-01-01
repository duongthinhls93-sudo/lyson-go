/// Địa chỉ app in trong mã QR và đường dẫn chia sẻ. Đổi ở đây thì mã mới dùng địa chỉ mới.
const appAddress = 'https://lyson-go.web.app/';

/// Trang ghi tác giả và giấy phép, in trên ảnh kỷ niệm vì ảnh đó khách gửi ra ngoài app.
final creditsAddress = '${appAddress.replaceFirst('https://', '')}#/credits';

/// Địa chỉ trước tháng 12/2026. Trang cũ vẫn mở được, nên mã QR và đường dẫn cũ vẫn dùng.
const oldAppAddress = 'https://duongthinhls93-sudo.github.io/lyson-go/';

/// Phần sau [page] (ví dụ "#/listen/") trong một địa chỉ của Lý Sơn Go. Địa chỉ lạ thì trả về null.
String? afterPage(String? raw, String page) {
  final text = raw?.trim() ?? '';
  for (final home in const [appAddress, oldAppAddress]) {
    if (text.startsWith('$home$page')) return text.substring(home.length + page.length);
  }
  return null;
}
