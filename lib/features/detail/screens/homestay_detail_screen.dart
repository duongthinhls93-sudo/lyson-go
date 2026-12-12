import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';

class HomestayDetailScreen extends StatefulWidget {
  final String id;
  const HomestayDetailScreen({super.key, required this.id});

  @override
  State<HomestayDetailScreen> createState() => _HomestayDetailScreenState();
}

class _HomestayDetailScreenState extends State<HomestayDetailScreen> {
  bool _booked = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Stack(
            children: [
              Container(
                height: 220,
                width: double.infinity,
                color: AppColors.placeholder,
                alignment: Alignment.bottomLeft,
                padding: const EdgeInsets.all(14),
                child: Text('Ảnh cơ sở', style: TextStyle(fontSize: 12, color: AppColors.tealDark)),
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
                const Text('Homestay mẫu 1', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('Gần cảng Bến Đình', style: TextStyle(fontSize: 14, color: AppColors.muted)),
                const SizedBox(height: 6),
                Text('View biển · Đón tại cảng', style: TextStyle(fontSize: 13, color: AppColors.teal, fontWeight: FontWeight.w500)),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(color: AppColors.greenBg, borderRadius: BorderRadius.circular(12)),
                  child: Text(
                    'Tàu hủy do thời tiết: đổi ngày miễn phí, không mất cọc.',
                    style: TextStyle(fontSize: 13, color: const Color(0xFF2B4A36), height: 1.5),
                  ),
                ),
                const SizedBox(height: 14),
                if (!_booked) ...[
                  _roomRow('Phòng đôi'),
                  const SizedBox(height: 10),
                  _roomRow('Phòng gia đình'),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: () => setState(() => _booked = true),
                    child: const Text('Đặt phòng'),
                  ),
                ],
                if (_booked)
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: AppColors.green, width: 2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Đã gửi yêu cầu đặt phòng', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.green)),
                        const SizedBox(height: 8),
                        Text(
                          'Chủ nhà sẽ xác nhận qua app và Zalo. Mã đặt phòng và QR nằm trong "Chuyến đi của tôi".',
                          style: TextStyle(fontSize: 14, color: AppColors.greenText, height: 1.5),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: () => context.go('/home'),
                          style: OutlinedButton.styleFrom(side: BorderSide(color: AppColors.green), foregroundColor: AppColors.green),
                          child: const Text('Về trang chủ'),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _roomRow(String name) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name, style: const TextStyle(fontSize: 15)),
          const Text.rich(TextSpan(children: [
            TextSpan(text: '[giá]', style: TextStyle(fontWeight: FontWeight.w700)),
            TextSpan(text: ' / đêm'),
          ])),
        ],
      ),
    );
  }
}
