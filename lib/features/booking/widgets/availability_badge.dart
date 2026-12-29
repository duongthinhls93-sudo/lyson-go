import 'package:flutter/material.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../data/sample_places.dart';

/// "Hôm nay còn phòng", "Hôm nay hết xe", "Đang tạm nghỉ".
String availabilityText(Availability a, String category) => switch ((a, category)) {
      (Availability.closed, _) => say('Đang tạm nghỉ', 'Closed for now'),
      (Availability.open, 'stay') => say('Hôm nay còn phòng', 'Rooms free today'),
      (Availability.full, 'stay') => say('Hôm nay hết phòng', 'Fully booked today'),
      (Availability.open, 'bike') => say('Hôm nay còn xe', 'Available today'),
      (Availability.full, 'bike') => say('Hôm nay hết xe', 'None left today'),
      (Availability.open, 'eat') => say('Hôm nay mở cửa', 'Open today'),
      (Availability.full, 'eat') => say('Hôm nay hết bàn', 'Full today'),
      (Availability.open, 'pharmacy' || 'fuel') => say('Hôm nay mở cửa', 'Open today'),
      (Availability.full, 'fuel') => say('Hôm nay hết xăng', 'Out of gas today'),
      (Availability.open, _) => say('Hôm nay còn chỗ', 'Places left today'),
      (Availability.full, _) => say('Hôm nay hết chỗ', 'Full today'),
    };

/// Các tình trạng một loại cơ sở báo được. Tiệm thuốc không có chuyện "hết chỗ".
List<Availability> availabilitiesOf(String category) =>
    [for (final a in Availability.values) if (a != Availability.full || category != 'pharmacy') a];

/// Nhãn tình trạng do cơ sở tự báo. Không hiện gì khi chưa báo hoặc tin đã qua ngày.
class AvailabilityBadge extends StatelessWidget {
  final Place place;
  const AvailabilityBadge(this.place, {super.key});

  @override
  Widget build(BuildContext context) {
    final a = place.availability;
    if (a == null) return const SizedBox.shrink();
    final open = a == Availability.open;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: open ? AppColors.greenBg : AppColors.alertBg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          availabilityText(a, place.category),
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: open ? AppColors.greenDark : AppColors.redText),
        ),
      ),
    );
  }
}
