import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/language.dart';
import '../../../core/widgets/section_title.dart';
import '../data/sights.dart';
import 'sight_card.dart';

/// "Điểm đến nổi bật": hàng thẻ ảnh vuốt ngang, dùng ở Trang chủ và tab Hành trình.
class FeaturedSights extends StatelessWidget {
  const FeaturedSights({super.key});

  /// Hai điểm hiện trước, các điểm khác vuốt ngang để xem.
  static const _first = ['sight_tovo', 'sight_thoiloi'];

  static final _featured = [
    for (final id in _first) sightById(id)!,
    ...sights.where((s) => !_first.contains(s.id)),
  ];

  @override
  Widget build(BuildContext context) {
    const side = EdgeInsets.symmetric(horizontal: 18);
    return Column(
      children: [
        Padding(
          padding: side,
          child: Row(
            children: [
              Expanded(child: SectionTitle(say('Điểm đến nổi bật', 'Places to see'))),
              TextButton(
                onPressed: () => context.push('/sights'),
                style: TextButton.styleFrom(padding: const EdgeInsets.only(left: 8), minimumSize: const Size(44, 44)),
                child: Text(say('Xem tất cả', 'See all')),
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
      ],
    );
  }
}
