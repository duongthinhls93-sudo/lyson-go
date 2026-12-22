import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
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
        const Text('Thông tin cảng', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        _buildPortCard(
          name: 'Cảng Sa Kỳ',
          address: PortInfo.saKyAddress,
          phone: widget.schedule?.saKyPort?.phone ?? PortInfo.saKyPhone,
          tips: [
            'Cách TP Quảng Ngãi khoảng 20 km, đi xe khoảng 30 phút',
            'Gọi cảng để hỏi giờ mở phòng vé và chỗ gửi xe',
          ],
        ),
        const SizedBox(height: 10),
        _buildPortCard(
          name: 'Cảng Bến Đình (Lý Sơn)',
          address: PortInfo.benDinhAddress,
          phone: widget.schedule?.lySonPort?.phone ?? PortInfo.benDinhPhone,
          tips: [
            'Ngay trung tâm đảo Lớn, đi bộ được đến các homestay',
            'Nhiều xe ôm và thuê xe máy ngay cổng cảng',
            'Nhớ giữ vé để xuất trình khi cần',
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
                onTap: () async {
                  final cleanPhone = phone.replaceAll(RegExp(r'[\s\-]'), '');
                  final uri = Uri(scheme: 'tel', path: cleanPhone);
                  if (await canLaunchUrl(uri)) await launchUrl(uri);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.teal.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(LucideIcons.phone, size: 14, color: AppColors.teal),
                      const SizedBox(width: 4),
                      Text('Gọi', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.teal)),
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
                const Expanded(
                  child: Text(
                    'Mẹo đi tàu cao tốc lần đầu',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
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
            title: 'Đến sớm 30 phút',
            desc: 'Đến sớm để làm thủ tục lên tàu. Dịp lễ và mùa hè nên đến sớm hơn.',
          ),
          _buildTipItem(
            icon: LucideIcons.ticket,
            title: 'Mua vé',
            desc: 'Mua tại phòng vé hoặc hỏi qua Zalo của cảng. Mùa cao điểm (hè, lễ) nên đặt trước.',
          ),
          _buildTipItem(
            icon: LucideIcons.luggage,
            title: 'Hành lý',
            desc: 'Hỏi phòng vé về mức hành lý miễn phí, nhất là khi mang đồ cồng kềnh.',
          ),
          _buildTipItem(
            icon: LucideIcons.frown,
            title: 'Say sóng',
            desc: 'Uống thuốc chống say 30 phút trước khi lên tàu. Ngồi giữa tàu ít rung hơn.',
          ),
          _buildTipItem(
            icon: LucideIcons.baby,
            title: 'Trẻ em',
            desc: 'Hỏi phòng vé về giá vé trẻ em và giấy tờ cần mang theo.',
          ),
          _buildTipItem(
            icon: LucideIcons.cloud,
            title: 'Thời tiết xấu',
            desc: 'Biển động cấp 6+ tàu dừng chạy. Theo dõi app để biết trạng thái mới nhất.',
          ),
          _buildTipItem(
            icon: LucideIcons.carFront,
            title: 'Gửi xe',
            desc: 'Hỏi rõ giá gửi xe theo ngày trước khi gửi và giữ phiếu cẩn thận.',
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
