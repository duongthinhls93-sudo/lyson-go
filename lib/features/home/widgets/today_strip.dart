import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import '../../../core/services/app_refresh.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/sun_times.dart';
import '../../../core/widgets/pressable.dart';
import '../data/weather_service.dart';
import 'weather_chip.dart';

/// Lý Sơn hôm nay: gió, sóng, giờ mặt trời mọc và lặn.
class TodayStrip extends StatefulWidget {
  const TodayStrip({super.key});

  @override
  State<TodayStrip> createState() => _TodayStripState();
}

class _TodayStripState extends State<TodayStrip> {
  WeatherNow? _now;

  @override
  void initState() {
    super.initState();
    _load();
    AppRefresh.instance.tick.addListener(_load);
  }

  @override
  void dispose() {
    AppRefresh.instance.tick.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final result = await WeatherService.load();
    if (mounted) setState(() => _now = result.data ?? _now);
  }

  @override
  Widget build(BuildContext context) {
    final w = _now;
    final sun = sunTimes(DateTime.now().toUtc().add(const Duration(hours: 7)));
    final wave = w?.waveHeight;
    final cells = [
      if (w != null) (LucideIcons.wind, say('Gió', 'Wind'), say('Cấp ${w.beaufort}', 'Force ${w.beaufort}')),
      if (wave != null) (LucideIcons.waves, say('Sóng', 'Waves'), '${say(wave.toStringAsFixed(1).replaceAll('.', ','), wave.toStringAsFixed(1))} m'),
      (LucideIcons.sunrise, say('Mặt trời mọc', 'Sunrise'), clock(sun.sunrise)),
      (LucideIcons.sunset, say('Mặt trời lặn', 'Sunset'), clock(sun.sunset)),
    ];
    return Pressable(
      onTap: () => showWeatherSheet(context),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (icon, label, value) in cells)
              Expanded(
                child: Column(
                  children: [
                    Icon(icon, size: 18, color: AppColors.teal),
                    const SizedBox(height: 4),
                    Text(value,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                    Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
