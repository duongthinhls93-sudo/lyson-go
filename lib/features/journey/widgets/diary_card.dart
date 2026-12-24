import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/money.dart';
import '../../passport/data/keepsake.dart';
import '../../passport/data/passport.dart';
import '../../sights/data/sights.dart';
import '../../trip/data/trip_money.dart';
import '../../trip/data/trip_plan.dart';
import '../data/trip_stage.dart';
import '../data/trip_notes.dart';
import 'journey_card.dart';

/// Nhật ký: tóm tắt từ những gì app đã ghi, và chỗ để khách viết thêm.
class DiaryCard extends StatefulWidget {
  final TripPlan? plan;
  const DiaryCard({super.key, required this.plan});

  @override
  State<DiaryCard> createState() => _DiaryCardState();
}

class _DiaryCardState extends State<DiaryCard> {
  late final _text = TextEditingController(text: TripNotes.instance.diaryOf(widget.plan));

  @override
  void didUpdateWidget(DiaryCard old) {
    super.didUpdateWidget(old);
    if (old.plan?.startIso != widget.plan?.startIso) _text.text = TripNotes.instance.diaryOf(widget.plan);
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  /// Con dấu đóng trong những ngày của chuyến này.
  List<Sight> _visited() {
    final p = widget.plan;
    return [
      for (final s in sights)
        if (Passport.instance.stamps[s.id] case final at?)
          if (p == null || (daysUntil(p.start, at) <= 0 && daysUntil(p.end, at) >= 0)) s,
    ];
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([Passport.instance, TripMoney.instance]),
        builder: (context, _) {
          final p = widget.plan;
          final visited = _visited();
          final spent = TripMoney.instance.total;
          final facts = [
            if (p != null)
              (
                LucideIcons.calendarDays,
                '${p.days == 1 ? dayMonth(p.start.day, p.start.month) : '${dayMonth(p.start.day, p.start.month)} – ${dayMonth(p.end.day, p.end.month)}'}'
                    ' · ${say('${p.people} người', '${p.people} ${p.people == 1 ? 'person' : 'people'}')}'
              ),
            (
              LucideIcons.stamp,
              visited.isEmpty
                  ? say('Chưa có con dấu nào trong chuyến này', 'No stamps from this trip')
                  : say('Đã đóng dấu: ${visited.map((s) => s.shownName).join(', ')}', 'Stamps: ${visited.map((s) => s.shownName).join(', ')}')
            ),
            if (spent > 0) (LucideIcons.wallet, say('Cả nhóm đã ghi chi ${vnd(spent)}', 'Group spending recorded: ${vnd(spent)}')),
          ];
          return JourneyCard(
            icon: LucideIcons.bookHeart,
            title: say('Nhật ký chuyến đi', 'Trip diary'),
            children: [
              const SizedBox(height: 10),
              for (final (icon, text) in facts)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(padding: const EdgeInsets.only(top: 2), child: Icon(icon, size: 17, color: AppColors.muted)),
                      const SizedBox(width: 10),
                      Expanded(child: Text(text, style: const TextStyle(fontSize: 14, height: 1.45))),
                    ],
                  ),
                ),
              const SizedBox(height: 4),
              TextField(
                controller: _text,
                minLines: 3,
                maxLines: 8,
                onChanged: (v) => TripNotes.instance.write(widget.plan, v),
                style: const TextStyle(fontSize: 15, height: 1.5),
                decoration: InputDecoration(
                  hintText: say('Điều bạn nhớ nhất ở Lý Sơn', 'What will you remember most about Lý Sơn?'),
                  hintStyle: const TextStyle(fontSize: 14, color: AppColors.muted),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(say('Tự lưu trên điện thoại này, không ai khác đọc được.', 'Saved on this phone only. Nobody else can read it.'),
                  style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted)),
            ],
          );
        },
      );
}

/// Ảnh kỷ niệm và giấy chứng nhận, làm từ các con dấu.
class KeepsakeCard extends StatelessWidget {
  const KeepsakeCard({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([Passport.instance, TripMoney.instance]),
        builder: (context, _) {
          final have = Passport.instance.stamps.length;
          return JourneyCard(
            icon: LucideIcons.image,
            title: say('Kỷ niệm mang về', 'Souvenirs'),
            children: [
              const SizedBox(height: 4),
              for (final k in KeepsakeKind.values)
                JourneyRow(
                  icon: k.icon,
                  title: k.title,
                  subtitle: have >= k.need
                      ? k.about
                      : say('Cần ${k.need} con dấu, bạn có $have', 'Needs ${k.need} ${k.need == 1 ? 'stamp' : 'stamps'}, you have $have'),
                  onTap: () => context.push(have >= k.need ? '/passport/${k.name}' : '/passport'),
                ),
              if (TripMoney.instance.members.isNotEmpty)
                JourneyRow(
                  icon: LucideIcons.wallet,
                  title: say('Chia tiền nhóm', 'Split the costs'),
                  subtitle: say('Xem ai trả lại ai bao nhiêu', 'See who pays whom'),
                  onTap: () => context.push('/trip/money'),
                ),
            ],
          );
        },
      );
}
