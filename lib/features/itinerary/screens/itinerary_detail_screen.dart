import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../data/itinerary_data.dart';

class ItineraryDetailScreen extends StatefulWidget {
  final String itineraryId;
  const ItineraryDetailScreen({super.key, required this.itineraryId});

  @override
  State<ItineraryDetailScreen> createState() => _ItineraryDetailScreenState();
}

class _ItineraryDetailScreenState extends State<ItineraryDetailScreen> {
  int _selectedDay = 0;

  ItineraryTemplate? get _itinerary {
    try {
      return sampleItineraries.firstWhere((i) => i.id == widget.itineraryId);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final it = _itinerary;
    if (it == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Không tìm thấy')),
        body: const Center(child: Text('Lịch trình không tồn tại')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.ground,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(it),
          SliverToBoxAdapter(child: _buildHeader(it)),
          SliverToBoxAdapter(child: _buildDayTabs(it)),
          SliverToBoxAdapter(child: _buildTimeline(it)),
          SliverToBoxAdapter(child: _buildIncludes(it)),
          SliverToBoxAdapter(child: _buildTips(it)),
          SliverToBoxAdapter(child: _buildCostNote(it)),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(it),
    );
  }

  Widget _buildAppBar(ItineraryTemplate it) {
    return SliverAppBar(
      expandedHeight: 180,
      pinned: true,
      backgroundColor: AppColors.teal,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _themeColor(it.theme),
                _themeColor(it.theme).withValues(alpha: 0.7),
              ],
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                Icon(_themeIcon(it.theme), color: Colors.white.withValues(alpha: 0.3), size: 64),
                const SizedBox(height: 8),
                Text(
                  it.durationLabel,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        title: Text(it.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _buildHeader(ItineraryTemplate it) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(it.subtitle, style: TextStyle(fontSize: 15, color: AppColors.muted, height: 1.4)),
          const SizedBox(height: 12),
          Row(
            children: [
              _infoChip(Icons.schedule, it.durationLabel),
              const SizedBox(width: 8),
              _infoChip(Icons.payments_outlined, it.estimatedCost),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _infoChip(_themeIcon(it.theme), it.themeLabel),
              const SizedBox(width: 8),
              Expanded(
                child: _infoChip(Icons.people_outline, it.bestFor),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.teal),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayTabs(ItineraryTemplate it) {
    if (it.dayStops.length <= 1) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: List.generate(it.dayStops.length, (i) {
          final active = _selectedDay == i;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedDay = i),
              child: Container(
                height: 44,
                margin: EdgeInsets.only(right: i < it.dayStops.length - 1 ? 8 : 0),
                decoration: BoxDecoration(
                  color: active ? AppColors.teal : Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: active ? null : Border.all(color: AppColors.border),
                ),
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Ngày ${i + 1}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: active ? Colors.white : AppColors.text,
                      ),
                    ),
                    Text(
                      '${it.dayStops[i].length} điểm',
                      style: TextStyle(
                        fontSize: 10,
                        color: active ? Colors.white70 : AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTimeline(ItineraryTemplate it) {
    final stops = it.dayStops[_selectedDay];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Lịch trình ngày ${_selectedDay + 1}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          ...List.generate(stops.length, (i) => _buildStopItem(stops[i], i == stops.length - 1)),
        ],
      ),
    );
  }

  Widget _buildStopItem(ItineraryStop stop, bool isLast) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 46,
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                stop.time,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.teal),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: _categoryColor(stop.category).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  _categoryIcon(stop.category),
                  size: 14,
                  color: _categoryColor(stop.category),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: AppColors.border,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          stop.name,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: _categoryColor(stop.category).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          _categoryLabel(stop.category),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: _categoryColor(stop.category),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    stop.description,
                    style: TextStyle(fontSize: 13, color: AppColors.muted, height: 1.3),
                  ),
                  if (stop.tip != null) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8E1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.lightbulb_outline, size: 14, color: Color(0xFFE6A817)),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              stop.tip!,
                              style: const TextStyle(fontSize: 12, color: Color(0xFF5D4E12), height: 1.3),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    'khoảng ${stop.durationMinutes} phút',
                    style: TextStyle(fontSize: 11, color: AppColors.muted),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIncludes(ItineraryTemplate it) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.check_circle_outline, size: 18, color: AppColors.green),
                SizedBox(width: 8),
                Text(
                  'Bao gồm',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...it.includes.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(Icons.check, size: 14, color: AppColors.green),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(item, style: const TextStyle(fontSize: 13, height: 1.3)),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildTips(ItineraryTemplate it) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8E1),
          border: Border.all(color: const Color(0xFFE6DDB8)),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.tips_and_updates, size: 18, color: Color(0xFFE6A817)),
                SizedBox(width: 8),
                Text(
                  'Lưu ý',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...it.tips.map((tip) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 3),
                    child: Icon(Icons.circle, size: 5, color: Color(0xFF8B7A30)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      tip,
                      style: const TextStyle(fontSize: 13, color: Color(0xFF5D4E12), height: 1.3),
                    ),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildCostNote(ItineraryTemplate it) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.teal.withValues(alpha: 0.06),
          border: Border.all(color: AppColors.teal.withValues(alpha: 0.2)),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(Icons.info_outline, size: 18, color: AppColors.teal),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Chi phí ước tính ${it.estimatedCost}. Giá thực tế phụ thuộc mùa, loại phòng và dịch vụ chọn.',
                style: TextStyle(fontSize: 12, color: AppColors.teal, height: 1.3),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar(ItineraryTemplate it) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(it.estimatedCost, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.teal)),
                  Text(it.durationLabel, style: TextStyle(fontSize: 12, color: AppColors.muted)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Tính năng lưu lịch trình sẽ có trong phiên bản tiếp theo'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.teal,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Lưu lịch trình'),
                ),
              ),
            ),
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

  Color _categoryColor(String cat) {
    switch (cat) {
      case 'transport': return const Color(0xFF3498DB);
      case 'sightseeing': return AppColors.teal;
      case 'food': return const Color(0xFFE67E22);
      case 'activity': return AppColors.green;
      case 'stay': return const Color(0xFF7B4B94);
      default: return AppColors.muted;
    }
  }

  IconData _categoryIcon(String cat) {
    switch (cat) {
      case 'transport': return Icons.directions_boat;
      case 'sightseeing': return Icons.photo_camera;
      case 'food': return Icons.restaurant;
      case 'activity': return Icons.scuba_diving;
      case 'stay': return Icons.hotel;
      default: return Icons.place;
    }
  }

  String _categoryLabel(String cat) {
    switch (cat) {
      case 'transport': return 'Di chuyển';
      case 'sightseeing': return 'Tham quan';
      case 'food': return 'Ăn uống';
      case 'activity': return 'Trải nghiệm';
      case 'stay': return 'Lưu trú';
      default: return 'Khác';
    }
  }
}
