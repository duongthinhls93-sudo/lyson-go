import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';

class TourDetailScreen extends StatelessWidget {
  final String id;
  const TourDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Stack(
            children: [
              Container(
                height: 200,
                width: double.infinity,
                color: AppColors.placeholder,
                alignment: Alignment.bottomLeft,
                padding: const EdgeInsets.all(14),
                child: Text('Ảnh tour', style: TextStyle(fontSize: 12, color: AppColors.tealDark)),
              ),
              Positioned(
                top: MediaQuery.of(context).padding.top + 8,
                left: 16,
                child: GestureDetector(
                  onTap: () => context.pop(),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
                    child: const Icon(Icons.arrow_back_ios_new, size: 18),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Tour Đảo Bé nửa ngày', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('Cano khứ hồi · lặn ngắm san hô · ăn trưa', style: TextStyle(fontSize: 14, color: AppColors.muted)),
                const SizedBox(height: 16),
                const Text('Lịch trình', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                ..._timeline.map((t) => _timelineItem(t)),
                const SizedBox(height: 16),
                _section('Bao gồm', ['Cano khứ hồi', 'Kính lặn, áo phao', 'Ăn trưa hải sản', 'Hướng dẫn viên']),
                const SizedBox(height: 12),
                _section('Không bao gồm', ['Thuê flycam', 'Đồ uống thêm']),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: AppColors.greenBg, borderRadius: BorderRadius.circular(12)),
                  child: Text(
                    'Hủy miễn phí trước 24 giờ. Biển động hủy tour: hoàn 100%.',
                    style: TextStyle(fontSize: 13, color: const Color(0xFF2B4A36), height: 1.5),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text.rich(TextSpan(children: [
                          TextSpan(text: '[giá]', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                          TextSpan(text: ' / người', style: TextStyle(fontSize: 14)),
                        ])),
                        const SizedBox(height: 2),
                        Text('Còn 8 chỗ', style: TextStyle(fontSize: 13, color: AppColors.green, fontWeight: FontWeight.w500)),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(140, 52),
                      ),
                      child: const Text('Đặt tour'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _timelineItem(_Timeline t) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 48, child: Text(t.time, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
          Container(
            width: 10,
            height: 10,
            margin: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(
              color: AppColors.teal,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(t.desc, style: const TextStyle(fontSize: 14, height: 1.4))),
        ],
      ),
    );
  }

  Widget _section(String title, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        ...items.map((i) => Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            children: [
              Icon(
                title == 'Bao gồm' ? Icons.check_circle_outline : Icons.remove_circle_outline,
                size: 16,
                color: title == 'Bao gồm' ? AppColors.green : AppColors.muted,
              ),
              const SizedBox(width: 8),
              Text(i, style: const TextStyle(fontSize: 14)),
            ],
          ),
        )),
      ],
    );
  }

  static const _timeline = [
    _Timeline('07:00', 'Tập trung tại cảng Bến Đình'),
    _Timeline('07:30', 'Cano ra Đảo Bé (20 phút)'),
    _Timeline('08:00', 'Lặn ngắm san hô, chụp ảnh dưới nước'),
    _Timeline('10:00', 'Tắm biển bãi cát trắng'),
    _Timeline('11:00', 'Ăn trưa hải sản trên Đảo Bé'),
    _Timeline('12:30', 'Cano về Đảo Lớn'),
  ];
}

class _Timeline {
  final String time, desc;
  const _Timeline(this.time, this.desc);
}
