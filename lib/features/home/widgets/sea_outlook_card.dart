import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/app_refresh.dart';
import '../../../core/services/app_settings.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pressable.dart';
import '../data/sea_forecast.dart';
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
        ? sea.title
        : say('Chuyến đi có ngày dự báo biển động: $dates', 'Rough sea expected during your trip: $dates');
    return Padding(
      padding: widget.gap,
      child: Pressable(
        onTap: () => showWeatherSheet(context),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppColors.amberBg, borderRadius: BorderRadius.circular(16)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(LucideIcons.waves, size: 20, color: AppColors.amber),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 15, height: 1.35, fontWeight: FontWeight.w700, color: AppColors.amber)),
                    const SizedBox(height: 3),
                    Text(
                      '${sea.trend} ${say('Tàu có chạy hay không, xem tin của cảng Sa Kỳ.', 'For ferries, see the notices from Sa Kỳ port.')}',
                      style: const TextStyle(fontSize: 13.5, height: 1.45, color: AppColors.amberBody),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(LucideIcons.chevronRight, size: 18, color: AppColors.amber),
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

  static Color _color(SeaState s) => switch (s) {
        SeaState.rough => const Color(0xFFFFB300),
        SeaState.maybe => const Color(0xFFFFE7A3),
        _ => Colors.white.withValues(alpha: 0.5),
      };

  @override
  Widget build(BuildContext context) {
    final before = sea.days.where((d) => d.date.compareTo(sea.today) < 0).lastOrNull;
    final days = [if (before != null) before, if (sea.current != null) sea.current!, ...sea.next];
    final top = days.fold(AppSettings.instance.roughWave, (a, d) => d.wave > a ? d.wave : a);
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
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [
              for (final d in days)
                Expanded(
                  child: Opacity(
                    opacity: d == before ? 0.8 : 1,
                    child: MergeSemantics(
                      child: Column(
                        children: [
                          const Spacer(),
                          Text('${meters(d.wave)} m',
                              style: white.copyWith(fontSize: 13.5, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          Container(
                            height: 8 + 40 * d.wave / top,
                            decoration: BoxDecoration(
                              color: _color(d.state),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(_day(d), textAlign: TextAlign.center, style: white),
                          SizedBox(
                            height: MediaQuery.textScalerOf(context).scale(12.5) * 1.35 * 2,
                            child: Text(d.word,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                style: white.copyWith(
                                    fontWeight: d.state == SeaState.rough ? FontWeight.w700 : FontWeight.w400)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          say('Sóng cao nhất ban ngày trên đường tàu Sa Kỳ – Lý Sơn, theo ba nguồn dự báo. Có thể thay đổi. Tàu có chạy hay không do cảng Sa Kỳ quyết định.',
              'Highest daytime waves on the Sa Kỳ – Lý Sơn route, from three forecasts. It can change. Sa Kỳ port decides if ferries run.'),
          style: white.copyWith(height: 1.45),
        ),
      ],
    );
  }

  String _day(SeaDay d) {
    if (d.date == sea.today) return say('Hôm nay', 'Today');
    if (d.date.compareTo(sea.today) < 0) return say('Hôm qua', dayMonth(d.day.day, d.day.month));
    return dayMonth(d.day.day, d.day.month);
  }
}
