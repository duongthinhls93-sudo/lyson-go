import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../booking/data/ferry_service.dart';

/// Hiện thay cho danh sách chuyến khi cảng thông báo không xuất tàu ngày đó.
class SuspendedDayNotice extends StatelessWidget {
  final FerryDay day;
  const SuspendedDayNotice({super.key, required this.day});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.redBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          const Icon(Icons.do_not_disturb_on_outlined, color: AppColors.red, size: 28),
          const SizedBox(height: 8),
          Text(
            'Ngày ${day.display}: không xuất tàu',
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.red),
          ),
          const SizedBox(height: 4),
          Text(
            '${day.note ?? 'Theo thông báo của cảng Sa Kỳ'}. Cần kiểm tra lại với cảng Sa Kỳ trước khi đi.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Color(0xFF6B3A26)),
          ),
        ],
      ),
    );
  }
}
