import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/app_theme.dart';
import 'icon_tile.dart';
import 'pressable.dart';

/// Một dòng trong [LinkCard].
class LinkRow {
  final IconData? icon;

  /// Hình vẽ riêng của app, thay cho [icon].
  final Widget? art;
  final String title;
  final String? sub;
  final Color color;
  final Color background;
  final VoidCallback onTap;
  const LinkRow(
    this.icon,
    this.title,
    this.onTap, {
    this.art,
    this.sub,
    this.color = AppColors.teal,
    this.background = AppColors.tealLight,
  });
}

/// Các lối vào xếp trong cùng một thẻ, cách nhau bằng đường kẻ mảnh.
class LinkCard extends StatelessWidget {
  final List<LinkRow> rows;

  /// Chỉ có hình nét, không có ô nền phía sau.
  final bool plain;
  const LinkCard(this.rows, {super.key, this.plain = false});

  static const _side = 16.0, _gap = 16.0;
  double get _tile => plain ? 24 : 40;

  @override
  Widget build(BuildContext context) => Container(
        decoration: AppCard.box,
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            for (final (i, r) in rows.indexed) ...[
              if (i > 0) Divider(height: 1, indent: _side + _tile + _gap, endIndent: _side, color: AppColors.borderLight),
              Pressable(
                onTap: r.onTap,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: _side, vertical: plain ? 17 : 10),
                  child: Row(
                    children: [
                      if (plain)
                        r.art ?? Icon(r.icon, size: _tile, color: r.color)
                      else
                        IconTile(r.icon, art: r.art, size: _tile, color: r.color, background: r.background),
                      const SizedBox(width: _gap),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.title,
                                style: TextStyle(
                                    fontSize: 15, height: 1.35, fontWeight: plain ? FontWeight.w500 : FontWeight.w600)),
                            if (r.sub case final s?)
                              Text(s, style: const TextStyle(fontSize: 13, height: 1.35, color: AppColors.muted)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(LucideIcons.chevronRight, size: 20, color: AppColors.muted),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      );
}
