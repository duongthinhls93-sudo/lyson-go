import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/account.dart';
import '../../../core/services/firebase_rest.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/section_title.dart';
import '../../booking/data/sample_places.dart';
import '../../booking/widgets/place_facts.dart' show dateText;
import '../../partner/data/partner_access.dart';
import '../data/reviews.dart';
import '../data/visits.dart';
import 'stars.dart';

const _muted = TextStyle(fontSize: 14, height: 1.5, color: AppColors.muted);

String visitText(VisitHow how) => switch (how) {
      VisitHow.gps => say('Đã đến tận nơi', 'Was at the place'),
      VisitHow.code => say('Khách của cơ sở', 'Guest of this place'),
    };

/// Mục đánh giá ở trang của cơ sở.
class PlaceReviews extends StatefulWidget {
  final Place place;
  const PlaceReviews(this.place, {super.key});

  @override
  State<PlaceReviews> createState() => _PlaceReviewsState();
}

class _PlaceReviewsState extends State<PlaceReviews> {
  static const _few = 3;
  bool _all = false;

  @override
  void initState() {
    super.initState();
    Reviews.instance.refresh();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([Reviews.instance, Account.instance, PartnerAccess.instance]),
        builder: (context, _) => _section(context),
      );

  Widget _section(BuildContext context) {
    final store = Reviews.instance, id = widget.place.id;
    final average = store.averageOf(id), mine = store.mineAt(id);
    final others = store.of(id).where((r) => r != mine).toList();
    // Đánh giá của chính khách đứng đầu, để dễ tìm lại mà sửa.
    final list = [if (mine != null) mine, ...others];
    final shown = _all ? list : list.take(_few).toList();
    final canWrite = store.ready && !PartnerAccess.instance.placeIds.contains(id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(say('Đánh giá của khách', 'Guest reviews')),
        const SizedBox(height: 8),
        if (average == null)
          Text(
            store.ready
                ? say('Chưa có đánh giá. Chỉ khách đã đến mới viết được.',
                    'No reviews yet. Only guests who have been here can write one.')
                : say('Chưa có đánh giá', 'No reviews yet'),
            style: _muted,
          )
        else
          Row(
            children: [
              Text(ratingText(average),
                  style: const TextStyle(fontSize: 34, height: 1.1, fontWeight: FontWeight.w700, letterSpacing: -1)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stars(average, size: 20),
                    const SizedBox(height: 2),
                    Text(
                      say('${reviewCount(list.length)}, đều của khách đã đến',
                          '${reviewCount(list.length)}, all by guests who have been here'),
                      style: _muted.copyWith(fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
        for (final r in shown) _ReviewTile(r, mine: r == mine),
        if (shown.length < list.length)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => setState(() => _all = true),
              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(44, 44)),
              child: Text(say('Xem cả ${list.length} đánh giá', 'See all ${list.length} reviews')),
            ),
          ),
        if (canWrite) ...[
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () => context.push('/review/$id'),
            icon: const Icon(LucideIcons.squarePen, size: 18),
            label: Text(mine == null
                ? say('Viết đánh giá', 'Write a review')
                : say('Sửa đánh giá của bạn', 'Edit your review')),
          ),
        ],
      ],
    );
  }
}

class _ReviewTile extends StatelessWidget {
  final Review review;
  final bool mine;
  const _ReviewTile(this.review, {required this.mine});

  Future<void> _report(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context), router = GoRouter.of(context);
    void tell(String text, [SnackBarAction? action]) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(content: Text(text), action: action));
    }

    if (!Account.instance.isSignedIn) {
      return tell(say('Đăng nhập rồi mới báo được.', 'Sign in first to report a review.'),
          SnackBarAction(label: say('Đăng nhập', 'Sign in'), onPressed: () => router.push('/login')));
    }
    final reason = await showDialog<ReportReason>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(say('Đánh giá này sai ở đâu?', 'What is wrong with this review?')),
        children: [
          for (final r in ReportReason.values)
            SimpleDialogOption(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
              onPressed: () => Navigator.pop(ctx, r),
              child: Text(r.label, style: const TextStyle(fontSize: 16)),
            ),
        ],
      ),
    );
    if (reason == null) return;
    try {
      await Reviews.instance.report(review, reason);
      tell(say('Đã báo cho quản trị. Cảm ơn bạn.', 'Reported to the app team. Thank you.'));
    } on FirebaseRestException catch (e) {
      tell(e.code == 'NETWORK'
          ? e.messageVi
          : say('Chưa báo được. Thử lại sau.', 'Could not report it. Please try again later.'));
    }
  }

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 12),
        padding: EdgeInsets.fromLTRB(16, 14, mine ? 16 : 6, 14),
        decoration: AppCard.box,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mine ? say('${review.name} (bạn)', '${review.name} (you)') : review.name,
                        style: const TextStyle(fontSize: 15, height: 1.4, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 3),
                      Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Stars(review.stars.toDouble(), size: 16),
                          Text(dateText(review.updatedAt), style: _muted.copyWith(fontSize: 13)),
                        ],
                      ),
                    ],
                  ),
                ),
                if (!mine)
                  IconButton(
                    tooltip: say('Báo đánh giá sai', 'Report this review'),
                    onPressed: () => _report(context),
                    icon: const Icon(LucideIcons.flag, size: 17, color: AppColors.muted),
                  ),
              ],
            ),
            if (review.text.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(top: 8, right: mine ? 0 : 10),
                child: Text(review.text,
                    style: const TextStyle(fontSize: 15, height: 1.55, color: AppColors.textSecondary)),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(LucideIcons.badgeCheck, size: 15, color: AppColors.teal),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(visitText(review.how),
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.teal)),
                ),
              ],
            ),
          ],
        ),
      );
}
