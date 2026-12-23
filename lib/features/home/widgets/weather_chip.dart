import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import '../../../core/services/app_refresh.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pressable.dart';
import '../data/weather_service.dart';
import 'weather_card.dart';

void showWeatherSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.ground,
    showDragHandle: true,
    isScrollControlled: true,
    useRootNavigator: true,
    builder: (_) => const SafeArea(
      child: SingleChildScrollView(padding: EdgeInsets.fromLTRB(18, 0, 18, 24), child: WeatherCard()),
    ),
  );
}

/// Nhiệt độ hiện tại. Bấm để xem gió, sóng và lời khuyên.
class WeatherChip extends StatefulWidget {
  const WeatherChip({super.key});

  @override
  State<WeatherChip> createState() => _WeatherChipState();
}

class _WeatherChipState extends State<WeatherChip> {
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
    if (mounted && result.data != null) setState(() => _now = result.data);
  }

  @override
  Widget build(BuildContext context) {
    final w = _now;
    final text = w == null ? say('Thời tiết', 'Weather') : '${w.temp.round()}°C';
    return Pressable(
      onTap: () => showWeatherSheet(context),
      label: w == null ? say('Xem thời tiết', 'See weather') : '${say('Xem thời tiết', 'See weather')}, ${w.description}',
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        alignment: Alignment.center,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(color: const Color(0xB3073D42), borderRadius: BorderRadius.circular(18)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(weatherIcon(w?.weatherCode, w?.isDay ?? true), size: 18, color: Colors.white),
              const SizedBox(width: 7),
              Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
              const SizedBox(width: 5),
              const Icon(LucideIcons.chevronDown, size: 15, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}
