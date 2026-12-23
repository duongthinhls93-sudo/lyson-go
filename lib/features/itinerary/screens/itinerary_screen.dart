import '../../../core/services/language.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../data/itinerary_data.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/section_title.dart';
import '../../passport/data/passport.dart';
import '../../passport/screens/passport_screen.dart';
import '../../trip/widgets/my_trip_card.dart';

class ItineraryScreen extends StatefulWidget {
  const ItineraryScreen({super.key});

  @override
  State<ItineraryScreen> createState() => _ItineraryScreenState();
}

class _ItineraryScreenState extends State<ItineraryScreen> {
  String _durationFilter = 'all';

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
    final filtered = _filtered;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 150),
        children: [
          Text(
            say('Chuyến đi', 'My trip'),
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: -0.5),
          ),
          const SizedBox(height: 16),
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
      ),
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
