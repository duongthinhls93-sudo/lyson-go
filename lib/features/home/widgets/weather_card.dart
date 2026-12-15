import 'package:flutter/material.dart';
import '../data/weather_service.dart';
import '../../../core/services/app_refresh.dart';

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

  static String _num(double v) => v.toStringAsFixed(1).replaceAll('.', ',');

  static DateTime _vn(DateTime t) => t.toUtc().add(const Duration(hours: 7));

  static String _hm(DateTime t) {
    final v = _vn(t);
    return '${v.hour.toString().padLeft(2, '0')}:${v.minute.toString().padLeft(2, '0')}';
  }

  String _footer() {
    if (_loading) return 'Đang tải thời tiết...';
    final w = _result?.data;
    if (w == null) return 'Chưa tải được thời tiết. Kiểm tra kết nối mạng.';
    if (_result!.fromCache) {
      return 'Đang offline · dữ liệu lúc ${_hm(w.fetchedAt)} ${_vn(w.fetchedAt).day}/${_vn(w.fetchedAt).month} · Open-Meteo';
    }
    return 'Cập nhật ${_hm(w.fetchedAt)} · Nguồn: Open-Meteo';
  }

  IconData _iconFor(WeatherNow? w, bool isDay) {
    final c = w?.weatherCode;
    if (c == null || c <= 1) {
      return isDay ? Icons.wb_sunny_outlined : Icons.nightlight_outlined;
    }
    if (c <= 3) return Icons.cloud_outlined;
    if (c == 45 || c == 48) return Icons.foggy;
    if (c >= 95) return Icons.thunderstorm_outlined;
    return Icons.water_drop_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final vn = DateTime.now().toUtc().add(const Duration(hours: 7));
    final hour = vn.hour;
    final w = _result?.data;
    final isDay =
        (w != null && !_result!.fromCache) ? w.isDay : (hour >= 6 && hour < 18);
    final greeting =
        hour < 12 ? 'Buổi sáng' : (hour < 18 ? 'Buổi chiều' : 'Buổi tối');

    final tip = _getSeasonTip(vn.month);
    final rough = w != null && w.isRoughSea;
    final calm = w != null && !_result!.fromCache && w.isCalmSea;
    final icon = _iconFor(w, isDay);
    final sunny = icon == Icons.wb_sunny_outlined;

    return GestureDetector(
      onTap: _loading ? null : _load,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDay
                ? [
                    const Color(0xFF074E56),
                    const Color(0xFF0B6E78),
                    const Color(0xFF1A9CAA)
                  ]
                : [
                    const Color(0xFF0E1412),
                    const Color(0xFF1C2321),
                    const Color(0xFF2D4A4F)
                  ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: isDay ? [0, 0.5, 1] : [0, 0.4, 1],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: (isDay ? const Color(0xFF0B6E78) : const Color(0xFF1C2321))
                  .withValues(alpha: 0.25),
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
                        style: TextStyle(
                            fontSize: 13,
                            color: Colors.white.withValues(alpha: 0.7)),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Lý Sơn, Quảng Ngãi',
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _formatDate(vn),
                        style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.7)),
                      ),
                    ],
                  ),
                ),
                Icon(
                  icon,
                  color:
                      sunny ? const Color(0xFFFFC107) : const Color(0xFFE0E6E8),
                  size: 36,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildWeatherItem(
                  Icons.thermostat_outlined,
                  w == null ? '—' : '${w.temp.round()}°C',
                  w?.description ?? 'Nhiệt độ',
                ),
                const SizedBox(width: 16),
                _buildWeatherItem(
                  Icons.air,
                  w == null ? '—' : '${w.windDirectionVi} cấp ${w.beaufort}',
                  'Gió',
                ),
                const SizedBox(width: 16),
                _buildWeatherItem(
                  Icons.waves,
                  w?.waveHeight == null ? '—' : '${_num(w!.waveHeight!)} m',
                  'Sóng',
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: rough
                    ? const Color(0xFFB23A0C).withValues(alpha: 0.85)
                    : Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    rough
                        ? Icons.warning_amber_rounded
                        : Icons.lightbulb_outline,
                    size: 14,
                    color: Colors.white.withValues(alpha: rough ? 1 : 0.8),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      rough
                          ? 'Sóng gió lớn, tàu có thể tạm dừng. Cần kiểm tra lại với cảng Sa Kỳ.'
                          : (calm ? 'Hôm nay biển khá êm. $tip' : tip),
                      style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.95)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _footer(),
              style: TextStyle(
                  fontSize: 10, color: Colors.white.withValues(alpha: 0.6)),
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
          Icon(icon, size: 16, color: Colors.white.withValues(alpha: 0.7)),
          const SizedBox(width: 4),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white)),
              Text(label,
                  style: TextStyle(
                      fontSize: 10,
                      color: Colors.white.withValues(alpha: 0.6))),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime vn) {
    final weekdays = [
      '',
      'Thứ 2',
      'Thứ 3',
      'Thứ 4',
      'Thứ 5',
      'Thứ 6',
      'Thứ 7',
      'Chủ nhật'
    ];
    return '${weekdays[vn.weekday]}, ${vn.day}/${vn.month}/${vn.year}';
  }

  String _getSeasonTip(int month) {
    if (month >= 4 && month <= 8) {
      return 'Mùa đẹp nhất! Biển thường lặng, hợp lặn san hô và ra Đảo Bé.';
    }
    if (month >= 9 && month <= 11) {
      return 'Mùa gió Đông Bắc bắt đầu, biển có thể động. Kiểm tra lịch tàu trước khi đi.';
    }
    if (month == 12 || month <= 2) {
      return 'Mùa biển động, tàu hay dừng chạy. Nên theo dõi thời tiết sát.';
    }
    return 'Thời tiết dễ chịu, bắt đầu vào mùa du lịch.';
  }
}
