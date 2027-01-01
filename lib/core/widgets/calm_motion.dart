import 'package:flutter/material.dart';
import '../utils/motion_port.dart' if (dart.library.js_interop) '../utils/motion_port_web.dart';

/// Flutter trên web không đọc cài đặt "giảm chuyển động" của máy. Đọc giúp, rồi báo cho mọi màn hình
/// qua `MediaQuery.disableAnimationsOf`.
class CalmMotion extends StatefulWidget {
  final Widget child;

  /// Thay cho cài đặt của máy khi kiểm tra.
  @visibleForTesting
  final bool? less;
  const CalmMotion({super.key, required this.child, this.less});

  @override
  State<CalmMotion> createState() => _CalmMotionState();
}

class _CalmMotionState extends State<CalmMotion> {
  @override
  void initState() {
    super.initState();
    watchMotion(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    watchMotion(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = MediaQuery.of(context);
    return MediaQuery(
      data: data.copyWith(disableAnimations: data.disableAnimations || (widget.less ?? lessMotion)),
      child: widget.child,
    );
  }
}
