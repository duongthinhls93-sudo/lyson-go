import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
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
int defaultDay(List<FerryDay> days, DateTime vnNow) {
  final today = days.indexWhere((d) => d.date == _iso(vnNow));
  if (today >= 0 && days[today].ferries.any((f) => !hasDeparted(f, days[today], vnNow))) return today;
  final next = nextDayWithTrips(days, today);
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

  bool _forDirection(FerryTrip f) => f.to == (_toIsland ? 'Lý Sơn' : 'Sa Kỳ');

  String _dayLabel(FerryDay day) {
    final dt = DateTime.tryParse(day.date);
    if (dt == null) return '';
    if (day.date == _iso(_now)) return 'Hôm nay';
    if (day.date == _iso(_now.add(const Duration(days: 1)))) return 'Ngày mai';
    return const ['', 'Thứ Hai', 'Thứ Ba', 'Thứ Tư', 'Thứ Năm', 'Thứ Sáu', 'Thứ Bảy', 'Chủ nhật'][dt.weekday];
  }

  static String _dayMonth(String display) => display.split('/').take(2).join('/');

  bool _bookable(FerryTrip f, FerryDay day) => f.seats != 0 && !hasDeparted(f, day, _now);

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
      if (d.ferries.any((f) => _forDirection(f) && _bookable(f, d))) return () => setState(() => _picked = d.date);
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
        const SnackBar(content: Text('Không mở được Zalo. Gọi cảng Sa Kỳ: ${PortInfo.saKyPhoneLabel}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.schedule;
    final days = s.days;
    final pickedIndex = days.indexWhere((d) => d.date == _picked);
    final index = pickedIndex >= 0 ? pickedIndex : defaultDay(days, _now);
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
            _alertStrip(s),
          const SizedBox(height: 14),
        ],
        ..._trips(days, index),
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
          end('Khởi hành', from, CrossAxisAlignment.start),
          Pressable(
            onTap: () => setState(() => _toIsland = !_toIsland),
            label: 'Đổi chiều, đang xem $from đi $to',
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(color: AppColors.tealLight, shape: BoxShape.circle),
              child: const Icon(LucideIcons.arrowLeftRight, size: 18, color: AppColors.teal),
            ),
          ),
          end('Điểm đến', to, CrossAxisAlignment.end),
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
    return Pressable(
      onTap: () => setState(() => _picked = day.date),
      selected: active,
      label: day.suspended ? 'Không xuất tàu' : null,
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
                color: active ? Colors.white : (day.suspended ? AppColors.redText : AppColors.text),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Đang xem ngày khác: vẫn nhắc hôm nay tàu ngừng, trong một dòng.
  Widget _alertStrip(FerrySchedule s) {
    return Pressable(
      onTap: () => showFerryAlerts(context, s, onFindStay: widget.onFindStay),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        decoration: BoxDecoration(
          color: AppColors.alertBg,
          border: Border.all(color: AppColors.alertBorder),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Row(
          children: [
            const Icon(LucideIcons.triangleAlert, size: 17, color: AppColors.redText),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                s.seaStatus.message,
                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.redText),
              ),
            ),
            const Icon(LucideIcons.chevronRight, size: 17, color: AppColors.redText),
          ],
        ),
      ),
    );
  }

  List<Widget> _trips(List<FerryDay> days, int index) {
    if (days.isEmpty) return [_empty('Chưa có dữ liệu lịch tàu')];
    final day = days[index];
    if (day.suspended) {
      final next = nextDayWithTrips(days, index);
      return [
        SuspendedDayNotice(
          day: day,
          brief: widget.schedule.seaStatus.isSuspended && day.date == _iso(_now),
          nextLabel: next < 0 ? null : 'Xem ${_dayLabel(days[next]).toLowerCase()} (${days[next].ferries.length} chuyến)',
          onNext: next < 0 ? null : () => setState(() => _picked = days[next].date),
        ),
      ];
    }
    final trips = day.ferries.where(_forDirection).toList()..sort((a, b) => a.depart.padLeft(5, '0').compareTo(b.depart.padLeft(5, '0')));
    final way = _toIsland ? 'ra đảo' : 'về đất liền';
    if (trips.isEmpty) return [_empty('Cảng chưa có lịch chuyến $way ngày ${_dayMonth(day.display)}')];
    final other = _otherTrip(days, index, trips);
    return [
      Row(
        children: [
          Expanded(
            child: Text(
              '${trips.length} chuyến $way',
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600, letterSpacing: -0.3),
            ),
          ),
          Text(day.display, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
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
          ? 'Cập nhật ${d.inMinutes} phút trước'
          : d.inHours < 24
              ? 'Cập nhật ${d.inHours} giờ trước'
              : 'Cập nhật ${d.inDays} ngày trước';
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
            const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons.circleCheck, size: 16, color: AppColors.teal),
                SizedBox(width: 7),
                Text('Nguồn Cảng Sa Kỳ', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.teal)),
              ],
            ),
            Text(ago, style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
          ],
        ),
        const Text(
          'Cần kiểm tra lại với cảng Sa Kỳ trước khi đi.',
          style: TextStyle(fontSize: 13, color: AppColors.muted),
        ),
      ],
    );
  }
}
