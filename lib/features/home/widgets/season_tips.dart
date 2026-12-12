import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class SeasonTips extends StatelessWidget {
  const SeasonTips({super.key});

  @override
  Widget build(BuildContext context) {
    final month = DateTime.now().toUtc().add(const Duration(hours: 7)).month;
    final tips = _getTips(month);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 3,
              height: 18,
              decoration: BoxDecoration(
                color: AppColors.teal,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Text(tips.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, letterSpacing: -0.3)),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 108,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: tips.items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) {
              final item = tips.items[i];
              return Container(
                width: 210,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: AppShadows.soft,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 34, height: 34,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [item.color.withValues(alpha: 0.15), item.color.withValues(alpha: 0.05)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(item.icon, size: 17, color: item.color),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 3),
                          Expanded(
                            child: Text(
                              item.desc,
                              style: TextStyle(fontSize: 11, color: AppColors.muted, height: 1.3),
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
          _TipItem(Icons.wb_sunny_outlined, 'Nắng nóng', 'Mang kem chống nắng SPF50+, mũ rộng vành, uống đủ nước.', const Color(0xFFE65100)),
          _TipItem(Icons.sailing_outlined, 'Đảo Bé mở cửa', 'Biển lặng, cano chạy đều. Đặt sớm vì đông khách.', AppColors.green),
          _TipItem(Icons.local_florist_outlined, 'Ruộng hành', 'Ruộng hành xanh ngát, đẹp để chụp ảnh.', const Color(0xFF7B1FA2)),
        ],
      );
    }
    if (month >= 10 && month <= 12) {
      return _SeasonData(
        title: 'Mùa tỏi Lý Sơn',
        emoji: '',
        items: [
          _TipItem(Icons.grass, 'Ruộng tỏi', 'Mùa trồng tỏi (T10-T3). Ruộng tỏi xanh rì, đặc trưng Lý Sơn.', AppColors.green),
          _TipItem(Icons.waves, 'Biển động', 'Gió Đông Bắc mạnh, tàu có thể dừng. Luôn kiểm tra lịch tàu.', AppColors.red),
          _TipItem(Icons.shopping_bag_outlined, 'Mua tỏi', 'Tỏi Lý Sơn chính gốc, giá tốt tại vườn. Hỏi homestay để mua.', const Color(0xFF5E4E1E)),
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
          _TipItem(Icons.grass, 'Thu hoạch tỏi', 'Tháng 2-3 thu hoạch tỏi, mùi thơm khắp đảo.', AppColors.green),
          _TipItem(Icons.festival_outlined, 'Lễ hội', 'Lễ Khao lề thế lính Hoàng Sa (tháng 3 âm lịch).', const Color(0xFF7B1FA2)),
          _TipItem(Icons.hotel_outlined, 'Giá phòng tốt', 'Mùa thấp điểm, nhiều homestay giảm giá.', AppColors.teal),
        ],
      );
    }
    return _SeasonData(
      title: 'Khám phá Lý Sơn',
      emoji: '',
      items: [
        _TipItem(Icons.explore_outlined, 'Vòng đảo', 'Thuê xe máy đi vòng Đảo Lớn, khoảng 2-3 tiếng.', AppColors.teal),
        _TipItem(Icons.restaurant_outlined, 'Hải sản', 'Gỏi tỏi non, cháo nhum, ốc hương — đặc sản phải thử.', const Color(0xFFE65100)),
        _TipItem(Icons.landscape_outlined, 'Check-in', 'Cổng Tò Vò, Hang Câu, Đỉnh Thới Lới — không thể bỏ qua.', AppColors.green),
        _TipItem(Icons.people_outline, 'Dân đảo', 'Người Lý Sơn hiền hòa, thân thiện. Hỏi đường thoải mái!', const Color(0xFF7B1FA2)),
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
