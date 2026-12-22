import 'audio_guides.g.dart';

/// Bài thuyết minh âm thanh của một điểm tham quan.
class AudioGuide {
  /// Trùng với id trong sights.dart.
  final String sightId;
  final String asset;
  final int seconds;

  /// Lời đọc, hiện dưới dạng chữ cho người không tiện nghe.
  final List<String> transcript;

  const AudioGuide({
    required this.sightId,
    required this.asset,
    required this.seconds,
    required this.transcript,
  });

  String get length => formatTime(Duration(seconds: seconds));
}

const audioGuides = generatedGuides;

AudioGuide? audioGuideFor(String sightId) {
  for (final g in audioGuides) {
    if (g.sightId == sightId) return g;
  }
  return null;
}

String formatTime(Duration d) => '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

/// Địa chỉ in trong mã QR. Mã đã in không sửa được: đừng đổi dạng địa chỉ này.
const listenBaseUrl = 'https://duongthinhls93-sudo.github.io/lyson-go/#/listen/';

String listenUrl(String sightId) => '$listenBaseUrl$sightId';

/// Gửi kèm khi mở trang nghe từ trong app (quét mã, danh sách, trang điểm đến).
/// Mở thẳng địa chỉ từ bên ngoài thì không có, và trang nghe sẽ mời quét trong app.
const listenFromApp = 'app';

/// Đọc nội dung mã QR. Chỉ nhận mã của Lý Sơn Go và điểm có bài nghe;
/// mọi mã khác trả về null, app không mở địa chỉ lạ.
String? sightIdFromQr(String? raw) {
  final text = raw?.trim() ?? '';
  if (!text.startsWith(listenBaseUrl)) return null;
  final id = text.substring(listenBaseUrl.length).split(RegExp(r'[/?#&]')).first;
  return audioGuideFor(id) == null ? null : id;
}
