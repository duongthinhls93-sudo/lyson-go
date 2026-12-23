import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/data/contacts.dart';
import '../../../core/services/app_refresh.dart';
import '../../../core/services/location_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../booking/data/ferry_service.dart';
import '../../map/data/map_focus.dart';
import '../data/departure.dart';
import '../data/trip_plan.dart';
import '../services/calendar_file.dart';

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
      _problem = here == null ? 'Chưa lấy được vị trí. Hãy bật định vị rồi thử lại.' : null;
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
    final day = switch (days) { 0 => 'hôm nay', 1 => 'ngày mai', _ => 'ngày ${d.boatAt.day}/${d.boatAt.month}' };
    final old = schedule?.oldSince(now);
    final body = TextStyle(fontSize: 14, height: 1.5, color: alert ? AppColors.redText : AppColors.textSecondary);
    const soft = TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted);

    final (title, line) = d.blocked
        ? (
            'Hỏi cảng trước khi ra',
            d.state == LegState.suspended
                ? 'Cảng báo không xuất tàu $day. Tàu về của bạn là chuyến ${d.leg.depart}.'
                : 'Chuyến ${d.leg.depart} $day của bạn không còn trong lịch cảng.'
          )
        : late
            ? ('Ra cảng ngay', 'Đã tới giờ có mặt ở cảng. Tàu chạy lúc ${d.leg.depart}, còn ${spell(d.boatAt.difference(now))}.')
            : (
                'Có mặt ở cảng lúc ${hm(d.portAt)}',
                'Tàu về chạy lúc ${d.leg.depart} $day.${today ? ' Còn ${spell(d.portAt.difference(now))} nữa tới giờ có mặt.' : ''}'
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
              Text(now.isBefore(leave) ? 'Nên đi lúc ${hm(leave)}' : 'Nên đi ngay bây giờ',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              Text('Từ chỗ bạn đi xe khoảng ${spell(Duration(minutes: (way!.travel!.inSeconds / 60).ceil()))}, dự phòng thêm $spareMinutes phút.',
                  style: soft),
            ],
            if (way?.where == Whereabouts.smallIsland)
              Text('Bạn đang ở Đảo Bé. Hãy hỏi giờ ca nô về Đảo Lớn để kịp giờ có mặt ở cảng.', style: body),
            if (way?.where == Whereabouts.offIsland)
              Text('Bạn chưa ở trên đảo nên app chưa tính được đường ra cảng.', style: body),
            if (_problem != null) Text(_problem!, style: body),
            const SizedBox(height: 6),
            Text(
              d.state == LegState.notPosted
                  ? 'App chưa so được chuyến này với lịch cảng. Cần kiểm tra lại với cảng Sa Kỳ.'
                  : old != null
                      ? 'Lịch tàu lấy lúc $old, có thể đã thay đổi. Cần kiểm tra lại với cảng Sa Kỳ.'
                      : 'Tính theo có mặt trước $portLeadMinutes phút. Cần kiểm tra lại với cảng Sa Kỳ.',
              style: soft,
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              if (d.blocked || late)
                _button(LucideIcons.phone, 'Gọi cảng Bến Đình', () => launchUrl(Uri.parse('tel:${PortInfo.benDinhPhone}'))),
              if (!d.blocked) ...[
                if (today && !late)
                  _button(LucideIcons.locateFixed, _locating ? 'Đang lấy vị trí' : way == null ? 'Tính giờ đi' : 'Tính lại',
                      _locating ? null : _locate),
                if (today)
                  _button(LucideIcons.navigation, 'Đường ra cảng', () {
                    MapFocus.pointId.value = portPointId;
                    context.go('/map');
                  }),
                if (!late) _button(LucideIcons.calendarPlus, 'Đặt chuông nhắc', () => _addToCalendar(context, d)),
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

  Future<void> _addToCalendar(BuildContext context, Departure d) => showModalBottomSheet<void>(
        useRootNavigator: true,
        context: context,
        backgroundColor: AppColors.surface,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (sheet) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Đặt chuông nhắc', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                const Text(
                  'Khi app đã đóng thì app không tự reo được. Hãy lưu giờ này vào lịch của điện thoại để máy nhắc bạn.',
                  style: TextStyle(fontSize: 14, height: 1.5, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 8),
                if (calendarFileSupported)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(LucideIcons.calendarPlus, color: AppColors.teal),
                    title: const Text('Lịch trên điện thoại', style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: const Text('Tải một file nhỏ, mở ra rồi bấm lưu. Dùng được khi mất mạng.'),
                    onTap: () {
                      openCalendarFile(calendarFile(d, createdUtc: DateTime.now().toUtc()), 'ra-cang-${isoDate(d.boatAt)}.ics');
                      Navigator.pop(sheet);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Đã tải file lịch. Mở file và bấm lưu để máy nhắc bạn.')),
                      );
                    },
                  ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(LucideIcons.externalLink, color: AppColors.teal),
                  title: const Text('Google Lịch', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Cần có mạng. Bấm Lưu trong Google Lịch.'),
                  onTap: () {
                    launchUrl(googleCalendarLink(d), mode: LaunchMode.externalApplication);
                    Navigator.pop(sheet);
                  },
                ),
                const SizedBox(height: 8),
                const Text(
                  'Lưu xong, hãy xem lại chuông nhắc đã bật chưa. Nếu bạn đổi tàu, xoá nhắc cũ rồi đặt lại.',
                  style: TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ),
      );
}
