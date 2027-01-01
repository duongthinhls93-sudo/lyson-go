import 'package:flutter/material.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../booking/data/ferry_service.dart';

/// Hiện thay cho danh sách chuyến khi cảng thông báo không xuất tàu ngày đó.
class SuspendedDayNotice extends StatelessWidget {
  final FerryDay day;

  /// Chiều khách đang xem, ví dụ "Sa Kỳ – Lý Sơn".
  final String route;

  /// Lý do khi chính ngày này không có ghi chú của cảng: tiêu đề bản tin đang hiện.
  final String? reason;

  /// Đầu trang đã giải thích lý do: chỉ hiện một dòng ngắn.
  final bool brief;

  /// Nhãn và hành động chuyển sang ngày gần nhất có chuyến.
  final String? nextLabel;
  final VoidCallback? onNext;

  const SuspendedDayNotice({super.key, required this.day, required this.route, this.reason, this.brief = false, this.nextLabel, this.onNext});

  String get _title {
    final d = DateTime.tryParse(day.date);
    return say('Tạm ngừng tàu chiều $route ngày ${day.display}',
        'Ferries suspended on $route${d == null ? '' : ' on ${dayMonth(d.day, d.month)}'}');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(16),
      decoration: AppCard.box,
      child: Column(
        children: [
          Text(
            _title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.redText),
          ),
          if (!brief) ...[
            const SizedBox(height: 4),
            Text(
              say('${day.note ?? reason ?? 'Theo thông báo của cảng Sa Kỳ'}. Cần kiểm tra lại với cảng Sa Kỳ trước khi đi.',
                  '${day.noteEn ?? reason ?? 'Sa Kỳ port says ferries are not running'}. Please check with Sa Kỳ port before you travel.'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, height: 1.45, color: AppColors.textSecondary),
            ),
          ],
          if (onNext != null) ...[
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onNext, child: Text(nextLabel ?? say('Xem ngày có chuyến', 'See the next day with ferries'))),
          ],
        ],
      ),
    );
  }
}

/// Ngày gần nhất sau [from] có chuyến theo lịch cảng, -1 nếu chưa có.
/// Có [to] ("Lý Sơn" hoặc "Sa Kỳ") thì chỉ tính chuyến tới đó: cảng có khi mới đăng một chiều.
int nextDayWithTrips(FerrySchedule s, int from, {required String today, String? to}) => s.days.indexWhere(
    (d) => s.stopOn(d.date, today: today) != FerryStop.stopped && d.ferries.any((f) => to == null || f.to == to),
    from + 1);
