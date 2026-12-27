import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/not_found_view.dart';
import '../data/sights.dart';
import '../widgets/panorama_view.dart';

/// Đứng tại chỗ nhìn quanh: ảnh 360° của một điểm đến.
class SightPanoramaScreen extends StatelessWidget {
  final String id;
  const SightPanoramaScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    final sight = sightById(id), panorama = sight?.panorama;
    if (sight == null || panorama == null) return const NotFoundView();
    return Scaffold(
      backgroundColor: AppColors.tealDark,
      appBar: AppBar(
        backgroundColor: AppColors.tealDark,
        foregroundColor: Colors.white,
        leading: IconButton(
          tooltip: say('Quay lại', 'Back'),
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => context.canPop() ? context.pop() : context.go('/sight/$id'),
        ),
        title: Text(sight.shownName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, box) {
            final view = PanoramaView(panorama,
                label: say('Ảnh 360° ${sight.shownName}. ${panorama.shownFrom}', '360° photo of ${sight.shownName}. ${panorama.shownFrom}'));
            // Máy nằm ngang: ảnh chiếm hết chỗ.
            if (box.maxWidth > box.maxHeight * 1.2) return view;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: (box.maxWidth * 1.05).clamp(0.0, box.maxHeight * 0.66), child: view),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(panorama.shownFrom,
                            style: const TextStyle(fontSize: 16, height: 1.5, fontWeight: FontWeight.w600, color: Colors.white)),
                        const SizedBox(height: 10),
                        Text(
                          say('Kéo sang hai bên để xoay. Chụm hai ngón để phóng to. Để máy nằm ngang thì ảnh lớn hơn.',
                              'Drag sideways to look around. Pinch to zoom. Turn your phone sideways for a bigger view.'),
                          style: const TextStyle(fontSize: 14.5, height: 1.5, color: AppColors.tealLight),
                        ),
                        const SizedBox(height: 10),
                        Text(say('Ảnh: ${panorama.author}', 'Photo: ${panorama.author}'),
                            style: const TextStyle(fontSize: 13.5, height: 1.5, color: AppColors.tealLight)),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
