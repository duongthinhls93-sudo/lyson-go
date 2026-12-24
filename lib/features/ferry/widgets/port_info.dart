import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/utils/contact.dart';
import '../../trip/data/departure.dart';
import '../../../core/services/language.dart';
import '../../../core/data/contacts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pressable.dart';
import '../../booking/data/ferry_service.dart';

/// Địa chỉ, số điện thoại hai cảng và mẹo đi tàu lần đầu.
class PortInfoSection extends StatefulWidget {
  final FerrySchedule? schedule;
  const PortInfoSection({super.key, required this.schedule});

  @override
  State<PortInfoSection> createState() => _PortInfoSectionState();
}

class _PortInfoSectionState extends State<PortInfoSection> {
  bool _showTips = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [_buildPortInfo(), const SizedBox(height: 16), _buildTravelTips()],
    );
  }

  Widget _buildPortInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(say('Thông tin cảng', 'The two ports'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        _buildPortCard(
          name: say('Cảng Sa Kỳ', 'Sa Kỳ port (mainland)'),
          address: PortInfo.saKyAddress,
          phone: widget.schedule?.saKyPort?.phone ?? PortInfo.saKyPhone,
          tips: [
            say('Cách TP Quảng Ngãi khoảng 20 km, đi xe khoảng 30 phút',
                'About 20 km from Quảng Ngãi city, around 30 minutes by car'),
            say('Gọi cảng để hỏi giờ mở phòng vé và chỗ gửi xe',
                'Call the port for ticket office hours and parking'),
          ],
        ),
        const SizedBox(height: 10),
        _buildPortCard(
          name: say('Cảng Bến Đình (Lý Sơn)', 'Bến Đình port (Lý Sơn)'),
          address: PortInfo.benDinhAddress,
          phone: widget.schedule?.lySonPort?.phone ?? PortInfo.benDinhPhone,
          tips: [
            say('Ngay trung tâm đảo Lớn, đi bộ được đến các homestay',
                'In the centre of the main island, walking distance to homestays'),
            say('Nhiều xe ôm và thuê xe máy ngay cổng cảng',
                'Motorbike taxis and motorbike rental at the port gate'),
            say('Nhớ giữ vé để xuất trình khi cần', 'Keep your ticket, you may be asked for it'),
          ],
        ),
      ],
    );
  }

  Widget _buildPortCard({
    required String name,
    required String address,
    required String phone,
    required List<String> tips,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.anchor, size: 18, color: AppColors.teal),
              const SizedBox(width: 8),
              Expanded(
                child: Text(name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              ),
              Pressable(
                onTap: () => callPhone(context, phone),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(color: AppColors.tealLight, borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(LucideIcons.phone, size: 16, color: AppColors.teal),
                      const SizedBox(width: 6),
                      Text(say('Gọi', 'Call'),
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.tealDark)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(LucideIcons.mapPin, size: 14, color: AppColors.muted),
              const SizedBox(width: 4),
              Expanded(child: Text(address, style: TextStyle(fontSize: 13, color: AppColors.muted))),
            ],
          ),
          const SizedBox(height: 8),
          ...tips.map((tip) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Container(
                    width: 4, height: 4,
                    decoration: BoxDecoration(color: AppColors.teal, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(tip, style: const TextStyle(fontSize: 13))),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildTravelTips() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Pressable(
          onTap: () => setState(() => _showTips = !_showTips),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.teal.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.teal.withValues(alpha: 0.15)),
            ),
            child: Row(
              children: [
                Icon(LucideIcons.lightbulb, size: 20, color: AppColors.teal),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    say('Mẹo đi tàu cao tốc lần đầu', 'First time on the speedboat? Tips'),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
                Icon(
                  _showTips ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                  color: AppColors.teal,
                ),
              ],
            ),
          ),
        ),
        if (_showTips) ...[
          const SizedBox(height: 10),
          _buildTipItem(
            icon: LucideIcons.clock,
            title: say('Đến sớm $portLeadMinutes phút', 'Arrive $portLeadMinutes minutes early'),
            desc: say('Đến sớm để làm thủ tục lên tàu. Dịp lễ và mùa hè nên đến sớm hơn.',
                'You need time to check in. Come earlier on holidays and in summer.'),
          ),
          _buildTipItem(
            icon: LucideIcons.ticket,
            title: say('Mua vé', 'Tickets'),
            desc: say('Mua tại phòng vé hoặc trên trang cangsaky.com.vn. Mùa cao điểm (hè, lễ) nên mua trước.',
                'Buy at the ticket office or on cangsaky.com.vn. Buy ahead in summer and on holidays.'),
          ),
          _buildTipItem(
            icon: LucideIcons.ticketX,
            title: say('Đổi, trả vé', 'Changes and returns'),
            desc: say('Làm trước giờ tàu chạy ít nhất 1 tiếng.', 'At least 1 hour before the ferry leaves.'),
          ),
          _buildTipItem(
            icon: LucideIcons.luggage,
            title: say('Hành lý', 'Luggage'),
            desc: say('Mỗi khách được mang 20 kg, nhiều hơn thì tính cước. Không mang vật nuôi và đồ ăn nặng mùi lên tàu.',
                'Each passenger may bring 20 kg and pays for more. No pets or strong-smelling food on board.'),
          ),
          _buildTipItem(
            icon: LucideIcons.frown,
            title: say('Say sóng', 'Seasickness'),
            desc: say('Uống thuốc chống say 30 phút trước khi lên tàu. Ngồi giữa tàu ít rung hơn.',
                'Take seasickness medicine 30 minutes before boarding. The middle of the boat moves less.'),
          ),
          _buildTipItem(
            icon: LucideIcons.baby,
            title: say('Trẻ em', 'Children'),
            desc: say('Dưới 14 tuổi phải đi cùng người lớn. Từ 6 tuổi phải có vé riêng, hỏi phòng vé về giá.',
                'Under 14 they must travel with an adult. From age 6 they need their own ticket. Ask about the fare.'),
          ),
          _buildTipItem(
            icon: LucideIcons.cloud,
            title: say('Thời tiết xấu', 'Bad weather'),
            desc: say('Biển động mạnh thì tàu dừng chạy. Theo dõi app để biết trạng thái mới nhất.',
                'Ferries stop when the sea is rough. Check the app for the latest status.'),
          ),
          _buildTipItem(
            icon: LucideIcons.carFront,
            title: say('Gửi xe', 'Parking'),
            desc: say('Hỏi rõ giá gửi xe theo ngày trước khi gửi và giữ phiếu cẩn thận.',
                'Ask the daily price before you park, and keep the slip safe.'),
          ),
          Text(
            say('Quy định về vé, hành lý và trẻ em lấy từ trang cangsaky.com.vn. Cần kiểm tra lại với cảng Sa Kỳ trước khi đi.',
                'Rules on tickets, luggage and children come from cangsaky.com.vn. Please check with Sa Kỳ port before you go.'),
            style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted),
          ),
        ],
      ],
    );
  }

  Widget _buildTipItem({
    required IconData icon,
    required String title,
    required String desc,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: AppColors.teal.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: AppColors.teal),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(desc, style: TextStyle(fontSize: 13, color: AppColors.muted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
