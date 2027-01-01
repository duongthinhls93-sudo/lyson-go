import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/brand_mark.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/wave_lines.dart';
import '../data/passport.dart';

/// Tấm Hộ chiếu Lý Sơn ở đầu tab Cá nhân: danh hiệu, số con dấu và vạch tiến độ.
class PassportCard extends StatelessWidget {
  const PassportCard({super.key});

  static const _seal = 92.0;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Passport.instance,
        builder: (context, _) {
          final count = Passport.instance.stamps.length, all = passportSights.length;
          final scale = MediaQuery.textScalerOf(context).scale(1);
          return Pressable(
            onTap: () => context.push('/passport'),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: ColoredBox(
                color: AppColors.passport,
                child: Stack(
                  children: [
                    const Positioned.fill(child: WaveLines()),
                    LayoutBuilder(
                      builder: (_, box) => Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            Expanded(child: _text(count, all)),
                            // Máy hẹp hoặc chữ phóng to thì nhường chỗ cho chữ.
                            if (box.maxWidth > 150 * scale + _seal + 50) ...[const SizedBox(width: 12), const _Seal()],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );

  Widget _text(int count, int all) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const BrandMark(height: 21, wave: AppColors.waveIdle),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  say('HỘ CHIẾU LÝ SƠN', 'LÝ SƠN PASSPORT'),
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.1, color: Color(0xFFF9E9D0)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(levelFor(count) ?? say('Bắt đầu khám phá', 'Start exploring'),
              style: AppTheme.display(24, color: Colors.white)),
          const SizedBox(height: 4),
          Text(say('$count trong $all con dấu', '$count of $all stamps'),
              style: const TextStyle(fontSize: 14, color: AppColors.onDark)),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: count / all,
              minHeight: 5,
              color: AppColors.sun,
              backgroundColor: const Color(0xFF436F70),
              semanticsLabel: say('Số con dấu đã có', 'Stamps collected'),
            ),
          ),
        ],
      );
}

/// Con dấu vành kép có hình thuyền.
class _Seal extends StatelessWidget {
  const _Seal();

  static const _gold = Color(0xFFD9BE86);

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Transform.rotate(
          angle: -0.1,
          child: Container(
            width: PassportCard._seal,
            height: PassportCard._seal,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: _gold, width: 1.5)),
            child: Container(
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: _gold)),
              child: const Icon(LucideIcons.sailboat, size: 40, color: AppColors.sunText),
            ),
          ),
        ),
      );
}
