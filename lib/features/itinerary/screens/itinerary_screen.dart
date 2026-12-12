import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../data/itinerary_data.dart';

class ItineraryScreen extends StatefulWidget {
  const ItineraryScreen({super.key});

  @override
  State<ItineraryScreen> createState() => _ItineraryScreenState();
}

class _ItineraryScreenState extends State<ItineraryScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _durationFilter = 'all';
  String _themeFilter = 'all';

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
    if (_themeFilter != 'all') {
      list = list.where((i) => i.theme == _themeFilter).toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Lịch trình',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.5),
                ),
                GestureDetector(
                  onTap: () => context.push('/chat'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF161B19), Color(0xFF243330)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF1C2321).withValues(alpha: 0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.auto_awesome, size: 15, color: const Color(0xFF9FD3D8)),
                        const SizedBox(width: 6),
                        const Text(
                          'Hỏi AI',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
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
        labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        unselectedLabelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        padding: const EdgeInsets.all(3),
        tabs: const [
          Tab(text: 'Lịch trình mẫu', height: 38),
          Tab(text: 'Chuyến đi của tôi', height: 38),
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
        const SizedBox(height: 8),
        _buildThemeFilter(),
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
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _filterChip('all', 'Tất cả', _durationFilter, (v) => setState(() => _durationFilter = v)),
          _filterChip('1', '1 ngày', _durationFilter, (v) => setState(() => _durationFilter = v)),
          _filterChip('2', '2N1Đ', _durationFilter, (v) => setState(() => _durationFilter = v)),
          _filterChip('3', '3N2Đ', _durationFilter, (v) => setState(() => _durationFilter = v)),
        ],
      ),
    );
  }

  Widget _buildThemeFilter() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _filterChip('all', 'Tất cả', _themeFilter, (v) => setState(() => _themeFilter = v)),
          _filterChip('classic', 'Phổ biến', _themeFilter, (v) => setState(() => _themeFilter = v)),
          _filterChip('spiritual', 'Tâm linh', _themeFilter, (v) => setState(() => _themeFilter = v)),
          _filterChip('adventure', 'Khám phá', _themeFilter, (v) => setState(() => _themeFilter = v)),
          _filterChip('family', 'Gia đình', _themeFilter, (v) => setState(() => _themeFilter = v)),
          _filterChip('budget', 'Tiết kiệm', _themeFilter, (v) => setState(() => _themeFilter = v)),
        ],
      ),
    );
  }

  Widget _filterChip(String value, String label, String current, void Function(String) onTap) {
    final active = current == value;
    return GestureDetector(
      onTap: () => onTap(value),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppColors.teal : Colors.white,
          border: Border.all(color: active ? AppColors.teal : AppColors.border),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: active ? Colors.white : AppColors.text,
          ),
        ),
      ),
    );
  }

  Widget _buildItineraryCard(ItineraryTemplate it) {
    final color = _themeColor(it.theme);
    return GestureDetector(
      onTap: () => context.push('/itinerary/${it.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: AppShadows.card,
        ),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color.withValues(alpha: 0.08), color.withValues(alpha: 0.02)],
                ),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(_themeIcon(it.theme), color: color, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(it.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(it.subtitle, style: TextStyle(fontSize: 13, color: AppColors.muted)),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: AppColors.muted, size: 20),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              child: Row(
                children: [
                  _metaItem(Icons.schedule, it.durationLabel),
                  _metaItem(Icons.payments_outlined, it.estimatedCost),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      it.themeLabel,
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: Row(
                children: [
                  Icon(Icons.people_outline, size: 13, color: AppColors.muted),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      it.bestFor,
                      style: TextStyle(fontSize: 12, color: AppColors.muted),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metaItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(right: 14),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.muted),
          const SizedBox(width: 4),
          Text(text, style: TextStyle(fontSize: 12, color: AppColors.muted)),
        ],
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
          Icon(Icons.search_off, size: 40, color: AppColors.muted),
          const SizedBox(height: 10),
          Text(
            'Chưa có lịch trình phù hợp',
            style: TextStyle(fontSize: 15, color: AppColors.muted),
          ),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: () => setState(() {
              _durationFilter = 'all';
              _themeFilter = 'all';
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
    return GestureDetector(
      onTap: () => context.push('/chat'),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF161B19), Color(0xFF243330)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1C2321).withValues(alpha: 0.2),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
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
              child: const Icon(Icons.auto_awesome, color: Color(0xFF9FD3D8), size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Lịch trình riêng cho bạn',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Cho trợ lý AI biết số ngày, ngân sách, sở thích — nhận lịch trình cá nhân hóa',
                    style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.7), height: 1.3),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: Colors.white.withValues(alpha: 0.5), size: 16),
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
                    child: Icon(Icons.map_outlined, size: 36, color: AppColors.teal.withValues(alpha: 0.5)),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Chưa có chuyến đi nào',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Lưu lịch trình mẫu hoặc tạo lịch trình\nriêng với trợ lý AI',
                    style: TextStyle(fontSize: 14, color: AppColors.muted, height: 1.4),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _actionButton(
                        Icons.explore,
                        'Xem lịch trình mẫu',
                        () => _tabController.animateTo(0),
                      ),
                      const SizedBox(width: 10),
                      _actionButton(
                        Icons.auto_awesome,
                        'Hỏi AI',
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
    return GestureDetector(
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

  Color _themeColor(String theme) {
    switch (theme) {
      case 'classic': return AppColors.teal;
      case 'spiritual': return const Color(0xFF7B4B94);
      case 'adventure': return const Color(0xFFE67E22);
      case 'family': return AppColors.green;
      case 'budget': return const Color(0xFF3498DB);
      default: return AppColors.teal;
    }
  }

  IconData _themeIcon(String theme) {
    switch (theme) {
      case 'classic': return Icons.explore;
      case 'spiritual': return Icons.temple_buddhist;
      case 'adventure': return Icons.hiking;
      case 'family': return Icons.family_restroom;
      case 'budget': return Icons.savings;
      default: return Icons.map;
    }
  }
}
