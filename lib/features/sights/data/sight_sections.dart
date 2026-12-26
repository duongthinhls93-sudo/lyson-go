import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import 'sections_history.dart';
import 'sections_nature.dart';
import 'sections_temples.dart';
import 'sight.dart';

/// Các mục đọc thêm ở trang điểm đến, theo thứ tự hiện trên trang.
enum SightTopic {
  nature('Vì sao có cảnh này', 'How it was formed', LucideIcons.mountain),
  history('Lịch sử', 'History', LucideIcons.bookOpen),
  culture('Văn hóa', 'Culture', LucideIcons.flame),
  see('Xem gì ở đây', 'What to see', LucideIcons.eye);

  final String _vi, _en;
  final IconData icon;
  const SightTopic(this._vi, this._en, this.icon);

  String get title => say(_vi, _en);
}

/// Một mục đọc thêm. Dấu xuống dòng ngăn các đoạn.
/// Khi sửa tiếng Việt phải sửa cả tiếng Anh.
class SightSection {
  final SightTopic topic;
  final String text;
  final String english;
  const SightSection(this.topic, this.text, this.english);

  List<String> get shownParagraphs => say(text, english).split('\n');
}

/// Nội dung đọc thêm của từng điểm, viết gọn lại từ sách Địa chí huyện Lý Sơn.
/// Không chép nguyên câu. Không thêm số liệu khi sách không có.
const sightReading = <String, List<SightSection>>{...natureSections, ...historySections, ...templeSections};

extension SightReading on Sight {
  List<SightSection> get sections => sightReading[id] ?? const [];
}
