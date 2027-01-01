import '../../../core/services/app_settings.dart';
import '../../../core/utils/bar_space.dart';
import '../../../core/services/language.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../data/itinerary_data.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/link_card.dart';
import '../../home/widgets/link_rows.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../journey/widgets/journey_view.dart';
import '../../../core/widgets/section_title.dart';
import '../../booking/data/ferry_service.dart';
import '../../trip/data/departure.dart' show vnNow;
import '../../trip/widgets/trip_menu.dart';
import '../../trip/widgets/trip_view.dart';

/// Tab Chuyến đi, gồm hai tab con: Chuyến đi và Hành trình.
class ItineraryScreen extends StatefulWidget {
  /// Mở sẵn tab Hành trình.
  final bool journey;

  /// Chỉ truyền vào khi kiểm thử.
  final FerrySchedule? schedule;
  final DateTime Function() now;
  const ItineraryScreen({super.key, this.journey = false, this.schedule, this.now = vnNow});

  @override
  State<ItineraryScreen> createState() => _ItineraryScreenState();
}

class _ItineraryScreenState extends State<ItineraryScreen> {
  String _durationFilter = 'all';
  late int _tab = widget.journey ? 1 : 0;

  List<ItineraryTemplate> get _filtered {
    var list = sampleItineraries;
    if (_durationFilter != 'all') {
      final d = int.tryParse(_durationFilter);
      if (d != null) list = list.where((i) => i.days == d).toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
            child: Row(
              children: [
                Expanded(
                  child: _TabNames(
                    [say('Chuyến đi', 'My trip'), say('Hành trình', 'Journey')],
                    index: _tab,
                    onChanged: (i) => setState(() => _tab = i),
                  ),
                ),
                const SizedBox(width: 8),
                const TripMenu(),
              ],
            ),
          ),
          Expanded(child: _tab == 0 ? _buildTrip() : const JourneyView()),
        ],
      ),
    );
  }

  Widget _buildTrip() {
    final filtered = _filtered;
    return ListView(
        key: const PageStorageKey('trip'),
        padding: EdgeInsets.fromLTRB(18, 0, 18, barSpace(context)),
        children: [
          TripView(schedule: widget.schedule, now: widget.now),
          const SizedBox(height: 28),
          SectionTitle(say('Lịch trình mẫu', 'Sample itineraries'), serif: true),
          const SizedBox(height: 12),
          _buildDurationFilter(),
          const SizedBox(height: 14),
          if (filtered.isEmpty) _buildEmptyFilter() else ...filtered.map(_buildItineraryCard),
          if (featureOn(AppFeature.assistant)) LinkCard([assistantRow(context)]),
        ],
      );
  }

  Widget _buildDurationFilter() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (value, label) in [('all', say('Tất cả',
            'All')), ('1', say('1 ngày',
            '1 day')), ('2', say('2N1Đ',
            '2 days')), ('3', say('3N2Đ',
            '3 days'))])
          ChoicePill(
            label: label,
            selected: _durationFilter == value,
            onTap: () => setState(() => _durationFilter = value),
          ),
      ],
    );
  }

  Widget _buildItineraryCard(ItineraryTemplate it) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Pressable(
        onTap: () => context.push('/itinerary/${it.id}'),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: AppCard.box,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconTile(_themeIcon(it.theme)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tr(it.name), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(tr(it.subtitle), style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(LucideIcons.chevronRight, size: 20, color: AppColors.muted),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                '${it.durationLabel} · ${tr(it.themeLabel)}',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 2),
              Text(tr(it.bestFor), style: const TextStyle(fontSize: 13, color: AppColors.muted)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyFilter() => EmptyView(
        icon: LucideIcons.searchX,
        title: say('Chưa có lịch trình phù hợp', 'No matching itinerary yet'),
        action: say('Xem tất cả', 'See all'),
        onAction: () => setState(() => _durationFilter = 'all'),
      );

  IconData _themeIcon(String theme) {
    switch (theme) {
      case 'classic': return LucideIcons.compass;
      case 'spiritual': return LucideIcons.landmark;
      case 'adventure': return LucideIcons.footprints;
      case 'family': return LucideIcons.users;
      case 'budget': return LucideIcons.piggyBank;
      default: return LucideIcons.map;
    }
  }
}

/// Tên hai tab con: tab đang mở chữ lớn và đậm, tab kia nhỏ và nhạt.
class _TabNames extends StatelessWidget {
  final List<String> names;
  final int index;
  final ValueChanged<int> onChanged;
  const _TabNames(this.names, {required this.index, required this.onChanged});

  static const _gap = 18.0;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    TextStyle style(int i, double k) =>
        AppTheme.display((i == index ? 29 : 19) * k, color: i == index ? AppColors.ink : AppColors.muted);
    return LayoutBuilder(
      builder: (context, box) {
        var width = 0.0;
        for (final (i, text) in names.indexed) {
          final p = TextPainter(
            text: TextSpan(text: text, style: DefaultTextStyle.of(context).style.merge(style(i, 1))),
            textScaler: scaler,
            textDirection: TextDirection.ltr,
          )..layout();
          width += p.width;
          p.dispose();
        }
        // Máy hẹp hoặc chữ phóng to: hai tên cùng nhỏ lại cho vừa, vùng bấm vẫn cao 48.
        final room = box.maxWidth - _gap * names.length - 2;
        final k = width > room ? room / width * 0.98 : 1.0;
        return Row(
          children: [
            for (final (i, text) in names.indexed)
              Pressable(
                onTap: () => onChanged(i),
                selected: i == index,
                child: Container(
                  height: 48,
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.only(right: _gap),
                  child: Text(text, maxLines: 1, softWrap: false, style: style(i, k)),
                ),
              ),
          ],
        );
      },
    );
  }
}
