import 'audio_guides.dart';
import 'guide_texts.g.dart';

/// Lời đọc, hiện dưới dạng chữ cho người không tiện nghe.
/// Chỉ dùng ở trang nghe và trợ lý: hai phần này tải sau khi app đã mở.
extension GuideText on AudioGuide {
  List<String> get transcript => guideTexts[sightId]!.$1;
  List<String> get englishTranscript => guideTexts[sightId]!.$2;
}
