import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import '../../../core/services/location_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/open_hours.dart';
import '../../../core/utils/sun_times.dart';
import '../../booking/data/ferry_service.dart';
import '../../booking/data/places.dart';
import '../../booking/screens/booking_screen.dart';
import '../../map/data/map_data.dart';
import '../../map/data/map_focus.dart';
import '../../map/widgets/place_marker.dart' show pointIcon;
import '../../passport/data/passport.dart' show formatMeters, metersBetween;
import '../../trip/data/planner.dart';
import '../../trip/data/trip_plan.dart';
import '../data/trip_stage.dart';
import 'journey_card.dart';

/// Các việc còn lại trong hôm nay, theo lịch app đã xếp.
class TodayPlanCard extends StatelessWidget {
  final TripPlan? plan;

  /// Lịch cảng, để báo chuyến nào hôm nay đang vướng tin ngừng tàu.
  final FerrySchedule? schedule;
  final DateTime now;
  const TodayPlanCard({super.key, required this.plan, this.schedule, required this.now});

  @override
  Widget build(BuildContext context) {
    final p = plan;
    final day = p == null ? -1 : -daysUntil(p.start, now);
    if (p == null || day < 0 || day >= p.days) {
      return JourneyCard(
        icon: LucideIcons.calendarDays,
        title: say('Hôm nay chưa có lịch', 'No plan for today'),
        children: [
          const SizedBox(height: 4),
          JourneyRow(
            icon: LucideIcons.wandSparkles,
            title: say('Để app xếp lịch', 'Let the app plan your days'),
            subtitle: say('Theo giờ tàu, giờ mặt trời lặn và sở thích của bạn', 'Around ferry times, sunset and what you like'),
            onTap: () => context.push('/trip/edit'),
          ),
        ],
      );
    }
    final days = scheduleFor(p, schedule, now), ready = days.isNotEmpty;
    final minute = now.hour * 60 + now.minute;
    final left = ready ? days[day].where((i) => i.end > minute).toList() : const <PlanItem>[];
    return JourneyCard(
      icon: LucideIcons.calendarDays,
      title: say('Lịch trình hôm nay', 'Today\'s plan'),
      trailing: p.days > 1 ? say('Ngày ${day + 1}/${p.days}', 'Day ${day + 1}/${p.days}') : null,
      children: [
        const SizedBox(height: 6),
        if (!ready)
          Text(say('Giờ hai chuyến tàu chưa hợp nhau nên app chưa xếp được lịch.', 'The ferry times do not work together, so there is no plan yet.'),
              style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.redText))
        else if (left.isEmpty)
          Text(say('Bạn đã đi hết lịch hôm nay.', 'You have finished today\'s plan.'),
              style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.textSecondary)),
        for (final i in left.take(4)) _item(context, i, i.start <= minute),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => context.push('/trip'),
            style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(44, 44)),
            child: Text(say('Xem cả chuyến đi', 'See the whole trip')),
          ),
        ),
      ],
    );
  }

  Widget _item(BuildContext context, PlanItem i, bool current) {
    final sight = i.activity?.sightId;
    final row = Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      constraints: const BoxConstraints(minHeight: 44),
      decoration: BoxDecoration(
        color: current ? AppColors.tealLight : null,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 52,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(clock(i.start), style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(i.title, style: const TextStyle(fontSize: 14.5, height: 1.35, fontWeight: FontWeight.w600)),
                if (i.alert.isNotEmpty)
                  Text(i.alert, style: const TextStyle(fontSize: 13, height: 1.4, fontWeight: FontWeight.w600, color: AppColors.redText)),
                if (current)
                  Text(say('Đang tới giờ này, đến ${clock(i.end)}', 'Now, until ${clock(i.end)}'),
                      style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.tealDark)),
              ],
            ),
          ),
          if (sight != null) const Icon(LucideIcons.chevronRight, size: 18, color: AppColors.muted),
        ],
      ),
    );
    return sight == null
        ? row
        : InkWell(borderRadius: BorderRadius.circular(12), onTap: () => context.push('/sight/$sight'), child: row);
  }
}

/// Bốn nơi gần khách nhất, trừ chỗ ở vì khách đã ở đảo thường có phòng rồi.
/// Chỉ lấy vị trí khi khách bấm, hoặc đã bật dùng vị trí.
class NearbyCard extends StatefulWidget {
  final Future<LatLng?> Function() locate;
  const NearbyCard({super.key, this.locate = LocationService.getCurrentPosition});

  @override
  State<NearbyCard> createState() => _NearbyCardState();
}

class _NearbyCardState extends State<NearbyCard> {
  LatLng? _found;
  bool _locating = false, _failed = false;

  Future<void> _locate() async {
    setState(() {
      _locating = true;
      _failed = false;
    });
    LatLng? at;
    try {
      at = await widget.locate();
    } catch (_) {
      // Hết giờ chờ GPS.
    }
    if (!mounted) return;
    setState(() {
      _locating = false;
      _found = at ?? _found;
      _failed = at == null;
    });
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([TripStageStore.instance, Places.instance]),
        builder: (context, _) {
          final here = _found ?? TripStageStore.instance.here;
          final away = here != null && !MapConfig.contains(here);
          final near = here == null || away
              ? const <(MapPoint, double)>[]
              : ([
                  for (final p in mapPoints)
                    if (p.category != 'stay' && MapConfig.onSmallIsland(p.position) == MapConfig.onSmallIsland(here))
                      (p, metersBetween(here, p.position)),
                ]..sort((a, b) => a.$2.compareTo(b.$2)));
          return JourneyCard(
            icon: LucideIcons.mapPin,
            title: say('Địa điểm gần bạn', 'Places near you'),
            children: [
              const SizedBox(height: 6),
              if (_failed)
                _text(LocationService.problem, AppColors.redText)
              else if (away)
                _text(say('Bạn chưa ở trên đảo nên app chưa tìm quanh bạn được.', 'You are not on the island yet, so there is nothing nearby to show.'), AppColors.textSecondary)
              else if (here == null)
                _text(say('App cần vị trí của bạn một lần để tìm nơi gần nhất.', 'The app needs your location once to find the nearest places.'), AppColors.textSecondary),
              for (final (p, m) in near.take(4))
                JourneyRow(
                  icon: pointIcon(p),
                  title: p.shownName,
                  subtitle: p.layerName,
                  trailing: formatMeters(m),
                  onTap: () {
                    MapFocus.pointId.value = p.id;
                    context.go('/map');
                  },
                ),
              if (near.isNotEmpty) _text(say('Khoảng cách tính theo đường chim bay.', 'Distances are in a straight line.'), AppColors.muted),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: _locating ? null : _locate,
                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                  icon: const Icon(LucideIcons.locateFixed, size: 18),
                  label: Text(_locating
                      ? say('Đang lấy vị trí', 'Finding your location')
                      : near.isEmpty
                          ? say('Tìm quanh tôi', 'Find places near me')
                          : say('Tìm lại', 'Search again')),
                ),
              ),
            ],
          );
        },
      );

  static Widget _text(String s, Color color) => Text(s, style: TextStyle(fontSize: 14, height: 1.5, color: color));
}

/// Vài quán ăn, quán đang mở cửa xếp trước.
class EatCard extends StatelessWidget {
  final DateTime? now;
  const EatCard({super.key, this.now});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Places.instance,
        builder: (context, _) {
          int rank(bool? open) => open == null ? 1 : (open ? 0 : 2);
          final all = [
            for (final (i, p) in allPlaces.where((p) => p.category == 'eat').indexed) (p, isOpenAt(p.hours, now), i),
          ]..sort((a, b) => rank(a.$2) != rank(b.$2) ? rank(a.$2) - rank(b.$2) : a.$3 - b.$3);
          return JourneyCard(
            icon: LucideIcons.utensils,
            color: AppColors.peachText,
            title: say('Ăn uống', 'Where to eat'),
            children: [
              const SizedBox(height: 6),
              for (final (p, open, _) in all.take(3))
                JourneyRow(
                  icon: LucideIcons.soup,
                  color: AppColors.peachText,
                  title: p.shownName,
                  subtitle: [
                    if (open != null) open ? say('Đang mở cửa', 'Open now') : say('Đang đóng cửa', 'Closed now'),
                    p.shownPrice,
                  ].join(' · '),
                  onTap: () => context.push('/place/${p.id}'),
                ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => BookingScreen.open(context, 'eat'),
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(44, 44)),
                  child: Text(say('Xem cả ${all.length} quán', 'See all ${all.length} places')),
                ),
              ),
            ],
          );
        },
      );
}
