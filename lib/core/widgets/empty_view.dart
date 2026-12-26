import 'package:flutter/material.dart';
import 'icon_tile.dart';

/// Chỗ chưa có gì để xem: nói rõ vì sao trống và nên làm gì tiếp.
class EmptyView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? text;
  final String? action;
  final VoidCallback? onAction;
  const EmptyView({super.key, required this.icon, required this.title, this.text, this.action, this.onAction});

  @override
  Widget build(BuildContext context) => Center(
        heightFactor: 1,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(child: IconTile(icon, size: 64)),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, height: 1.35, fontWeight: FontWeight.w700),
              ),
              if (text case final t?) ...[
                const SizedBox(height: 6),
                Text(t, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5)),
              ],
              if (action case final a?) ...[
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: onAction,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(160, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                  ),
                  child: Text(a),
                ),
              ],
            ],
          ),
        ),
      );
}
