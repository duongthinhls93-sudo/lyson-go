import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/section_title.dart';

class IslandStats extends StatelessWidget {
  const IslandStats({super.key});

  @override
  Widget build(BuildContext context) {
    const stats = [
      ('10 km²', 'Diện tích'),
      ('25.600', 'Dân số (2024)'),
      ('24 km', 'Vòng đảo (khoảng)'),
      ('35 phút', 'Tàu nhanh'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Lý Sơn trong con số'),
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
