import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/account.dart';
import '../../../core/theme/app_theme.dart';
import '../../partner/widgets/place_photo_editor.dart';
import '../../sights/data/nearby_sights.dart';
import '../../sights/data/sights.dart';
// Khách không cần trang ghim vị trí, nên chỉ tải khi quản trị bấm.
import '../screens/map_points_screen.dart' deferred as points;

/// Khung trên trang điểm đến, chỉ quản trị thấy: đứng tại chỗ thì thêm ảnh và ghim vị trí luôn.
class SightAdminBox extends StatelessWidget {
  final Sight sight;
  const SightAdminBox(this.sight, {super.key});

  Future<void> _pin(BuildContext context) async {
    try {
      await points.loadLibrary();
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Chưa mở được. Kiểm tra mạng rồi mở lại app.')));
      return;
    }
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(fullscreenDialog: true, builder: (_) => points.MapPointForm(sight: sight)),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Account.instance,
        builder: (context, _) => !Account.instance.isAdmin
            ? const SizedBox.shrink()
            : Container(
                margin: const EdgeInsets.only(top: 20),
                padding: const EdgeInsets.all(16),
                decoration: AppCard.box,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Row(
                      children: [
                        Icon(LucideIcons.lock, size: 17, color: AppColors.muted),
                        SizedBox(width: 7),
                        Expanded(
                          child: Text('Chỉ quản trị thấy khung này',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.muted)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (needsPosition(sight)) ...[
                      OutlinedButton.icon(
                        onPressed: () => _pin(context),
                        icon: const Icon(LucideIcons.mapPinPlus, size: 18),
                        label: const Text('Ghim vị trí'),
                      ),
                      const SizedBox(height: 8),
                    ],
                    PlacePhotoEditor(id: sight.id, name: sight.name, note: PlacePhotoEditor.sightNote),
                  ],
                ),
              ),
      );
}
