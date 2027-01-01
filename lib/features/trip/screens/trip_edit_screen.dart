import '../../../core/services/language.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/money_field.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/unsaved_guard.dart';
import '../../booking/data/ferry_service.dart';
import '../../booking/data/places.dart';
import '../../booking/data/sample_places.dart';
import '../../ferry/widgets/suspended_day_notice.dart';
import '../data/departure.dart';
import '../data/trip_fit.dart';
import '../data/trip_plan.dart';
import '../widgets/trip_fit_card.dart';
import '../../../core/widgets/home_leading.dart';

const _weekdays = ['Thứ Hai', 'Thứ Ba', 'Thứ Tư', 'Thứ Năm', 'Thứ Sáu', 'Thứ Bảy', 'Chủ nhật'];

const _englishDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String dayLabel(DateTime d) => say('${_weekdays[d.weekday - 1]}, ${d.day}/${d.month}/${d.year}',
    '${_englishDays[d.weekday - 1]}, ${dayMonth(d.day, d.month)} ${d.year}');

DateTime vnToday() {
  final t = DateTime.now().toUtc().add(const Duration(hours: 7));
  return DateTime(t.year, t.month, t.day);
}

/// Nhập ngày đi, số người, sở thích để app xếp lịch.
class TripEditScreen extends StatefulWidget {
  /// Giá trị trợ lý điền sẵn: days, people, budget, interest, date (2027-01-05),
  /// stay (mã nơi ở, hoặc 'small' khi khách muốn ngủ ở Đảo Bé mà chưa chọn nơi).
  final Map<String, String> query;

  /// Lịch cảng và giờ hiện tại truyền sẵn, để thử.
  final FerrySchedule? schedule;
  final DateTime Function()? now;
  const TripEditScreen({super.key, this.query = const {}, this.schedule, this.now});

  @override
  State<TripEditScreen> createState() => _TripEditScreenState();
}

class _TripEditScreenState extends State<TripEditScreen> {
  final _old = TripStore.instance.plan;

  /// Chuyến cũ đã đi xong thì đây là lập chuyến mới, chỉ điền sẵn số người, sở thích, xe.
  late final bool _editing = _old != null && !TripStore.isOver(_old);
  late DateTime _start = _firstStart();
  late int _days = (int.tryParse(widget.query['days'] ?? '') ?? _old?.days ?? 2).clamp(1, TripPlan.maxDays);
  late int _people = (int.tryParse(widget.query['people'] ?? '') ?? _old?.people ?? 2).clamp(1, TripPlan.maxPeople);
  late final Set<Interest> _interests = {
    ...?_old?.interests,
    if (Interest.values.asNameMap()[widget.query['interest']] case final i?) i,
  };
  late Vehicle _vehicle = _old?.vehicle ?? Vehicle.motorbike;
  late final _budget = _money(int.tryParse(widget.query['budget'] ?? '') ?? _old?.budget);
  late final _food = _money(_old?.foodPerDay);
  late FerrySchedule? _schedule = widget.schedule;

  /// Nơi ở trên đảo khách đã nói với trợ lý. Rỗng khi mở trang này theo cách khác.
  late final List<Place> _stays = _staysAsked();
  late String? _stay = widget.query['stay'] == 'small' ? _stays.firstOrNull?.id : _stays.where((p) => p.id == widget.query['stay']).firstOrNull?.id;

  List<Place> _staysAsked() {
    final asked = widget.query['stay'];
    if (asked == null) return const [];
    final place = placeById(asked);
    if (place == null && asked != 'small') return const [];
    final small = place == null || placeOnSmallIsland(place);
    // Nơi có giá và số điện thoại đứng trước, để khách liên hệ được ngay.
    int rank(Place p) => (p.hasPrice ? 0 : 2) + (p.hasPhone ? 0 : 1);
    return [
      for (final p in allPlaces)
        if (p.category == 'stay' && p.availability != Availability.closed && placeOnSmallIsland(p) == small) p,
    ]..sort((a, b) => rank(a) != rank(b) ? rank(a) - rank(b) : a.name.compareTo(b.name));
  }

  DateTime get _now => (widget.now ?? vnNow)();
  DateTime get _today => DateTime(_now.year, _now.month, _now.day);

  @override
  void initState() {
    super.initState();
    _before;
    if (_schedule == null) _loadSchedule();
  }

  /// Mọi điều khách chọn và gõ ở trang này, để biết có gì đổi so với lúc mở trang.
  late final _before = _filled;
  String get _filled => [
        isoDate(_start), _days, _people, _vehicle.name, _stay, _budget.text, _food.text,
        for (final i in Interest.values) _interests.contains(i), //
      ].join('|');

  Future<void> _loadSchedule() async {
    final s = await FerryService.load();
    if (mounted) setState(() => _schedule = s);
  }

  /// Cảng báo không xuất tàu ngày đi hoặc ngày về đang chọn: nói ngay ở đây, khỏi lập xong mới biết.
  Widget? _noFerry() {
    final plan = TripPlan(start: _start, days: _days);
    final problem = tripProblem(plan, _schedule, _now);
    if (problem == null || !problem.suspended) {
      // Tàu đang ngừng mà cảng chưa chắc ngày chạy lại: vẫn cho lập, nhưng nói trước.
      final unsure = [true, false].any((o) => legState(plan, _schedule, _now, outbound: o) == LegState.unsure);
      return unsure
          ? _NoFerry(
              text: say('Tàu đang ngừng, cảng chưa chắc những ngày này có tàu.',
                  'Ferries have stopped and the port is not certain about these dates.'),
              next: null,
              onPick: (_) {},
            )
          : null;
    }
    final days = _schedule?.days ?? const <FerryDay>[];
    final next = problem == TripProblem.suspendedOut
        ? nextDayWithTrips(_schedule!, days.indexWhere((d) => d.date == plan.startIso), today: isoDate(_now), to: 'Lý Sơn')
        : -1;
    return _NoFerry(
      text: problemText(plan, problem),
      next: next < 0 ? null : DateTime.tryParse(days[next].date),
      onPick: (d) => setState(() => _start = DateTime(d.year, d.month, d.day)),
    );
  }

  /// Ngày đi cũ, kể cả khi khách đang ở giữa chuyến. Chưa có hoặc đã đi xong thì là ngày mai.
  DateTime _firstStart() {
    final today = _today;
    final asked = DateTime.tryParse(widget.query['date'] ?? '');
    if (asked != null && !asked.isBefore(today) && asked.difference(today).inDays < 365) return asked;
    return _editing ? _old!.start : DateTime(today.year, today.month, today.day + 1);
  }

  static TextEditingController _money(int? v) =>
      TextEditingController(text: v == null ? '' : const ThousandsFormatter().format('$v'));

  @override
  void dispose() {
    _budget.dispose();
    _food.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = _today;
    final picked = await showDatePicker(
      context: context,
      initialDate: _start,
      // Đang ở giữa chuyến thì ngày đi nằm trước hôm nay.
      firstDate: _start.isBefore(today) ? _start : today,
      lastDate: DateTime(today.year + 1, today.month, today.day),
      helpText: say('Chọn ngày ra đảo', 'Choose the day you go to the island'),
    );
    if (picked != null && mounted) setState(() => _start = picked);
  }

  void _save() {
    final draft = TripPlan(start: _start, days: _days);
    // Chuyến cũ đã đi xong thì chuyến mới không mang theo tàu, mã vé, nơi đã chọn và nơi đã bỏ.
    final old = _editing ? _old : null;
    // Đổi ngày thì chuyến tàu cũ không còn đúng, khách chọn lại.
    final keepOut = old != null && old.startIso == draft.startIso;
    final keepBack = old != null && old.endIso == draft.endIso;
    TripStore.instance.save(TripPlan(
      start: _start,
      days: _days,
      people: _people,
      interests: _interests,
      vehicle: _vehicle,
      budget: MoneyField.read(_budget),
      foodPerDay: MoneyField.read(_food),
      out: keepOut ? old.out : null,
      back: keepBack ? old.back : null,
      note: old?.note ?? '',
      skipped: old?.skipped ?? const {},
      places: {...?old?.places, if (_days > 1 && _stay != null) _stay!},
    ));
    // Sửa từ trang chuyến đi thì quay lại đó, còn lại mở trang chuyến đi.
    if (_old != null && context.canPop() && widget.query.isEmpty) {
      context.pop();
    } else {
      context.pushReplacement('/trip');
    }
  }

  @override
  Widget build(BuildContext context) => UnsavedGuard(
        fields: Listenable.merge([_budget, _food]),
        changed: () => _filled != _before,
        child: _page(context),
      );

  Widget _page(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          leading: homeLeading(context),
          title: Text(_editing ? say('Sửa chuyến đi', 'Edit trip') : say('Lập chuyến đi', 'Plan a trip'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          _Label(say('Ngày ra đảo', 'Day you go to the island')),
          Pressable(
            onTap: _pickDate,
            child: Container(
              constraints: const BoxConstraints(minHeight: 52),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: AppCard.box,
              child: Row(
                children: [
                  const Icon(LucideIcons.calendarDays, size: 20, color: AppColors.teal),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(dayLabel(_start), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  ),
                  Text(say('Đổi',
                      'Change'), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.teal)),
                ],
              ),
            ),
          ),
          if (_noFerry() case final notice?) notice,
          const SizedBox(height: 14),
          _Stepper(
            label: say('Số ngày', 'Days'),
            value: _days,
            text: _days == 1 ? say('Đi về trong ngày',
                'Day trip') : say('$_days ngày ${_days - 1} đêm',
                '$_days days, ${_days - 1} ${_days == 2 ? 'night' : 'nights'}'),
            max: TripPlan.maxDays,
            onChanged: (v) => setState(() => _days = v),
          ),
          const SizedBox(height: 10),
          _Stepper(
            label: say('Số người', 'People'),
            value: _people,
            text: say('$_people người', '$_people ${_people == 1 ? 'person' : 'people'}'),
            max: TripPlan.maxPeople,
            onChanged: (v) => setState(() => _people = v),
          ),
          if (_days > 1 && _stays.isNotEmpty) ...[
            _Label(
              placeOnSmallIsland(_stays.first) ? say('Chỗ ngủ trên Đảo Bé', 'Where to sleep on Đảo Bé') : say('Chỗ ngủ trên Đảo Lớn', 'Where to sleep on the main island'),
              hint: say('Để lịch tính đúng chặng đi lại. Chọn rồi vẫn đổi được, app chưa đặt phòng.', 'So the plan counts the right travel legs. You can change it later. This does not book a room.'),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final p in _stays)
                  ChoicePill(
                    label: p.shownName,
                    selected: _stay == p.id,
                    onTap: () => setState(() => _stay = _stay == p.id ? null : p.id),
                  ),
              ],
            ),
          ],
          _Label(say('Bạn thích gì?', 'What do you like?'), hint: say('Chọn một hoặc nhiều mục', 'Choose one or more')),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final i in Interest.values)
                ChoicePill(
                  label: i.title,
                  selected: _interests.contains(i),
                  onTap: () => setState(() => _interests.remove(i) || _interests.add(i)),
                ),
            ],
          ),
          _Label(say('Đi lại trên đảo', 'Getting around the island')),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final v in Vehicle.values)
                ChoicePill(label: v.title, selected: _vehicle == v, onTap: () => setState(() => _vehicle = v)),
            ],
          ),
          _Label(say('Ngân sách cả nhóm', 'Budget for the whole group'), hint: say('Không bắt buộc', 'Optional')),
          MoneyField(controller: _budget, hint: say('Ví dụ 4.000.000', 'e.g. 4,000,000')),
          _Label(say('Tiền ăn mỗi người mỗi ngày',
              'Food per person per day'), hint: say('Không bắt buộc. App chưa có giá trung bình nên bạn tự ước tính.',
              'Optional. The app has no average price yet, so please use your own estimate.')),
          MoneyField(controller: _food, hint: say('Nhập số tiền', 'Enter an amount')),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
          child: ElevatedButton(
              onPressed: _save,
              child: Text(_editing
                  ? say('Lưu và xếp lại lịch', 'Save and plan again')
                  : say('Xếp lịch cho tôi', 'Plan it for me'))),
        ),
      ),
    );
  }
}

/// Ngày đang chọn không có tàu, kèm nút đổi sang ngày gần nhất có chuyến ra đảo.
class _NoFerry extends StatelessWidget {
  final String text;
  final DateTime? next;
  final ValueChanged<DateTime> onPick;
  const _NoFerry({required this.text, required this.next, required this.onPick});

  @override
  Widget build(BuildContext context) => Semantics(
        liveRegion: true,
        child: Container(
          margin: const EdgeInsets.only(top: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.alertBg,
            border: Border.all(color: AppColors.alertBorder),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Icon(LucideIcons.triangleAlert, size: 19, color: AppColors.redText),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '$text ${say('Cần kiểm tra lại với cảng Sa Kỳ.', 'Please check with Sa Kỳ port.')}',
                      style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.redText),
                    ),
                  ),
                ],
              ),
              if (next case final d?) ...[
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => onPick(d),
                  child: Text(say('Đổi sang ngày ${dayMonth(d.day, d.month)}', 'Change to ${dayMonth(d.day, d.month)}')),
                ),
              ],
            ],
          ),
        ),
      );
}

class _Label extends StatelessWidget {
  final String text;
  final String? hint;
  const _Label(this.text, {this.hint});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            if (hint != null)
              Text(hint!, style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted)),
          ],
        ),
      );
}

class _Stepper extends StatelessWidget {
  final String label;
  final String text;
  final int value;
  final int max;
  final ValueChanged<int> onChanged;
  const _Stepper({
    required this.label,
    required this.text,
    required this.value,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
      decoration: AppCard.box,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          IconButton(
            tooltip: say('Bớt ${label.toLowerCase()}', 'Fewer ${label.toLowerCase()}'),
            onPressed: value > 1 ? () => onChanged(value - 1) : null,
            icon: const Icon(LucideIcons.circleMinus),
            color: AppColors.teal,
          ),
          IconButton(
            tooltip: say('Thêm ${label.toLowerCase()}', 'More ${label.toLowerCase()}'),
            onPressed: value < max ? () => onChanged(value + 1) : null,
            icon: const Icon(LucideIcons.circlePlus),
            color: AppColors.teal,
          ),
        ],
      ),
    );
  }
}
