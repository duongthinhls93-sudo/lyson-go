import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../booking/data/places.dart';
import '../../booking/widgets/place_facts.dart' show StoredPhoto;
import '../data/sight_photos.dart';
import '../data/sights.dart';

/// Ảnh đại diện của một điểm đến: ảnh chủ app tự chụp, không có thì ảnh có sẵn trong app,
/// chưa có cả hai thì hiện [empty].
class SightThumb extends StatelessWidget {
  final Sight sight;

  /// Dùng ảnh lớn cho khung rộng.
  final bool large;
  final Widget? empty;
  const SightThumb(this.sight, {super.key, this.large = false, this.empty});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Places.instance,
        builder: (_, __) {
          final none = empty ??
              ColoredBox(
                color: AppColors.tealLight,
                child: Center(child: Icon(sight.group.icon, color: AppColors.teal, size: 32)),
              );
          final asset = sight.thumb == null
              ? none
              : Image.asset(
                  large ? sight.photos.first.asset : sight.thumb!,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                  errorBuilder: (_, __, ___) => none,
                );
          return ownPhotoAt(sight) == null ? asset : ExcludeSemantics(child: StoredPhoto(sight.id, sight.name, empty: asset));
        },
      );
}
