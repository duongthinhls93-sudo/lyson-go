import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../home/widgets/sea_outlook_card.dart';
import '../../../core/services/app_refresh.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/line_tabs.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/section_title.dart';
import '../../account/widgets/kept_where.dart';
import '../../booking/data/ferry_service.dart';
import '../data/departure.dart';
import '../data/planner.dart';
import '../data/trip_fit.dart';
import '../data/trip_plan.dart';
import '../data/trip_status.dart';
import '../data/day_label.dart';
import 'chosen_places.dart';
import 'cost_card.dart';
import 'day_timeline.dart';
import 'departure_card.dart';
import 'trip_cover.dart';
import 'trip_fit_card.dart';

/// Toàn bộ chuyến đi của khách: thẻ ảnh, tình trạng tàu, lịch từng ngày, chi phí, ghi chú.
/// Dùng chung cho tab Chuyến đi và trang /trip. Chưa có chuyến nào thì là lời mời lập chuyến.
class TripView extends StatefulWidget {
  /// Chỉ truyền vào khi kiểm thử.
  final FerrySchedule? schedule;
  final DateTime Function() now;
  const TripView({super.key, this.schedule, this.now = vnNow});

  @override
  State<TripView> createState() => _TripViewState();
}

class _TripViewState extends State<TripView> {
  late FerrySchedule? _schedule = widget.schedule;
  final _note = TextEditingController(text: TripStore.instance.plan?.note);

  /// Tab đang mở. Null là để app chọn: đang đi thì mở đúng ngày hôm nay.
  int? _tab;

  /// Cuộn khung này ra khỏi màn hình hay sang tab Hành trình là Flutter bỏ nó đi, nên ngày đang xem
  /// phải cất riêng theo từng chuyến để quay lại vẫn đúng chỗ. Sang hôm sau thì mở theo ngày mới.
  Object get _tabKey => 'trip-tab-$_start-${isoDate(widget.now())}';

  void _open(int tab) {
    setState(() => _tab = tab);
    PageStorage.maybeOf(context)?.writeState(context, tab, identifier: _tabKey);
  }

  /// Ngày ra đảo của chuyến đang xem, để đổi sang chuyến khác thì mở lại từ đầu.
  String? _start = TripStore.instance.plan?.startIso;

  @override
  void initState() {
    super.initState();
    _tab = PageStorage.maybeOf(context)?.readState(context, identifier: _tabKey) as int?;
    TripStore.instance.addListener(_changed);
    if (widget.schedule == null) {
      _load();
      AppRefresh.instance.tick.addListener(_load);
    }
  }

  @override
  void dispose() {
    TripStore.instance.removeListener(_changed);
    AppRefresh.instance.tick.removeListener(_load);
    _note.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final s = await FerryService.load();
    if (mounted) setState(() => _schedule = s);
  }

  void _changed() {
    final plan = TripStore.instance.plan, note = plan?.note ?? '';
    // Ghi chú có thể vừa đổi ở trang khác, ví dụ nhận chuyến của nhóm.
    if (_note.text != note) _note.text = note;
    if (_start != plan?.startIso) {
      _start = plan?.startIso;
      _tab = null;
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final plan = TripStore.instance.plan;
    return plan == null ? const TripInvite() : _trip(plan);
  }

  Widget _trip(TripPlan plan) {
    final now = widget.now();
    final over = tripOver(plan, now), running = tripRunning(plan, now);
    final problem = over ? null : tripProblem(plan, _schedule, now);
    // Giờ tàu chưa khớp nhau thì chưa xếp lịch từng ngày, tránh khách làm theo.
    final schedule = scheduleFor(plan, _schedule, now), ready = schedule.isNotEmpty;
    final (chipIcon, chip) = over
        ? (LucideIcons.circleCheck, say('Đã đi xong', 'Finished'))
        : problem != null
            ? (LucideIcons.triangleAlert, say('Cần sửa', 'Needs a fix'))
            : running
                ? (LucideIcons.mapPin, say('Đang đi', 'On the trip'))
                : plan.out == null || plan.back == null
                    ? (LucideIcons.calendarDays, say('Bản nháp', 'Draft'))
                    : (LucideIcons.circleCheck, say('Đã chọn tàu', 'Ferries chosen'));
    // Tính bằng ngày UTC: máy của khách nước ngoài có thể đang đổi giờ mùa hè, ngày chỉ có 23 tiếng.
    final today = DateTime.utc(now.year, now.month, now.day)
        .difference(DateTime.utc(plan.start.year, plan.start.month, plan.start.day))
        .inDays;
    final tab = (_tab ?? (running ? today : 0)).clamp(0, schedule.length);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TripCover(
          icon: chipIcon,
          chip: chip,
          title: tripName(plan),
          text: tripSummary(plan),
          actionIcon: over ? LucideIcons.plus : LucideIcons.pencil,
          action: over ? say('Lập chuyến đi mới', 'Plan a new trip') : say('Sửa chuyến đi', 'Edit trip'),
          onAction: () => context.push('/trip/edit'),
        ),
        if (over) ...[
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => context.push('/trip/edit'),
            child: Text(say('Lập chuyến đi mới', 'Plan a new trip')),
          ),
        ] else ...[
          const SizedBox(height: 12),
          if (problem != null) ...[
            TripFitCard(
              plan: plan,
              schedule: _schedule,
              now: now,
              // Lấy bản mới nhất: khách có thể vừa gõ thêm ghi chú vé.
              onApply: (p) => TripStore.instance.save(p.withNote(TripStore.instance.plan!.note)),
            ),
            OutlinedButton.icon(
              onPressed: () => context.push('/trip/ferries'),
              icon: const Icon(LucideIcons.ship, size: 18),
              label: Text(say('Xem và đổi chuyến tàu', 'See and change ferries')),
            ),
          ] else
            FerryStatusCard(plan: plan, schedule: _schedule, now: now),
          const SizedBox(height: 10),
          DepartureCard(schedule: _schedule, now: widget.now, soonOnly: true, gap: 10),
          SeaOutlookCard(trip: (from: plan.startIso, to: plan.endIso), gap: const EdgeInsets.only(bottom: 10)),
        ],
        if (ready) ...[
          LineTabs(
            tabs: [
              for (var i = 1; i <= schedule.length; i++) say('Ngày $i', 'Day $i'),
              say('Chi phí', 'Costs'),
            ],
            index: tab,
            onChanged: _open,
          ),
          if (tab < schedule.length) ..._day(plan, tab, schedule[tab], problem) else ..._costs(plan),
        ] else ...[
          Text(
            say('Chọn đủ tàu đi và tàu về hợp giờ, app sẽ xếp lịch từng ngày cho bạn.',
                'Choose ferries that work together and the app will plan each day for you.'),
            style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 14),
          _send(problem),
          const SizedBox(height: 22),
          SectionTitle(say('Chi phí', 'Costs'), serif: true),
          ..._costs(plan),
        ],
        const SizedBox(height: 26),
        SectionTitle(say('Nơi bạn đã chọn', 'Places you chose'), serif: true),
        const SizedBox(height: 10),
        ChosenPlaces(plan),
        const SizedBox(height: 22),
        SectionTitle(say('Mã vé, ghi chú', 'Ticket codes and notes'), serif: true),
        const SizedBox(height: 10),
        TextField(
          controller: _note,
          minLines: 2,
          maxLines: 5,
          onChanged: (v) => TripStore.instance.save(TripStore.instance.plan!.withNote(v)),
          style: const TextStyle(fontSize: 15, height: 1.5),
          decoration: InputDecoration(
            hintText: say('Mã đặt vé, số phòng, số điện thoại chủ nhà', "Booking codes, room number, your host's phone"),
            hintStyle: const TextStyle(fontSize: 14, color: AppColors.muted),
          ),
        ),
        const SizedBox(height: 10),
        KeptWhere(say('Chuyến đi', 'Your trip')),
      ],
    );
  }

  List<Widget> _day(TripPlan plan, int day, List<PlanItem> items, TripProblem? problem) => [
        const SizedBox(height: 14),
        Text(
          dayLabel(DateTime(plan.start.year, plan.start.month, plan.start.day + day)),
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.muted),
        ),
        DayTimeline(
          items: items,
          onSkip: (a) => TripStore.instance.save(plan.withSkipped({...plan.skipped, a.id})),
        ),
        if (plan.skipped.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => TripStore.instance.save(plan.withSkipped(const {})),
              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(44, 44)),
              child: Text(say('Thêm lại ${plan.skipped.length} nơi đã bỏ',
                  'Put back ${plan.skipped.length} removed ${plan.skipped.length == 1 ? 'place' : 'places'}')),
            ),
          ),
        const SizedBox(height: 10),
        Text(
          say('Giờ tham quan do app xếp để tham khảo. Cần kiểm tra lại với cảng Sa Kỳ trước khi đi.',
              'Visit times are suggested by the app. Please check with Sa Kỳ port before you travel.'),
          style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted),
        ),
        const SizedBox(height: 12),
        _send(problem),
      ];

  Widget _send(TripProblem? problem) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedButton.icon(
            onPressed: problem != null ? null : () => context.push('/trip/share'),
            icon: const Icon(LucideIcons.qrCode, size: 18),
            label: Text(say('Gửi cho nhóm', 'Send to group')),
          ),
          if (problem != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                say('Sửa giờ tàu xong mới gửi được cho nhóm.', 'Fix the ferries first, then you can send the plan.'),
                style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted),
              ),
            ),
        ],
      );

  List<Widget> _costs(TripPlan plan) => [
        const SizedBox(height: 14),
        CostCard(plan: plan, ferryPrice: _anyPrice()),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => context.push('/trip/money'),
          icon: const Icon(LucideIcons.wallet, size: 18),
          label: Text(say('Chia tiền trong nhóm', 'Split costs in your group')),
        ),
      ];

  /// Giá vé đang có trong lịch cảng, để ước tính khi khách chưa chọn chuyến.
  String? _anyPrice() {
    for (final d in _schedule?.days ?? const <FerryDay>[]) {
      for (final f in d.ferries) {
        if (f.price.isNotEmpty) return f.price;
      }
    }
    return null;
  }
}

/// Lời mời lập chuyến, cùng kiểu thẻ ảnh với chuyến đã có.
class TripInvite extends StatelessWidget {
  const TripInvite({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: TripStore.instance,
        builder: (context, _) {
          final kept = TripStore.instance.placeIds.length;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TripCover(
                icon: LucideIcons.calendarPlus,
                chip: say('Chưa có chuyến', 'No trip yet'),
                title: say('Lập chuyến đi của bạn', 'Plan your trip'),
                text: kept > 0
                    ? say('Đang giữ $kept nơi bạn đã thêm. Lập chuyến để app xếp lịch.',
                        '$kept ${kept == 1 ? 'place' : 'places'} kept. Plan a trip and the app will use ${kept == 1 ? 'it' : 'them'}.')
                    : say('App xếp lịch theo giờ tàu, sở thích và tính chi phí',
                        'A plan around ferry times and your interests, with costs'),
                actionIcon: LucideIcons.arrowRight,
                action: say('Lập chuyến đi', 'Plan a trip'),
                onAction: () => context.push('/trip/edit'),
                wholeCard: true,
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => context.push('/trip/edit'),
                child: Text(say('Lập chuyến đi', 'Plan a trip')),
              ),
            ],
          );
        },
      );
}

/// Một dòng cho biết còn thiếu chuyến tàu nào, bấm vào để chọn hoặc đổi.
class FerryStatusCard extends StatelessWidget {
  final TripPlan plan;
  final FerrySchedule? schedule;
  final DateTime now;
  const FerryStatusCard({super.key, required this.plan, required this.schedule, required this.now});

  @override
  Widget build(BuildContext context) {
    final (state, bad) = tripStatus(plan, schedule, now);
    final legs = {for (final o in [true, false]) o: legState(plan, schedule, now, outbound: o)};
    final noOut = plan.out == null, noBack = plan.back == null, missing = noOut || noBack;
    final soldOut = legs.values.contains(LegState.soldOut);
    final calm = !bad && !missing && !soldOut;

    final String title, text;
    if (bad) {
      title = state;
      text = say('Xem từng chuyến và gọi cảng trước khi đi', 'See each ferry and call the port first');
    } else if (missing) {
      title = noOut && noBack
          ? say('Chưa chọn tàu đi và về', 'Ferries not chosen yet')
          : noOut
              ? say('Chưa chọn tàu đi', 'Ferry to the island not chosen')
              : say('Chưa chọn tàu về', 'Ferry back not chosen');
      // Cảng chưa đăng lịch những ngày này thì chưa có gì để chọn.
      final waiting = [if (noOut) legs[true], if (noBack) legs[false]].every((s) => s == LegState.notPosted);
      text = schedule != null && waiting
          ? say('Cảng chưa đăng lịch. App thường có lịch trước 2 ngày.', 'Not posted yet. The app usually has times 2 days ahead.')
          : say('Xem lịch để hoàn tất chuyến đi', 'See the times to complete your trip');
    } else if (soldOut) {
      title = say('Chuyến bạn chọn đã hết chỗ', 'A ferry you chose is sold out');
      text = say('Nếu bạn có vé rồi thì không sao', 'If you already have a ticket, you are fine');
    } else {
      title = state;
      text = say('Đi ${plan.out!.depart}, ${_day(plan.start)} · Về ${plan.back!.depart}, ${_day(plan.end)}',
          'Go ${plan.out!.depart}, ${_day(plan.start)} · Back ${plan.back!.depart}, ${_day(plan.end)}');
    }
    return Pressable(
      onTap: () => context.push('/trip/ferries'),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 13, 12, 13),
        decoration: BoxDecoration(
            color: calm ? AppColors.tealLight : AppColors.alertBg, borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            Icon(calm ? LucideIcons.ship : bad ? LucideIcons.triangleAlert : LucideIcons.calendarClock,
                size: 26, color: calm ? AppColors.teal : const Color(0xFFB4532A)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          fontSize: 15,
                          height: 1.35,
                          fontWeight: FontWeight.w700,
                          color: calm ? AppColors.tealDark : AppColors.peachTitle)),
                  const SizedBox(height: 1),
                  Text(text,
                      style: TextStyle(
                          fontSize: 13, height: 1.4, color: calm ? AppColors.textSecondary : AppColors.peachBody)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(LucideIcons.chevronRight, size: 20, color: calm ? AppColors.teal : AppColors.peachTitle),
          ],
        ),
      ),
    );
  }

  static String _day(DateTime d) => dayMonth(d.day, d.month);
}
