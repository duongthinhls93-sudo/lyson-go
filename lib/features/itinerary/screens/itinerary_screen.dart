import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data/service_kinds.dart';
import '../../../core/theme/app_theme.dart';
import '../data/itinerary_data.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/icon_tile.dart';

class ItineraryScreen extends StatefulWidget {
  const ItineraryScreen({super.key});

  @override
  State<ItineraryScreen> createState() => _ItineraryScreenState();
}

class _ItineraryScreenState extends State<ItineraryScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _durationFilter = 'all';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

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
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 24, 16, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Lịch trình',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.5),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildSampleTab(),
                _buildMyTripsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: AppShadows.soft,
      ),
      child: TabBar(
        controller: _tabController,
        labelColor: Colors.white,
        unselectedLabelColor: AppColors.text,
        indicator: BoxDecoration(
          color: AppColors.teal,
          borderRadius: BorderRadius.circular(10),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        padding: const EdgeInsets.all(3),
        labelPadding: const EdgeInsets.symmetric(horizontal: 4),
        tabs: const [
          Tab(text: 'Lịch trình mẫu', height: 38),
          Tab(text: 'Chuyến của tôi', height: 38),
        ],
      ),
    );
  }

  Widget _buildSampleTab() {
    final filtered = _filtered;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        _buildDurationFilter(),
        const SizedBox(height: 14),
        if (filtered.isEmpty)
          _buildEmptyFilter()
        else
          ...filtered.map((it) => _buildItineraryCard(it)),
        const SizedBox(height: 12),
        _buildAiSuggestionCard(),
      ],
    );
  }

  Widget _buildDurationFilter() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (value, label) in const [('all', 'Tất cả'), ('1', '1 ngày'), ('2', '2N1Đ'), ('3', '3N2Đ')])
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
                        Text(it.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(it.subtitle, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                      ],
                    ),
                  ),
                  const Icon(LucideIcons.chevronRight, color: AppColors.muted),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                '${it.durationLabel} · ${it.themeLabel}',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 2),
              Text(it.bestFor, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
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
            'Chưa có lịch trình phù hợp',
            style: TextStyle(fontSize: 15, color: AppColors.muted),
          ),
          const SizedBox(height: 6),
          Pressable(
            onTap: () => setState(() {
              _durationFilter = 'all';
            }),
            child: Text(
              'Xem tất cả',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.teal),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiSuggestionCard() {
    return Pressable(
      onTap: () => context.push('/chat'),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.tealDark,
          borderRadius: BorderRadius.circular(18),
          
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFF9FD3D8).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(ServiceKind.assistant.icon, color: const Color(0xFF9FD3D8), size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Cần gợi ý thêm?',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Hỏi trợ lý Lý Sơn về lịch tàu, chỗ ở và điểm nên đi',
                    style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.85), height: 1.3),
                  ),
                ],
              ),
            ),
            Icon(LucideIcons.chevronRight, color: Colors.white.withValues(alpha: 0.5), size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildMyTripsTab() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.teal.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(40),
                    ),
                    child: Icon(LucideIcons.map, size: 36, color: AppColors.teal.withValues(alpha: 0.5)),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Chưa có chuyến đi nào',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Xem lịch trình mẫu hoặc hỏi trợ lý\nđể chuẩn bị chuyến đi',
                    style: TextStyle(fontSize: 14, color: AppColors.muted, height: 1.4),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _actionButton(
                        LucideIcons.compass,
                        'Xem lịch trình mẫu',
                        () => _tabController.animateTo(0),
                      ),
                      const SizedBox(width: 10),
                      _actionButton(
                        ServiceKind.assistant.icon,
                        'Hỏi trợ lý',
                        () => context.push('/chat'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionButton(IconData icon, String label, VoidCallback onTap) {
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.teal,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: Colors.white),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
          ],
        ),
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
