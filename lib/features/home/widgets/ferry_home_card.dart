import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/app_refresh.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pressable.dart';
import '../../booking/data/ferry_service.dart';
import '../../booking/screens/booking_screen.dart';
import '../../ferry/widgets/suspended_day_notice.dart';

/// Tình hình tàu hôm nay, gọn trong một thẻ. Bấm để xem lịch tàu.
class FerryHomeCard extends StatefulWidget {
  const FerryHomeCard({super.key});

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
  Widget build(BuildContext context) => FerryHomeCardView(schedule: _schedule);
}

class FerryHomeCardView extends StatelessWidget {
  final FerrySchedule? schedule;

  /// Giờ Việt Nam hiện tại, chỉ truyền vào khi kiểm thử.
  final DateTime? now;
  const FerryHomeCardView({super.key, required this.schedule, this.now});

  DateTime get _vnNow => now ?? DateTime.now().toUtc().add(const Duration(hours: 7));

  /// Giờ lấy lịch nếu đã quá 3 tiếng (thường do máy mất mạng), để khách không tưởng là tin mới.
  /// Từ lúc đó cảng có thể đã báo ngừng tàu.
  String? _oldSince(FerrySchedule s) {
    final at = DateTime.tryParse(s.scrapedAt)?.toUtc().add(const Duration(hours: 7));
    if (at == null || _vnNow.difference(at) < const Duration(hours: 3)) return null;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(at.hour)}:${two(at.minute)} ngày ${at.day}/${at.month}';
  }

  static String _dayMonth(String display) => display.split('/').take(2).join('/');

  /// Tiêu đề và dòng bên phải.
  (String, String) _content(FerrySchedule s) {
    final status = s.seaStatus;
    if (status.isSuspended) {
      final date = RegExp(r'\d{1,2}/\d{1,2}').firstMatch(status.resumeEstimate ?? '')?[0];
      return (status.message, date == null ? 'Chưa rõ ngày chạy lại' : 'Dự kiến có tàu $date');
    }
    final vn = _vnNow;
    final today = vn.toIso8601String().substring(0, 10);
    final hm = vn.toIso8601String().substring(11, 16);
    final i = s.days.indexWhere((d) => d.date == today);
    final trips = i < 0
        ? const <String>[]
        : [
            for (final f in s.days[i].ferries)
              if (f.to == 'Lý Sơn') f.depart.padLeft(5, '0')
          ];
    final left = trips.where((t) => t.compareTo(hm) > 0).toList()..sort();
    if (left.isNotEmpty) {
      return (
        !status.isOk
            ? status.message
            : _oldSince(s) == null
                ? 'Hôm nay có tàu ra đảo'
                : 'Hôm nay có lịch tàu',
        'Chuyến kế ${left.first}'
      );
    }
    final next = nextDayWithTrips(s.days, i);
    final nextText = next < 0 ? 'Chưa có lịch ngày tới' : 'Có lịch ngày ${_dayMonth(s.days[next].display)}';
    return (trips.isEmpty ? 'Hôm nay chưa có lịch tàu' : 'Hết chuyến ra đảo hôm nay', nextText);
  }

  @override
  Widget build(BuildContext context) {
    final s = schedule;
    if (s == null) {
      return Container(
        height: 98,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
        child: const Text('Đang tải tình hình tàu…', style: TextStyle(fontSize: 14, color: AppColors.muted)),
      );
    }
    final (title, right) = _content(s);
    final ok = s.seaStatus.level == SeaLevel.ok;
    final old = _oldSince(s);
    final accent = !ok ? AppColors.redText : (old == null ? AppColors.greenDark : AppColors.text);
    const strong = TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.text);
    const soft = TextStyle(fontSize: 13, color: AppColors.muted);
    return Pressable(
      onTap: () => BookingScreen.open(context, 'tau'),
      child: Container(
        padding: const EdgeInsets.fromLTRB(15, 13, 13, 13),
        decoration: BoxDecoration(
          color: !ok ? AppColors.alertBg : (old == null ? AppColors.greenBg : AppColors.surface),
          border: Border.all(
            color:
                !ok ? AppColors.alertBorder : (old == null ? AppColors.green.withValues(alpha: 0.2) : AppColors.border),
          ),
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
            _pair(const Text('Sa Kỳ → Lý Sơn', style: strong), Text(right, style: soft)),
            _pair(
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Xem lịch tàu',
                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.teal)),
                  SizedBox(width: 5),
                  Icon(LucideIcons.arrowRight, size: 15, color: AppColors.teal),
                ],
              ),
              const Text('Cần kiểm tra lại với cảng', style: soft),
            ),
            if (old != null) Text('Tin lấy lúc $old, có thể đã thay đổi', style: soft),
          ],
        ),
      ),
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
