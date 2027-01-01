import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../services/language.dart';
import '../widgets/empty_view.dart';
import 'reload.dart' if (dart.library.js_interop) 'reload_web.dart';

/// Vẽ một trang từ địa chỉ.
typedef PageMaker = Widget Function(GoRouterState);

/// Một nhóm trang không kèm trong phần tải đầu tiên, để khách mở app nhanh hơn.
/// App hiện xong thì tự tải nốt ([loadSoon]); khách bấm vào trước đó thì tải ngay lúc bấm.
class LaterPages {
  final Future<void> Function() _load;

  /// Danh sách trang, theo đúng địa chỉ trong app_router.dart.
  final Map<String, PageMaker> Function() _pages;
  LaterPages(this._load, this._pages);

  Future<void>? _running;
  bool ready = false;

  Future<void> load() => _running ??= _load().then((_) => ready = true, onError: (Object e) {
        _running = null;
        throw e;
      });

  PageMaker at(String path) => _pages()[path]!;

  /// Tải lần lượt khi máy đã rảnh. Lỗi mạng thì thôi, lúc khách mở trang sẽ tải lại.
  static Future<void> loadSoon(List<LaterPages> groups) async {
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    for (final g in groups) {
      try {
        await g.load();
      } catch (e) {
        debugPrint('LaterPages: $e');
      }
    }
  }
}

/// Trang thuộc nhóm tải sau: đang tải thì hiện vòng chờ, tải hỏng thì mời tải lại.
class LaterPage extends StatefulWidget {
  final LaterPages group;
  final WidgetBuilder builder;
  const LaterPage(this.group, this.builder, {super.key});

  @override
  State<LaterPage> createState() => _LaterPageState();
}

class _LaterPageState extends State<LaterPage> {
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    if (!widget.group.ready) _load();
  }

  Future<void> _load() async {
    try {
      await widget.group.load();
    } catch (_) {
      _failed = true;
    }
    if (mounted) setState(() {});
  }

  void _again() {
    // App có bản mới trong lúc đang mở thì phần tải sau không khớp nữa: mở lại cả trang mới hết lỗi.
    if (reloadApp()) return;
    setState(() => _failed = false);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.group.ready) return widget.builder(context);
    return Scaffold(
      appBar: Navigator.canPop(context) ? AppBar() : null,
      body: Center(
        child: _failed
            ? SingleChildScrollView(
                child: EmptyView(
                  icon: LucideIcons.wifiOff,
                  title: say('Chưa mở được trang này', 'This page did not load'),
                  text: say('Kiểm tra mạng rồi tải lại.', 'Check your connection and reload.'),
                  action: say('Tải lại', 'Reload'),
                  onAction: _again,
                ),
              )
            : CircularProgressIndicator(semanticsLabel: say('Đang tải', 'Loading')),
      ),
    );
  }
}
