import '../../../core/services/language.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../booking/screens/booking_screen.dart';
import '../data/itinerary_data.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/not_found_view.dart';
import '../../../core/widgets/home_leading.dart';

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
      return NotFoundView(message: say('Lịch trình này không còn nữa', 'This itinerary is no longer listed'));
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
      leading: homeLeading(context),
      pinned: true,
      backgroundColor: AppColors.teal,
      foregroundColor: Colors.white,
      title: Text(
        tr(it.name),
        style: const TextStyle(
          fontFamily: AppTheme.fontFamily,
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildHeader(ItineraryTemplate it) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tr(it.subtitle), style: TextStyle(fontSize: 15, color: AppColors.muted, height: 1.4)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _infoChip(LucideIcons.clock, it.durationLabel),
              _infoChip(_themeIcon(it.theme), tr(it.themeLabel)),
              _infoChip(LucideIcons.users, tr(it.bestFor)),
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
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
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
            child: Pressable(
              onTap: () => setState(() => _selectedDay = i),
              child: Container(
                constraints: const BoxConstraints(minHeight: 48),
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
                      say('Ngày ${i + 1}', 'Day ${i + 1}'),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: active ? Colors.white : AppColors.text,
                      ),
                    ),
                    Text(
                      say('${it.dayStops[i].length} điểm', '${it.dayStops[i].length} stops'),
                      style: TextStyle(
                        fontSize: 12,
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
            say('Lịch trình ngày ${_selectedDay + 1}', 'Day ${_selectedDay + 1} plan'),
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
            width: 48,
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                stop.isFerry ? say('Theo lịch cảng', 'See ferry times') : stop.time,
                style: TextStyle(fontSize: stop.isFerry ? 12 : 13, fontWeight: FontWeight.w700, color: AppColors.teal),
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
                  color: AppColors.tealLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  _categoryIcon(stop.category),
                  size: 14,
                  color: AppColors.tealDark,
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
                          tr(stop.name),
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.tealLight,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          _categoryLabel(stop.category),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.tealDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tr(stop.description),
                    style: TextStyle(fontSize: 13, color: AppColors.muted, height: 1.3),
                  ),
                  if (stop.tip != null) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.ground,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(LucideIcons.lightbulb, size: 14, color: AppColors.teal),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              tr(stop.tip!),
                              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.3),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    say('khoảng ${stop.durationMinutes} phút', 'about ${stop.durationMinutes} min'),
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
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
            Row(
              children: [
                Icon(LucideIcons.circleCheck, size: 18, color: AppColors.green),
                SizedBox(width: 8),
                Expanded(child: Text(
                  say('Các khoản cần chuẩn bị', 'What to budget for'),
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                )),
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
                    child: Icon(LucideIcons.check, size: 14, color: AppColors.green),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(tr(item), style: const TextStyle(fontSize: 13, height: 1.3)),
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
          color: AppColors.ground,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(LucideIcons.lightbulb, size: 18, color: AppColors.teal),
                SizedBox(width: 8),
                Expanded(child: Text(
                  say('Lưu ý', 'Good to know'),
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                )),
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
                    child: Icon(LucideIcons.circle, size: 5, color: AppColors.muted),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      tr(tip),
                      style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.3),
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
            Icon(LucideIcons.info, size: 18, color: AppColors.teal),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                say('Giờ trong lịch trình, kể cả giờ tàu, chỉ để tham khảo. Xem lịch tàu thật và kiểm tra lại với cảng Sa Kỳ trước khi đi. '
                'Chi phí cả chuyến chưa được cập nhật, hãy hỏi giá từng dịch vụ trước khi đi.', 'The times here, ferries included, are only a guide. See the real ferry times and check with Sa Kỳ port before you travel. The cost of the whole trip has not been added yet, so ask for prices before you go.'),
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
                  Text(say('Giờ tàu thay đổi theo ngày',
                      'Ferry times change daily'), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  Text(say('Kiểm tra trước khi đi',
                      'Check before you go'), style: TextStyle(fontSize: 13, color: AppColors.muted)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: () => BookingScreen.open(context, 'tau'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.teal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: FittedBox(fit: BoxFit.scaleDown, child: Text(say('Xem lịch tàu', 'Ferry times'))),
                ),
              ),
            ),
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

  IconData _categoryIcon(String cat) {
    switch (cat) {
      case 'transport': return LucideIcons.ship;
      case 'sightseeing': return LucideIcons.camera;
      case 'food': return LucideIcons.utensils;
      case 'activity': return LucideIcons.fish;
      case 'stay': return LucideIcons.bedDouble;
      default: return LucideIcons.mapPin;
    }
  }

  String _categoryLabel(String cat) {
    switch (cat) {
      case 'transport': return say('Di chuyển', 'Transport');
      case 'sightseeing': return say('Tham quan', 'Sight');
      case 'food': return say('Ăn uống', 'Food');
      case 'activity': return say('Trải nghiệm', 'Activity');
      case 'stay': return say('Lưu trú', 'Stay');
      default: return say('Khác', 'Other');
    }
  }
}
