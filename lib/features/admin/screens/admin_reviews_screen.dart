import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/account.dart';
import '../../../core/services/firebase_rest.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/home_leading.dart';
import '../../booking/data/places.dart';
import '../../booking/widgets/place_facts.dart' show dateText;
import '../../reviews/data/reviews.dart';
import '../../reviews/widgets/place_reviews.dart' show visitText;
import '../../reviews/widgets/stars.dart';

/// Xem mọi đánh giá, gỡ bài sai. Bài khách báo sai đứng trước.
class AdminReviewsScreen extends StatefulWidget {
  const AdminReviewsScreen({super.key});

  @override
  State<AdminReviewsScreen> createState() => _AdminReviewsScreenState();
}

class _AdminReviewsScreenState extends State<AdminReviewsScreen> {
  Map<String, ReportReason>? _reports;
  bool _failed = false;
  String? _busy, _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    Map<String, ReportReason>? reports;
    try {
      await Reviews.instance.refresh(force: true);
      reports = await ReviewAdmin.reports();
    } on FirebaseRestException catch (_) {}
    if (!mounted) return;
    setState(() {
      _failed = reports == null;
      _reports = reports ?? _reports;
    });
  }

  Future<void> _change(Review r, Future<void> Function() action) async {
    setState(() {
      _busy = r.id;
      _error = null;
    });
    try {
      await action();
      await _load();
    } on FirebaseRestException catch (e) {
      if (mounted) setState(() => _error = e.messageVi);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<void> _remove(Review r) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Gỡ đánh giá này?'),
        content: const Text('Đánh giá mất hẳn, và người viết không đăng lại được cho cơ sở này.\n\n'
            'Chỉ gỡ bài sai sự thật, xúc phạm hoặc quảng cáo. Bài chê đúng thì nên giữ, để khách tin các bài khen.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Giữ lại')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            child: const Text('Gỡ'),
          ),
        ],
      ),
    );
    if (yes == true) await _change(r, () => ReviewAdmin.remove(r));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(leading: homeLeading(context, to: '/admin'), title: const Text('Đánh giá của khách')),
        body: ListenableBuilder(
          listenable: Listenable.merge([Reviews.instance, Places.instance, Account.instance]),
          builder: (context, _) => Account.instance.isAdmin
              ? _list()
              : const Center(child: Text('Chỉ quản trị xem được trang này.')),
        ),
      );

  Widget _list() {
    const note = TextStyle(fontSize: 14, height: 1.5, color: AppColors.muted);
    final reports = _reports;
    final all = Reviews.instance.all;
    final flagged = [for (final r in all) if (reports?[r.id] != null) r];
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            Account.instance.reviewsReady == false
                ? 'Firebase còn dùng quy tắc cũ nên chưa có đánh giá. Chủ app vào trang Quản trị và làm theo thẻ "Cần cập nhật quy tắc bảo mật".'
                : _failed
                    ? 'Chưa tải được. Kiểm tra mạng rồi thử lại.'
                    : reports == null
                        ? 'Đang tải đánh giá.'
                        : all.isEmpty
                            ? 'Chưa có đánh giá nào. In mã đánh giá cho từng cơ sở ở mục Xác minh và thêm ảnh.'
                            : flagged.isEmpty
                                ? '${all.length} đánh giá. Không có bài nào bị báo sai.'
                                : '${all.length} đánh giá, ${flagged.length} bài bị báo sai xếp ở trên.',
            style: note,
          ),
          if (_failed)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(onPressed: _load, child: const Text('Thử lại')),
            ),
          if (_error case final error?) ...[
            const SizedBox(height: 10),
            Text(error, style: const TextStyle(fontSize: 14, color: AppColors.red)),
          ],
          const SizedBox(height: 14),
          for (final r in flagged) _card(r, reports?[r.id]),
          for (final r in all)
            if (!flagged.contains(r)) _card(r, null),
        ],
      ),
    );
  }

  Widget _card(Review r, ReportReason? report) => Container(
        key: ValueKey(r.id),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: AppCard.box,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (report != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    const Icon(LucideIcons.flag, size: 16, color: AppColors.red),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text('Khách báo: ${report.label.toLowerCase()}',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.red)),
                    ),
                  ],
                ),
              ),
            Text(placeById(r.place)?.name ?? 'Cơ sở đã bỏ khỏi app',
                style: const TextStyle(fontSize: 16, height: 1.35, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Stars(r.stars.toDouble(), size: 16),
                Text('${r.name}, ${dateText(r.updatedAt)}', style: const TextStyle(fontSize: 14, height: 1.45)),
              ],
            ),
            Text(visitText(r.how), style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted)),
            if (r.text.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(r.text, style: const TextStyle(fontSize: 15, height: 1.5)),
              ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 16,
              children: [
                if (report != null)
                  TextButton(
                    onPressed: _busy != null ? null : () => _change(r, () => ReviewAdmin.keep(r)),
                    style: _flat,
                    child: const Text('Bài này ổn, giữ lại'),
                  ),
                TextButton(
                  onPressed: _busy != null ? null : () => _remove(r),
                  style: _flat.copyWith(foregroundColor: const WidgetStatePropertyAll(AppColors.red)),
                  child: Text(_busy == r.id ? 'Đang làm' : 'Gỡ đánh giá'),
                ),
                TextButton(
                    onPressed: () => context.push('/place/${r.place}'), style: _flat, child: const Text('Mở trang cơ sở')),
              ],
            ),
          ],
        ),
      );

  static final _flat = TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(44, 44));
}
