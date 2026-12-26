import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pressable.dart';
import '../../sights/data/sights.dart';
import '../../trip/data/trip_plan.dart';
import '../data/trip_stage.dart';

/// Ảnh đầu tab Hành trình. Ảnh và tiêu đề đổi theo chặng của khách.
class JourneyBanner extends StatelessWidget {
  final TripStage stage;
  final TripPlan? plan;
  final DateTime now;
  const JourneyBanner({super.key, required this.stage, required this.plan, required this.now});

  /// Ảnh thật có ghi nguồn: điểm đến, ảnh thứ mấy, phần ảnh cần giữ lại.
  static (String, int, double) _photo(TripStage s) => switch (s) {
        TripStage.explore => ('sight_daobe', 0, 0.6),
        TripStage.planned => ('sight_chuahang', 2, 0),
        TripStage.onIsland => ('sight_thoiloi', 0, 0),
        TripStage.leaving => ('sight_toi', 1, 0.5),
        TripStage.done => ('sight_tovo', 0, 0.3),
      };

  /// Có số ngày khi biết ngày đi.
  String get _title {
    final to = plan == null ? null : daysUntil(plan!.start, now);
    return switch (stage) {
      TripStage.explore => say('Lên kế hoạch ra đảo', 'Plan your visit'),
      TripStage.planned when to == 1 => say('Mai ra Lý Sơn', 'Lý Sơn tomorrow'),
      TripStage.planned when to != null && to > 1 => say('Còn $to ngày nữa', '$to days to go'),
      TripStage.planned => say('Chuẩn bị ra đảo', 'Get ready to go'),
      TripStage.onIsland when to != null && to <= 0 && -to < plan!.days =>
        say('Ngày ${1 - to} ở Lý Sơn', 'Day ${1 - to} on Lý Sơn'),
      TripStage.onIsland => say('Đang ở Lý Sơn', 'On Lý Sơn'),
      TripStage.leaving => say('Sắp rời đảo', 'Leaving soon'),
      TripStage.done => say('Hẹn gặp lại Lý Sơn', 'See you again'),
    };
  }

  @override
  Widget build(BuildContext context) {
    final (id, index, focus) = _photo(stage);
    final sight = sightById(id)!;
    final photo = sight.photos[index];
    return Pressable(
      onTap: () => context.push('/sight/$id'),
      label: say('$_title. Ảnh ${sight.name}, chụp bởi ${photo.author}. Xem ${sight.name}',
          '$_title. Photo of ${sight.shownName} by ${photo.author}. See ${sight.shownName}'),
      child: ExcludeSemantics(
        // Chữ nằm trên ảnh có chỗ giới hạn: phóng to tối đa 1,3 lần.
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: Container(
            constraints: const BoxConstraints(minHeight: 150),
            decoration: BoxDecoration(
              color: AppColors.tealDark,
              borderRadius: BorderRadius.circular(16),
              image: DecorationImage(image: AssetImage(photo.asset), fit: BoxFit.cover, alignment: Alignment(0, focus)),
            ),
            child: Container(
              constraints: const BoxConstraints(minHeight: 150),
              padding: const EdgeInsets.fromLTRB(16, 40, 16, 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  // Đủ tối sau tên và dòng nguồn ảnh để đọc được ngoài nắng.
                  colors: [Color(0x14073D42), Color(0x9E073D42), Color(0xE6073D42)],
                  stops: [0, 0.55, 1],
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Máy hẹp: thu chữ lại cho vừa một dòng.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _title,
                      style: const TextStyle(
                        fontFamily: AppTheme.displayFamily,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${sight.shownName.split(' (').first} · ${say('Ảnh', 'Photo')}: ${photo.author} · ${photo.shownLicense}',
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.35,
                      color: Colors.white,
                      shadows: [Shadow(color: Color(0xCC073D42), blurRadius: 4)],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
