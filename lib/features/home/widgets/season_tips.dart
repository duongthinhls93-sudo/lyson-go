import 'package:flutter/material.dart';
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
          _TipItem(Icons.scuba_diving, 'Lặn san hô', 'Nước trong vắt, san hô rực rỡ. Mùa đẹp nhất trong năm.', AppColors.teal),
          _TipItem(Icons.wb_sunny_outlined, 'Nắng nóng', 'Mang kem chống nắng SPF50+, mũ rộng vành, uống đủ nước.', AppColors.teal),
          _TipItem(Icons.sailing_outlined, 'Đảo Bé mở cửa', 'Biển lặng, cano chạy đều. Đặt sớm vì đông khách.', AppColors.teal),
          _TipItem(Icons.local_florist_outlined, 'Ruộng hành', 'Ruộng hành xanh ngát, đẹp để chụp ảnh.', AppColors.teal),
        ],
      );
    }
    if (month >= 10 && month <= 12) {
      return _SeasonData(
        title: 'Mùa tỏi Lý Sơn',
        emoji: '',
        items: [
          _TipItem(Icons.grass, 'Ruộng tỏi', 'Mùa trồng tỏi (T10-T3). Ruộng tỏi xanh rì, đặc trưng Lý Sơn.', AppColors.teal),
          _TipItem(Icons.waves, 'Biển động', 'Gió Đông Bắc mạnh, tàu có thể dừng. Luôn kiểm tra lịch tàu.', AppColors.red),
          _TipItem(Icons.shopping_bag_outlined, 'Mua tỏi', 'Tỏi Lý Sơn chính gốc, giá tốt tại vườn. Hỏi homestay để mua.', AppColors.teal),
          _TipItem(Icons.photo_camera_outlined, 'Cảnh đẹp', 'Sóng vỗ Hang Câu cực ấn tượng mùa gió.', AppColors.teal),
        ],
      );
    }
    if (month >= 1 && month <= 3) {
      return _SeasonData(
        title: 'Đầu năm ở Lý Sơn',
        emoji: '',
        items: [
          _TipItem(Icons.warning_amber_rounded, 'Biển động', 'Thường xuyên dừng tàu. Nên có lịch trình linh hoạt.', AppColors.red),
          _TipItem(Icons.grass, 'Thu hoạch tỏi', 'Tháng 2-3 thu hoạch tỏi, mùi thơm khắp đảo.', AppColors.teal),
          _TipItem(Icons.festival_outlined, 'Lễ hội', 'Lễ Khao lề thế lính Hoàng Sa (tháng 3 âm lịch).', AppColors.teal),
          _TipItem(Icons.hotel_outlined, 'Giá phòng tốt', 'Mùa thấp điểm, nhiều homestay giảm giá.', AppColors.teal),
        ],
      );
    }
    return _SeasonData(
      title: 'Khám phá Lý Sơn',
      emoji: '',
      items: [
        _TipItem(Icons.explore_outlined, 'Vòng đảo', 'Thuê xe máy đi vòng Đảo Lớn, khoảng 2-3 tiếng.', AppColors.teal),
        _TipItem(Icons.restaurant_outlined, 'Hải sản', 'Gỏi tỏi non, cháo nhum, ốc hương — đặc sản phải thử.', AppColors.teal),
        _TipItem(Icons.landscape_outlined, 'Check-in', 'Cổng Tò Vò, Hang Câu, Đỉnh Thới Lới — không thể bỏ qua.', AppColors.teal),
        _TipItem(Icons.people_outline, 'Dân đảo', 'Người Lý Sơn hiền hòa, thân thiện. Hỏi đường thoải mái!', AppColors.teal),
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
