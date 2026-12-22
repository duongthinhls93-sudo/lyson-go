import 'package:flutter/material.dart';

/// Vùng bấm được dùng chung: mờ nhẹ khi nhấn, báo cho trình đọc màn hình
/// biết đây là nút, và bấm được bằng bàn phím.
class Pressable extends StatefulWidget {
  final VoidCallback? onTap;
  final Widget child;

  /// Tên đọc cho người dùng trình đọc màn hình, cần khi nút chỉ có biểu tượng.
  final String? label;

  /// Đang được chọn hay không, với nút lọc và thẻ ngày.
  final bool? selected;

  const Pressable({super.key, required this.onTap, required this.child, this.label, this.selected});

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;
  bool _focused = false;

  void _setDown(bool v) {
    if (_down != v && mounted) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Semantics(
      container: true,
      button: true,
      enabled: widget.onTap != null,
      selected: widget.selected,
      label: widget.label,
      child: FocusableActionDetector(
        enabled: widget.onTap != null,
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) {
            widget.onTap?.call();
            return null;
          }),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onTapDown: (_) => _setDown(true),
          onTapUp: (_) => _setDown(false),
          onTapCancel: () => _setDown(false),
          child: AnimatedOpacity(
            duration: still ? Duration.zero : const Duration(milliseconds: 120),
            opacity: _down ? 0.6 : 1,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                border: _focused ? Border.all(color: Theme.of(context).colorScheme.primary, width: 2) : null,
                borderRadius: BorderRadius.circular(12),
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
