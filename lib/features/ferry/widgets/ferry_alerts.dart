import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import '../../../core/services/app_refresh.dart';
import '../../../core/services/push/push_opt_in_card.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pressable.dart';
import '../../booking/data/ferry_service.dart';
import 'sea_status_banner.dart';

/// Bảng thông báo tàu: tình hình hiện tại và nút bật báo trên điện thoại.
Future<void> showFerryAlerts(BuildContext context, FerrySchedule? schedule, {VoidCallback? onFindStay}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.ground,
    showDragHandle: true,
    isScrollControlled: true,
    useRootNavigator: true,
    builder: (sheet) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(say('Thông báo tàu', 'Ferry alerts'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            SeaStatusBanner(
              schedule: schedule,
              onFindStay: onFindStay == null
                  ? null
                  : () {
                      Navigator.pop(sheet);
                      onFindStay();
                    },
            ),
            const PushOptInCard(),
          ],
        ),
      ),
    ),
  );
}

/// Chuông ở tab Dịch vụ. Có chấm cam khi cảng đang cảnh báo hoặc ngừng tàu.
class FerryBell extends StatefulWidget {
  final VoidCallback? onFindStay;
  const FerryBell({super.key, this.onFindStay});

  @override
  State<FerryBell> createState() => _FerryBellState();
}

class _FerryBellState extends State<FerryBell> {
  FerrySchedule? _schedule;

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
    if (mounted) setState(() => _schedule = schedule);
  }

  @override
  Widget build(BuildContext context) {
    final status = _schedule?.seaStatus;
    final alert = status != null && status.level != SeaLevel.ok;
    return Pressable(
      onTap: () => showFerryAlerts(context, _schedule, onFindStay: widget.onFindStay),
      label: alert
          ? say('Thông báo tàu: ${status.message}', 'Ferry alerts: ${status.title}')
          : say('Thông báo tàu', 'Ferry alerts'),
      child: Container(
        width: 44,
        height: 44,
        decoration: const BoxDecoration(color: AppColors.tealLight, shape: BoxShape.circle),
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Icon(LucideIcons.bell, size: 21, color: AppColors.teal),
            if (alert)
              Positioned(
                right: 11,
                top: 10,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: AppColors.coral,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.tealLight, width: 1.2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
