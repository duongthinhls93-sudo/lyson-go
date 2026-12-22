import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../booking/data/ferry_service.dart';

/// Hiện thay cho danh sách chuyến khi cảng thông báo không xuất tàu ngày đó.
class SuspendedDayNotice extends StatelessWidget {
  final FerryDay day;

  /// Đầu trang đã giải thích lý do: chỉ hiện một dòng ngắn.
  final bool brief;

  /// Nhãn và hành động chuyển sang ngày gần nhất có chuyến.
  final String? nextLabel;
  final VoidCallback? onNext;

  const SuspendedDayNotice({super.key, required this.day, this.brief = false, this.nextLabel, this.onNext});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            'Ngày ${day.display}: không xuất tàu',
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.redText),
          ),
          if (!brief) ...[
            const SizedBox(height: 4),
            Text(
              '${day.note ?? 'Theo thông báo của cảng Sa Kỳ'}. Cần kiểm tra lại với cảng Sa Kỳ trước khi đi.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, height: 1.45, color: AppColors.textSecondary),
            ),
          ],
          if (onNext != null) ...[
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onNext, child: Text(nextLabel ?? 'Xem ngày có chuyến')),
          ],
        ],
      ),
    );
  }
}

/// Ngày gần nhất sau [from] có chuyến theo lịch cảng, -1 nếu chưa có.
int nextDayWithTrips(List<FerryDay> days, int from) =>
    days.indexWhere((d) => !d.suspended && d.ferries.isNotEmpty, from + 1);
