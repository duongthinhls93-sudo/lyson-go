import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/data/service_kinds.dart';
import '../../../core/services/here.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/contact.dart';
import '../../../core/utils/open_hours.dart';
import '../../../core/widgets/pressable.dart';
import '../../map/data/map_data.dart';
import '../../map/data/map_focus.dart';
import '../../passport/data/passport.dart' show metersBetween;
import '../../trip/data/trip_plan.dart';
import '../data/place_photos.dart';
import '../data/places.dart';
import '../data/sample_places.dart';
import 'availability_badge.dart';

/// Từ chỗ khách tới cơ sở, tính theo đường thẳng. Null khi chưa biết khách ở đâu,
/// cơ sở chưa có vị trí, hoặc hai nơi ở hai đảo khác nhau.
double? metersTo(Place p) {
  final here = Here.instance.onIsland, point = pointOf(p.id);
  if (here == null || point == null) return null;
  if (MapConfig.onSmallIsland(here) != MapConfig.onSmallIsland(point.position)) return null;
  return metersBetween(here, point.position);
}

/// Ảnh cơ sở. Chưa có ảnh thật thì hiện [empty], không dùng ảnh minh hoạ.
class PlacePhoto extends StatelessWidget {
  final Place place;
  final Widget empty;
  final BoxFit fit;
  const PlacePhoto(this.place, {super.key, this.empty = const SizedBox.shrink(), this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: PlacePhotos.instance,
        builder: (_, __) => switch (PlacePhotos.instance.of(place)) {
          final bytes? => Image.memory(
              bytes,
              fit: fit,
              width: double.infinity,
              height: double.infinity,
              gaplessPlayback: true,
              semanticLabel: say('Ảnh ${place.name}', 'Photo of ${place.name}'),
              errorBuilder: (_, __, ___) => empty,
            ),
          null => empty,
        },
      );
}

/// Ô thay cho ảnh khi cơ sở chưa gửi ảnh.
class NoPhoto extends StatelessWidget {
  final String category;
  const NoPhoto(this.category, {super.key});

  @override
  Widget build(BuildContext context) {
    final kind = ServiceKind.of(category);
    return Container(
      color: kind?.background ?? AppColors.tealLight,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(4),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(kind?.icon ?? LucideIcons.mapPin, size: 26, color: kind?.color ?? AppColors.teal),
            const SizedBox(height: 5),
            Text(say('Chưa có ảnh', 'No photo yet'),
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

/// "Đã xác minh" chỉ hiện khi quản trị đã gọi hoặc đến kiểm tra.
class VerifiedLine extends StatelessWidget {
  final Place place;

  /// Kèm ngày kiểm tra và ý nghĩa của dấu này, dùng ở trang chi tiết.
  final bool full;
  const VerifiedLine(this.place, {super.key, this.full = false});

  @override
  Widget build(BuildContext context) {
    final at = place.verifiedAt;
    final color = at == null ? AppColors.muted : AppColors.teal;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1.5),
          child: Icon(at == null ? LucideIcons.badge : LucideIcons.badgeCheck, size: 15, color: color),
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            at == null
                ? say('Chưa xác minh', 'Not verified')
                : full
                    ? say('Đã xác minh ngày ${dateText(at)}. Lý Sơn Go đã liên hệ và kiểm tra thông tin.',
                        'Verified on ${dateText(at)}. Lý Sơn Go contacted this place and checked the details.')
                    : say('Đã xác minh ${dateText(at)}', 'Verified ${dateText(at)}'),
            style: TextStyle(fontSize: 13, height: 1.4, fontWeight: at == null ? FontWeight.w500 : FontWeight.w600, color: color),
          ),
        ),
      ],
    );
  }
}

String dateText(DateTime at) {
  final t = vnTime(at);
  return '${dayMonth(t.day, t.month)}${say('/', ' ')}${t.year}';
}

/// "Cập nhật 08:30 hôm nay", "Cập nhật 20/12/2026".
String freshText(DateTime at, [DateTime? now]) {
  final t = vnTime(at), today = vnTime(now ?? DateTime.now());
  if (t.year == today.year && t.month == today.month && t.day == today.day) {
    final clock = '${'${t.hour}'.padLeft(2, '0')}:${'${t.minute}'.padLeft(2, '0')}';
    return say('Cập nhật $clock hôm nay', 'Updated today at $clock');
  }
  return say('Cập nhật ${dateText(at)}', 'Updated ${dateText(at)}');
}

/// Đang mở hay đóng, còn chỗ hay hết, và tin đó có từ lúc nào.
class PlaceStatus extends StatelessWidget {
  final Place place;
  const PlaceStatus(this.place, {super.key});

  @override
  Widget build(BuildContext context) {
    final now = place.availability;
    // Cơ sở báo tạm nghỉ thì giờ mở cửa thường ngày không còn đúng.
    final open = now == Availability.closed ? null : isOpenAt(place.hours);
    final fresh = place.freshAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (now != Availability.closed && place.hasHours)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(LucideIcons.clock, size: 14, color: open == false ? AppColors.red : AppColors.green),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  switch (open) {
                    true => '${say('Đang trong giờ mở cửa', 'Within opening hours')} · ${place.shownHours}',
                    false => '${say('Ngoài giờ mở cửa', 'Outside opening hours')} · ${place.shownHours}',
                    null => place.shownHours,
                  },
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                    color: open == false ? AppColors.red : AppColors.greenDark,
                  ),
                ),
              ),
            ],
          ),
        AvailabilityBadge(place),
        Padding(
          padding: EdgeInsets.only(top: place.hasHours || now != null ? 5 : 0),
          child: Text(
            fresh == null
                ? say('Cơ sở chưa cập nhật tình trạng.', 'No update from this place yet.') +
                    (place.hasPhone ? say(' Nên gọi hỏi trước.', ' Call before you go.') : '')
                : freshText(fresh),
            style: const TextStyle(fontSize: 12.5, height: 1.4, color: AppColors.muted),
          ),
        ),
      ],
    );
  }
}

/// Gọi, Zalo, chỉ đường. Thiếu số hoặc vị trí thì nói rõ thay vì để nút không bấm được.
class PlaceActions extends StatelessWidget {
  final Place place;
  const PlaceActions(this.place, {super.key});

  @override
  Widget build(BuildContext context) {
    final point = pointOf(place.id);
    final missing = [
      if (!place.hasPhone) say('số điện thoại', 'phone number'),
      // Tour không có một chỗ cố định để chỉ đường tới.
      if (point == null && place.category != 'tour') say('vị trí trên bản đồ', 'map location'),
    ];
    final buttons = [
      if (place.hasPhone)
        PlaceAction(LucideIcons.phone, say('Gọi điện', 'Call'), () => callPhone(context, place.phone), main: true),
      if (place.hasPhone && hasZalo(place.phone))
        PlaceAction(LucideIcons.messageCircle, 'Zalo', () => openZalo(context, place.phone)),
      if (point != null)
        PlaceAction(LucideIcons.navigation, say('Chỉ đường', 'Directions'), () {
          MapFocus.directions = true;
          MapFocus.pointId.value = point.id;
          context.go('/map');
        }),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (buttons.isNotEmpty) Row(
            spacing: 8,
            children: [for (final b in buttons) Expanded(child: buttons.length > 1 ? b : b.wide())],
          ),
        if (missing.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: buttons.isEmpty ? 0 : 8),
            child: Text(
              say('Chưa có ${missing.join(' và ')}.', 'No ${missing.join(' or ')} yet.'),
              style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
            ),
          ),
      ],
    );
  }
}

/// Nút hình trên chữ dưới, để ba nút vừa một hàng trên máy hẹp.
class PlaceAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool main;

  /// Chỉ có một nút thì hình và chữ nằm cùng hàng cho thẻ đỡ cao.
  final bool oneLine;
  const PlaceAction(this.icon, this.label, this.onTap, {super.key, this.main = false, this.oneLine = false});

  PlaceAction wide() => PlaceAction(icon, label, onTap, main: main, oneLine: true);

  @override
  Widget build(BuildContext context) {
    final color = main ? Colors.white : AppColors.teal;
    return Pressable(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(minHeight: oneLine ? 46 : 54),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        decoration: BoxDecoration(
          color: main ? AppColors.teal : AppColors.surface,
          border: Border.all(color: AppColors.teal),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Flex(
          direction: oneLine ? Axis.horizontal : Axis.vertical,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: color),
            SizedBox.square(dimension: oneLine ? 8 : 3),
            Flexible(
              flex: oneLine ? 1 : 0,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: color)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Thêm hoặc bỏ cơ sở khỏi chuyến đi của khách.
class AddToTripButton extends StatelessWidget {
  final Place place;
  const AddToTripButton(this.place, {super.key});

  void _toggle(BuildContext context, bool added) {
    final store = TripStore.instance, messenger = ScaffoldMessenger.of(context), router = GoRouter.of(context);
    store.togglePlace(place.id);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      content: Text(added
          ? say('Đã bỏ khỏi hành trình', 'Removed from your trip')
          : store.hasOpenTrip
              ? say('Đã thêm vào chuyến đi của bạn', 'Added to your trip')
              : say('Đã giữ lại. Lập chuyến đi để app xếp lịch.', 'Kept for later. Plan a trip and the app will use it.')),
      action: added
          ? SnackBarAction(label: say('Thêm lại', 'Undo'), onPressed: () {
              if (!store.placeIds.contains(place.id)) store.togglePlace(place.id);
            })
          : store.hasOpenTrip
              ? SnackBarAction(label: say('Xem', 'View'), onPressed: () => router.push('/trip'))
              : SnackBarAction(label: say('Lập chuyến', 'Plan'), onPressed: () => router.push('/trip/edit')),
    ));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: TripStore.instance,
        builder: (context, _) {
          final added = TripStore.instance.placeIds.contains(place.id);
          return OutlinedButton.icon(
            onPressed: () => _toggle(context, added),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 46),
              backgroundColor: added ? AppColors.tealLight : null,
              side: BorderSide(color: added ? AppColors.tealLight : AppColors.border),
            ),
            icon: Icon(added ? LucideIcons.check : LucideIcons.calendarPlus, size: 18),
            label: Text(added ? say('Đã có trong hành trình', 'In your trip') : say('Thêm vào hành trình', 'Add to my trip')),
          );
        },
      );
}
