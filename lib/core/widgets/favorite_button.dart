import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../services/favorites.dart';
import '../services/language.dart';
import '../theme/app_theme.dart';
import 'pressable.dart';

/// Nút tim để lưu địa điểm. Vùng bấm luôn 44 px dù hình tròn nhỏ hơn.
class FavoriteButton extends StatelessWidget {
  final String id;
  final String name;
  final Color background;

  const FavoriteButton({super.key, required this.id, required this.name, this.background = Colors.white});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Favorites.instance,
      builder: (_, __) {
        final saved = Favorites.instance.contains(id);
        return Pressable(
          onTap: () => Favorites.instance.toggle(id),
          selected: saved,
          label: saved ? say('Bỏ lưu $name', 'Remove $name from saved') : say('Lưu $name', 'Save $name'),
          child: SizedBox.square(
            dimension: 44,
            child: Center(
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(color: background, shape: BoxShape.circle),
                child: Icon(
                  saved ? Icons.favorite_rounded : LucideIcons.heart,
                  size: 18,
                  color: saved ? AppColors.coral : AppColors.tealDark,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
