import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import '../../../core/services/app_refresh.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pressable.dart';
import '../../booking/data/ferry_service.dart';
import '../../booking/screens/booking_screen.dart';
import '../../ferry/widgets/suspended_day_notice.dart';

/// Tình hình tàu hôm nay, gọn trong một thẻ. Bấm để xem lịch tàu.
class FerryHomeCard extends StatefulWidget {
  /// true: tàu ra đảo. false: tàu về đất liền.
  final bool outbound;
  const FerryHomeCard({super.key, this.outbound = true});

  @override
  State<FerryHomeCard> createState() => _FerryHomeCardState();
}

class _FerryHomeCardState extends State<FerryHomeCard> {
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
  Widget build(BuildContext context) => FerryHomeCardView(schedule: _schedule, outbound: widget.outbound);
}

class FerryHomeCardView extends StatelessWidget {
  final FerrySchedule? schedule;

  /// Giờ Việt Nam hiện tại, chỉ truyền vào khi kiểm thử.
  final DateTime? now;
  final bool outbound;
  const FerryHomeCardView({super.key, required this.schedule, this.now, this.outbound = true});

  DateTime get _vnNow => now ?? DateTime.now().toUtc().add(const Duration(hours: 7));

  /// "24/12/2026" thành "24/12" hoặc "24 Dec".
  static String _dayMonth(String display) {
    final m = RegExp(r'(\d{1,2})/(\d{1,2})').firstMatch(display);
    if (m == null || !AppLanguage.english) return m?.group(0) ?? display;
    return dayMonth(int.parse(m[1]!), int.parse(m[2]!));
  }

  /// Tiêu đề và dòng bên phải.
  (String, String) _content(FerrySchedule s) {
    final status = s.seaStatus;
    final vn = _vnNow;
    final today = vn.toIso8601String().substring(0, 10);
    if (status.isSuspended) {
      final resume = status.resumeOn(today);
      if (resume == null) return (status.title, say('Chưa rõ ngày chạy lại', 'Restart date not known'));
      final d = DateTime.parse(resume.date), before = DateTime(d.year, d.month, d.day - 1);
      return (
        status.title,
        // "Sau ngày 24/12": hết ngày 24 vẫn chưa có tàu, ngày sau đó chưa chắc.
        status.resumeIsAfter
            ? say('Chưa có tàu đến hết ${before.day}/${before.month}', 'None until after ${dayMonth(before.day, before.month)}')
            : say('Dự kiến có tàu ${d.day}/${d.month}', 'Expected again ${dayMonth(d.day, d.month)}')
      );
    }
    final hm = vn.toIso8601String().substring(11, 16);
    final i = s.days.indexWhere((d) => d.date == today);
    final trips = i < 0
        ? const <String>[]
        : [
            for (final f in s.days[i].ferries)
              if (f.to == (outbound ? 'Lý Sơn' : 'Sa Kỳ')) f.depart.padLeft(5, '0')
          ];
    final left = trips.where((t) => t.compareTo(hm) > 0).toList()..sort();
    // Cảng có thông báo thì luôn hiện tiêu đề của thông báo, kể cả khi đã hết chuyến hôm nay.
    final notice = status.isOk ? null : status.title;
    final stopped = s.stopOn(today, today: today) == FerryStop.stopped;
    if (left.isNotEmpty && !stopped) {
      return (
        notice ??
            (s.oldSince(_vnNow) == null
                ? outbound
                    ? say('Hôm nay có tàu ra đảo', 'Ferries to the island today')
                    : say('Hôm nay có tàu về đất liền', 'Ferries to the mainland today')
                : say('Hôm nay có lịch tàu', 'Ferries scheduled today')),
        say('Chuyến kế ${left.first}', 'Next at ${left.first}')
      );
    }
    final next = nextDayWithTrips(s, i, today: today, to: outbound ? 'Lý Sơn' : 'Sa Kỳ');
    final nextText = next < 0
        ? say('Chưa có lịch ngày tới', 'No later times listed')
        : say('Có lịch ngày ${_dayMonth(s.days[next].display)}', 'Next listed ${_dayMonth(s.days[next].display)}');
    return (
      notice ??
          (stopped
              ? say('Hôm nay không xuất tàu', 'No ferries today')
              : trips.isEmpty
              ? outbound
                  ? say('Hôm nay chưa có lịch tàu ra đảo', 'No ferries out listed today')
                  : say('Hôm nay chưa có lịch tàu về', 'No ferries back listed today')
              : outbound
                  ? say('Hết chuyến ra đảo hôm nay', 'No more ferries out today')
                  : say('Hết chuyến về hôm nay', 'No more ferries back today')),
      nextText
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = schedule;
    if (s == null) {
      return Container(
        height: 98,
        alignment: Alignment.center,
        decoration: AppCard.box,
        child: Text(say('Đang tải tình hình tàu…', 'Loading ferry status…'),
            style: const TextStyle(fontSize: 14, color: AppColors.muted)),
      );
    }
    final (title, right) = _content(s);
    final today = _vnNow.toIso8601String().substring(0, 10);
    final level = s.stopOn(today, today: today) == FerryStop.stopped ? SeaLevel.suspended : s.seaStatus.level;
    final ok = level == SeaLevel.ok;
    final old = s.oldSince(_vnNow);
    // Đỏ khi tàu ngừng chạy, vàng khi chỉ cần lưu ý, xanh khi tàu chạy bình thường.
    final (Color accent, Color background, Color border) = switch (level) {
      SeaLevel.suspended => (AppColors.redText, AppColors.alertBg, AppColors.alertBorder),
      SeaLevel.warning => (AppColors.amber, AppColors.amberBg, AppColors.amber.withValues(alpha: 0.25)),
      SeaLevel.ok when old == null => (AppColors.greenDark, AppColors.greenBg, AppColors.green.withValues(alpha: 0.2)),
      SeaLevel.ok => (AppColors.text, AppColors.surface, AppColors.border),
    };
    const strong = TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.text);
    const soft = TextStyle(fontSize: 13, color: AppColors.muted);
    return Pressable(
      onTap: () => BookingScreen.open(context, 'tau'),
      child: Container(
        padding: const EdgeInsets.fromLTRB(15, 13, 13, 13),
        decoration: BoxDecoration(
          color: background,
          border: Border.all(color: border),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 5,
          children: [
            Row(
              children: [
                Icon(ok ? LucideIcons.ship : LucideIcons.triangleAlert, size: 19, color: accent),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: accent)),
                ),
                Icon(LucideIcons.chevronRight, size: 19, color: accent),
              ],
            ),
            _pair(Text(outbound ? 'Sa Kỳ – Lý Sơn' : 'Lý Sơn – Sa Kỳ', style: strong), _when(right, soft)),
            _pair(
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(say('Xem lịch tàu', 'See ferry times'),
                        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.teal)),
                  ),
                  const SizedBox(width: 5),
                  const Icon(LucideIcons.arrowRight, size: 15, color: AppColors.teal),
                ],
              ),
              Text(say('Cần kiểm tra lại với cảng', 'Please check with the port'), style: soft),
            ),
            if (old != null) Text(say('Tin lấy lúc $old, có thể đã thay đổi', 'As of $old, may have changed'), style: soft),
          ],
        ),
      ),
    );
  }

  /// "Chuyến kế 09:00": giờ hoặc ngày đậm lên để liếc là thấy.
  static Widget _when(String text, TextStyle style) {
    final at = text.indexOf(RegExp(r'\d'));
    return Text.rich(
      TextSpan(
        text: at < 0 ? text : text.substring(0, at),
        children: [
          if (at >= 0)
            TextSpan(
              text: text.substring(at),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.text),
            ),
        ],
      ),
      style: style,
    );
  }

  /// Hai đầu một hàng; máy hẹp hoặc chữ lớn thì tự xuống dòng.
  static Widget _pair(Widget a, Widget b) => SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          runSpacing: 2,
          children: [a, b],
        ),
      );
}
