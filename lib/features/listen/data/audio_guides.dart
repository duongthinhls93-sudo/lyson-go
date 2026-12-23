import 'package:flutter/foundation.dart';
import '../../../core/services/storage_service.dart';
import 'audio_guides.g.dart';

/// Giọng đọc khách chọn. Tên giá trị trùng với đuôi file trong assets/audio.
enum GuideVoice {
  female('Giọng nữ'),
  male('Giọng nam'),
  english('English');

  final String label;
  const GuideVoice(this.label);

  static const _key = 'guide_voice';

  /// Giọng đang chọn, nhớ lại cho lần mở app sau.
  static final chosen = ValueNotifier(values.asNameMap()[StorageService.getString(_key)] ?? female);

  static bool get inEnglish => chosen.value == english;

  /// Giọng tiếng Việt dùng gần nhất, để quay lại khi khách bỏ tiếng Anh.
  static GuideVoice get vietnamese => StorageService.getString(_vietnameseKey) == male.name ? male : female;
  static const _vietnameseKey = 'guide_voice_vi';

  void choose() {
    chosen.value = this;
    StorageService.setString(_key, name);
    if (this != english) StorageService.setString(_vietnameseKey, name);
  }
}

/// Chữ trên màn hình, theo thứ tiếng khách đang chọn.
String say(String vi, String en) => GuideVoice.inEnglish ? en : vi;

/// Tên và lời đọc tiếng Anh của một bài.
class EnglishGuide {
  final String title;
  final String sub;
  final List<String> transcript;
  const EnglishGuide({required this.title, required this.sub, required this.transcript});
}

/// Bài thuyết minh âm thanh của một điểm tham quan.
class AudioGuide {
  /// Trùng với id trong sights.dart.
  final String sightId;

  /// Thời lượng theo từng giọng đọc.
  final Map<GuideVoice, int> seconds;

  /// Lời đọc, hiện dưới dạng chữ cho người không tiện nghe.
  final List<String> transcript;
  final EnglishGuide english;

  const AudioGuide({
    required this.sightId,
    required this.seconds,
    required this.transcript,
    required this.english,
  });

  String assetFor(GuideVoice voice) => 'assets/audio/${sightId}_${voice.name}.mp3';

  Duration durationFor(GuideVoice voice) => Duration(seconds: seconds[voice]!);

  String get length => formatTime(durationFor(GuideVoice.chosen.value));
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
