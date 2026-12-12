import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class TripCard extends StatelessWidget {
  const TripCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.dark,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'CHUYẾN ĐI CỦA TÔI',
            style: TextStyle(
              fontSize: 12,
              letterSpacing: 1,
              color: const Color(0xFFB9C4C1),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Chưa có chuyến đi',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            'Đặt tàu và phòng để bắt đầu',
            style: TextStyle(fontSize: 13, color: const Color(0xFFC9D2CF)),
          ),
        ],
      ),
    );
  }
}
