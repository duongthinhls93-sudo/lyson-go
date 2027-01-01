import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/language.dart';
import '../../../core/widgets/section_title.dart';
import '../../booking/data/places.dart';
import '../data/sight_photos.dart';
import '../data/sights.dart';
import 'sight_card.dart';

/// "Điểm đến nổi bật": hàng thẻ ảnh vuốt ngang, dùng ở Trang chủ và tab Hành trình.
class FeaturedSights extends StatelessWidget {
  const FeaturedSights({super.key});

  /// Hai điểm hiện trước, các điểm khác vuốt ngang để xem. Nơi chưa có ảnh thì không hiện ở đây;
  /// danh sách đầy đủ nằm ở trang "Xem tất cả".
  static const ids = [
    'sight_tovo', 'sight_thoiloi', 'sight_daobe', 'sight_chuahang', 'sight_hangcau', //
    'sight_mucu', 'sight_amlinhtu', 'sight_chuaduc', 'sight_giengtien', 'sight_xola', 'sight_cangca', 'sight_toi',
  ];

  /// Máy điện thoại thấy hai thẻ, màn rộng thấy ba.
  static double _width(double all) => all >= 720 ? (all - 36 - 24) / 3 : (all - 36 - 12) / 2;

  static final _featured = [for (final id in ids) sightById(id)!];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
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
        ListenableBuilder(
          listenable: Places.instance,
          builder: (_, __) => LayoutBuilder(builder: (_, box) => SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                for (final s in _featured)
                  if (showsPhoto(s)) SightCard(sight: s, width: _width(box.maxWidth)),
              ],
            ),
          )),
        ),
      ],
    );
  }
}
