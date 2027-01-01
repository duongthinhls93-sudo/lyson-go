import '../../../core/services/language.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/utils/contact.dart';
import '../../../core/data/contacts.dart';
import '../../../core/services/app_refresh.dart';
import '../../../core/services/location_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../booking/data/ferry_service.dart';
import '../../map/data/map_focus.dart';
import '../data/departure.dart';
import '../data/trip_plan.dart';
import 'reminder_sheet.dart';

/// Nhắc giờ ra cảng cho chuyến tàu về, tự đếm lại mỗi phút khi app đang mở.
class DepartureCard extends StatefulWidget {
  /// Trang chủ chỉ hiện từ hôm trước ngày về.
  final bool soonOnly;

  /// Lịch tàu có sẵn. Để trống thì thẻ tự tải và tự làm mới.
  final FerrySchedule? schedule;
  final bool loadSchedule;

  /// Chỉ truyền vào khi kiểm thử.
  final DateTime Function() now;
  final Future<LatLng?> Function() locate;

  /// Khoảng trống bên dưới, chỉ có khi thẻ hiện.
  final double gap;

  const DepartureCard({
    super.key,
    this.soonOnly = false,
    this.schedule,
    this.loadSchedule = false,
    this.now = vnNow,
    this.locate = LocationService.getCurrentPosition,
    this.gap = 0,
  });

  @override
  State<DepartureCard> createState() => _DepartureCardState();
}

class _DepartureCardState extends State<DepartureCard> {
  FerrySchedule? _loaded;
  Timer? _minute;
  bool _locating = false;
  String? _problem;
  ({Whereabouts where, Duration? travel})? _way;

  @override
  void initState() {
    super.initState();
    _minute = Timer.periodic(const Duration(seconds: 30), (_) => setState(() {}));
    if (widget.loadSchedule) {
      _load();
      AppRefresh.instance.tick.addListener(_load);
    }
  }

  @override
  void dispose() {
    _minute?.cancel();
    AppRefresh.instance.tick.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final s = await FerryService.load();
    if (mounted) setState(() => _loaded = s);
  }

  Future<void> _locate() async {
    setState(() {
      _locating = true;
      _problem = null;
    });
    LatLng? here;
    try {
      here = await widget.locate();
    } catch (_) {
      // Hết giờ chờ GPS: báo như khi không lấy được vị trí.
    }
    if (!mounted) return;
    setState(() {
      _locating = false;
      _way = here == null ? null : wayToPort(here);
      _problem = here == null ? LocationService.problem : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: TripStore.instance,
      builder: (context, _) {
        final now = widget.now();
        final schedule = widget.schedule ?? _loaded;
        final d = departureOf(TripStore.instance.plan, schedule, now);
        if (d == null || (widget.soonOnly && d.daysFrom(now) > 1)) return const SizedBox.shrink();
        return Padding(padding: EdgeInsets.only(bottom: widget.gap), child: _card(context, d, now, schedule));
      },
    );
  }

  Widget _card(BuildContext context, Departure d, DateTime now, FerrySchedule? schedule) {
    final days = d.daysFrom(now);
    final today = days == 0;
    final late = !now.isBefore(d.portAt);
    final leave = _way?.travel == null ? null : d.leaveAt(_way!.travel!);
    final alert = d.blocked || late || (leave != null && !now.isBefore(leave));
    final day = switch (days) { 0 => say('hôm nay',
        'today'), 1 => say('ngày mai',
        'tomorrow'), _ => say('ngày ${d.boatAt.day}/${d.boatAt.month}',
        'on ${dayMonth(d.boatAt.day, d.boatAt.month)}') };
    final old = schedule?.oldSince(now);
    final body = TextStyle(fontSize: 14, height: 1.5, color: alert ? AppColors.redText : AppColors.textSecondary);
    const soft = TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted);

    final (title, line) = d.blocked
        ? (
            say('Hỏi cảng trước khi ra', 'Check with the port first'),
            d.state == LegState.suspended
                ? say('Cảng báo không xuất tàu $day. Tàu về của bạn là chuyến ${d.leg.depart}.',
                    'The port says no ferries are running $day. Your ferry back is at ${d.leg.depart}.')
                : say('Chuyến ${d.leg.depart} $day của bạn không còn trong lịch cảng.',
                    'Your ${d.leg.depart} ferry $day is no longer in the port schedule.')
          )
        : late
            ? (say('Ra cảng ngay',
                'Go to the port now'), say('Đã tới giờ có mặt ở cảng. Tàu chạy lúc ${d.leg.depart}, còn ${spell(d.boatAt.difference(now))}.',
                'It is time to be at the port. The ferry leaves at ${d.leg.depart}, in ${spell(d.boatAt.difference(now))}.'))
            : (
                say('Có mặt ở cảng lúc ${hm(d.portAt)}', 'Be at the port by ${hm(d.portAt)}'),
                say('Tàu về chạy lúc ${d.leg.depart} $day.${today ? ' Còn ${spell(d.portAt.difference(now))} nữa tới giờ có mặt.' : ''}',
                    'Your ferry back leaves at ${d.leg.depart} $day.${today ? ' ${spell(d.portAt.difference(now))} until you need to be there.' : ''}')
              );

    final way = _way;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: alert ? AppColors.alertBg : AppColors.surface,
        border: Border.all(color: alert ? AppColors.alertBorder : AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(alert ? LucideIcons.triangleAlert : LucideIcons.alarmClock,
                  size: 20, color: alert ? AppColors.redText : AppColors.teal),
              const SizedBox(width: 10),
              Expanded(child: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
            ],
          ),
          const SizedBox(height: 6),
          Text(line, style: body),
          if (!d.blocked) ...[
            if (leave != null && !late) ...[
              const SizedBox(height: 6),
              Text(now.isBefore(leave) ? say('Nên đi lúc ${hm(leave)}',
                  'Leave at ${hm(leave)}') : say('Nên đi ngay bây giờ',
                  'Leave now'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              Text(say('Từ chỗ bạn đi xe khoảng ${spell(Duration(minutes: (way!.travel!.inSeconds / 60).ceil()))}, dự phòng thêm $spareMinutes phút.',
                  'About ${spell(Duration(minutes: (way.travel!.inSeconds / 60).ceil()))} by road from where you are, plus $spareMinutes minutes to spare.'),
                  style: soft),
            ],
            if (way?.where == Whereabouts.smallIsland)
              Text(say('Bạn đang ở Đảo Bé. Hãy hỏi giờ ca nô về Đảo Lớn để kịp giờ có mặt ở cảng.',
                  'You are on Đảo Bé. Ask when the boats go back to the main island so you reach the port in time.'), style: body),
            if (way?.where == Whereabouts.offIsland)
              Text(say('Bạn chưa ở trên đảo nên app chưa tính được đường ra cảng.',
                  'You are not on the island yet, so the app cannot work out the way to the port.'), style: body),
            if (_problem != null) Text(_problem!, style: body),
            const SizedBox(height: 6),
            Text(
              d.state == LegState.unsure
                  ? say('Tàu đang ngừng, chuyến này có thể không chạy. Gọi cảng Sa Kỳ trước khi ra.',
                      'Ferries have stopped, so this one may not run. Call Sa Kỳ port before you go.')
                  : d.state == LegState.notPosted
                  ? say('App chưa so được chuyến này với lịch cảng. Cần kiểm tra lại với cảng Sa Kỳ.',
                      'The app could not compare this ferry with the port schedule. Please check with Sa Kỳ port.')
                  : old != null
                      ? say('Lịch tàu lấy lúc $old, có thể đã thay đổi. Cần kiểm tra lại với cảng Sa Kỳ.',
                          'Ferry times are from $old and may have changed. Please check with Sa Kỳ port.')
                      : say('Tính theo có mặt trước $portLeadMinutes phút. Cần kiểm tra lại với cảng Sa Kỳ.',
                          'Based on being there $portLeadMinutes minutes early. Please check with Sa Kỳ port.'),
              style: soft,
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              if (d.blocked || late)
                _button(LucideIcons.phone, say('Gọi cảng Bến Đình',
                    'Call Bến Đình port'), () => callPhone(context, PortInfo.benDinhPhone)),
              if (!d.blocked) ...[
                if (today && !late)
                  _button(LucideIcons.locateFixed, _locating ? say('Đang lấy vị trí',
                      'Finding your location') : way == null ? say('Tính giờ đi',
                      'When should I leave?') : say('Tính lại',
                      'Work it out again'),
                      _locating ? null : _locate),
                if (today)
                  _button(LucideIcons.navigation, say('Đường ra cảng', 'Way to the port'), () {
                    MapFocus.pointId.value = portPointId;
                    context.go('/map');
                  }),
                if (!late) _button(LucideIcons.calendarPlus, say('Đặt chuông nhắc',
                    'Set a reminder'), () => showReminderSheet(context, d)),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _button(IconData icon, String label, VoidCallback? onPressed) => OutlinedButton.icon(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44), padding: const EdgeInsets.symmetric(horizontal: 14)),
        icon: Icon(icon, size: 18),
        label: Text(label),
      );
}
