import 'package:flutter/material.dart';
import '../../../core/services/app_refresh.dart';
import '../../../core/theme/app_theme.dart';
import '../../booking/data/ferry_service.dart';
import '../../booking/screens/booking_screen.dart';
import '../../ferry/widgets/sea_status_banner.dart';

class SeaStatusCard extends StatefulWidget {
  const SeaStatusCard({super.key});

  @override
  State<SeaStatusCard> createState() => _SeaStatusCardState();
}

class _SeaStatusCardState extends State<SeaStatusCard> {
  FerrySchedule? _schedule;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
    AppRefresh.instance.tick.addListener(_load);
  }

  @override
  void dispose() {
    AppRefresh.instance.tick.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final schedule = await FerryService.load();
    if (mounted) {
      setState(() {
        _schedule = schedule;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Container(
        height: 112,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.center,
        child: const Text('Đang tải trạng thái tàu…', style: TextStyle(fontSize: 14, color: AppColors.muted)),
      );
    }
    return SeaStatusBanner(
      schedule: _schedule,
      onFindStay: () => BookingScreen.open(context, 'stay'),
    );
  }
}
