import '../../../core/services/language.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/app_refresh.dart';
import '../../../core/theme/app_theme.dart';
import '../../account/widgets/kept_where.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/sun_times.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/section_title.dart';
import '../../booking/data/ferry_service.dart';
import '../../booking/screens/booking_screen.dart';
import '../data/departure.dart';
import '../data/planner.dart';
import '../data/trip_fit.dart';
import '../data/trip_plan.dart';
import '../widgets/chosen_places.dart';
import '../widgets/departure_card.dart';
import '../widgets/leg_card.dart';
import '../widgets/trip_fit_card.dart';
import 'trip_edit_screen.dart';
import '../../../core/widgets/home_leading.dart';

/// Chuyến đi của khách: tàu, lịch từng ngày, chi phí và ghi chú vé.
class TripScreen extends StatefulWidget {
  /// Chỉ truyền vào khi kiểm thử.
  final FerrySchedule? schedule;
  final String? today;
  final DateTime Function()? now;
  const TripScreen({super.key, this.schedule, this.today, this.now});

  @override
  State<TripScreen> createState() => _TripScreenState();
}

class _TripScreenState extends State<TripScreen> {
  FerrySchedule? _schedule;
  late final _note = TextEditingController(text: TripStore.instance.plan?.note);

  @override
  void initState() {
    super.initState();
    _schedule = widget.schedule;
    if (_schedule == null) {
      _load();
      AppRefresh.instance.tick.addListener(_load);
    }
  }

  @override
  void dispose() {
    AppRefresh.instance.tick.removeListener(_load);
    _note.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final s = await FerryService.load();
    if (mounted) setState(() => _schedule = s);
  }

  void _choose(FerryLeg? leg, {required bool outbound}) {
    var next = TripStore.instance.plan!.withLeg(outbound: outbound, leg: leg);
    if (outbound && next.back != null && !timesFit(next)) {
      next = next.withLegs(leg, null);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(say('Tàu về cũ không còn kịp giờ. Bạn chọn lại tàu về nhé.',
            'Your old ferry back no longer fits. Please choose another one.')),
      ));
    }
    TripStore.instance.save(next);
  }

  Future<void> _delete() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(say('Xoá chuyến đi?', 'Delete this trip?')),
        content: Text(say('Lịch, chuyến tàu đã chọn và ghi chú vé sẽ mất.',
            'The plan, your chosen ferries and your ticket notes will be lost.')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(say('Giữ lại', 'Keep'))),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            child: Text(say('Xoá', 'Delete')),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    TripStore.instance.clear();
    context.canPop() ? context.pop() : context.go('/itinerary');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: TripStore.instance,
      builder: (context, _) {
        final plan = TripStore.instance.plan;
        return Scaffold(
          appBar: AppBar(
            leading: homeLeading(context),
            title: Text(say('Chuyến đi của tôi', 'My trip')),
            actions: [
              if (plan != null) ...[
                IconButton(
                  tooltip: say('Sửa chuyến đi', 'Edit trip'),
                  onPressed: () => context.push('/trip/edit'),
                  icon: const Icon(LucideIcons.pencil, size: 20),
                ),
                IconButton(
                  tooltip: say('Xoá chuyến đi', 'Delete trip'),
                  onPressed: _delete,
                  icon: const Icon(LucideIcons.trash2, size: 20),
                ),
              ],
            ],
          ),
          body: plan == null ? _empty(context) : _body(plan),
        );
      },
    );
  }

  Widget _empty(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(say('Bạn chưa lập chuyến đi nào.',
                  'You have not planned a trip yet.'), style: TextStyle(fontSize: 15)),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: () => context.push('/trip/edit'), child: Text(say('Lập chuyến đi',
                  'Plan a trip'))),
            ],
          ),
        ),
      );

  Widget _body(TripPlan plan) {
    final today = widget.today ?? isoDate(vnToday());
    final now = (widget.now ?? vnNow)();
    final problem = tripProblem(plan, _schedule, now);
    // Giờ tàu chưa khớp nhau thì chưa xếp lịch từng ngày, tránh khách làm theo.
    final ready = canSchedule(plan) && problem != TripProblem.tooShort;
    final schedule = ready ? buildSchedule(plan) : const <List<PlanItem>>[];
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 32),
      children: [
        Text(
          [
            plan.days == 1 ? say('Đi về trong ngày',
                'Day trip') : say('${plan.days} ngày ${plan.nights} đêm',
                '${plan.days} days, ${plan.nights} ${plan.nights == 1 ? 'night' : 'nights'}'),
            say('${plan.people} người', '${plan.people} ${plan.people == 1 ? 'person' : 'people'}'),
            if (plan.interests.isNotEmpty) plan.interests.map((i) => i.title).join(', '),
          ].join(' · '),
          style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.muted),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final (icon, label, route) in [
              (LucideIcons.qrCode, say('Gửi cho nhóm', 'Send to group'), '/trip/share'),
              (LucideIcons.wallet, say('Chia tiền', 'Split costs'), '/trip/money'),
            ])
              OutlinedButton.icon(
                onPressed: route == '/trip/share' && problem != null ? null : () => context.push(route),
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                icon: Icon(icon, size: 18),
                label: Text(label),
              ),
          ],
        ),
        if (problem != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              say('Sửa giờ tàu xong mới gửi được cho nhóm.', 'Fix the ferries first, then you can send the plan.'),
              style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted),
            ),
          ),
        const SizedBox(height: 20),
        SectionTitle(say('Tàu', 'Ferries')),
        const SizedBox(height: 10),
        TripFitCard(
          plan: plan,
          schedule: _schedule,
          now: now,
          // Lấy bản mới nhất: khách có thể vừa gõ thêm ghi chú vé.
          onApply: (p) => TripStore.instance.save(p.withNote(TripStore.instance.plan!.note)),
        ),
        for (final outbound in [true, false]) ...[
          LegCard(
            plan: plan,
            outbound: outbound,
            schedule: _schedule,
            today: today,
            now: now,
            onChoose: (leg) => _choose(leg, outbound: outbound),
          ),
          const SizedBox(height: 10),
        ],
        DepartureCard(schedule: _schedule, now: widget.now ?? vnNow, gap: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => BookingScreen.open(context, 'tau'),
            style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(44, 44)),
            child: Text(say('Xem lịch tàu và hỏi vé', 'Ferry times and tickets')),
          ),
        ),
        const SizedBox(height: 10),
        SectionTitle(say('Nơi bạn đã chọn', 'Places you chose')),
        const SizedBox(height: 10),
        ChosenPlaces(plan),
        if (!ready)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              say('Chọn đủ tàu đi và tàu về hợp giờ, app sẽ xếp lịch từng ngày cho bạn.',
                  'Choose ferries that work together and the app will plan each day for you.'),
              style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.textSecondary),
            ),
          ),
        for (final (i, items) in schedule.indexed) ...[
          const SizedBox(height: 16),
          SectionTitle(say('Ngày ${i + 1}', 'Day ${i + 1}')),
          Text(
            dayLabel(DateTime(plan.start.year, plan.start.month, plan.start.day + i)),
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                for (final (k, item) in items.indexed) ...[
                  if (k > 0) const Divider(height: 1, color: AppColors.borderLight),
                  _ItemRow(
                    item: item,
                    onSkip: item.activity == null
                        ? null
                        : () => TripStore.instance.save(plan.withSkipped({...plan.skipped, item.activity!.id})),
                  ),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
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
        Text(
          say('Giờ tham quan do app xếp để tham khảo. Cần kiểm tra lại với cảng Sa Kỳ trước khi đi.',
              'Visit times are suggested by the app. Please check with Sa Kỳ port before you travel.'),
          style: TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted),
        ),
        const SizedBox(height: 22),
        SectionTitle(say('Chi phí cả nhóm', 'Cost for the group')),
        const SizedBox(height: 10),
        CostCard(plan: plan, ferryPrice: _anyPrice()),
        const SizedBox(height: 22),
        SectionTitle(say('Mã vé, ghi chú', 'Ticket codes and notes')),
        const SizedBox(height: 10),
        TextField(
          controller: _note,
          minLines: 2,
          maxLines: 5,
          onChanged: (v) => TripStore.instance.save(TripStore.instance.plan!.withNote(v)),
          style: const TextStyle(fontSize: 15, height: 1.5),
          decoration: InputDecoration(
            hintText: say('Mã đặt vé, số phòng, số điện thoại chủ nhà',
                "Booking codes, room number, your host's phone"),
            hintStyle: const TextStyle(fontSize: 14, color: AppColors.muted),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.border),
            ),
          ),
        ),
        const SizedBox(height: 10),
        KeptWhere(say('Chuyến đi', 'Your trip')),
      ],
    );
  }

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

class _ItemRow extends StatelessWidget {
  final PlanItem item;
  final VoidCallback? onSkip;
  const _ItemRow({required this.item, this.onSkip});

  @override
  Widget build(BuildContext context) {
    final sight = item.activity?.sightId;
    final text = Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.title,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: sight == null ? AppColors.text : AppColors.teal,
            ),
          ),
          if (item.note.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(item.note, style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted)),
          ],
        ],
      ),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 11),
          child: SizedBox(
            width: MediaQuery.textScalerOf(context).scale(54),
            child: Text(clock(item.start),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
          ),
        ),
        Expanded(
          child: sight == null ? text : Pressable(onTap: () => context.push('/sight/$sight'), child: text),
        ),
        if (onSkip != null)
          IconButton(
            tooltip: say('Bỏ ${item.title}', 'Remove ${item.title}'),
            onPressed: onSkip,
            icon: const Icon(LucideIcons.x, size: 17, color: AppColors.muted),
          )
        else
          const SizedBox(width: 10),
      ],
    );
  }
}

class CostCard extends StatelessWidget {
  final TripPlan plan;
  final String? ferryPrice;
  const CostCard({super.key, required this.plan, this.ferryPrice});

  @override
  Widget build(BuildContext context) {
    final lines = estimateCost(plan, ferryPrice: ferryPrice);
    final total = totalOf(lines);
    final missing = lines.where((l) => l.amount == null).map((l) => l.label.replaceFirstMapped(RegExp('^.'), (m) => m[0]!.toLowerCase())).toList();
    final budget = plan.budget;
    final n = plan.people;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final l in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                        Text(l.detail, style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l.amount == null ? say('Chưa tính', 'Not included') : vndRange(l.amount!.low, l.amount!.high),
                      textAlign: TextAlign.right,
                      style: TextStyle(fontSize: 14, color: l.amount == null ? AppColors.muted : AppColors.text),
                    ),
                  ),
                ],
              ),
            ),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 12),
          Text(say('Tổng dự tính', 'Estimated total'), style: TextStyle(fontSize: 13, color: AppColors.muted)),
          Text(vndRange(total.low, total.high), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          if (n > 1)
            Text(say('Mỗi người ${vndRange(total.low ~/ n, total.high ~/ n)}',
                '${vndRange(total.low ~/ n, total.high ~/ n)} per person'),
                style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.textSecondary)),
          if (missing.isNotEmpty)
            Text(say('Chưa gồm ${missing.join(', ')}.', 'Not included yet: ${missing.join(', ')}.'),
                style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.textSecondary)),
          if (budget != null) ...[
            const SizedBox(height: 10),
            BudgetNote(
              budget: budget,
              low: total.low, high: total.high, missing: missing,
              onAddFood: plan.foodPerDay == null ? () => context.push('/trip/edit') : null,
            ),
          ],
          const SizedBox(height: 10),
          Text(
            say('Tính từ giá trong app, để tham khảo. Nên gọi hỏi lại trước khi đặt.',
                'Based on prices in the app, as a guide only. Call to check before you book.'),
            style: TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

enum BudgetState { within, unknown, over }

/// So tổng dự tính với ngân sách. Còn khoản chưa có giá thì chưa kết luận là đủ tiền,
/// nhưng các khoản đã biết mà vượt rồi thì chắc chắn vượt.
BudgetState budgetState({required int budget, required int low, required int high, required bool complete}) => low > budget
    ? BudgetState.over
    : complete && high <= budget
        ? BudgetState.within
        : BudgetState.unknown;

class BudgetNote extends StatelessWidget {
  final int budget;
  final int low;
  final int high;

  /// Các khoản chưa có số tiền, viết thường.
  final List<String> missing;

  /// Mở chỗ nhập tiền ăn, khi khoản này còn thiếu.
  final VoidCallback? onAddFood;
  const BudgetNote({
    super.key,
    required this.budget,
    required this.low,
    required this.high,
    required this.missing,
    this.onAddFood,
  });

  @override
  Widget build(BuildContext context) {
    final names = missing.join(', ');
    final (icon, background, color, title, text) =
        switch (budgetState(budget: budget, low: low, high: high, complete: missing.isEmpty)) {
      BudgetState.within => (
          LucideIcons.circleCheck,
          AppColors.greenBg,
          AppColors.greenDark,
          say('Trong ngân sách', 'Within budget'),
          say('Đã tính đủ các khoản ở trên. Còn khoảng ${vnd(budget - high)} so với ngân sách ${vnd(budget)}.',
              'Every cost above is included. About ${vnd(budget - high)} left of your ${vnd(budget)} budget.'),
        ),
      BudgetState.over => (
          LucideIcons.circleX,
          AppColors.redBg,
          AppColors.redText,
          say('Vượt ngân sách', 'Over budget'),
          say('Cao hơn ngân sách ${vnd(budget)} ít nhất ${vnd(low - budget)}${missing.isEmpty ? '' : ', chưa kể $names'}.',
              'At least ${vnd(low - budget)} over your ${vnd(budget)} budget${missing.isEmpty ? '' : ', not counting $names'}.'),
        ),
      BudgetState.unknown => (
          LucideIcons.circleQuestionMark,
          AppColors.goldBg,
          AppColors.gold,
          say('Chưa đủ dữ liệu để kết luận', 'Not enough information yet'),
          missing.isEmpty
              ? say('Tổng có thể thấp hoặc cao hơn ngân sách ${vnd(budget)}, tuỳ mức giá bạn chọn. Gọi hỏi giá để biết chắc.',
                  'The total may be under or over your ${vnd(budget)} budget, depending on the prices you choose. Call to confirm prices.')
              : say('Ngân sách ${vnd(budget)}, nhưng còn thiếu tiền $names. Bổ sung khoản này rồi mới biết đủ hay không.',
                  'Your budget is ${vnd(budget)}, but the cost of $names is missing. Add it to see if the budget is enough.'),
        ),
    };
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 14, height: 1.4, fontWeight: FontWeight.w700, color: color)),
                Text(text, style: TextStyle(fontSize: 13, height: 1.5, color: color)),
                if (onAddFood case final add?)
                  TextButton(
                    onPressed: add,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(44, 44),
                      foregroundColor: color,
                    ),
                    child: Text(
                      say('Nhập tiền ăn', 'Enter food cost'),
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w700, decoration: TextDecoration.underline),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
