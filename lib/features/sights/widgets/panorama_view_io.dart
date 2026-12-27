import 'package:flutter/widgets.dart';
import '../data/sight.dart';

/// Ngoài trình duyệt chưa có bộ xoay ảnh: hiện ảnh phẳng, kéo ngang.
Widget panoramaView(SightPanorama p, String label) => SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Image.asset(p.asset, fit: BoxFit.fitHeight, height: double.infinity, semanticLabel: label),
    );
