import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/contact.dart';
import '../../../core/widgets/pressable.dart';
import '../../booking/data/places.dart';
import '../../booking/data/sample_places.dart' show Place;
import '../../booking/widgets/place_facts.dart' show KindTile;
import '../../booking/screens/booking_screen.dart';
import '../data/planner.dart';
import '../data/trip_plan.dart';
import '../data/trip_stay.dart';

/// Chỗ ở, quán ăn, tour, xe khách đã thêm vào chuyến. App chỉ ghi lại, chưa đặt giúp.
class ChosenPlaces extends StatelessWidget {
  final TripPlan plan;
  const ChosenPlaces(this.plan, {super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Places.instance,
        builder: (context, _) {
          final places = pickedPlaces(plan.places);
          final needsBoat = places.any(placeOnSmallIsland);
          final unreached =
              needsBoat && canSchedule(plan) ? unreachedVisits(plan, buildSchedule(plan)) : const <Place>[];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (places.isNotEmpty)
                Container(
                  padding: const EdgeInsets.fromLTRB(12, 4, 2, 4),
                  decoration: AppCard.box,
                  child: Column(
                    children: [
                      for (final (i, p) in places.indexed) ...[
                        if (i > 0) const Divider(height: 1, endIndent: 10, color: AppColors.borderLight),
                        Row(
                          children: [
                            Expanded(
                              child: Pressable(
                                onTap: () => context.push('/place/${p.id}'),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  child: Row(
                                    children: [
                                      KindTile(p.category, size: 44),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(p.shownName,
                                                style: const TextStyle(fontSize: 14.5, height: 1.35, fontWeight: FontWeight.w600)),
                                            Text(p.shownPrice,
                                                style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted)),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            if (p.hasPhone)
                              IconButton(
                                tooltip: say('Gọi ${p.shownName}', 'Call ${p.shownName}'),
                                onPressed: () => callPhone(context, p.phone),
                                icon: const Icon(LucideIcons.phone, size: 18, color: AppColors.teal),
                              ),
                            IconButton(
                              tooltip: say('Bỏ ${p.shownName}', 'Remove ${p.shownName}'),
                              onPressed: () => TripStore.instance.save(TripStore.instance.plan!.withPlaces({...plan.places}..remove(p.id))),
                              icon: const Icon(LucideIcons.x, size: 18, color: AppColors.muted),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              if (places.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    say('App chưa đặt giúp. Bạn gọi cơ sở để giữ chỗ.', 'Nothing is booked yet. Call each place to reserve.'),
                    style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted),
                  ),
                ),
              if (bothIslandsNote(plan) case final note?) _note(note),
              if (needsBoat)
                _note(say('Có nơi ở Đảo Bé: đi ca nô khoảng 30 phút từ cảng Bến Đình, biển động thì nghỉ. ${boatTimesText ?? 'App chưa có giờ và giá vé ca nô, hỏi ở bến.'}',
                    'You chose a place on Đảo Bé: about 30 minutes by boat from Bến Đình port, no boats in rough sea. ${boatTimesText ?? 'The app has no boat times or fares, so ask at the pier.'}')),
              if (unreached.isNotEmpty)
                _note(say('Chưa xếp được buổi sáng nào để sang Đảo Bé: ${unreached.map((p) => p.shownName).join(', ')}. Thêm một ngày, hoặc bỏ nơi này.',
                    'No free morning for Đảo Bé: ${unreached.map((p) => p.shownName).join(', ')}. Add a day or remove it.'), alert: true),
              Wrap(
                spacing: 18,
                children: [
                  for (final (seg, label) in [
                    if (plan.nights > 0) ('stay', say('Thêm chỗ ở', 'Add a stay')),
                    ('eat', say('Thêm quán ăn', 'Add food')),
                  ])
                    TextButton(
                      onPressed: () => BookingScreen.open(context, seg),
                      style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(44, 44)),
                      child: Text(label),
                    ),
                ],
              ),
            ],
          );
        },
      );

  Widget _note(String text, {bool alert = false}) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(text,
            style: TextStyle(fontSize: 13, height: 1.5, color: alert ? AppColors.redText : AppColors.textSecondary)),
      );
}
