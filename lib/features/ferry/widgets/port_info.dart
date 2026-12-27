import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/utils/contact.dart';
import '../../../core/services/language.dart';
import '../../../core/data/contacts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/pressable.dart';
import '../../booking/data/ferry_service.dart';
import '../data/port_tips.dart';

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
            saKyAccess,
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
            benDinhTransport,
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
      decoration: AppCard.box,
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
            decoration: const BoxDecoration(color: AppColors.tealLight, borderRadius: AppCard.radius),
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
                Icon(_showTips ? LucideIcons.chevronUp : LucideIcons.chevronDown, size: 20, color: AppColors.teal),
              ],
            ),
          ),
        ),
        if (_showTips) ...[
          const SizedBox(height: 10),
          for (final t in PortTip.values) _buildTipItem(icon: t.icon, title: t.title, desc: t.text),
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
        decoration: AppCard.box,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconTile(icon, size: 38),
            const SizedBox(width: 12),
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
