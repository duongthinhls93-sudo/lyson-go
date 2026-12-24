import '../../../core/services/language.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/section_title.dart';

class IslandStats extends StatelessWidget {
  const IslandStats({super.key});

  @override
  Widget build(BuildContext context) {
    final stats = [
      ('10 km²', say('Diện tích', 'Area')),
      (say('25.600', '25,600'), say('Dân số (2024)', 'People (2024)')),
      // Đo theo đường trong app (OpenStreetMap), qua các chỗ sát bờ quanh Đảo Lớn.
      ('22 km', say('Vòng đảo (khoảng)', 'Around the island (about)')),
      (say('35 phút', '35 min'), say('Tàu nhanh', 'Fast ferry')),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(say('Lý Sơn trong con số', 'Lý Sơn in numbers')),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: AppShadows.soft,
          ),
          child: Column(
            children: [
              for (var i = 0; i < stats.length; i += 2)
                Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (value, label) in stats.skip(i).take(2))
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                value,
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.teal),
                              ),
                              Text(label, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
