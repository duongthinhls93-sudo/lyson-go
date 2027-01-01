import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/app_settings.dart';
import '../../../core/services/language.dart';
import '../../../core/services/push/push_opt_in_card.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/home_leading.dart';
import '../../around/widgets/around_card.dart';
import '../../booking/screens/booking_screen.dart';

/// Bật tắt các tin báo: tàu ngừng chạy và điểm tham quan ở gần.
class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(leading: homeLeading(context, to: '/account'), title: Text(say('Thông báo', 'Alerts'))),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 32),
          children: [
            const PushOptInCard(),
            if (!featureOn(AppFeature.ferryPush)) ...[
              const SizedBox(height: 8),
              Text(
                say('Tin tàu tự động đang tạm tắt. Xem tình hình ở trang lịch tàu.',
                    'Automatic ferry alerts are paused. See the ferry page for news.'),
                style: const TextStyle(fontSize: 14, height: 1.45, color: AppColors.amber),
              ),
            ],
            if (featureOn(AppFeature.around)) ...[const SizedBox(height: 12), const AroundCard()],
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: () => BookingScreen.open(context, 'tau'),
              icon: const Icon(LucideIcons.ship, size: 19),
              label: Text(say('Xem lịch tàu', 'See ferry times')),
            ),
            const SizedBox(height: 12),
            Text(
              say('Giờ tàu có thể đổi theo thời tiết, cần kiểm tra lại với cảng Sa Kỳ trước khi đi.',
                  'Ferry times can change with the weather. Please check with Sa Kỳ port before you go.'),
              style: const TextStyle(fontSize: 13, height: 1.45, color: AppColors.muted),
            ),
          ],
        ),
      );
}
