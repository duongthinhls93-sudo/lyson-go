import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/account.dart';
import '../../../core/services/language.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/home_leading.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/link_card.dart';
import '../../../core/widgets/pill_tabs.dart';
import '../../../core/widgets/section_title.dart';
import '../../account/data/device_data.dart';
import '../data/policy.dart';

/// Quyền riêng tư và điều khoản sử dụng, kèm nút để khách tự quản lý dữ liệu.
class PolicyScreen extends StatefulWidget {
  /// Mở sẵn tab Điều khoản.
  final bool terms;
  const PolicyScreen({super.key, this.terms = false});

  @override
  State<PolicyScreen> createState() => _PolicyScreenState();
}

class _PolicyScreenState extends State<PolicyScreen> {
  late var _tab = widget.terms ? 1 : 0;
  final _scroll = ScrollController();
  bool _busy = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _erase() async {
    if (_busy) return;
    final signedIn = Account.instance.isSignedIn;
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(say('Xoá dữ liệu trên máy này?', 'Delete the data on this phone?')),
        content: Text(signedIn
            ? say(
                'App sẽ đăng xuất và xoá địa điểm đã lưu, con dấu, bài đã nghe và chuyến đi khỏi máy này. Bản sao trong tài khoản vẫn còn.\n\n'
                    'Nhật ký, danh sách chuẩn bị và sổ chia tiền không có bản sao, xoá là mất hẳn.',
                'The app will sign you out and remove your saved places, stamps, audio history and trip from this phone. The copy in your account stays.\n\n'
                    'Your diary, packing list and shared expenses have no copy, so they will be gone for good.')
            : say(
                'Địa điểm đã lưu, con dấu, bài đã nghe, chuyến đi, nhật ký, danh sách chuẩn bị và sổ chia tiền sẽ mất hẳn, không lấy lại được.\n\n'
                    'Thông báo tàu, nếu đang bật, vẫn giữ nguyên.',
                'Your saved places, stamps, audio history, trip, diary, packing list and shared expenses will be gone for good.\n\n'
                    'Ferry alerts stay on if you use them.')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(say('Giữ lại', 'Keep it'))),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            child: Text(say('Xoá', 'Delete')),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    var done = false;
    try {
      done = await eraseDeviceData();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    messenger.showSnackBar(SnackBar(
      content: Text(done
          ? say('Đã xoá dữ liệu trên máy này.', 'The data on this phone has been deleted.')
          : say('Đã đăng xuất, nhưng chưa sao lưu được nên app chưa xoá gì. Muốn xoá luôn, hãy bấm xoá lần nữa.',
              'You are signed out, but the backup did not go through, so nothing was deleted. Tap delete again if you still want to.')),
    ));
  }

  void _show(int tab) {
    setState(() => _tab = tab);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final privacy = _tab == 0;
    final d = policyUpdated;
    final date = '${d.day}/${d.month}/${d.year}';
    return Scaffold(
      appBar: AppBar(
        leading: homeLeading(context, to: '/account'),
        title: Text(say('Riêng tư và điều khoản', 'Privacy and terms')),
      ),
      body: ListView(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 40),
        children: [
          PillTabs(
            tabs: [
              (LucideIcons.shieldCheck, say('Quyền riêng tư', 'Privacy')),
              (LucideIcons.fileText, say('Điều khoản', 'Terms')),
            ],
            index: _tab,
            onChanged: _show,
          ),
          const SizedBox(height: 12),
          Text(
            say('Cập nhật ngày $date', 'Updated on $date (day/month/year)'),
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          const SizedBox(height: 12),
          _Summary(privacy ? privacySummary : termsSummary),
          if (privacy) ...[
            const SizedBox(height: 24),
            SectionTitle(say('Tự quản lý dữ liệu', 'Manage your data')),
            const SizedBox(height: 10),
            LinkCard([
              LinkRow(LucideIcons.circleUserRound, say('Tài khoản của tôi', 'My account'), () => context.push('/profile'),
                  sub: say('Xem, sửa hoặc xoá tài khoản', 'See, change or delete your account')),
              LinkRow(LucideIcons.bell, say('Thông báo và vị trí', 'Alerts and location'), () => context.push('/alerts'),
                  sub: say('Bật hoặc tắt từng loại tin', 'Turn each kind on or off')),
              LinkRow(LucideIcons.trash2, say('Xoá dữ liệu trên máy này', 'Delete the data on this phone'), _erase,
                  sub: _busy
                      ? say('Đang xoá', 'Deleting')
                      : say('Địa điểm đã lưu, chuyến đi, nhật ký', 'Saved places, trip, diary'),
                  color: AppColors.red,
                  background: AppColors.redBg),
            ]),
          ],
          const SizedBox(height: 24),
          SectionTitle(say('Chi tiết', 'Details')),
          const SizedBox(height: 10),
          // Đổi tab thì các mục của tab kia đóng lại.
          _Parts(privacy ? privacyParts : termsParts, key: ValueKey(_tab)),
          if (!privacy) ...[
            const SizedBox(height: 12),
            LinkCard([
              LinkRow(LucideIcons.copyright, say('Nguồn ảnh và bản quyền', 'Photo and data credits'),
                  () => context.push('/credits'),
                  sub: say('Tác giả, giấy phép và nguồn dữ liệu', 'Authors, licenses and data sources')),
            ]),
          ],
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  final List<(IconData, String)> points;
  const _Summary(this.points);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: AppCard.box,
        child: Column(
          children: [
            for (final (i, (icon, text)) in points.indexed) ...[
              if (i > 0) const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 22, color: AppColors.teal),
                  const SizedBox(width: 12),
                  Expanded(child: Text(text, style: const TextStyle(fontSize: 15, height: 1.45, color: AppColors.text))),
                ],
              ),
            ],
          ],
        ),
      );
}

class _Parts extends StatelessWidget {
  final List<PolicyPart> parts;
  const _Parts(this.parts, {super.key});

  @override
  Widget build(BuildContext context) => Material(
        color: AppColors.surface,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(side: AppCard.line, borderRadius: AppCard.radius),
        child: Column(
          children: [
            for (final (i, p) in parts.indexed) ...[
              if (i > 0) const Divider(height: 1, color: AppColors.borderLight),
              ExpansionTile(
                shape: const Border(),
                collapsedShape: const Border(),
                tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                childrenPadding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                iconColor: AppColors.teal,
                collapsedIconColor: AppColors.muted,
                leading: IconTile(p.icon, size: 38),
                // Trình đọc màn hình cần biết dòng này bấm được.
                title: Semantics(
                  button: true,
                  child: Text(
                    p.title,
                    style: const TextStyle(fontSize: 15, height: 1.35, fontWeight: FontWeight.w600, color: AppColors.text),
                  ),
                ),
                children: [
                  for (final line in p.lines)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(line, style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.textSecondary)),
                    ),
                ],
              ),
            ],
          ],
        ),
      );
}
