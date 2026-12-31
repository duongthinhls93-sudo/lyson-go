import 'package:flutter/material.dart';
import '../../../core/utils/bar_space.dart';
import '../../../core/services/language.dart';
import '../../../core/widgets/link_card.dart';
import '../../sights/widgets/featured_sights.dart';
import '../widgets/english_note.dart';
import '../widgets/ferry_home_card.dart';
import '../widgets/home_hero.dart';
import '../widgets/link_rows.dart';
import '../widgets/new_address_card.dart';
import '../widgets/shortcut_row.dart';
import '../widgets/today_strip.dart';
import '../../trip/widgets/departure_card.dart';
import '../../trip/widgets/my_trip_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: AppLanguage.changes,
        // Các mục bên trong là const: đổi khoá để dựng lại hết khi đổi thứ tiếng.
        builder: (context, _, __) =>
            KeyedSubtree(key: ValueKey(AppLanguage.english), child: Builder(builder: _page)),
      );

  Widget _page(BuildContext context) {
    const side = EdgeInsets.symmetric(horizontal: 18);
    return ListView(
      padding: EdgeInsets.only(bottom: barSpace(context)),
      children: [
        const HomeHero(),
        const SizedBox(height: 16),
        const NewAddressCard(),
        const Padding(padding: side, child: FerryHomeCard()),
        const SizedBox(height: 10),
        const Padding(padding: side, child: DepartureCard(soonOnly: true, loadSchedule: true, gap: 10)),
        const Padding(padding: side, child: TodayStrip()),
        const SizedBox(height: 18),
        const Padding(padding: EdgeInsets.symmetric(horizontal: 14), child: ShortcutRow()),
        if (AppLanguage.english)
          const Padding(padding: EdgeInsets.fromLTRB(18, 16, 18, 4), child: EnglishNote()),
        const SizedBox(height: 12),
        const FeaturedSights(),
        const SizedBox(height: 20),
        const Padding(padding: side, child: MyTripCard(dark: true)),
        const SizedBox(height: 12),
        Padding(padding: side, child: LinkCard([storiesRow(context), specialtyRow(context), assistantRow(context)])),
      ],
    );
  }
}
