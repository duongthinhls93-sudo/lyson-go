import 'package:flutter/material.dart';
import '../../../core/utils/bar_space.dart';
import '../../../core/services/language.dart';
import '../../../core/widgets/link_card.dart';
import '../../sights/widgets/featured_sights.dart';
import '../widgets/english_note.dart';
import '../widgets/ferry_home_card.dart';
import '../widgets/home_actions.dart';
import '../widgets/home_hero.dart';
import '../widgets/link_rows.dart';
import '../widgets/new_address_card.dart';
import '../widgets/shortcut_row.dart';
import '../widgets/sea_outlook_card.dart';
import '../widgets/today_strip.dart';
import '../../trip/widgets/departure_card.dart';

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
    final extra = HomeHero.sideRoom(context);
    return ListView(
      padding: EdgeInsets.only(bottom: barSpace(context)),
      children: [
        const HomeHero(),
        const SizedBox(height: 16),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: extra),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const NewAddressCard(),
              const Padding(padding: side, child: FerryHomeCard(slot: FerrySlot.alert, gap: 12)),
              const Padding(padding: side, child: HomeActions()),
              const SizedBox(height: 20),
              const Padding(padding: EdgeInsets.symmetric(horizontal: 14), child: ShortcutRow()),
              const SizedBox(height: 20),
              const Padding(padding: side, child: DepartureCard(soonOnly: true, loadSchedule: true, gap: 12)),
              const Padding(padding: side, child: FerryHomeCard(slot: FerrySlot.normal, gap: 12)),
              const Padding(padding: side, child: SeaOutlookCard(gap: EdgeInsets.only(bottom: 12), note: false)),
              const Padding(padding: side, child: TodayStrip(underSea: true)),
              if (AppLanguage.english)
                const Padding(padding: EdgeInsets.fromLTRB(18, 12, 18, 0), child: EnglishNote()),
              const SizedBox(height: 16),
              const FeaturedSights(),
              const SizedBox(height: 20),
              Padding(
                padding: side,
                child: LinkCard([storiesRow(context), if (panoramaRow(context) case final row?) row, specialtyRow(context)]),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
