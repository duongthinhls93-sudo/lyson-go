import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/section_title.dart';

class SeasonTips extends StatelessWidget {
  const SeasonTips({super.key});

  @override
  Widget build(BuildContext context) {
    final month = DateTime.now().toUtc().add(const Duration(hours: 7)).month;
    final tips = _getTips(month);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(tips.title),
        const SizedBox(height: 12),
        SizedBox(
          height: 124 * MediaQuery.textScalerOf(context).scale(13) / 13,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: tips.items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) {
              final item = tips.items[i];
              return Container(
                width: 236,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: AppShadows.soft,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    item.color == AppColors.red
                        ? IconTile.danger(item.icon, size: 36)
                        : IconTile(item.icon, size: 36),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 3),
                          Expanded(
                            child: Text(
                              item.desc,
                              style: TextStyle(fontSize: 13, color: AppColors.muted, height: 1.35),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  _SeasonData _getTips(int month) {
    if (month >= 4 && month <= 8) {
      return _SeasonData(
        title: 'Mùa hè Lý Sơn',
        emoji: '',
        items: [
          _TipItem(LucideIcons.fish, 'Lặn san hô', 'Nước trong vắt, san hô rực rỡ. Mùa đẹp nhất trong năm.', AppColors.teal),
          _TipItem(LucideIcons.sun, 'Nắng nóng', 'Mang kem chống nắng SPF50+, mũ rộng vành, uống đủ nước.', AppColors.teal),
          _TipItem(LucideIcons.sailboat, 'Đảo Bé mở cửa', 'Biển lặng, cano chạy đều. Đặt sớm vì đông khách.', AppColors.teal),
          _TipItem(LucideIcons.flower2, 'Ruộng hành', 'Ruộng hành xanh ngát, đẹp để chụp ảnh.', AppColors.teal),
        ],
      );
    }
    if (month >= 10 && month <= 12) {
      return _SeasonData(
        title: 'Mùa tỏi Lý Sơn',
        emoji: '',
        items: [
          _TipItem(LucideIcons.sprout, 'Ruộng tỏi', 'Mùa trồng tỏi (T10-T3). Ruộng tỏi xanh rì, đặc trưng Lý Sơn.', AppColors.teal),
          _TipItem(LucideIcons.waves, 'Biển động', 'Gió Đông Bắc mạnh, tàu có thể dừng. Luôn kiểm tra lịch tàu.', AppColors.red),
          _TipItem(LucideIcons.shoppingBag, 'Mua tỏi', 'Tỏi Lý Sơn chính gốc, giá tốt tại vườn. Hỏi homestay để mua.', AppColors.teal),
          _TipItem(LucideIcons.camera, 'Cảnh đẹp', 'Sóng vỗ Hang Câu cực ấn tượng mùa gió.', AppColors.teal),
        ],
      );
    }
    if (month >= 1 && month <= 3) {
      return _SeasonData(
        title: 'Đầu năm ở Lý Sơn',
        emoji: '',
        items: [
          _TipItem(LucideIcons.triangleAlert, 'Biển động', 'Thường xuyên dừng tàu. Nên có lịch trình linh hoạt.', AppColors.red),
          _TipItem(LucideIcons.sprout, 'Thu hoạch tỏi', 'Tháng 2-3 thu hoạch tỏi, mùi thơm khắp đảo.', AppColors.teal),
          _TipItem(LucideIcons.partyPopper, 'Lễ hội', 'Lễ Khao lề thế lính Hoàng Sa (tháng 3 âm lịch).', AppColors.teal),
          _TipItem(LucideIcons.bedDouble, 'Giá phòng tốt', 'Mùa thấp điểm, nhiều homestay giảm giá.', AppColors.teal),
        ],
      );
    }
    return _SeasonData(
      title: 'Khám phá Lý Sơn',
      emoji: '',
      items: [
        _TipItem(LucideIcons.compass, 'Vòng đảo', 'Thuê xe máy đi vòng Đảo Lớn, khoảng 2-3 tiếng.', AppColors.teal),
        _TipItem(LucideIcons.utensils, 'Hải sản', 'Gỏi tỏi non, cháo nhum, ốc hương — đặc sản phải thử.', AppColors.teal),
        _TipItem(LucideIcons.mountain, 'Check-in', 'Cổng Tò Vò, Hang Câu, Đỉnh Thới Lới — không thể bỏ qua.', AppColors.teal),
        _TipItem(LucideIcons.users, 'Dân đảo', 'Người Lý Sơn hiền hòa, thân thiện. Hỏi đường thoải mái!', AppColors.teal),
      ],
    );
  }
}

class _SeasonData {
  final String title;
  final String emoji;
  final List<_TipItem> items;
  const _SeasonData({required this.title, required this.emoji, required this.items});
}

class _TipItem {
  final IconData icon;
  final String title;
  final String desc;
  final Color color;
  const _TipItem(this.icon, this.title, this.desc, this.color);
}
