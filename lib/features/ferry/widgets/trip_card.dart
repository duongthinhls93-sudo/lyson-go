import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../booking/data/ferry_service.dart';

/// Thẻ một chuyến tàu.
class TripCard extends StatelessWidget {
  final FerryTrip trip;
  final bool departed;
  final VoidCallback onAsk;

  /// Bấm khi chuyến này hết chỗ. Null khi không còn chuyến nào khác.
  final VoidCallback? onOther;

  /// Đặt chuông giờ ra cảng. Null khi đã quá giờ có mặt.
  final VoidCallback? onRemind;

  const TripCard({super.key, required this.trip, required this.onAsk, this.onOther, this.onRemind, this.departed = false});

  @override
  Widget build(BuildContext context) {
    final full = trip.seats == 0;
    const time = TextStyle(fontSize: 21, fontWeight: FontWeight.w700, letterSpacing: -0.3);
    final (String? badge, Color bg, Color fg) = departed
        ? (say('Đã xuất cảng', 'Departed'), AppColors.borderLight, AppColors.muted)
        : full
            ? (say('Hết chỗ', 'Sold out'), AppColors.alertBg, AppColors.peachText)
            : trip.seats > 0
                ? (say('Còn ${trip.seats} ghế', '${trip.seats} ${trip.seats == 1 ? 'seat' : 'seats'} left'), AppColors.tealLight, AppColors.teal)
                : (null, Colors.transparent, AppColors.muted);
    final style = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(0, 44)),
      padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 14, vertical: 8)),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(13))),
    );
    return Opacity(
      opacity: departed ? 0.6 : 1,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: AppCard.box,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 6,
              spacing: 8,
              children: [
                Semantics(
                  label: say('Khởi hành ${trip.depart}, đến ${trip.arrive}', 'Departs ${trip.depart}, arrives ${trip.arrive}'),
                  excludeSemantics: true,
                  // Chữ phóng rất to thì cả dòng giờ thu vừa khung.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(trip.depart, style: time),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 7),
                          child: Icon(LucideIcons.moveRight, size: 26, color: Color(0xFF8FB5AF)),
                        ),
                        Text(trip.arrive, style: time),
                      ],
                    ),
                  ),
                ),
                if (badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
                    child: Text(badge, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: fg)),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              [trip.boat, trip.durationText].where((s) => s.isNotEmpty).join('  ·  '),
              style: const TextStyle(fontSize: 13, color: AppColors.muted),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 13),
              child: CustomPaint(size: Size(double.infinity, 1), painter: _Dashes()),
            ),
            LayoutBuilder(builder: (context, box) {
              final price = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(trip.price.isEmpty ? say('Hỏi giá tại cảng', 'Ask the port for the price') : trip.priceText,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  if (trip.price.isNotEmpty)
                    Text(say('mỗi khách', 'per person'), style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                ],
              );
              if (departed) return price;
              final button = full && onOther != null
                  ? OutlinedButton.icon(
                      onPressed: onOther,
                      icon: const Icon(LucideIcons.arrowRight, size: 17),
                      label: Text(say('Xem chuyến khác', 'See other trips')),
                      style: style,
                    )
                  : ElevatedButton.icon(
                      onPressed: onAsk,
                      icon: const Icon(LucideIcons.messageCircle, size: 17),
                      label: Text(say('Hỏi vé qua Zalo', 'Ask about tickets on Zalo')),
                      style: style,
                    );
              // Máy hẹp hoặc chữ phóng to: nút xuống hàng riêng.
              if (box.maxWidth / (MediaQuery.textScalerOf(context).scale(14) / 14) < (AppLanguage.english ? 360 : 270)) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 10,
                  children: [price, button],
                );
              }
              return Row(children: [Expanded(child: price), button]);
            }),
            if (onRemind != null && !departed)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: onRemind,
                  icon: const Icon(LucideIcons.alarmClock, size: 17),
                  label: Text(say('Nhắc tôi giờ ra cảng', 'Remind me to go to the port')),
                  style: TextButton.styleFrom(padding: const EdgeInsets.only(right: 8), minimumSize: const Size(44, 44)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Dashes extends CustomPainter {
  const _Dashes();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.border;
    for (var x = 0.0; x < size.width; x += 7) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 4, 1), paint);
    }
  }

  @override
  bool shouldRepaint(_Dashes old) => false;
}
