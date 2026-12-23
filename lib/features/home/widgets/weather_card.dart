import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../data/weather_service.dart';
import '../../../core/services/language.dart';
import '../../../core/services/app_refresh.dart';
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
  }

  @override
  void dispose() {
    AppRefresh.instance.tick.removeListener(_load);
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
    final hour = vn.hour;
    final w = _result?.data;
    final isDay = (w != null && !_result!.fromCache) ? w.isDay : (hour >= 6 && hour < 18);
    final greeting = hour < 12
        ? say('Buổi sáng', 'Morning')
        : (hour < 18 ? say('Buổi chiều', 'Afternoon') : say('Buổi tối', 'Evening'));

    final tip = _getSeasonTip(vn.month);
    final rough = w != null && w.isRoughSea;
    final calm = w != null && !_result!.fromCache && w.isCalmSea;
    final icon = weatherIcon(w?.weatherCode, isDay);
    final sunny = icon == LucideIcons.sun;

    return Pressable(
      onTap: _loading ? null : _load,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDay
                ? [const Color(0xFF074E56), const Color(0xFF006E6F), const Color(0xFF0E7A85)]
                : [const Color(0xFF0E1412), const Color(0xFF1C2321), const Color(0xFF2D4A4F)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: isDay ? [0, 0.5, 1] : [0, 0.4, 1],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: (isDay ? const Color(0xFF006E6F) : const Color(0xFF1C2321)).withValues(alpha: 0.25),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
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
                      Text(
                        greeting,
                        style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.85)),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Lý Sơn, Quảng Ngãi',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _formatDate(vn),
                        style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.85)),
                      ),
                    ],
                  ),
                ),
                Icon(
                  icon,
                  color: sunny ? const Color(0xFFFFC107) : const Color(0xFFE0E6E8),
                  size: 36,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildWeatherItem(
                  LucideIcons.thermometer,
                  w == null ? '—' : '${w.temp.round()}°C',
                  w?.description ?? say('Nhiệt độ', 'Temperature'),
                ),
                const SizedBox(width: 8),
                _buildWeatherItem(
                  LucideIcons.wind,
                  w == null ? '—' : say('${w.windDirectionVi} cấp ${w.beaufort}', '${w.windDirectionEn}, force ${w.beaufort}'),
                  say('Gió', 'Wind'),
                ),
                const SizedBox(width: 8),
                _buildWeatherItem(
                  LucideIcons.waves,
                  w?.waveHeight == null ? '—' : '${_num(w!.waveHeight!)} m',
                  say('Sóng', 'Waves'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: rough ? const Color(0xFFB23A0C).withValues(alpha: 0.85) : Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    rough ? LucideIcons.triangleAlert : LucideIcons.lightbulb,
                    size: 14,
                    color: Colors.white.withValues(alpha: rough ? 1 : 0.8),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      rough
                          ? say('Sóng gió lớn, tàu có thể tạm dừng. Cần kiểm tra lại với cảng Sa Kỳ.',
                              'Rough sea, ferries may stop. Please check with Sa Kỳ port.')
                          : (calm ? '${say('Hôm nay biển khá êm.', 'The sea is fairly calm today.')} $tip' : tip),
                      style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.95)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _footer(),
              style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.85)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherItem(IconData icon, String value, String label) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.white.withValues(alpha: 0.85)),
          const SizedBox(width: 4),
          Expanded(
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
              Text(label, style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.85))),
            ],
          )),
        ],
      ),
    );
  }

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
