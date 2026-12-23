import '../../../core/services/language.dart';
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
            // Thẻ kế tiếp trượt ra tới mép màn hình, không bị cắt ngang ở lề.
            clipBehavior: Clip.none,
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
        title: say('Mùa hè Lý Sơn', 'Summer on Lý Sơn'),
        emoji: '',
        items: [
          _TipItem(LucideIcons.fish, say('Lặn san hô',
              'Snorkeling'), say('Nước trong vắt, san hô rực rỡ. Mùa đẹp nhất trong năm.',
              'Very clear water and bright coral. The best time of the year.'), AppColors.teal),
          _TipItem(LucideIcons.sun, say('Nắng nóng',
              'Strong sun'), say('Mang kem chống nắng SPF50+, mũ rộng vành, uống đủ nước.',
              'Bring SPF50+ sunscreen and a wide hat, and drink plenty of water.'), AppColors.teal),
          _TipItem(LucideIcons.sailboat, say('Đảo Bé mở cửa',
              'Đảo Bé is open'), say('Biển lặng, cano chạy đều. Đặt sớm vì đông khách.',
              'Calm sea and regular boats. Book early, it gets busy.'), AppColors.teal),
          _TipItem(LucideIcons.flower2, say('Ruộng hành',
              'Shallot fields'), say('Ruộng hành xanh ngát, đẹp để chụp ảnh.',
              'Lush green shallot fields, lovely for photos.'), AppColors.teal),
        ],
      );
    }
    if (month >= 10 && month <= 12) {
      return _SeasonData(
        title: say('Mùa tỏi Lý Sơn', 'Garlic season on Lý Sơn'),
        emoji: '',
        items: [
          _TipItem(LucideIcons.sprout, say('Ruộng tỏi',
              'Garlic fields'), say('Mùa trồng tỏi (T10-T3). Ruộng tỏi xanh rì, đặc trưng Lý Sơn.',
              'Garlic season (Oct to Mar). Deep green fields, typical of Lý Sơn.'), AppColors.teal),
          _TipItem(LucideIcons.waves, say('Biển động',
              'Rough sea'), say('Gió Đông Bắc mạnh, tàu có thể dừng. Luôn kiểm tra lịch tàu.',
              'Strong northeast wind, ferries may stop. Always check the ferry times.'), AppColors.red),
          _TipItem(LucideIcons.shoppingBag, say('Mua tỏi',
              'Buy garlic'), say('Tỏi Lý Sơn chính gốc, giá tốt tại vườn. Hỏi homestay để mua.',
              'Real Lý Sơn garlic at a good price from the farm. Ask your homestay.'), AppColors.teal),
          _TipItem(LucideIcons.camera, say('Cảnh đẹp',
              'Great views'), say('Sóng vỗ Hang Câu cực ấn tượng mùa gió.',
              'The waves at Hang Câu are impressive in the windy season.'), AppColors.teal),
        ],
      );
    }
    if (month >= 1 && month <= 3) {
      return _SeasonData(
        title: say('Đầu năm ở Lý Sơn', 'Early year on Lý Sơn'),
        emoji: '',
        items: [
          _TipItem(LucideIcons.triangleAlert, say('Biển động',
              'Rough sea'), say('Thường xuyên dừng tàu. Nên có lịch trình linh hoạt.',
              'Ferries often stop. Keep your plans flexible.'), AppColors.red),
          _TipItem(LucideIcons.sprout, say('Thu hoạch tỏi',
              'Garlic harvest'), say('Tháng 2-3 thu hoạch tỏi, mùi thơm khắp đảo.',
              'Garlic is harvested in Feb and Mar. You can smell it all over the island.'), AppColors.teal),
          _TipItem(LucideIcons.partyPopper, say('Lễ hội',
              'Festival'), say('Lễ Khao lề thế lính Hoàng Sa (tháng 3 âm lịch).',
              'The Khao lề thế lính ceremony for the Hoàng Sa sailors (third lunar month).'), AppColors.teal),
          _TipItem(LucideIcons.bedDouble, say('Giá phòng tốt',
              'Good room prices'), say('Mùa thấp điểm, nhiều homestay giảm giá.',
              'Low season, many homestays cut their prices.'), AppColors.teal),
        ],
      );
    }
    return _SeasonData(
      title: say('Khám phá Lý Sơn', 'Discover Lý Sơn'),
      emoji: '',
      items: [
        _TipItem(LucideIcons.compass, say('Vòng đảo',
            'Around the island'), say('Thuê xe máy đi vòng Đảo Lớn, khoảng 2-3 tiếng.',
            'Rent a motorbike and ride around the main island in about 2-3 hours.'), AppColors.teal),
        _TipItem(LucideIcons.utensils, say('Hải sản',
            'Seafood'), say('Gỏi tỏi non, cháo nhum, ốc hương — đặc sản phải thử.',
            'Young garlic salad, sea urchin porridge, sweet snails. Try them all.'), AppColors.teal),
        _TipItem(LucideIcons.mountain, 'Check-in', say('Cổng Tò Vò, Hang Câu, Đỉnh Thới Lới — không thể bỏ qua.',
            'Tò Vò Gate, Hang Câu, Thới Lới Peak. Not to be missed.'), AppColors.teal),
        _TipItem(LucideIcons.users, say('Dân đảo',
            'Islanders'), say('Người Lý Sơn hiền hòa, thân thiện. Hỏi đường thoải mái!',
            'Lý Sơn people are kind and friendly. Feel free to ask for directions!'), AppColors.teal),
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
