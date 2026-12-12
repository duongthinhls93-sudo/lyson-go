import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';

class FoodDetailScreen extends StatelessWidget {
  final String id;
  const FoodDetailScreen({super.key, required this.id});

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
                child: Text('Ảnh quán', style: TextStyle(fontSize: 12, color: AppColors.tealDark)),
              ),
              Positioned(
                top: MediaQuery.of(context).padding.top + 8,
                left: 16,
                child: _backButton(context),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Quán hải sản mẫu', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('Gần cảng Bến Đình · Mở 10:00–21:00', style: TextStyle(fontSize: 14, color: AppColors.muted)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: AppColors.greenBg, borderRadius: BorderRadius.circular(8)),
                  child: Text('Giá minh bạch', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.green)),
                ),
                const SizedBox(height: 16),
                const Text('Thực đơn', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                _menuItem('Gỏi tỏi Lý Sơn', '80.000đ'),
                _menuItem('Hải sản tổng hợp', '350.000đ/kg'),
                _menuItem('Cơm chiên hải sản', '60.000đ'),
                _menuItem('Ốc hương xào bơ tỏi', '120.000đ'),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F5F5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.auto_awesome, color: AppColors.teal, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Tóm tắt review', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.teal)),
                            const SizedBox(height: 4),
                            Text(
                              'Khách khen gỏi tỏi tươi, hải sản giá đúng bảng. Chê hơi chờ lâu giờ cao điểm.',
                              style: TextStyle(fontSize: 13, color: AppColors.muted, height: 1.5),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(minimumSize: const Size(0, 48)),
                        child: const Text('Đặt bàn'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {},
                        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                        child: const Text('Chỉ đường'),
                      ),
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

  Widget _menuItem(String name, String price) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(color: AppColors.placeholder, borderRadius: BorderRadius.circular(8)),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600))),
            Text(price, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.teal)),
          ],
        ),
      ),
    );
  }

  Widget _backButton(BuildContext context) {
    return GestureDetector(
      onTap: () => context.pop(),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
        child: const Icon(Icons.arrow_back_ios_new, size: 18),
      ),
    );
  }
}
