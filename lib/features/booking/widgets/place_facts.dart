import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/data/service_kinds.dart';
import '../../../core/services/here.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/contact.dart';
import '../../../core/utils/open_hours.dart';
import '../../../core/widgets/fit_text.dart';
import '../../../core/widgets/icon_tile.dart';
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
  Widget build(BuildContext context) => StoredPhoto(place.id, place.name, empty: empty, fit: fit);
}

/// Ảnh trong kho chung, tìm theo mã của cơ sở hoặc điểm đến. Đang tải hay chưa có thì hiện [empty].
class StoredPhoto extends StatelessWidget {
  final String id, name;
  final Widget empty;
  final BoxFit fit;
  const StoredPhoto(this.id, this.name, {super.key, this.empty = const SizedBox.shrink(), this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: PlacePhotos.instance,
        builder: (_, __) => switch (PlacePhotos.instance.of(id)) {
          final bytes? => Image.memory(
              bytes,
              fit: fit,
              width: double.infinity,
              height: double.infinity,
              gaplessPlayback: true,
              semanticLabel: say('Ảnh $name', 'Photo of $name'),
              errorBuilder: (_, __, ___) => empty,
            ),
          null => empty,
        },
      );
}

/// Biểu tượng của nhóm dịch vụ, đứng thay ảnh khi cơ sở chưa gửi ảnh thật.
class KindTile extends StatelessWidget {
  final String category;
  final double size;
  const KindTile(this.category, {super.key, this.size = 56});

  @override
  Widget build(BuildContext context) {
    final kind = ServiceKind.of(category);
    return IconTile(
      kind?.icon ?? LucideIcons.mapPin,
      size: size,
      color: kind?.color ?? AppColors.teal,
      background: kind?.background ?? AppColors.tealLight,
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
          child: Icon(at == null ? LucideIcons.info : LucideIcons.badgeCheck, size: 15, color: color),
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

  /// Hình đồng hồ trước giờ mở cửa. Trang chi tiết đã có sẵn ở đầu dòng.
  final bool icon;
  const PlaceStatus(this.place, {super.key, this.icon = true});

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
              if (icon) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(LucideIcons.clock, size: 14, color: open == false ? AppColors.red : AppColors.green),
                ),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Text(
                  switch (open) {
                    true => '${say('Đang trong giờ mở cửa', 'Within opening hours')} · ${place.shownHours}',
                    false => '${say('Ngoài giờ mở cửa', 'Outside opening hours')} · ${place.shownHours}',
                    null => place.shownHours,
                  },
                  style: TextStyle(
                    fontSize: icon ? 13 : 15,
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
            switch (fresh) {
              final at? => freshText(at),
              // Chỉ nhắc liên hệ khi có số để gọi.
              null when place.category == 'stay' && place.hasPhone =>
                say('Liên hệ để kiểm tra tình trạng phòng', 'Contact the property to check availability'),
              null => say('Cơ sở chưa cập nhật tình trạng.', 'No update from this place yet.') +
                  (place.hasPhone ? say(' Nên gọi hỏi trước.', ' Call before you go.') : ''),
            },
            style: const TextStyle(fontSize: 12.5, height: 1.4, color: AppColors.muted),
          ),
        ),
      ],
    );
  }
}

/// Gọi, Zalo, chỉ đường, thêm vào hành trình.
/// Thiếu số hoặc vị trí thì nói rõ thay vì để nút không bấm được.
class PlaceActions extends StatelessWidget {
  final Place place;

  /// Kèm nút thêm vào hành trình trong cùng hàng, dùng cho thẻ ở danh sách.
  final bool trip;

  /// Nói rõ còn thiếu gì. Trang chi tiết đã ghi ở phần thông tin.
  final bool note;
  const PlaceActions(this.place, {super.key, this.trip = false, this.note = true});

  /// Có gì để bấm ngoài việc thêm vào hành trình.
  static bool any(Place p) => p.hasPhone || pointOf(p.id) != null;

  @override
  Widget build(BuildContext context) {
    final point = pointOf(place.id);
    final missing = [
      if (!place.hasPhone) say('số điện thoại', 'phone number'),
      // Tour không có một chỗ cố định để chỉ đường tới.
      if (point == null && place.category != 'tour') say('vị trí trên bản đồ', 'map location'),
    ];
    final zalo = place.hasPhone && hasZalo(place.phone);
    final trip = this.trip && !place.isUtility;
    final count = [place.hasPhone, zalo, point != null, trip].where((on) => on).length;
    List<Widget> buttonsFor({required bool flat, required bool full}) => [
      if (place.hasPhone)
        PlaceAction(LucideIcons.phone, say('Gọi điện', 'Call'), () => callPhone(context, place.phone),
            main: true, oneLine: flat),
      if (zalo) PlaceAction(LucideIcons.messageCircle, say('Nhắn Zalo', 'Chat on Zalo'), () => openZalo(context, place.phone), oneLine: flat),
      if (point != null)
        PlaceAction(LucideIcons.navigation, say('Chỉ đường', 'Directions'), () {
          MapFocus.directions = true;
          MapFocus.pointId.value = point.id;
          context.go('/map');
        }, main: !place.hasPhone, oneLine: flat),
      if (trip) AddToTripButton(place, compact: !full, oneLine: flat),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (note && missing.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(bottom: count == 0 ? 0 : 10),
            child: Text(
              say('Chưa có ${missing.join(' và ')}.', 'No ${missing.join(' or ')} yet.'),
              style: const TextStyle(fontSize: 12.5, height: 1.4, color: AppColors.muted),
            ),
          ),
        if (count > 0)
          LayoutBuilder(builder: (context, box) {
            final names = [
              if (place.hasPhone) say('Gọi điện', 'Call'),
              if (zalo) say('Nhắn Zalo', 'Chat on Zalo'),
              if (point != null) say('Chỉ đường', 'Directions'),
              if (trip) say('Đã thêm', 'Added'),
            ];
            final each = (box.maxWidth - 8 * (count - 1)) / count;
            bool fits(double room, double size) =>
                names.every((n) => fitsOneLine(context, n, TextStyle(fontSize: size, fontWeight: FontWeight.w700), room));
            // Một hai nút thì hình và chữ cùng hàng, nhiều hơn thì hình trên chữ dưới.
            // Chữ không vừa một hàng thì chia hai nút một hàng, không thu chữ nhỏ tới mức khó đọc.
            final flat = count < 3;
            final perRow = flat || fits(each - 10, 12.5) ? count : 2;
            final buttons = buttonsFor(flat: flat || perRow < count, full: count == 1);
            return Column(
              spacing: 8,
              children: [
                for (var i = 0; i < count; i += perRow)
                  // Các nút cao bằng nhau, kể cả khi có nút phải thu nhỏ chữ.
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 8,
                      children: [for (final b in buttons.skip(i).take(perRow)) Expanded(child: b)],
                    ),
                  ),
              ],
            );
          }),
      ],
    );
  }
}

/// Một nút trong hàng nút của cơ sở.
class PlaceAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool main;

  /// Việc đã làm rồi, như nơi đã có trong hành trình.
  final bool done;

  /// Hình và chữ cùng hàng; không thì hình trên chữ dưới.
  final bool oneLine;

  /// Tên đầy đủ cho trình đọc màn hình, khi chữ trên nút phải viết ngắn.
  final String? fullLabel;
  const PlaceAction(
    this.icon,
    this.label,
    this.onTap, {
    super.key,
    this.main = false,
    this.done = false,
    this.oneLine = false,
    this.fullLabel,
  });

  @override
  Widget build(BuildContext context) {
    final color = main ? Colors.white : AppColors.teal;
    return Pressable(
      onTap: onTap,
      label: fullLabel,
      child: ExcludeSemantics(
        excluding: fullLabel != null,
        child: Container(
          constraints: BoxConstraints(minHeight: oneLine ? 48 : 54),
          padding: EdgeInsets.symmetric(horizontal: oneLine ? 8 : 4, vertical: 7),
          decoration: BoxDecoration(
            color: main ? AppColors.teal : done ? AppColors.tealLight : AppColors.surface,
            border: Border.all(color: main ? AppColors.teal : done ? AppColors.tealLight : AppColors.outline),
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
                  child: Text(label,
                      style: TextStyle(fontSize: oneLine ? 14 : 13, fontWeight: FontWeight.w700, color: color)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Thêm hoặc bỏ cơ sở khỏi chuyến đi của khách.
class AddToTripButton extends StatelessWidget {
  final Place place;

  /// Chữ ngắn, khi nằm chung hàng với nút khác.
  final bool compact;
  final bool oneLine;
  const AddToTripButton(this.place, {super.key, this.compact = false, this.oneLine = true});

  void _toggle(BuildContext context, bool added) {
    final store = TripStore.instance, messenger = ScaffoldMessenger.of(context), router = GoRouter.of(context);
    store.togglePlace(place.id);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      content: Text(added
          ? say('Đã bỏ khỏi chuyến', 'Removed from your trip')
          : store.hasOpenTrip
              ? say('Đã thêm vào chuyến', 'Added to your trip')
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
          final full = added ? say('Đã thêm vào chuyến', 'Added to your trip') : say('Thêm vào chuyến', 'Add to trip');
          return PlaceAction(
            added ? LucideIcons.check : LucideIcons.mapPinPlus,
            !compact ? full : added ? say('Đã thêm', 'Added') : say('Thêm', 'Add'),
            () => _toggle(context, added),
            done: added,
            oneLine: oneLine,
            // Nói rõ chạm lần nữa thì bỏ, để người nghe máy đọc không tưởng là thêm lần hai.
            fullLabel: added
                ? '$full. ${say('Chạm để bỏ khỏi chuyến', 'Tap to remove it')}'
                : compact
                    ? full
                    : null,
          );
        },
      );
}
