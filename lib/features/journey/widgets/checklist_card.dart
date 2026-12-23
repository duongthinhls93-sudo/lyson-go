import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pressable.dart';
import '../../booking/screens/booking_screen.dart';
import '../data/trip_notes.dart';
import 'journey_card.dart';

/// Danh sách việc cần nhớ, bấm để đánh dấu.
class ChecklistCard extends StatefulWidget {
  final String title;
  final List<CheckItem> items;

  /// Hiện trước bấy nhiêu việc, còn lại nằm sau nút "Xem thêm".
  final int first;
  const ChecklistCard({super.key, required this.title, required this.items, this.first = 5});

  @override
  State<ChecklistCard> createState() => _ChecklistCardState();
}

class _ChecklistCardState extends State<ChecklistCard> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final notes = TripNotes.instance;
    return ListenableBuilder(
      listenable: notes,
      builder: (context, _) {
        final items = widget.items;
        final done = items.where(notes.isDone).length;
        final shown = _all ? items : items.take(widget.first).toList();
        return JourneyCard(
          icon: LucideIcons.listChecks,
          title: widget.title,
          trailing: '$done/${items.length}',
          children: [
            const SizedBox(height: 6),
            for (final i in shown) _row(i, notes.isDone(i)),
            if (items.length > widget.first)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => setState(() => _all = !_all),
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(44, 44)),
                  child: Text(_all
                      ? say('Thu gọn', 'Show less')
                      : say('Xem thêm ${items.length - widget.first} việc', 'Show ${items.length - widget.first} more')),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _row(CheckItem i, bool done) => Row(
        children: [
          Expanded(
            child: MergeSemantics(
              child: Semantics(
                checked: done,
                child: Pressable(
                  onTap: i.done != null ? () => context.push(i.route!) : () => TripNotes.instance.toggle(i),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 52),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Icon(done ? LucideIcons.circleCheckBig : LucideIcons.circle,
                              size: 22, color: done ? AppColors.greenDark : AppColors.muted),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(i.title,
                                    style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: done ? AppColors.muted : AppColors.text)),
                                Text(i.hint, style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (i.route case final route?)
            IconButton(
              tooltip: say('Mở: ${i.title}', 'Open: ${i.title}'),
              onPressed: () => route == 'stay' ? BookingScreen.open(context, 'stay') : context.push(route),
              icon: const Icon(LucideIcons.chevronRight, size: 20, color: AppColors.teal),
            ),
        ],
      );
}
