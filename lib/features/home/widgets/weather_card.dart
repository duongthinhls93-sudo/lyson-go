import 'package:flutter/material.dart';

class WeatherCard extends StatelessWidget {
  const WeatherCard({super.key});

  @override
  Widget build(BuildContext context) {
    final vn = DateTime.now().toUtc().add(const Duration(hours: 7));
    final hour = vn.hour;
    final isDay = hour >= 6 && hour < 18;
    final greeting = hour < 12 ? 'Buổi sáng' : (hour < 18 ? 'Buổi chiều' : 'Buổi tối');

    final month = vn.month;
    final season = _getSeason(month);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDay
              ? [const Color(0xFF074E56), const Color(0xFF0B6E78), const Color(0xFF1A9CAA)]
              : [const Color(0xFF0E1412), const Color(0xFF1C2321), const Color(0xFF2D4A4F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: isDay ? [0, 0.5, 1] : [0, 0.4, 1],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (isDay ? const Color(0xFF0B6E78) : const Color(0xFF1C2321)).withValues(alpha: 0.25),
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
                      style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.7)),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Lý Sơn, Quảng Ngãi',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatDate(vn),
                      style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.7)),
                    ),
                  ],
                ),
              ),
              Icon(
                isDay ? Icons.wb_sunny_outlined : Icons.nightlight_outlined,
                color: isDay ? const Color(0xFFFFC107) : const Color(0xFFB0BEC5),
                size: 36,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildWeatherItem(Icons.thermostat_outlined, season.temp, 'Nhiệt độ'),
              const SizedBox(width: 16),
              _buildWeatherItem(Icons.air, season.wind, 'Gió'),
              const SizedBox(width: 16),
              _buildWeatherItem(Icons.waves, season.wave, 'Sóng'),
            ],
          ),
          if (season.tip.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.lightbulb_outline, size: 14, color: Colors.white.withValues(alpha: 0.8)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      season.tip,
                      style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.9)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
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
              Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
              Text(label, style: TextStyle(fontSize: 10, color: Colors.white.withValues(alpha: 0.6))),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime vn) {
    final weekdays = ['', 'Thứ 2', 'Thứ 3', 'Thứ 4', 'Thứ 5', 'Thứ 6', 'Thứ 7', 'Chủ nhật'];
    return '${weekdays[vn.weekday]}, ${vn.day}/${vn.month}/${vn.year}';
  }

  _SeasonInfo _getSeason(int month) {
    if (month >= 4 && month <= 8) {
      return const _SeasonInfo(
        temp: '28–32°C',
        wind: 'Nhẹ 2–3',
        wave: '0.5–1m',
        tip: 'Mùa đẹp nhất! Biển lặng, lý tưởng lặn san hô và ra Đảo Bé.',
      );
    }
    if (month >= 9 && month <= 11) {
      return const _SeasonInfo(
        temp: '24–28°C',
        wind: 'ĐB 4–5',
        wave: '1–2m',
        tip: 'Mùa gió Đông Bắc bắt đầu, biển có thể động. Kiểm tra lịch tàu trước khi đi.',
      );
    }
    if (month == 12 || month <= 2) {
      return const _SeasonInfo(
        temp: '20–25°C',
        wind: 'ĐB 5–6',
        wave: '2–3m',
        tip: 'Mùa biển động, tàu hay dừng chạy. Nên theo dõi thời tiết sát.',
      );
    }
    return const _SeasonInfo(
      temp: '25–30°C',
      wind: 'Nhẹ 3–4',
      wave: '0.5–1.5m',
      tip: 'Thời tiết dễ chịu, bắt đầu vào mùa du lịch.',
    );
  }
}

class _SeasonInfo {
  final String temp;
  final String wind;
  final String wave;
  final String tip;

  const _SeasonInfo({required this.temp, required this.wind, required this.wave, required this.tip});
}
