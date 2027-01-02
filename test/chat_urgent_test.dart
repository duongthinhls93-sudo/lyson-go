import 'package:flutter_test/flutter_test.dart';
import 'package:lyson_go/features/chat/data/chat_text.dart';
import 'package:lyson_go/features/chat/data/chat_urgent.dart';

void main() {
  test('chuyện không gấp thì không bị coi là gấp', () {
    for (final q in [
      'điện thoại rơi xuống biển',
      'my phone fell into the sea',
      'mất ví',
      'i lost my wallet',
      'đậu phộng lạc',
      'tàu có lắc không',
      'đi lại trên đảo',
      'xuống biển tắm ở đâu',
      'nước biển có sạch không',
      'sự tích hòn mù cu',
      'broken bridge',
      'bị nước cuốn ra xa thì làm gì'
    ]) {
      expect(urgentReply(Question(q)), isNull, reason: q);
    }
  });

  test('chuyện gấp luôn có nút gọi', () {
    for (final q in [
      'bạn tôi bị sóng cuốn',
      'bạn tôi bị nước cuốn',
      'có người ngã xuống biển',
      'bé nhà tôi đi lạc',
      'dị ứng cua',
      'she is missing my daughter is missing',
      'my son broke his arm'
    ]) {
      expect(urgentReply(Question(q))?.calls, isNotEmpty, reason: q);
    }
  });
}
