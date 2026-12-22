import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/section_title.dart';
import '../../sights/data/sights.dart';
import '../../sights/widgets/sight_card.dart';
import '../widgets/ferry_home_card.dart';
import '../widgets/home_hero.dart';
import '../widgets/shortcut_row.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  /// Hai điểm hiện trước, các điểm khác vuốt ngang để xem.
  static const _first = ['sight_tovo', 'sight_thoiloi'];

  static final _featured = [
    for (final id in _first) sightById(id)!,
    ...sights.where((s) => !_first.contains(s.id)),
  ];

  @override
  Widget build(BuildContext context) {
    const side = EdgeInsets.symmetric(horizontal: 18);
    return ListView(
      padding: const EdgeInsets.only(bottom: 96),
      children: [
        const HomeHero(),
        const SizedBox(height: 16),
        const Padding(padding: side, child: FerryHomeCard()),
        const SizedBox(height: 18),
        const Padding(padding: EdgeInsets.symmetric(horizontal: 14), child: ShortcutRow()),
        const SizedBox(height: 12),
        Padding(
          padding: side,
          child: Row(
            children: [
              const Expanded(child: SectionTitle('Điểm đến nổi bật')),
              TextButton(
                onPressed: () => context.push('/sights'),
                style: TextButton.styleFrom(padding: const EdgeInsets.only(left: 8), minimumSize: const Size(44, 44)),
                child: const Text('Xem tất cả'),
              ),
            ],
          ),
        ),
        LayoutBuilder(builder: (_, box) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: side,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [for (final s in _featured) SightCard(sight: s, width: (box.maxWidth - 36 - 12) / 2)],
            ),
          );
        }),
        const SizedBox(height: 20),
        const Padding(padding: side, child: _TripCard()),
      ],
    );
  }
}

/// Lối vào lịch trình mẫu được chọn nhiều cho lần đầu ra đảo.
class _TripCard extends StatelessWidget {
  const _TripCard();

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: () => context.push('/itinerary/it2'),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.tealDark, borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(color: Color(0xFF1B5458), shape: BoxShape.circle),
              child: const Icon(LucideIcons.route, size: 19, color: Color(0xFFBFE3DC)),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Lý Sơn trong 2 ngày 1 đêm',
                    style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                  SizedBox(height: 2),
                  Text('Xem lịch trình Đảo Lớn và Đảo Bé', style: TextStyle(fontSize: 13, color: Color(0xFFC9DEDB))),
                ],
              ),
            ),
            const Icon(LucideIcons.chevronRight, size: 20, color: Colors.white),
          ],
        ),
      ),
    );
  }
}
