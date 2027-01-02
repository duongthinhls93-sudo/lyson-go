import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../home/widgets/sea_outlook_card.dart';
import '../../../core/services/language.dart';
import '../../../core/data/contacts.dart';
import '../../../core/services/app_refresh.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pressable.dart';
import '../../booking/data/ferry_service.dart';
import '../../trip/data/departure.dart';
import '../../trip/widgets/reminder_sheet.dart';
import 'ferry_alerts.dart';
import 'port_info.dart';
import 'sea_status_banner.dart';
import 'suspended_day_notice.dart';
import 'trip_card.dart';

DateTime _vnNow() => DateTime.now().toUtc().add(const Duration(hours: 7));

String _iso(DateTime t) => t.toIso8601String().substring(0, 10);

/// Chuyến đã rời bến chưa, theo giờ Việt Nam dù máy đặt múi giờ nào.
bool hasDeparted(FerryTrip f, FerryDay day, DateTime vnNow) =>
    '${day.date} ${f.depart.padLeft(5, '0')}'.compareTo('${_iso(vnNow)} ${vnNow.toIso8601String().substring(11, 16)}') <= 0;

/// Ngày mở sẵn: hôm nay nếu còn chuyến, không thì ngày gần nhất có chuyến.
/// Có [to] thì chỉ xét chuyến tới đó.
int defaultDay(FerrySchedule s, DateTime vnNow, {String? to}) {
  final days = s.days, iso = _iso(vnNow), today = days.indexWhere((d) => d.date == iso);
  if (today >= 0 &&
      s.stopOn(iso, today: iso) == FerryStop.none &&
      days[today].ferries.any((f) => (to == null || f.to == to) && !hasDeparted(f, days[today], vnNow))) {
    return today;
  }
  final next = nextDayWithTrips(s, today, today: iso, to: to);
  return next >= 0 ? next : (today < 0 ? 0 : today);
}

/// Mục Lịch tàu trong tab Dịch vụ: chọn chiều, chọn ngày, danh sách chuyến.
class FerrySection extends StatefulWidget {
  final VoidCallback onFindStay;
  const FerrySection({super.key, required this.onFindStay});

  @override
  State<FerrySection> createState() => _FerrySectionState();
}

class _FerrySectionState extends State<FerrySection> {
  FerrySchedule? _schedule;

  @override
  void initState() {
    super.initState();
    _load();
    AppRefresh.instance.tick.addListener(_load);
  }

  @override
  void dispose() {
    AppRefresh.instance.tick.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final schedule = await FerryService.load();
    if (mounted) setState(() => _schedule = schedule);
  }

  @override
  Widget build(BuildContext context) {
    final s = _schedule;
    if (s == null) {
      return const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()));
    }
    return FerryScheduleView(schedule: s, onFindStay: widget.onFindStay);
  }
}

class FerryScheduleView extends StatefulWidget {
  final FerrySchedule schedule;
  final VoidCallback onFindStay;

  /// Giờ Việt Nam hiện tại, chỉ truyền vào khi kiểm thử.
  final DateTime? now;
  const FerryScheduleView({super.key, required this.schedule, required this.onFindStay, this.now});

  @override
  State<FerryScheduleView> createState() => _FerryScheduleViewState();
}

class _FerryScheduleViewState extends State<FerryScheduleView> {
  bool _toIsland = true;

  /// Ngày khách tự chọn; null thì app chọn ngày có chuyến gần nhất.
  String? _picked;
  final _tripKeys = <int, GlobalKey>{};

  DateTime get _now => widget.now ?? _vnNow();

  String get _to => _toIsland ? 'Lý Sơn' : 'Sa Kỳ';

  bool _forDirection(FerryTrip f) => f.to == _to;

  String _dayLabel(FerryDay day) {
    final dt = DateTime.tryParse(day.date);
    if (dt == null) return '';
    if (day.date == _iso(_now)) return say('Hôm nay', 'Today');
    if (day.date == _iso(_now.add(const Duration(days: 1)))) return say('Ngày mai', 'Tomorrow');
    if (AppLanguage.english) {
      return const ['', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][dt.weekday];
    }
    return const ['', 'Thứ Hai', 'Thứ Ba', 'Thứ Tư', 'Thứ Năm', 'Thứ Sáu', 'Thứ Bảy', 'Chủ nhật'][dt.weekday];
  }

  static String _dayMonth(String display) {
    final parts = display.split('/').map(int.tryParse).toList();
    if (!AppLanguage.english || parts.length < 2 || parts[0] == null || parts[1] == null) {
      return display.split('/').take(2).join('/');
    }
    return dayMonth(parts[0]!, parts[1]!);
  }

  bool _bookable(FerryTrip f, FerryDay day) => f.seats != 0 && !hasDeparted(f, day, _now);

  FerryStop _stop(FerryDay day) => widget.schedule.stopOn(day.date, today: _iso(_now));

  /// Chuyến còn chỗ tiếp theo cùng chiều: trong ngày trước, rồi các ngày sau.
  VoidCallback? _otherTrip(List<FerryDay> days, int dayIndex, List<FerryTrip> trips) {
    final i = trips.indexWhere((f) => _bookable(f, days[dayIndex]));
    if (i >= 0) {
      return () {
        final target = _tripKeys[i]?.currentContext;
        if (target != null) {
          final still = MediaQuery.disableAnimationsOf(context);
          Scrollable.ensureVisible(target,
              duration: still ? Duration.zero : const Duration(milliseconds: 300), alignment: 0.4, curve: Curves.easeOut);
        }
      };
    }
    for (final d in days.skip(dayIndex + 1)) {
      if (_stop(d) != FerryStop.stopped && d.ferries.any((f) => _forDirection(f) && _bookable(f, d))) return () => setState(() => _picked = d.date);
    }
    return null;
  }

  VoidCallback? _remind(FerryTrip f, FerryDay day) {
    // So trên cùng dạng giờ: bỏ dấu múi giờ, chỉ giữ giờ Việt Nam.
    final n = _now;
    final d = Departure.ofTrip(f, day.date, DateTime(n.year, n.month, n.day, n.hour, n.minute));
    return d == null ? null : () => showReminderSheet(context, d);
  }

  Future<void> _ask() async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await launchUrl(Uri.parse(PortInfo.zaloUrl), mode: LaunchMode.externalApplication);
    if (!ok) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(say('Không mở được Zalo. Gọi cảng Sa Kỳ: ${PortInfo.saKyPhoneLabel}',
              'Zalo could not be opened. Call Sa Kỳ port: ${PortInfo.saKyPhoneLabel}')),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.schedule;
    final days = s.days;
    final pickedIndex = days.indexWhere((d) => d.date == _picked);
    final index = pickedIndex >= 0 ? pickedIndex : defaultDay(s, _now, to: _to);
    final day = days.isEmpty ? null : days[index];
    final isToday = day?.date == _iso(_now);
    final alert = s.seaStatus.level != SeaLevel.ok;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _direction(),
        const SizedBox(height: 14),
        if (days.isNotEmpty) ...[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [for (var i = 0; i < days.length; i++) Expanded(child: _dayTab(days[i], i == index))],
            ),
          ),
          const SizedBox(height: 14),
        ],
        if (alert) ...[
          if (isToday || day == null)
            SeaStatusBanner(schedule: s, onFindStay: widget.onFindStay)
          else
            _alertStrip(s, unsure: _stop(day) == FerryStop.unsure),
          const SizedBox(height: 14),
        ],
        // Bấm tin đẩy "Có thể cấm tàu" là tới đây, nên thẻ phải thấy ngay. Cảng đã có thông báo thì nhường chỗ.
        if (!alert) const SeaOutlookCard(gap: EdgeInsets.only(bottom: 14)),
        ..._trips(days, index),
        if (alert) const SeaOutlookCard(gap: EdgeInsets.only(top: 14)),
        const SizedBox(height: 14),
        _source(s),
        const SizedBox(height: 24),
        PortInfoSection(schedule: s),
      ],
    );
  }

  Widget _direction() {
    final from = _toIsland ? 'Sa Kỳ' : 'Lý Sơn';
    final to = _toIsland ? 'Lý Sơn' : 'Sa Kỳ';
    Widget end(String label, String place, CrossAxisAlignment align) => Expanded(
          child: Column(
            crossAxisAlignment: align,
            children: [
              Text(label, style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
              const SizedBox(height: 4),
              Text(place, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600, letterSpacing: -0.3)),
            ],
          ),
        );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: _box(false),
      child: Row(
        children: [
          end(say('Khởi hành', 'From'), from, CrossAxisAlignment.start),
          Pressable(
            onTap: () => setState(() => _toIsland = !_toIsland),
            label: say('Đổi chiều, đang xem $from đi $to', 'Swap direction, now $from to $to'),
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(color: AppColors.tealLight, shape: BoxShape.circle),
              child: const Icon(LucideIcons.arrowLeftRight, size: 18, color: AppColors.teal),
            ),
          ),
          end(say('Điểm đến', 'To'), to, CrossAxisAlignment.end),
        ],
      ),
    );
  }

  static BoxDecoration _box(bool active) => BoxDecoration(
        color: active ? AppColors.teal : AppColors.surface,
        border: Border.all(color: active ? AppColors.teal : AppColors.border),
        borderRadius: BorderRadius.circular(15),
      );

  Widget _dayTab(FerryDay day, bool active) {
    final stop = _stop(day);
    return Pressable(
      onTap: () => setState(() => _picked = day.date),
      selected: active,
      label: switch (stop) {
        FerryStop.stopped => say('Không xuất tàu', 'No ferries'),
        FerryStop.unsure => say('Chưa chắc có tàu', 'Ferries not certain'),
        FerryStop.none => null,
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
        decoration: _box(active),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _dayLabel(day),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                color: active ? Colors.white : AppColors.muted,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              _dayMonth(day.display),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: active ? Colors.white : switch (stop) {
                        FerryStop.stopped => AppColors.redText,
                        FerryStop.unsure => AppColors.amber,
                        FerryStop.none => AppColors.text,
                      },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Đang xem ngày khác: vẫn nhắc thông báo của cảng, trong một dòng.
  Widget _alertStrip(FerrySchedule s, {bool unsure = false}) {
    final stopped = s.seaStatus.isSuspended;
    final accent = stopped ? AppColors.redText : AppColors.amber;
    return Pressable(
      onTap: () => showFerryAlerts(context, s, onFindStay: widget.onFindStay),
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        decoration: BoxDecoration(
          color: stopped ? AppColors.alertBg : AppColors.amberBg,
          border: Border.all(color: stopped ? AppColors.alertBorder : AppColors.amber.withValues(alpha: 0.25)),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Row(
          children: [
            Icon(LucideIcons.triangleAlert, size: 17, color: accent),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.seaStatus.title,
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: accent),
                  ),
                  if (unsure)
                    Text(
                      say('Ngày này chưa chắc có tàu, gọi cảng trước khi đi.', 'Ferries may not run on this day. Call the port first.'),
                      style: TextStyle(fontSize: 13, height: 1.45, color: accent),
                    ),
                ],
              ),
            ),
            Icon(LucideIcons.chevronRight, size: 17, color: accent),
          ],
        ),
      ),
    );
  }

  List<Widget> _trips(List<FerryDay> days, int index) {
    if (days.isEmpty) return [_empty(say('Chưa thể cập nhật lịch tàu', 'Could not refresh the ferry timetable'))];
    final day = days[index];
    if (_stop(day) == FerryStop.stopped) {
      final next = nextDayWithTrips(widget.schedule, index, today: _iso(_now), to: _to);
      final count = next < 0 ? 0 : days[next].ferries.where(_forDirection).length;
      return [
        SuspendedDayNotice(
          day: day,
          route: _toIsland ? 'Sa Kỳ – Lý Sơn' : 'Lý Sơn – Sa Kỳ',
          reason: widget.schedule.seaStatus.isSuspended ? widget.schedule.seaStatus.title : null,
          brief: widget.schedule.seaStatus.isSuspended && day.date == _iso(_now),
          nextLabel: next < 0 ? null : say('Xem ${_dayLabel(days[next]).toLowerCase()} ($count chuyến)',
                  'See ${_dayLabel(days[next])} ($count ${count == 1 ? 'trip' : 'trips'})'),
          onNext: next < 0 ? null : () => setState(() => _picked = days[next].date),
        ),
      ];
    }
    final trips = day.ferries.where(_forDirection).toList()..sort((a, b) => a.depart.padLeft(5, '0').compareTo(b.depart.padLeft(5, '0')));
    final way = _toIsland ? say('ra đảo', 'to the island') : say('về đất liền', 'to the mainland');
    if (trips.isEmpty) {
      final date = _dayMonth(day.display);
      return [_empty(say('Chưa có lịch chuyến $way cho ngày $date', 'Timetable $way not yet available for $date'))];
    }
    final other = _otherTrip(days, index, trips);
    return [
      Row(
        children: [
          Expanded(
            child: Text(
              say('${trips.length} chuyến $way', '${trips.length} ${trips.length == 1 ? 'ferry' : 'ferries'} $way'),
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600, letterSpacing: -0.3),
            ),
          ),
          Text(say(day.display, _dayMonth(day.display)), style: const TextStyle(fontSize: 13, color: AppColors.muted)),
        ],
      ),
      for (final (i, f) in trips.indexed)
        Padding(
          key: _tripKeys.putIfAbsent(i, GlobalKey.new),
          padding: const EdgeInsets.only(top: 12),
          child: TripCard(trip: f, departed: hasDeparted(f, day, _now), onAsk: _ask, onOther: other, onRemind: _remind(f, day)),
        ),
    ];
  }

  Widget _empty(String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Text(text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: AppColors.muted)),
      );

  Widget _source(FerrySchedule s) {
    final scraped = DateTime.tryParse(s.scrapedAt);
    var ago = '';
    if (scraped != null) {
      final d = DateTime.now().difference(scraped);
      ago = d.inMinutes < 60
          ? say('Cập nhật ${d.inMinutes} phút trước', 'Updated ${d.inMinutes} min ago')
          : d.inHours < 24
              ? say('Cập nhật ${d.inHours} giờ trước', 'Updated ${d.inHours} h ago')
              : say('Cập nhật ${d.inDays} ngày trước', 'Updated ${d.inDays} days ago');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 5,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          runSpacing: 4,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(LucideIcons.circleCheck, size: 16, color: AppColors.teal),
                const SizedBox(width: 7),
                Flexible(
                  child: Text(say('Nguồn Cảng Sa Kỳ', 'Source: Sa Kỳ port'),
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.teal)),
                ),
              ],
            ),
            Text(ago, style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
          ],
        ),
        Text(
          say('Cần kiểm tra lại với cảng Sa Kỳ trước khi đi.', 'Please check with Sa Kỳ port before you travel.'),
          style: const TextStyle(fontSize: 13, color: AppColors.muted),
        ),
        if (AppLanguage.english)
          const Text(
            'Zalo is the messaging app most people use in Vietnam. No Zalo? Call the port, numbers are below.',
            style: TextStyle(fontSize: 13, color: AppColors.muted),
          ),
      ],
    );
  }
}
