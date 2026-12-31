import 'package:flutter/material.dart';
import '../../../core/services/language.dart';
import '../../../core/widgets/home_leading.dart';
import '../../booking/data/ferry_service.dart';
import '../data/departure.dart';
import '../widgets/trip_menu.dart';
import '../widgets/trip_view.dart';

/// Chuyến đi của khách khi mở từ trang khác. Nội dung giống hệt tab Chuyến đi.
class TripScreen extends StatelessWidget {
  /// Chỉ truyền vào khi kiểm thử.
  final FerrySchedule? schedule;
  final DateTime Function() now;
  const TripScreen({super.key, this.schedule, this.now = vnNow});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          leading: homeLeading(context),
          title: Text(say('Chuyến đi của tôi', 'My trip')),
          actions: const [Padding(padding: EdgeInsets.only(right: 14), child: TripMenu())],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
          children: [TripView(schedule: schedule, now: now)],
        ),
      );
}
