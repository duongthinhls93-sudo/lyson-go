import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import '../../features/listen/data/audio_guides.dart';
export '../../features/listen/data/audio_guides.dart' show say;
export '../l10n/english.dart' show tr;

/// Thứ tiếng khách chọn cho app: tiếng Việt hoặc tiếng Anh.
/// Đi cùng giọng đọc, để khách chỉ phải chọn một lần.
class AppLanguage {
  static ValueListenable<GuideVoice> get changes => GuideVoice.chosen;

  static bool get english => GuideVoice.inEnglish;

  static void useEnglish(bool on) {
    if (on == english) return;
    (on ? GuideVoice.english : GuideVoice.vietnamese).choose();
  }

  /// Vẽ lại mọi trang đang mở bằng thứ tiếng mới, kể cả trang nằm bên dưới,
  /// mà không làm mất chữ đang gõ hay chỗ đang cuộn.
  static void redraw(BuildContext context) {
    void mark(Element e) {
      e.markNeedsBuild();
      e.visitChildren(mark);
    }

    (context as Element).visitChildren(mark);
  }
}

/// "24/12", hoặc "24 Dec" để khách nước ngoài không nhầm ngày với tháng.
String dayMonth(int day, int month) => say(
      '$day/$month',
      '$day ${const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][month - 1]}',
    );
