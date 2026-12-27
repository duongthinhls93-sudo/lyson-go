import 'package:flutter/widgets.dart';
import '../data/sight.dart';
import 'panorama_view_io.dart' if (dart.library.js_interop) 'panorama_view_web.dart' as platform;

/// Khung xoay ảnh 360°.
class PanoramaView extends StatelessWidget {
  final SightPanorama panorama;

  /// Tên cho máy đọc màn hình.
  final String label;
  const PanoramaView(this.panorama, {super.key, required this.label});

  @override
  Widget build(BuildContext context) => platform.panoramaView(panorama, label);
}
