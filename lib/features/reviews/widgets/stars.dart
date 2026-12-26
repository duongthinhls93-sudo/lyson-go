import 'package:flutter/material.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../data/reviews.dart';

/// Năm ngôi sao, tính tới nửa sao. Trình đọc màn hình đọc thành số.
class Stars extends StatelessWidget {
  final double value;
  final double size;
  const Stars(this.value, {super.key, this.size = 18});

  @override
  Widget build(BuildContext context) {
    final half = (value * 2).round() / 2;
    final whole = half == half.roundToDouble();
    return Semantics(
      label: say('${whole ? half.round() : ratingText(half)} trên 5 sao', '${whole ? half.round() : half} out of 5 stars'),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 5; i++)
            Icon(
              half >= i
                  ? Icons.star_rounded
                  : half >= i - .5
                      ? Icons.star_half_rounded
                      : Icons.star_outline_rounded,
              size: size,
              color: AppColors.star,
            ),
        ],
      ),
    );
  }
}

String reviewCount(int n) => say('$n đánh giá', '$n ${n == 1 ? 'review' : 'reviews'}');

/// "★ 4,5 · 12 đánh giá". Chưa có đánh giá thì không hiện gì, để không ai hiểu là 0 điểm.
class RatingLine extends StatelessWidget {
  final String placeId;
  final EdgeInsets padding;
  const RatingLine(this.placeId, {super.key, this.padding = EdgeInsets.zero});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Reviews.instance,
        builder: (_, __) {
          final average = Reviews.instance.averageOf(placeId);
          if (average == null) return const SizedBox.shrink();
          final count = Reviews.instance.of(placeId).length;
          return Padding(
            padding: padding,
            child: Semantics(
              label: say('${ratingText(average)} trên 5 sao, ${reviewCount(count)}',
                  '${ratingText(average)} out of 5 stars, ${reviewCount(count)}'),
              excludeSemantics: true,
              child: Row(
                children: [
                  const Icon(Icons.star_rounded, size: 17, color: AppColors.star),
                  const SizedBox(width: 3),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        text: ratingText(average),
                        style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.text),
                        children: [
                          TextSpan(
                            text: ' · ${reviewCount(count)}',
                            style: const TextStyle(fontWeight: FontWeight.w500, color: AppColors.muted),
                          ),
                        ],
                      ),
                      style: const TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
}
