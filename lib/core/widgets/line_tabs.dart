import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'pressable.dart';

/// Hàng tab chữ có gạch chân ở tab đang mở. Nhiều tab quá thì kéo ngang được.
class LineTabs extends StatefulWidget {
  final List<String> tabs;
  final int index;
  final ValueChanged<int> onChanged;
  const LineTabs({super.key, required this.tabs, required this.index, required this.onChanged});

  @override
  State<LineTabs> createState() => _LineTabsState();
}

class _LineTabsState extends State<LineTabs> {
  final _scroll = ScrollController();
  final _open = GlobalKey();

  @override
  void initState() {
    super.initState();
    _show();
  }

  @override
  void didUpdateWidget(LineTabs old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index || old.tabs.length != widget.tabs.length) _show();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Kéo ngang để tab đang mở nằm trong khung nhìn. Không đụng tới chỗ cuộn của cả trang.
  void _show() => WidgetsBinding.instance.addPostFrameCallback((_) {
        final tab = _open.currentContext?.findRenderObject();
        if (!mounted || tab == null || !_scroll.hasClients) return;
        _scroll.position.ensureVisible(tab, alignment: 0.5, duration: const Duration(milliseconds: 200));
      });

  @override
  Widget build(BuildContext context) {
    final n = widget.tabs.length;
    return LayoutBuilder(
      builder: (context, box) => DecoratedBox(
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
        child: SingleChildScrollView(
          controller: _scroll,
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final (i, text) in widget.tabs.indexed)
                Pressable(
                  key: i == widget.index ? _open : null,
                  onTap: () => widget.onChanged(i),
                  selected: i == widget.index,
                  child: Container(
                    constraints: BoxConstraints(minHeight: 48, minWidth: box.maxWidth / (n > 4 ? 4.5 : n)),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      border: Border(
                          bottom: BorderSide(color: i == widget.index ? AppColors.teal : Colors.transparent, width: 3)),
                    ),
                    child: Text(
                      text,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: i == widget.index ? FontWeight.w700 : FontWeight.w500,
                        color: i == widget.index ? AppColors.teal : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
