import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/money.dart';
import '../data/planner.dart';
import '../data/trip_plan.dart';

/// Dự tính chi phí cả nhóm, từng khoản một.
class CostCard extends StatelessWidget {
  final TripPlan plan;
  final String? ferryPrice;
  const CostCard({super.key, required this.plan, this.ferryPrice});

  @override
  Widget build(BuildContext context) {
    final lines = estimateCost(plan, ferryPrice: ferryPrice);
    final total = totalOf(lines);
    final missing = lines.where((l) => l.amount == null).map((l) => l.label.replaceFirstMapped(RegExp('^.'), (m) => m[0]!.toLowerCase())).toList();
    final budget = plan.budget;
    final n = plan.people;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppCard.box,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final l in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                        Text(l.detail, style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l.amount == null ? say('Chưa tính', 'Not included') : vndRange(l.amount!.low, l.amount!.high),
                      textAlign: TextAlign.right,
                      style: TextStyle(fontSize: 14, color: l.amount == null ? AppColors.muted : AppColors.text),
                    ),
                  ),
                ],
              ),
            ),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 12),
          Text(say('Tổng dự tính', 'Estimated total'), style: TextStyle(fontSize: 13, color: AppColors.muted)),
          Text(vndRange(total.low, total.high), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          if (n > 1)
            Text(say('Mỗi người ${vndRange(total.low ~/ n, total.high ~/ n)}',
                '${vndRange(total.low ~/ n, total.high ~/ n)} per person'),
                style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.textSecondary)),
          if (missing.isNotEmpty)
            Text(say('Chưa gồm ${missing.join(', ')}.', 'Not included yet: ${missing.join(', ')}.'),
                style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.textSecondary)),
          if (budget != null) ...[
            const SizedBox(height: 10),
            BudgetNote(
              budget: budget,
              low: total.low, high: total.high, missing: missing,
              onAddFood: plan.foodPerDay == null ? () => context.push('/trip/edit') : null,
            ),
          ],
          const SizedBox(height: 10),
          Text(
            say('Tính từ giá trong app, để tham khảo. Nên gọi hỏi lại trước khi đặt.',
                'Based on prices in the app, as a guide only. Call to check before you book.'),
            style: TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

enum BudgetState { within, unknown, over }

/// So tổng dự tính với ngân sách. Còn khoản chưa có giá thì chưa kết luận là đủ tiền,
/// nhưng các khoản đã biết mà vượt rồi thì chắc chắn vượt.
BudgetState budgetState({required int budget, required int low, required int high, required bool complete}) => low > budget
    ? BudgetState.over
    : complete && high <= budget
        ? BudgetState.within
        : BudgetState.unknown;

class BudgetNote extends StatelessWidget {
  final int budget;
  final int low;
  final int high;

  /// Các khoản chưa có số tiền, viết thường.
  final List<String> missing;

  /// Mở chỗ nhập tiền ăn, khi khoản này còn thiếu.
  final VoidCallback? onAddFood;
  const BudgetNote({
    super.key,
    required this.budget,
    required this.low,
    required this.high,
    required this.missing,
    this.onAddFood,
  });

  @override
  Widget build(BuildContext context) {
    final names = missing.join(', ');
    final (icon, background, color, title, text) =
        switch (budgetState(budget: budget, low: low, high: high, complete: missing.isEmpty)) {
      BudgetState.within => (
          LucideIcons.circleCheck,
          AppColors.greenBg,
          AppColors.greenDark,
          say('Trong ngân sách', 'Within budget'),
          say('Đã tính đủ các khoản ở trên. Còn khoảng ${vnd(budget - high)} so với ngân sách ${vnd(budget)}.',
              'Every cost above is included. About ${vnd(budget - high)} left of your ${vnd(budget)} budget.'),
        ),
      BudgetState.over => (
          LucideIcons.circleX,
          AppColors.redBg,
          AppColors.redText,
          say('Vượt ngân sách', 'Over budget'),
          say('Cao hơn ngân sách ${vnd(budget)} ít nhất ${vnd(low - budget)}${missing.isEmpty ? '' : ', chưa kể $names'}.',
              'At least ${vnd(low - budget)} over your ${vnd(budget)} budget${missing.isEmpty ? '' : ', not counting $names'}.'),
        ),
      BudgetState.unknown => (
          LucideIcons.circleQuestionMark,
          AppColors.goldBg,
          AppColors.gold,
          say('Chưa đủ dữ liệu để kết luận', 'Not enough information yet'),
          missing.isEmpty
              ? say('Tổng có thể thấp hoặc cao hơn ngân sách ${vnd(budget)}, tuỳ mức giá bạn chọn. Gọi hỏi giá để biết chắc.',
                  'The total may be under or over your ${vnd(budget)} budget, depending on the prices you choose. Call to confirm prices.')
              : say('Ngân sách ${vnd(budget)}, nhưng còn thiếu tiền $names. Bổ sung khoản này rồi mới biết đủ hay không.',
                  'Your budget is ${vnd(budget)}, but the cost of $names is missing. Add it to see if the budget is enough.'),
        ),
    };
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 14, height: 1.4, fontWeight: FontWeight.w700, color: color)),
                Text(text, style: TextStyle(fontSize: 13, height: 1.5, color: color)),
                if (onAddFood case final add?)
                  TextButton(
                    onPressed: add,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(44, 44),
                      foregroundColor: color,
                    ),
                    child: Text(
                      say('Nhập tiền ăn', 'Enter food cost'),
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w700, decoration: TextDecoration.underline),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
