import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../data/weather_service.dart';
import '../../../core/services/app_settings.dart';
import '../../../core/services/language.dart';
import '../../../core/services/app_refresh.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pressable.dart';

/// Biểu tượng cho mã thời tiết WMO; chưa có mã thì theo ngày hay đêm.
IconData weatherIcon(int? code, bool isDay) {
  if (code == null || code <= 1) return isDay ? LucideIcons.sun : LucideIcons.moon;
  if (code <= 3) return LucideIcons.cloud;
  if (code == 45 || code == 48) return LucideIcons.cloudFog;
  if (code >= 95) return LucideIcons.cloudLightning;
  return LucideIcons.cloudRain;
}

class WeatherCard extends StatefulWidget {
  const WeatherCard({super.key});

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard> {
  WeatherResult? _result;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
    AppRefresh.instance.tick.addListener(_load);
    AppSettings.instance.addListener(_load);
  }

  @override
  void dispose() {
    AppRefresh.instance.tick.removeListener(_load);
    AppSettings.instance.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() => _loading = true);
    final r = await WeatherService.load();
    if (mounted) {
      setState(() {
        _result = r;
        _loading = false;
      });
    }
  }

  static String _num(double v) => say(v.toStringAsFixed(1).replaceAll('.', ','), v.toStringAsFixed(1));

  static DateTime _vn(DateTime t) => t.toUtc().add(const Duration(hours: 7));

  static String _hm(DateTime t) {
    final v = _vn(t);
    return '${v.hour.toString().padLeft(2, '0')}:${v.minute.toString().padLeft(2, '0')}';
  }

  String _footer() {
    if (_loading) return say('Đang tải thời tiết...', 'Loading weather...');
    final w = _result?.data;
    if (w == null) return say('Chưa tải được thời tiết. Kiểm tra kết nối mạng.', 'Weather could not be loaded. Check your connection.');
    if (_result!.fromCache) {
      return '${say('Đang offline · dữ liệu lúc', 'Offline · data from')} ${_hm(w.fetchedAt)} '
          '${dayMonth(_vn(w.fetchedAt).day, _vn(w.fetchedAt).month)} · Open-Meteo';
    }
    return say('Cập nhật ${_hm(w.fetchedAt)} · Nguồn: Open-Meteo', 'Updated ${_hm(w.fetchedAt)} · Source: Open-Meteo');
  }

  @override
  Widget build(BuildContext context) {
    final vn = DateTime.now().toUtc().add(const Duration(hours: 7));
    final w = _result?.data;
    final isDay = (w != null && !_result!.fromCache) ? w.isDay : (vn.hour >= 6 && vn.hour < 18);
    final tip = _getSeasonTip(vn.month);
    final rough = w != null && w.isRoughSea;
    final calm = w != null && !_result!.fromCache && w.isCalmSea;
    final icon = weatherIcon(w?.weatherCode, isDay);

    return Pressable(
      onTap: _loading ? null : _load,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isDay ? AppColors.teal : AppColors.tealDark,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Lý Sơn, Quảng Ngãi',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
                      const SizedBox(height: 2),
                      Text(_formatDate(vn), style: const TextStyle(fontSize: 13, color: Colors.white)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Icon(icon, color: icon == LucideIcons.sun ? const Color(0xFFFFC107) : Colors.white, size: 40),
              ],
            ),
            if (w != null) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('${w.temp.round()}°C',
                      style: const TextStyle(
                          fontSize: 42, height: 1.15, fontWeight: FontWeight.w700, letterSpacing: -1, color: Colors.white)),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(w.description,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                      Text(
                        say('${w.tempMin.round()}° đến ${w.tempMax.round()}° trong ngày',
                            '${w.tempMin.round()}° to ${w.tempMax.round()}° today'),
                        style: const TextStyle(fontSize: 13, color: Colors.white),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 10,
                  children: [
                    _cell(
                      LucideIcons.wind,
                      say('Gió', 'Wind'),
                      say('${w.windDirectionVi} cấp ${w.beaufort}', '${w.windDirectionEn}, force ${w.beaufort}'),
                    ),
                    _cell(
                      LucideIcons.waves,
                      say('Sóng', 'Waves'),
                      w.waveHeight == null ? say('Chưa có số liệu', 'No data yet') : '${_num(w.waveHeight!)} m',
                    ),
                  ],
                ),
              ),
            ],
            if (w != null && featureOn(AppFeature.forecast)) ..._waves(w, vn),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: rough ? AppColors.redBg : Colors.white.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Icon(rough ? LucideIcons.triangleAlert : LucideIcons.lightbulb,
                        size: 17, color: rough ? AppColors.red : Colors.white),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      rough
                          ? say('Sóng gió lớn, cẩn thận khi xuống biển. Tàu có chạy hay không, xem thông báo của cảng Sa Kỳ.',
                              'Rough sea, take care near the water. For ferries, see the notices from Sa Kỳ port.')
                          : (calm ? '${say('Hôm nay biển khá êm.', 'The sea is fairly calm today.')} $tip' : tip),
                      style: TextStyle(fontSize: 13.5, height: 1.45, color: rough ? AppColors.redText : Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(_footer(), style: const TextStyle(fontSize: 12.5, height: 1.4, color: Colors.white)),
          ],
        ),
      ),
    );
  }

  /// Sóng cao nhất từng ngày, từ ngày mai.
  List<Widget> _waves(WeatherNow w, DateTime vn) {
    final today = vn.toIso8601String().substring(0, 10);
    final days = w.waves.where((d) => d.date.compareTo(today) > 0).toList();
    if (days.isEmpty) return const [];
    const text = TextStyle(fontSize: 14, height: 1.7, color: Colors.white);
    return [
      const SizedBox(height: 14),
      Text(say('Sóng cao nhất những ngày tới', 'Highest waves in the coming days'),
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
      for (final d in days)
        Row(
          children: [
            Expanded(child: Text(_waveDay(DateTime.parse(d.date)), style: text)),
            Text(
              '${_num(d.max)} m${d.max >= AppSettings.instance.roughWave ? say(', biển động', ', rough') : ''}',
              style: text.copyWith(fontWeight: d.max >= AppSettings.instance.roughWave ? FontWeight.w700 : FontWeight.w400),
            ),
          ],
        ),
      Text(say('Dự báo, có thể thay đổi. Tàu có chạy hay không do cảng Sa Kỳ quyết định.', 'A forecast, it can change. Sa Kỳ port decides if ferries run.'),
          style: const TextStyle(fontSize: 12.5, height: 1.45, color: Colors.white)),
    ];
  }

  static String _waveDay(DateTime d) {
    const vi = ['Thứ 2', 'Thứ 3', 'Thứ 4', 'Thứ 5', 'Thứ 6', 'Thứ 7', 'Chủ nhật'];
    const en = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${say(vi[d.weekday - 1], en[d.weekday - 1])}, ${dayMonth(d.day, d.month)}';
  }

  Widget _cell(IconData icon, String label, String value) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
          child: Row(
            children: [
              Icon(icon, size: 20, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(value,
                        style: const TextStyle(fontSize: 15, height: 1.3, fontWeight: FontWeight.w700, color: Colors.white)),
                    Text(label, style: const TextStyle(fontSize: 12.5, color: Colors.white)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

  String _formatDate(DateTime vn) {
    if (AppLanguage.english) {
      const names = ['', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return '${names[vn.weekday]}, ${dayMonth(vn.day, vn.month)} ${vn.year}';
    }
    final weekdays = ['', 'Thứ 2', 'Thứ 3', 'Thứ 4', 'Thứ 5', 'Thứ 6', 'Thứ 7', 'Chủ nhật'];
    return '${weekdays[vn.weekday]}, ${vn.day}/${vn.month}/${vn.year}';
  }

  String _getSeasonTip(int month) {
    if (month >= 4 && month <= 8) {
      return say('Mùa đẹp nhất! Biển thường lặng, hợp lặn san hô và ra Đảo Bé.',
          'Best season. The sea is often calm, good for snorkelling and Đảo Bé.');
    }
    if (month >= 9 && month <= 11) {
      return say('Mùa gió Đông Bắc bắt đầu, biển có thể động. Kiểm tra lịch tàu trước khi đi.',
          'The northeast monsoon begins and the sea can be rough. Check ferry times before you go.');
    }
    if (month == 12 || month <= 2) {
      return say('Mùa biển động, tàu hay dừng chạy. Nên theo dõi thời tiết sát.',
          'Rough-sea season, ferries often stop. Keep a close eye on the weather.');
    }
    return say('Thời tiết dễ chịu, bắt đầu vào mùa du lịch.', 'Pleasant weather, the travel season is starting.');
  }
}
