import 'dart:js_interop';
import 'package:web/web.dart' as web;

final _query = web.window.matchMedia('(prefers-reduced-motion: reduce)');

bool get lessMotion => _query.matches;

void watchMotion(void Function()? changed) =>
    _query.onchange = changed == null ? null : ((web.Event _) => changed()).toJS;
