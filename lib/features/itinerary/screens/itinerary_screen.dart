import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class ItineraryScreen extends StatefulWidget {
  const ItineraryScreen({super.key});

  @override
  State<ItineraryScreen> createState() => _ItineraryScreenState();
}

class _ItineraryScreenState extends State<ItineraryScreen> {
  int _day = 1;

  static const _days = {
    1: [
      _Stop('08:00', 'Tàu Sa Kỳ → Lý Sơn', 'Tàu 45 phút, có mặt tại cảng trước 1 giờ'),
      _Stop('09:00', 'Nhận xe máy, gửi đồ', 'Homestay đón tại cảng Bến Đình'),
      _Stop('10:00', 'Chùa Hang, Hang Câu', 'Đi sớm tránh nắng'),
      _Stop('12:00', 'Ăn trưa gỏi tỏi', 'Quán gần Chùa Hang'),
      _Stop('15:30', 'Đỉnh Thới Lới', 'Miệng núi lửa, view toàn đảo'),
      _Stop('17:30', 'Hoàng hôn ở Cổng Tò Vò', 'App nhắc trước 30 phút'),
    ],
    2: [
      _Stop('06:30', 'Cano ra Đảo Bé', 'Đặt trong tour Đảo Bé'),
      _Stop('07:30', 'Lặn ngắm san hô', 'Không chạm, không bẻ san hô'),
      _Stop('11:30', 'Ăn trưa hải sản', 'Quán có giá niêm yết'),
      _Stop('13:00', 'Mua tỏi, hành mang về', 'Hoặc đặt giao về nhà'),
      _Stop('15:00', 'Tàu Lý Sơn → Sa Kỳ', 'Kiểm tra lịch cảng trước ngày đi'),
    ],
  };

  @override
  Widget build(BuildContext context) {
    final stops = _days[_day]!;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
        children: [
          const Text('Lịch trình 2 ngày 1 đêm', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          Row(
            children: [
              _dayButton(1),
              const SizedBox(width: 8),
              _dayButton(2),
            ],
          ),
          const SizedBox(height: 14),
          ...stops.map((s) => _buildStop(s)),
          const SizedBox(height: 14),
          _buildAiHint(),
        ],
      ),
    );
  }

  Widget _dayButton(int day) {
    final active = _day == day;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _day = day),
        child: Container(
          height: 44,
          decoration: BoxDecoration(
            color: active ? AppColors.teal : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: active ? null : Border.all(color: AppColors.border),
          ),
          alignment: Alignment.center,
          child: Text(
            'Ngày $day',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: active ? Colors.white : AppColors.text,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStop(_Stop stop) {
    return IntrinsicHeight(
      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(stop.time, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(width: 14),
          Column(
            children: [
              const SizedBox(height: 16),
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: AppColors.teal,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              Expanded(
                child: Container(width: 2, color: const Color(0xFFC9D9DA)),
              ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(stop.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(stop.sub, style: TextStyle(fontSize: 13, color: AppColors.muted)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiHint() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.dark,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.auto_awesome, color: const Color(0xFF9FD3D8), size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Hỏi trợ lý: "Chiều mưa thì đi đâu?" – lịch tự đổi khi tàu hủy.',
              style: TextStyle(fontSize: 14, color: Colors.white, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stop {
  final String time, name, sub;
  const _Stop(this.time, this.name, this.sub);
}
