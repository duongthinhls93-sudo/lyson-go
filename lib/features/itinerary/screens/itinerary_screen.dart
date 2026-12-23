import '../../../core/services/language.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../data/itinerary_data.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/pill_tabs.dart';
import '../../journey/widgets/journey_view.dart';
import '../../../core/widgets/section_title.dart';
import '../../passport/data/passport.dart';
import '../../passport/screens/passport_screen.dart';
import '../../trip/widgets/my_trip_card.dart';

/// Tab Chuyến đi, gồm hai tab con: Chuyến đi và Hành trình.
class ItineraryScreen extends StatefulWidget {
  /// Mở sẵn tab Hành trình.
  final bool journey;
  const ItineraryScreen({super.key, this.journey = false});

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
            child: PillTabs(
              tabs: [
                (LucideIcons.luggage, say('Chuyến đi', 'My trip')),
                (LucideIcons.route, say('Hành trình', 'Journey')),
              ],
              index: _tab,
              onChanged: (i) => setState(() => _tab = i),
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
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 150),
        children: [
          const MyTripCard(),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: Passport.instance,
            builder: (context, _) => PassportProgress(
              count: Passport.instance.stamps.length,
              onTap: () => context.push('/passport'),
            ),
          ),
          const SizedBox(height: 24),
          SectionTitle(say('Lịch trình mẫu', 'Sample itineraries')),
          const SizedBox(height: 12),
          _buildDurationFilter(),
          const SizedBox(height: 14),
          if (filtered.isEmpty) _buildEmptyFilter() else ...filtered.map(_buildItineraryCard),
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
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: AppShadows.card,
          ),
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
                  const Icon(LucideIcons.chevronRight, color: AppColors.muted),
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

  Widget _buildEmptyFilter() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(LucideIcons.searchX, size: 40, color: AppColors.muted),
          const SizedBox(height: 10),
          Text(
            say('Chưa có lịch trình phù hợp', 'No matching itinerary yet'),
            style: TextStyle(fontSize: 15, color: AppColors.muted),
          ),
          const SizedBox(height: 6),
          Pressable(
            onTap: () => setState(() {
              _durationFilter = 'all';
            }),
            child: Text(
              say('Xem tất cả', 'See all'),
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.teal),
            ),
          ),
        ],
      ),
    );
  }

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
