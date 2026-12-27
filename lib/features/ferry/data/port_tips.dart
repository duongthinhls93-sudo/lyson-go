import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import '../../trip/data/departure.dart' show portLeadMinutes;

/// Điều cần biết khi đi tàu. Trang Lịch tàu và trợ lý cùng đọc từ đây.
enum PortTip {
  early(LucideIcons.clock),
  ticket(LucideIcons.ticket),
  change(LucideIcons.ticketX),
  luggage(LucideIcons.luggage),
  seasick(LucideIcons.frown),
  kids(LucideIcons.baby),
  weather(LucideIcons.cloud),
  parking(LucideIcons.carFront);

  const PortTip(this.icon);
  final IconData icon;

  String get title => switch (this) {
        early => say('Đến sớm $portLeadMinutes phút', 'Arrive $portLeadMinutes minutes early'),
        ticket => say('Mua vé', 'Tickets'),
        change => say('Đổi, trả vé', 'Changes and returns'),
        luggage => say('Hành lý', 'Luggage'),
        seasick => say('Say sóng', 'Seasickness'),
        kids => say('Trẻ em', 'Children'),
        weather => say('Thời tiết xấu', 'Bad weather'),
        parking => say('Gửi xe', 'Parking'),
      };

  String get text => switch (this) {
        early => say('Đến sớm để làm thủ tục lên tàu. Dịp lễ và mùa hè nên đến sớm hơn.',
            'You need time to check in. Come earlier on holidays and in summer.'),
        ticket => say('Mua tại phòng vé hoặc trên trang cangsaky.com.vn. Mùa cao điểm (hè, lễ) nên mua trước.',
            'Buy at the ticket office or on cangsaky.com.vn. Buy ahead in summer and on holidays.'),
        change => say('Làm trước giờ tàu chạy ít nhất 1 tiếng.', 'At least 1 hour before the ferry leaves.'),
        luggage => say(
            'Mỗi khách được mang 20 kg, nhiều hơn thì tính cước. Không mang vật nuôi và đồ ăn nặng mùi lên tàu.',
            'Each passenger may bring 20 kg and pays for more. No pets or strong-smelling food on board.'),
        seasick => say('Uống thuốc chống say 30 phút trước khi lên tàu. Ngồi giữa tàu ít rung hơn.',
            'Take seasickness medicine 30 minutes before boarding. The middle of the boat moves less.'),
        kids => say('Dưới 14 tuổi phải đi cùng người lớn. Từ 6 tuổi phải có vé riêng, hỏi phòng vé về giá.',
            'Under 14 they must travel with an adult. From age 6 they need their own ticket. Ask about the fare.'),
        weather => say('Biển động mạnh thì tàu dừng chạy. Theo dõi app để biết trạng thái mới nhất.',
            'Ferries stop when the sea is rough. Check the app for the latest status.'),
        parking => say('Hỏi rõ giá gửi xe theo ngày trước khi gửi và giữ phiếu cẩn thận.',
            'Ask the daily price before you park, and keep the slip safe.'),
      };
}

/// Đường tới cảng Sa Kỳ.
String get saKyAccess => say('Cách TP Quảng Ngãi khoảng 20 km, đi xe khoảng 30 phút',
    'About 20 km from Quảng Ngãi city, around 30 minutes by car');

/// Đi lại ở cảng Bến Đình.
String get benDinhTransport => say('Nhiều xe ôm và thuê xe máy ngay cổng cảng',
    'Motorbike taxis and motorbike rental at the port gate');
