import 'dart:ui_web' as ui_web;
import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;
import '../../../core/services/language.dart';
import '../data/sight.dart';

/// Trang nhỏ web/pano/index.html nằm trong app, không tải gì từ trang ngoài.
Widget panoramaView(SightPanorama p, String label) => HtmlElementView.fromTagName(
      key: ValueKey(p.asset),
      tagName: 'iframe',
      onElementCreated: (element) {
        final frame = element as web.HTMLIFrameElement;
        frame.title = label;
        frame.style
          ..border = '0'
          ..width = '100%'
          ..height = '100%';
        frame.src = Uri(path: 'pano/index.html', queryParameters: {
          'src': ui_web.assetManager.getAssetUrl(p.asset),
          'wide': '${p.wide}',
          'tall': '${p.tall}',
          'horizon': '${p.horizon}',
          if (AppLanguage.english) 'lang': 'en',
        }).toString();
      },
    );
