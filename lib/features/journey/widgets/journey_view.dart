import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/services/app_settings.dart';
import '../../../core/utils/bar_space.dart';
import '../../../core/services/app_refresh.dart';
import '../../../core/services/language.dart';
import '../../../core/widgets/link_card.dart';
import '../../around/widgets/around_card.dart';
import '../../booking/data/ferry_service.dart';
import '../../home/widgets/ferry_home_card.dart';
import '../../home/widgets/link_rows.dart';
import '../../home/widgets/today_strip.dart';
import '../../sights/widgets/featured_sights.dart';
import '../../trip/data/departure.dart' show vnNow;
import '../../trip/data/trip_plan.dart';
import '../../trip/widgets/departure_card.dart';
import '../../trip/widgets/my_trip_card.dart';
import '../data/trip_notes.dart';
import '../data/trip_stage.dart';
import 'checklist_card.dart';
import 'countdown_card.dart';
import 'diary_card.dart';
import 'island_cards.dart';
import 'journey_banner.dart';
import 'stage_strip.dart';

/// Tab Hành trình. Nội dung xếp theo chặng của chuyến đi, xem [TripStage].
class JourneyView extends StatefulWidget {
  /// Chỉ truyền vào khi kiểm thử.
  final DateTime Function() now;
  final FerrySchedule? schedule;
  const JourneyView({super.key, this.now = vnNow, this.schedule});

  @override
  State<JourneyView> createState() => _JourneyViewState();
}

class _JourneyViewState extends State<JourneyView> {
  FerrySchedule? _schedule;
  Timer? _minute;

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
    TripStageStore.instance.refresh();
    final s = widget.schedule ?? await FerryService.load();
    if (mounted) setState(() => _schedule = s);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([AppLanguage.changes, TripStore.instance, TripStageStore.instance]),
        // Các mục bên trong là const: đổi khoá để dựng lại hết khi đổi thứ tiếng.
        builder: (context, _) => KeyedSubtree(key: ValueKey(AppLanguage.english), child: Builder(builder: _page)),
      );

  Widget _page(BuildContext context) {
    final now = widget.now();
    final plan = TripStore.instance.plan;
    // Chuyến cũ đã đi xong: vẫn giữ lại, nhưng mời lập chuyến mới.
    final over = plan != null && daysUntil(plan.end, now) < 0;
    final stage = TripStageStore.instance.current(plan, now);
    Widget card(Widget child, {double gap = 12}) =>
        Padding(padding: EdgeInsets.fromLTRB(18, 0, 18, gap), child: child);

    return ListView(
      // Đổi chặng thì trang mới bắt đầu từ đầu.
      key: ValueKey(stage),
      padding: EdgeInsets.only(bottom: barSpace(context)),
      children: [
        card(JourneyBanner(stage: stage, plan: plan, now: now), gap: 10),
        card(StageStrip(stage: stage, now: now), gap: 10),
        ...switch (stage) {
          TripStage.explore => [
              card(const FerryHomeCard()),
              card(MyTripCard(invite: over, schedule: widget.schedule)),
              const FeaturedSights(),
              const SizedBox(height: 20),
              if (featureOn(AppFeature.assistant)) card(LinkCard([assistantRow(context)])),
            ],
          TripStage.planned => [
              card(plan == null || over
                  ? const MyTripCard(invite: true)
                  : CountdownCard(plan: plan, schedule: _schedule, now: now)),
              card(const FerryHomeCard()),
              card(ChecklistCard(title: say('Danh sách chuẩn bị', 'Packing list'), items: packingList(over ? null : plan))),
              if (featureOn(AppFeature.assistant)) card(LinkCard([assistantRow(context)])),
            ],
          TripStage.onIsland => [
              card(DepartureCard(soonOnly: true, schedule: _schedule, now: widget.now, gap: 12), gap: 0),
              card(TodayPlanCard(plan: plan, schedule: _schedule, now: now)),
              card(const TodayStrip()),
              card(const NearbyCard()),
              if (featureOn(AppFeature.around)) card(const AroundCard()),
              card(EatCard(now: now)),
              card(const FerryHomeCard(outbound: false)),
              card(LinkCard([storiesRow(context), if (featureOn(AppFeature.assistant)) assistantRow(context)])),
            ],
          TripStage.leaving => [
              card(DepartureCard(schedule: _schedule, now: widget.now, gap: 12), gap: 0),
              card(const FerryHomeCard(outbound: false)),
              card(ChecklistCard(title: say('Trước khi rời đảo', 'Before you leave'), items: leavingList(plan))),
              card(LinkCard([specialtyRow(context), if (featureOn(AppFeature.assistant)) assistantRow(context)])),
            ],
          TripStage.done => [
              card(DiaryCard(plan: plan)),
              card(const KeepsakeCard()),
              card(const MyTripCard(invite: true)),
              card(LinkCard([specialtyRow(context), if (featureOn(AppFeature.assistant)) assistantRow(context)])),
            ],
        },
      ],
    );
  }
}
