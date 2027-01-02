import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import '../../../core/services/app_refresh.dart';
import '../../../core/data/contacts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/contact.dart';
import '../../../core/widgets/pressable.dart';
import '../../booking/data/ferry_service.dart';
import '../../booking/screens/booking_screen.dart';
import '../../ferry/widgets/suspended_day_notice.dart';
import 'card_icon.dart';

/// Trang chủ có hai chỗ dành cho tàu: ngay dưới ô tìm khi cảng báo ngừng hay đổi lịch, và bên dưới khi bình thường.
/// Mỗi lúc chỉ một chỗ hiện, để cùng một tin không lặp lại.
enum FerrySlot { any, alert, normal }

/// Cảng đang có điều phải báo cho khách: ngừng tàu hoặc đổi lịch.
bool ferryAlert(FerrySchedule s, DateTime vnNow) {
  final today = vnNow.toIso8601String().substring(0, 10);
  return !s.seaStatus.isOk || s.stopOn(today, today: today) == FerryStop.stopped;
}

/// Tình hình tàu hôm nay, gọn trong một thẻ. Bấm để xem lịch tàu.
class FerryHomeCard extends StatefulWidget {
  /// true: tàu ra đảo. false: tàu về đất liền.
  final bool outbound;
  final FerrySlot slot;

  /// Khoảng trống bên dưới, chỉ có khi thẻ hiện.
  final double gap;
  const FerryHomeCard({super.key, this.outbound = true, this.slot = FerrySlot.any, this.gap = 0});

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
  Widget build(BuildContext context) {
    final s = _schedule;
    final alert = s != null && ferryAlert(s, DateTime.now().toUtc().add(const Duration(hours: 7)));
    if (widget.slot == FerrySlot.alert && !alert || widget.slot == FerrySlot.normal && alert) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(bottom: widget.gap),
      child: FerryHomeCardView(schedule: s, outbound: widget.outbound, urgent: widget.slot == FerrySlot.alert),
    );
  }
}

class FerryHomeCardView extends StatelessWidget {
  final FerrySchedule? schedule;

  /// Giờ Việt Nam hiện tại, chỉ truyền vào khi kiểm thử.
  final DateTime? now;
  final bool outbound;

  /// Đứng đầu Trang chủ: nói thêm ngày, chiều nào, nguồn tin, và có nút gọi cảng.
  final bool urgent;
  const FerryHomeCardView({super.key, required this.schedule, this.now, this.outbound = true, this.urgent = false});

  DateTime get _vnNow => now ?? DateTime.now().toUtc().add(const Duration(hours: 7));

  /// "24/12/2026" thành "24/12" hoặc "24 Dec".
  static String _dayMonth(String display) {
    final m = RegExp(r'(\d{1,2})/(\d{1,2})').firstMatch(display);
    if (m == null || !AppLanguage.english) return m?.group(0) ?? display;
    return dayMonth(int.parse(m[1]!), int.parse(m[2]!));
  }

  /// "Ngày 28/12" hoặc "Từ 28/12 đến 30/12": những ngày liền nhau cảng báo không xuất tàu, tính từ hôm nay.
  String? _stoppedDays(FerrySchedule s) {
    final vn = _vnNow, today = vn.toIso8601String().substring(0, 10);
    DateTime at(int n) => DateTime.utc(vn.year, vn.month, vn.day + n);
    bool stopped(int n) => s.stopOn(at(n).toIso8601String().substring(0, 10), today: today) == FerryStop.stopped;
    var n = 0;
    while (n < 14 && stopped(n)) {
      n++;
    }
    if (n == 0) return null;
    final first = at(0), last = at(n - 1), from = dayMonth(first.day, first.month), to = dayMonth(last.day, last.month);
    return n == 1 ? say('ngày $from', 'on $from') : say('từ $from đến hết $to', 'from $from to $to');
  }

  /// Chiều tàu, ngày, và nơi lấy tin.
  List<String> _facts(FerrySchedule s) {
    final days = _stoppedDays(s);
    final at = s.seaStatus.updatedTime?.toUtc().add(const Duration(hours: 7));
    final time = at == null ? null : '${'${at.hour}'.padLeft(2, '0')}:${'${at.minute}'.padLeft(2, '0')}';
    return [
      days == null
          ? say('Tuyến Sa Kỳ – Lý Sơn', 'Sa Kỳ – Lý Sơn route')
          : say('Cả hai chiều Sa Kỳ – Lý Sơn, $days', 'Both ways between Sa Kỳ and Lý Sơn, $days'),
      time == null
          ? say('Nguồn: cảng Sa Kỳ', 'Source: Sa Kỳ port')
          : say('Nguồn: cảng Sa Kỳ, tin lúc $time ngày ${dayMonth(at!.day, at.month)}',
              'Source: Sa Kỳ port, $time on ${dayMonth(at.day, at.month)}'),
    ];
  }

  /// Tiêu đề và dòng bên phải.
  (String, String) _content(FerrySchedule s) {
    // Máy chưa tải được lịch lần nào, khác với cảng chưa đăng lịch.
    if (s.days.isEmpty && s.scrapedAt.isEmpty && s.seaStatus.isOk) {
      return (say('Chưa thể cập nhật lịch tàu', 'Could not refresh the ferry timetable'), say('Kiểm tra lại mạng', 'Check your connection'));
    }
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
                  ? say('Hôm nay chưa có lịch tàu ra đảo', 'Timetable to the island not yet available today')
                  : say('Hôm nay chưa có lịch tàu về', 'Timetable to the mainland not yet available today')
              : outbound
                  ? say('Hôm nay đã hết chuyến ra đảo', 'No more departures to the island today')
                  : say('Hôm nay đã hết chuyến về', 'No more departures to the mainland today')),
      nextText
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = schedule;
    if (s == null) {
      return Container(
        height: 94,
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
    // Đỏ khi tàu ngừng chạy, vàng khi chỉ cần lưu ý. Bình thường thì thẻ trắng, chỉ ô hình tàu màu xanh.
    final (Color accent, Color background, Color border) = switch (level) {
      SeaLevel.suspended => (AppColors.redText, AppColors.alertBg, AppColors.alertBorder),
      SeaLevel.warning => (AppColors.amber, AppColors.amberBg, AppColors.amber.withValues(alpha: 0.25)),
      SeaLevel.ok => (AppColors.text, AppColors.surface, AppColors.border),
    };
    void open() => BookingScreen.open(context, 'tau');
    if (urgent) return _urgent(context, s, title, right, accent, background, border, old: old, onOpen: open);
    // "Chuyến kế 15:00": giờ hoặc ngày đứng riêng, cỡ lớn. Câu dài hoặc không có số thì nằm dưới tiêu đề.
    final at = right.indexOf(RegExp(r'\d')), big = at > 0 && at <= 15;
    final route = outbound ? 'Sa Kỳ – Lý Sơn' : 'Lý Sơn – Sa Kỳ';
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(title, style: TextStyle(fontSize: 15, height: 1.3, fontWeight: FontWeight.w700, color: accent)),
        Text(big ? route : right, style: const TextStyle(fontSize: 13, height: 1.35, color: AppColors.textSecondary)),
      ],
    );
    Widget value({required bool end}) => Text.rich(
          TextSpan(
            text: '${right.substring(0, at).trim()}${end ? '\n' : ' '}',
            children: [
              TextSpan(
                text: right.substring(at),
                style: TextStyle(fontSize: 22, height: 1.2, fontWeight: FontWeight.w700, color: accent),
              ),
            ],
          ),
          textAlign: end ? TextAlign.end : TextAlign.start,
          style: const TextStyle(fontSize: 12.5, height: 1.3, color: AppColors.muted),
        );
    return Pressable(
      onTap: open,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 13, 12, 11),
        decoration: BoxDecoration(
          color: background,
          border: Border.all(color: border),
          borderRadius: BorderRadius.circular(16),
        ),
        child: LayoutBuilder(builder: (context, box) {
          // Máy hẹp hoặc chữ to: giờ tàu xuống dưới tiêu đề.
          final wide = box.maxWidth / (MediaQuery.textScalerOf(context).scale(14) / 14) >= 270;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CardIcon(
                    ok ? LucideIcons.ship : LucideIcons.triangleAlert,
                    color: ok ? AppColors.teal : accent,
                    background: ok ? AppColors.tealLight : Colors.white.withValues(alpha: 0.75),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: wide || !big
                        ? words
                        : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [words, value(end: false)]),
                  ),
                  if (wide && big) ...[const SizedBox(width: 8), value(end: true)],
                  const SizedBox(width: 4),
                  Icon(LucideIcons.chevronRight, size: 19, color: ok ? AppColors.muted : accent),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(old == null ? LucideIcons.info : LucideIcons.clock,
                        size: 14, color: old == null ? AppColors.muted : AppColors.amber),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      old == null
                          ? say('Cần kiểm tra lại với cảng', 'Please check with the port')
                          : say('Tin lúc $old. Cần kiểm tra lại với cảng', 'As of $old. Please check with the port'),
                      style: TextStyle(fontSize: 12.5, height: 1.4, color: old == null ? AppColors.muted : AppColors.amber),
                    ),
                  ),
                ],
              ),
            ],
          );
        }),
      ),
    );
  }

  static String _oldText(String old) => say('Chưa thể cập nhật lịch tàu. Tin lấy lúc $old, có thể đã thay đổi',
      'Could not refresh the ferry timetable. As of $old, may have changed');

  /// Thẻ cảnh báo ở đầu Trang chủ.
  Widget _urgent(BuildContext context, FerrySchedule s, String title, String right, Color accent, Color background, Color border,
      {required String? old, required VoidCallback onOpen}) {
    final button = OutlinedButton.styleFrom(
      foregroundColor: accent,
      iconColor: accent,
      side: BorderSide(color: accent.withValues(alpha: 0.6)),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      minimumSize: const Size(0, 48),
    );
    const line = TextStyle(fontSize: 14, height: 1.4, color: AppColors.text);
    final buttons = [
      OutlinedButton.icon(
        onPressed: onOpen,
        style: button,
        icon: const Icon(LucideIcons.ship, size: 18),
        label: Text(say('Xem lịch tàu', 'Ferry times')),
      ),
      OutlinedButton.icon(
        onPressed: () => callPhone(context, s.saKyPort?.phone ?? PortInfo.saKyPhone),
        style: button,
        icon: const Icon(LucideIcons.phone, size: 18),
        label: Text(say('Gọi cảng', 'Call port')),
      ),
    ];
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: background,
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Icon(LucideIcons.triangleAlert, size: 20, color: accent),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: accent)),
                    ),
                  ],
                ),
                Text(_facts(s).first, style: line),
                // Tiêu đề và dòng trên đã nói ngừng tới ngày nào thì không nhắc lại.
                if (!s.seaStatus.resumeIsAfter || _stoppedDays(s) == null)
                  Text(right, style: line.copyWith(fontWeight: FontWeight.w700)),
                Text('${_facts(s).last}. ${say('Cần kiểm tra lại với cảng.', 'Please check with the port.')}',
                    style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted)),
                if (old != null)
                  Text(_oldText(old), style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, box) => box.maxWidth / (MediaQuery.textScalerOf(context).scale(14) / 14) < 270
                ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 8, children: buttons)
                : Row(spacing: 10, children: [for (final b in buttons) Expanded(child: b)]),
          ),
        ],
      ),
    );
  }
}
