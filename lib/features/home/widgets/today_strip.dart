import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import '../../../core/services/app_refresh.dart';
import '../../../core/services/app_settings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/sun_times.dart';
import '../../../core/widgets/pressable.dart';
import '../data/weather_service.dart';
import 'weather_chip.dart';

/// Lý Sơn hôm nay: gió, sóng, giờ mặt trời mọc và lặn.
class TodayStrip extends StatefulWidget {
  /// Ngay trên đã có thẻ biển động thì không nhắc lại số sóng.
  final bool underSea;
  const TodayStrip({super.key, this.underSea = false});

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
    final told = widget.underSea && featureOn(AppFeature.forecast) && (w?.sea?.roughDays.isNotEmpty ?? false);
    final wave = told ? null : w?.waveHeight;
    final cells = [
      if (w != null) (LucideIcons.wind, say('Gió', 'Wind'), say('Cấp ${w.beaufort}', 'Force ${w.beaufort}')),
      if (wave != null) (LucideIcons.waves, say('Sóng', 'Waves'), '${say(wave.toStringAsFixed(1).replaceAll('.', ','), wave.toStringAsFixed(1))} m'),
      (LucideIcons.sunrise, say('Bình minh', 'Sunrise'), clock(sun.sunrise)),
      (LucideIcons.sunset, say('Hoàng hôn', 'Sunset'), clock(sun.sunset)),
    ];
    return Pressable(
      onTap: () => showWeatherSheet(context),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: AppCard.box,
        child: LayoutBuilder(builder: (context, box) {
          // Máy hẹp hoặc chữ to: hình nằm trên số, không chen nhau một hàng.
          final stacked = box.maxWidth / cells.length < MediaQuery.textScalerOf(context).scale(80);
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (icon, label, value) in cells)
                Expanded(
                  child: Column(
                    children: [
                      Flex(
                        direction: stacked ? Axis.vertical : Axis.horizontal,
                        mainAxisSize: MainAxisSize.min,
                        spacing: stacked ? 3 : 5,
                        children: [
                          Icon(icon, size: 17, color: AppColors.teal),
                          Text(value, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700)),
                        ],
                      ),
                      const SizedBox(height: 1),
                      Text(label,
                          textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                    ],
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }
}
