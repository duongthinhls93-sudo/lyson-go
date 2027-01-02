import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/app_refresh.dart';
import '../../../core/services/app_settings.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pressable.dart';
import '../data/sea_forecast.dart';
import 'card_icon.dart';
import 'weather_chip.dart';

/// Báo trước biển động trong ba ngày tới. Không có ngày nào động thì không chiếm chỗ. Bấm để xem từng ngày.
class SeaOutlookCard extends StatefulWidget {
  /// Khoảng trống trên và dưới, chỉ có khi thẻ hiện.
  final EdgeInsets gap;

  /// Chỉ xét những ngày của chuyến đi, dạng "2027-01-03". Để trống thì xét mọi ngày.
  final ({String from, String to})? trip;
  const SeaOutlookCard({super.key, this.gap = EdgeInsets.zero, this.trip});

  @override
  State<SeaOutlookCard> createState() => _SeaOutlookCardState();
}

class _SeaOutlookCardState extends State<SeaOutlookCard> {
  SeaOutlook? _sea;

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
    final sea = featureOn(AppFeature.forecast) ? await SeaForecast.load() : null;
    if (mounted) setState(() => _sea = sea);
  }

  @override
  Widget build(BuildContext context) {
    final sea = _sea, trip = widget.trip;
    final rough = [
      for (final d in sea?.roughDays ?? const <SeaDay>[])
        if (trip == null || d.date.compareTo(trip.from) >= 0 && d.date.compareTo(trip.to) <= 0) d
    ];
    if (sea == null || rough.isEmpty) return const SizedBox.shrink();
    final dates = [for (final d in rough) dayMonth(d.day.day, d.day.month)].join(', ');
    final title = trip == null
        ? sea.title.replaceFirst('Dự báo b', 'B')
        : say('Chuyến đi gặp biển động: $dates', 'Rough sea during your trip: $dates');
    // Cùng những ngày với tin đẩy "Có thể cấm tàu" của máy chủ, xem tools/sea_alert.js.
    final ahead = [
      for (final d in rough)
        if (d.date.compareTo(sea.today) > 0) dayMonth(d.day.day, d.day.month)
    ].join(', ');
    return Padding(
      padding: widget.gap,
      child: Pressable(
        onTap: () => showWeatherSheet(context),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 13, 12, 12),
          decoration: BoxDecoration(
            color: AppColors.amberBg,
            border: Border.all(color: AppColors.amber.withValues(alpha: 0.18)),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CardIcon(LucideIcons.waves, color: AppColors.amber, background: Colors.white.withValues(alpha: 0.75)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(title,
                            style: const TextStyle(
                                fontSize: 15, height: 1.3, fontWeight: FontWeight.w700, color: AppColors.amber)),
                        Text(say('Dự báo sóng cao nhất ban ngày', 'Forecast, highest daytime waves'),
                            style: const TextStyle(fontSize: 13, height: 1.35, color: AppColors.amberBody)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(LucideIcons.chevronRight, size: 19, color: AppColors.amber),
                ],
              ),
              const SizedBox(height: 10),
              SeaColumns(sea, [if (sea.current != null) sea.current!, ...sea.next], onDark: false),
              const SizedBox(height: 8),
              if (ahead.isNotEmpty)
                Text(
                  say('Có thể cấm tàu ngày $ahead.', 'Ferries may stop on $ahead.'),
                  style: const TextStyle(
                      fontSize: 14, height: 1.4, fontWeight: FontWeight.w700, color: AppColors.amberBody),
                ),
              Text(
                say('Đây là dự báo. Tàu có chạy hay không, xem tin của cảng Sa Kỳ.',
                    'This is a forecast. For ferries, see the notices from Sa Kỳ port.'),
                style: const TextStyle(fontSize: 12.5, height: 1.4, color: AppColors.amberBody),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Hôm qua, hôm nay và ba ngày tới, cột cao theo sóng. Nằm trong thẻ thời tiết nền xanh.
class SeaBars extends StatelessWidget {
  final SeaOutlook sea;
  const SeaBars(this.sea, {super.key});

  @override
  Widget build(BuildContext context) {
    final before = sea.days.where((d) => d.date.compareTo(sea.today) < 0).lastOrNull;
    final days = [if (before != null) before, if (sea.current != null) sea.current!, ...sea.next];
    const white = TextStyle(fontSize: 12.5, height: 1.35, color: Colors.white);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(sea.title,
            style: const TextStyle(fontSize: 15, height: 1.35, fontWeight: FontWeight.w700, color: Colors.white)),
        if (sea.trend.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(sea.trend, style: white.copyWith(fontSize: 13.5)),
        ],
        const SizedBox(height: 12),
        SeaColumns(sea, days, onDark: true),
        const SizedBox(height: 6),
        Text(
          say('Sóng cao nhất ban ngày trên đường tàu Sa Kỳ – Lý Sơn, theo ba nguồn dự báo. Có thể thay đổi. Tàu có chạy hay không do cảng Sa Kỳ quyết định.',
              'Highest daytime waves on the Sa Kỳ – Lý Sơn route, from three forecasts. It can change. Sa Kỳ port decides if ferries run.'),
          style: white.copyWith(height: 1.45),
        ),
      ],
    );
  }
}

/// Mỗi ngày một cột: số mét, cột cao theo sóng, tên ngày. Nền tối thì có thêm chữ nói mức của biển.
class SeaColumns extends StatelessWidget {
  final SeaOutlook sea;
  final List<SeaDay> days;
  final bool onDark;
  const SeaColumns(this.sea, this.days, {super.key, required this.onDark});

  Color _color(SeaState s) => switch (s) {
        SeaState.rough => onDark ? const Color(0xFFFFB300) : const Color(0xFFD96C0B),
        SeaState.maybe => onDark ? const Color(0xFFFFE7A3) : const Color(0xFFF3BC74),
        _ => onDark ? Colors.white.withValues(alpha: 0.5) : const Color(0xFF9CC5BE),
      };

  @override
  Widget build(BuildContext context) {
    final top = days.fold(AppSettings.instance.roughWave, (a, d) => d.wave > a ? d.wave : a);
    final text = TextStyle(fontSize: 12.5, height: 1.35, color: onDark ? Colors.white : AppColors.amberBody);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: onDark ? 6 : 8,
        children: [
          for (final d in days) Expanded(child: _column(context, d, top, text)),
        ],
      ),
    );
  }

  Widget _column(BuildContext context, SeaDay d, double top, TextStyle text) {
    final rough = d.state == SeaState.rough, bold = text.copyWith(fontWeight: FontWeight.w700);
    return Opacity(
      opacity: d.date.compareTo(sea.today) < 0 ? 0.8 : 1,
      child: Semantics(
        label: '${_day(d)}: ${meters(d.wave)} m, ${d.word}',
        excludeSemantics: true,
        child: Column(
          children: [
            const Spacer(),
            Text('${meters(d.wave)} m',
                style: bold.copyWith(fontSize: 13.5, color: rough && !onDark ? AppColors.amber : null)),
            const SizedBox(height: 3),
            Container(
              height: onDark ? 8 + 40 * d.wave / top : 4 + 20 * d.wave / top,
              decoration: BoxDecoration(color: _color(d.state), borderRadius: BorderRadius.circular(onDark ? 6 : 5)),
            ),
            SizedBox(height: onDark ? 6 : 4),
            Text(_day(d), textAlign: TextAlign.center, style: rough && !onDark ? bold : text),
            if (onDark)
              SizedBox(
                height: MediaQuery.textScalerOf(context).scale(12.5) * 1.35 * 2,
                child: Text(d.word, textAlign: TextAlign.center, maxLines: 2, style: rough ? bold : text),
              ),
          ],
        ),
      ),
    );
  }

  String _day(SeaDay d) {
    if (d.date == sea.today) return say('Hôm nay', 'Today');
    if (d.date.compareTo(sea.today) < 0) return say('Hôm qua', dayMonth(d.day.day, d.day.month));
    return dayMonth(d.day.day, d.day.month);
  }
}
