import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pressable.dart';

/// Ghi nguồn dữ liệu bản đồ. Hướng dẫn của OpenStreetMap cho thu lại sau 5 giây
/// hoặc khi khách chạm vào bản đồ, nên chỉ hiện lúc mở rồi còn một chấm nhỏ dẫn tới trang nguồn.
class MapCredit extends StatefulWidget {
  final ValueListenable<bool> touched;
  const MapCredit({super.key, required this.touched});

  static const shownFor = Duration(seconds: 5);

  @override
  State<MapCredit> createState() => _MapCreditState();
}

class _MapCreditState extends State<MapCredit> {
  bool _open = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(MapCredit.shownFor, _close);
    widget.touched.addListener(_close);
  }

  void _close() {
    _timer?.cancel();
    if (_open && mounted) setState(() => _open = false);
  }

  @override
  void dispose() {
    _timer?.cancel();
    widget.touched.removeListener(_close);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: () => context.push('/credits'),
        label: say('Nguồn dữ liệu bản đồ: OpenStreetMap, Overture Maps', 'Map data: OpenStreetMap, Overture Maps'),
        // Chỗ luôn cao bằng nhau, để lúc thu lại các nút phía trên không nhảy.
        child: Container(
          constraints: const BoxConstraints(minWidth: 52, minHeight: 32),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          alignment: Alignment.centerLeft,
          child: DecoratedBox(
            // Nền mờ để đọc được khi bản đồ hoặc tên ghim nằm ngay dưới.
            decoration: BoxDecoration(
              color: AppColors.ground.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: _open ? const EdgeInsets.symmetric(horizontal: 8, vertical: 2) : const EdgeInsets.all(3),
              child: _open
                  ? const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('© OpenStreetMap contributors, Overture Maps',
                          style: TextStyle(fontSize: 11, height: 1.45, color: AppColors.textSecondary)),
                    )
                  : const Icon(LucideIcons.info, size: 16, color: AppColors.textSecondary),
            ),
          ),
        ),
      );
}
