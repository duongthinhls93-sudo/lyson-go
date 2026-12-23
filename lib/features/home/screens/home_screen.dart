import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/app_refresh.dart';
import '../../../core/services/language.dart';
import '../../../core/widgets/section_title.dart';
import '../../booking/data/ferry_service.dart';
import '../../sights/data/sights.dart';
import '../../sights/widgets/sight_card.dart';
import '../data/home_stage.dart';
import '../data/trip_notes.dart';
import '../widgets/checklist_card.dart';
import '../widgets/countdown_card.dart';
import '../widgets/diary_card.dart';
import '../widgets/english_note.dart';
import '../widgets/ferry_home_card.dart';
import '../widgets/home_hero.dart';
import '../widgets/island_cards.dart';
import '../widgets/shortcut_row.dart';
import '../widgets/stage_strip.dart';
import '../widgets/today_strip.dart';
import '../../specialty/widgets/specialty_link.dart';
import '../../trip/data/departure.dart' show vnNow;
import '../../trip/data/trip_plan.dart';
import '../../trip/widgets/departure_card.dart';
import '../../listen/widgets/stories_link.dart';
import '../../trip/widgets/my_trip_card.dart';

/// Trang chủ. Nội dung xếp theo chặng của chuyến đi, xem [HomeStage].
class HomeScreen extends StatefulWidget {
  /// Chỉ truyền vào khi kiểm thử.
  final DateTime Function() now;
  final FerrySchedule? schedule;
  const HomeScreen({super.key, this.now = vnNow, this.schedule});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  FerrySchedule? _schedule;
  Timer? _minute;

  /// Hai điểm hiện trước, các điểm khác vuốt ngang để xem.
  static const _first = ['sight_tovo', 'sight_thoiloi'];

  static final _featured = [
    for (final id in _first) sightById(id)!,
    ...sights.where((s) => !_first.contains(s.id)),
  ];

  @override
  void initState() {
    super.initState();
    _refresh();
    AppRefresh.instance.tick.addListener(_refresh);
    // Tới giờ tàu, tới ngày về thì trang tự đổi, không cần mở lại app.
    _minute = Timer.periodic(const Duration(minutes: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _minute?.cancel();
    AppRefresh.instance.tick.removeListener(_refresh);
    super.dispose();
  }

  Future<void> _refresh() async {
    HomeStageStore.instance.refresh();
    final s = widget.schedule ?? await FerryService.load();
    if (mounted) setState(() => _schedule = s);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([AppLanguage.changes, TripStore.instance, HomeStageStore.instance]),
        // Các mục bên trong là const: đổi khoá để dựng lại hết khi đổi thứ tiếng.
        builder: (context, _) => KeyedSubtree(key: ValueKey(AppLanguage.english), child: Builder(builder: _page)),
      );

  /// Tiêu đề trên ảnh, có số ngày khi biết ngày đi.
  static String? _title(HomeStage stage, TripPlan? p, DateTime now) {
    if (p == null) return null;
    final to = daysUntil(p.start, now);
    if (stage == HomeStage.planned && to > 0) {
      return to == 1 ? say('Mai ra Lý Sơn', 'Lý Sơn tomorrow') : say('Còn $to ngày nữa', '$to days to go');
    }
    if (stage == HomeStage.onIsland && to <= 0 && -to < p.days) {
      return say('Ngày ${1 - to} ở Lý Sơn', 'Day ${1 - to} on Lý Sơn');
    }
    return null;
  }

  Widget _page(BuildContext context) {
    const side = EdgeInsets.symmetric(horizontal: 18);
    final now = widget.now();
    final plan = TripStore.instance.plan;
    // Chuyến cũ đã đi xong: vẫn giữ lại, nhưng mời lập chuyến mới.
    final over = plan != null && daysUntil(plan.end, now) < 0;
    final stage = HomeStageStore.instance.current(plan, now);
    Widget card(Widget child, {double gap = 12}) =>
        Padding(padding: EdgeInsets.fromLTRB(18, 0, 18, gap), child: child);

    const shortcuts = Padding(padding: EdgeInsets.fromLTRB(14, 6, 14, 18), child: ShortcutRow());
    final emergency = [if (AppLanguage.english) card(const EnglishNote())];
    final today = card(const TodayStrip());
    final stories = card(const StoriesLink());
    final gifts = card(const SpecialtyLink());

    return ListView(
      // Đổi chặng thì trang mới bắt đầu từ đầu.
      key: ValueKey(stage),
      padding: const EdgeInsets.only(bottom: 150),
      children: [
        HomeHero(stage: stage, title: _title(stage, plan, now)),
        const SizedBox(height: 10),
        Padding(padding: side, child: StageStrip(stage: stage, now: now)),
        const SizedBox(height: 10),
        ...switch (stage) {
          HomeStage.explore => [
              card(const FerryHomeCard()),
              card(MyTripCard(invite: over)),
              shortcuts,
              ...emergency,
              ..._places(context),
              today,
              stories,
              gifts,
            ],
          HomeStage.planned => [
              if (plan == null || over) card(const MyTripCard(invite: true)) else card(CountdownCard(plan: plan, schedule: _schedule, now: now)),
              card(const FerryHomeCard()),
              card(ChecklistCard(title: say('Danh sách chuẩn bị', 'Packing list'), items: packingList(over ? null : plan))),
              shortcuts,
              ...emergency,
              today,
              ..._places(context),
              stories,
            ],
          HomeStage.onIsland => [
              card(DepartureCard(soonOnly: true, schedule: _schedule, now: widget.now, gap: 12), gap: 0),
              card(TodayPlanCard(plan: plan, now: now)),
              today,
              card(const NearbyCard()),
              card(const EatCard()),
              shortcuts,
              ...emergency,
              ..._places(context),
              card(const FerryHomeCard(outbound: false)),
              stories,
              gifts,
            ],
          HomeStage.leaving => [
              card(DepartureCard(schedule: _schedule, now: widget.now, gap: 12), gap: 0),
              card(const FerryHomeCard(outbound: false)),
              card(ChecklistCard(title: say('Trước khi rời đảo', 'Before you leave'), items: leavingList(plan))),
              gifts,
              today,
              shortcuts,
              ...emergency,
              stories,
            ],
          HomeStage.done => [
              card(DiaryCard(plan: plan)),
              card(const KeepsakeCard()),
              card(const MyTripCard(invite: true)),
              gifts,
              stories,
              ..._places(context),
              shortcuts,
              ...emergency,
            ],
        },
      ],
    );
  }

  List<Widget> _places(BuildContext context) => [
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
        LayoutBuilder(builder: (_, box) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [for (final s in _featured) SightCard(sight: s, width: (box.maxWidth - 36 - 12) / 2)],
            ),
          );
        }),
        const SizedBox(height: 20),
      ];
}
