import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/utils/contact.dart';
import '../../../core/services/account.dart';
import '../../../core/services/app_refresh.dart';
import '../../../core/services/firebase_rest.dart';
import '../../../core/services/push/push_opt_in_card.dart';
import '../../../core/services/push/push_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../booking/data/places.dart';
import '../../partner/data/partner_access.dart';
import '../../../core/widgets/home_leading.dart';

/// Chủ app duyệt yêu cầu nhận cơ sở và xem ai đang quản lý cơ sở nào.
class AdminPartnersScreen extends StatefulWidget {
  const AdminPartnersScreen({super.key});

  @override
  State<AdminPartnersScreen> createState() => _AdminPartnersScreenState();
}

class _AdminPartnersScreenState extends State<AdminPartnersScreen> {
  List<PartnerRequest>? _requests;
  Map<String, List<String>> _partners = const {};
  bool _failed = false, _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
    // Có tin mới lúc trang này đang mở, hoặc vừa quay lại app.
    AppRefresh.instance.tick.addListener(_reload);
  }

  @override
  void dispose() {
    AppRefresh.instance.tick.removeListener(_reload);
    super.dispose();
  }

  void _reload() {
    if (!_busy) _load(quiet: true);
  }

  /// [quiet]: app tự tải lại, hỏng thì giữ danh sách đang hiện.
  Future<void> _load({bool quiet = false}) async {
    if (!quiet) setState(() => _failed = false);
    List<PartnerRequest>? requests;
    Map<String, List<String>>? partners;
    try {
      await Places.instance.refresh(force: true);
      requests = await PartnerAdmin.requests();
      partners = await PartnerAdmin.partners();
    } on FirebaseRestException catch (_) {}
    if (!mounted || (quiet && (requests == null || partners == null))) return;
    setState(() {
      _failed = requests == null || partners == null;
      if (!_failed) {
        _requests = requests;
        _partners = partners!;
      }
    });
  }

  Future<void> _change(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
      await _load();
    } on FirebaseRestException catch (e) {
      if (mounted) setState(() => _error = e.messageVi);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool> _sure(String title, String text, String action) async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: Text(text),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Thôi')),
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(action)),
          ],
        ),
      ) ==
      true;

  Future<void> _approve(PartnerRequest r) async {
    if (await _sure('Giao cơ sở này?',
        '${r.email} sẽ tự sửa được giá, số điện thoại, giờ và tình trạng của ${placeById(r.placeId)?.name ?? r.name}. Nên gọi xác nhận trước.', 'Duyệt')) {
      await _change(() => PartnerAdmin.approve(r));
    }
  }

  Future<void> _decline(PartnerRequest r) async {
    if (await _sure('Bỏ yêu cầu này?', 'Người gửi có thể gửi lại yêu cầu khác.', 'Bỏ yêu cầu')) {
      await _change(() => PartnerAdmin.decline(r));
    }
  }

  Future<void> _remove(String email) async {
    if (await _sure('Gỡ quyền?', '$email sẽ không sửa được cơ sở nữa. Thông tin đã đăng vẫn giữ nguyên.', 'Gỡ quyền')) {
      await _change(() => PartnerAdmin.remove(email));
    }
  }

  @override
  Widget build(BuildContext context) {
    const heading = TextStyle(fontSize: 16, fontWeight: FontWeight.w700);
    final requests = _requests;
    return Scaffold(
      appBar: AppBar(leading: homeLeading(context, to: '/admin'), title: const Text('Cơ sở dịch vụ')),
      body: !Account.instance.isOwner
          ? const Center(child: Text('Chỉ chủ app xem được trang này.'))
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text(
                    'Chủ cơ sở mở tab Cá nhân, bấm Dành cho cơ sở dịch vụ, đăng nhập rồi gửi yêu cầu. Yêu cầu hiện ở đây.',
                    style: TextStyle(fontSize: 14, height: 1.5, color: AppColors.muted),
                  ),
                  ListenableBuilder(
                    listenable: Account.instance,
                    builder: (_, __) => Account.instance.alertsReady == true
                        ? const PushOptInCard(kind: PushKind.requests)
                        : const SizedBox.shrink(),
                  ),
                  const SizedBox(height: 20),
                  if (_error case final error?) ...[
                    Text(error, style: const TextStyle(fontSize: 14, color: AppColors.red)),
                    const SizedBox(height: 12),
                  ],
                  if (_failed)
                    TextButton(onPressed: _load, child: const Text('Chưa tải được danh sách. Bấm để thử lại'))
                  else if (requests == null)
                    const Center(child: CircularProgressIndicator(strokeWidth: 2))
                  else ...[
                    const Text('Chờ duyệt', style: heading),
                    const SizedBox(height: 10),
                    if (requests.isEmpty) const Text('Không có yêu cầu nào.', style: TextStyle(fontSize: 15)),
                    for (final r in requests) _requestCard(r),
                    const SizedBox(height: 24),
                    const Text('Đang quản lý', style: heading),
                    const SizedBox(height: 10),
                    if (_partners.isEmpty) const Text('Chưa giao cơ sở nào.', style: TextStyle(fontSize: 15)),
                    for (final e in _partners.entries)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text([for (final id in e.value) placeById(id)?.name ?? id].join(', '),
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                        subtitle: Text(e.key, style: const TextStyle(fontSize: 14)),
                        trailing: TextButton(
                          onPressed: _busy ? null : () => _remove(e.key),
                          style: TextButton.styleFrom(foregroundColor: AppColors.red),
                          child: const Text('Gỡ'),
                        ),
                      ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _requestCard(PartnerRequest r) {
    final others = [
      for (final e in _partners.entries)
        if (!r.isNew && e.value.contains(r.placeId) && e.key != r.email) e.key,
    ];
    // Tên lấy từ app, không lấy chữ người gửi khai, để không duyệt nhầm cơ sở.
    final known = r.isNew ? null : placeById(r.placeId);
    const text = TextStyle(fontSize: 14, height: 1.5);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: AppShadows.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(known?.name ?? r.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(r.isNew ? 'Cơ sở mới, ${r.area}' : 'Đã có trong app', style: text),
          Text(r.email, style: text),
          if (known != null && known.hasPhone) Text('Số đang có trong app: ${known.phone}', style: text),
          if (!r.isNew && known == null)
            const Text('Cơ sở này không còn trong app, đừng duyệt.', style: TextStyle(fontSize: 14, color: AppColors.red)),
          if (others.isNotEmpty)
            Text('${others.join(', ')} đang quản lý cơ sở này.', style: const TextStyle(fontSize: 14, color: AppColors.red)),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => callPhone(context, r.phone),
            icon: const Icon(LucideIcons.phone, size: 18),
            label: Text('Gọi ${r.phone}'),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(44)),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextButton(onPressed: _busy ? null : () => _decline(r), child: const Text('Bỏ')),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: _busy || (!r.isNew && known == null) ? null : () => _approve(r),
                  child: const Text('Duyệt'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
