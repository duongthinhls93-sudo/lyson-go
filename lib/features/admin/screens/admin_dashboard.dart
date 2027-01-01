import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/data/service_kinds.dart';
import '../../../core/services/account.dart';
import '../../../core/services/firebase_rest.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/link_card.dart';
import '../../../core/widgets/pressable.dart';
import '../../auth/widgets/login_form.dart';
import '../../booking/data/ferry_service.dart';
import '../../booking/data/places.dart';
import '../../booking/data/sample_places.dart';
import '../../partner/data/partner_access.dart';
import '../../reviews/data/reviews.dart';
import '../data/place_gaps.dart';
import '../widgets/admin_access.dart';
import 'admin_places_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final _auth = Account.instance;
  FerrySchedule? _schedule;
  bool _following = false;

  @override
  void initState() {
    super.initState();
    _auth.addListener(_onAuth);
    _auth.refresh();
    PartnerAdmin.count();
    Places.instance.refresh(force: true);
    _countReports();
    _loadData();
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuth);
    super.dispose();
  }

  void _onAuth() {
    if (mounted) setState(() {});
  }

  /// Có bài bị báo sai không. Hỏng thì thôi, trang đánh giá sẽ tải lại.
  Future<void> _countReports() async {
    if (!_auth.isAdmin) return;
    try {
      await ReviewAdmin.reports();
    } on FirebaseRestException catch (_) {}
  }

  Future<void> _loadData() async {
    final s = await FerryService.load(forceRefresh: true);
    if (mounted) setState(() => _schedule = s);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Quay lại',
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/account'),
        ),
        title: const Text('Quản trị'),
      ),
      body: SafeArea(
        child: !_auth.isSignedIn
            ? ListView(
                padding: const EdgeInsets.all(24),
                children: const [
                  Text('Đăng nhập quản trị', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                  SizedBox(height: 6),
                  Text(
                    'Dành cho chủ app và người được chủ app thêm vào.',
                    style: TextStyle(fontSize: 14, color: AppColors.muted),
                  ),
                  SizedBox(height: 20),
                  LoginForm(allowSignUp: false, back: '/admin'),
                ],
              )
            : _auth.role == AccountRole.guest
            ? const NoAdminAccess()
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildHeader(),
                  const SizedBox(height: 20),
                  if (_auth.rulesReady == false ||
                      (_auth.isOwner && [_auth.partnersReady, _auth.cardsReady, _auth.alertsReady, _auth.reviewsReady, _auth.kindsReady, _auth.editsReady, _auth.settingsReady].contains(false))) ...[
                    const UpdateRulesCard(),
                    const SizedBox(height: 20),
                  ],
                  _sectionTitle('Tàu và biển'),
                  const SizedBox(height: 4),
                  const Text(
                    'App tự theo thông báo của cảng Sa Kỳ. Bản tin bạn đăng sẽ thay tin của cảng cho tới khi bạn gỡ.',
                    style: TextStyle(fontSize: 13, height: 1.45, color: AppColors.muted),
                  ),
                  const SizedBox(height: 10),
                  _buildSeaStatusCard(),
                  const SizedBox(height: 20),
                  if (_auth.isOwner && _auth.settingsReady == true) ...[
                    _sectionTitle('Điều khiển app'),
                    const SizedBox(height: 10),
                    LinkCard([
                      LinkRow(LucideIcons.send, 'Gửi thông báo', () => context.push('/admin/push'),
                          sub: 'Soạn tin gửi vào điện thoại khách'),
                      LinkRow(LucideIcons.toggleRight, 'Bật tắt tính năng', () => context.push('/admin/features'),
                          sub: 'Tin tàu tự động, dự báo sóng, trợ lý'),
                      LinkRow(LucideIcons.squarePen, 'Liên hệ, phí, ca nô', () => context.push('/admin/info'),
                          sub: 'Tên, Zalo công khai, giờ và giá ca nô'),
                      LinkRow(LucideIcons.listChecks, 'Hướng phát triển', () => context.push('/admin/plans'),
                          sub: 'Chọn việc làm tiếp cho app'),
                    ]),
                    const SizedBox(height: 20),
                  ],
                  const _ServicesCard(),
                  const SizedBox(height: 20),
                  _sectionTitle('Bản đồ và điểm đến'),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () => context.push('/admin/map'),
                    icon: const Icon(LucideIcons.mapPinPlus, size: 20),
                    label: const Text('Quản lý điểm trên bản đồ'),
                    style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () => context.push('/admin/places?loai=${AdminPlacesScreen.sightTab}'),
                    icon: const Icon(LucideIcons.imagePlus, size: 20),
                    label: const Text('Thêm ảnh điểm đến'),
                    style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
                  ),
                  if (_auth.reviewsReady == true) ...[
                    const SizedBox(height: 20),
                    _sectionTitle('Đánh giá của khách'),
                    const SizedBox(height: 4),
                    const Text(
                      'Đọc mọi đánh giá, gỡ bài sai sự thật, xúc phạm hoặc quảng cáo.',
                      style: TextStyle(fontSize: 13, color: AppColors.muted),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () => context.push('/admin/reviews'),
                      icon: const Icon(LucideIcons.star, size: 20),
                      label: ValueListenableBuilder(
                        valueListenable: ReviewAdmin.reported,
                        builder: (_, reported, __) =>
                            Text(reported == 0 ? 'Xem đánh giá' : 'Xem đánh giá, $reported bài bị báo sai'),
                      ),
                      style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
                    ),
                  ],
                  if (_auth.isOwner) ...[
                    const SizedBox(height: 20),
                    _sectionTitle('Người quản trị'),
                    const SizedBox(height: 4),
                    const Text(
                      'Cho người khác cùng đăng bản tin và sửa bản đồ.',
                      style: TextStyle(fontSize: 13, color: AppColors.muted),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () => context.push('/admin/people'),
                      icon: const Icon(LucideIcons.userPlus, size: 20),
                      label: const Text('Thêm hoặc gỡ người phụ'),
                      style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
                    ),
                  ],
                ],
              ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(color: AppColors.tealDark, borderRadius: AppCard.radius),
      child: Row(
        children: [
          IconTile(LucideIcons.shieldUser, size: 48, color: Colors.white, background: Colors.white.withValues(alpha: 0.14)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  switch (_auth.role) {
                    AccountRole.owner => 'Chủ app',
                    AccountRole.helper => 'Người phụ quản trị',
                    _ => 'Quản trị Lý Sơn Go',
                  },
                  style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Colors.white),
                ),
                const SizedBox(height: 2),
                Text(
                  _auth.email,
                  style: TextStyle(
                      fontSize: 13, color: Colors.white.withValues(alpha: 0.8)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700));
  }

  static String _timeAgo(String iso) {
    final t = DateTime.tryParse(iso);
    if (t == null) return '';
    final diff = DateTime.now().toUtc().difference(t.toUtc());
    if (diff.inMinutes < 2) return 'vừa cập nhật';
    if (diff.inMinutes < 60) return 'cập nhật ${diff.inMinutes} phút trước';
    if (diff.inHours < 24) return 'cập nhật ${diff.inHours} giờ trước';
    return 'cập nhật ${diff.inDays} ngày trước';
  }

  Widget _buildSeaStatusCard() {
    final sea = _schedule?.seaStatus;
    if (sea == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: AppCard.box,
        child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    final (bg, fg, icon, label) = switch (sea.level) {
      SeaLevel.ok => (
          AppColors.greenBg,
          AppColors.green,
          LucideIcons.circleCheck,
          sea.message.isEmpty ? 'Biển êm' : sea.message
        ),
      SeaLevel.warning => (
          AppColors.amberBg,
          AppColors.amber,
          LucideIcons.triangleAlert,
          'Cảnh báo — ${sea.message}'
        ),
      SeaLevel.suspended => (
          AppColors.redBg,
          AppColors.red,
          LucideIcons.octagonX,
          'Tạm dừng — ${sea.message}'
        ),
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: fg, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Text(label,
                    style: TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600, color: fg)),
              ),
            ],
          ),
          if (_timeAgo(sea.updatedAt).isNotEmpty) ...[
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: 34),
              child: Text(_timeAgo(sea.updatedAt),
                  style: TextStyle(fontSize: 12, color: AppColors.muted)),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            FerryService.hasBulletin ? 'Đang hiện bản tin do quản trị đăng.' : 'Đang theo tin của cảng Sa Kỳ.',
            style: const TextStyle(fontSize: 14, height: 1.5),
          ),
          if (_portLine() case final line?) Text(line, style: const TextStyle(fontSize: 14, height: 1.5)),
          const SizedBox(height: 12),
          if (FerryService.hasBulletin) ...[
            ElevatedButton.icon(
              onPressed: _following ? null : _followPort,
              icon: const Icon(LucideIcons.undo2, size: 18),
              label: Text(_following ? 'Đang gỡ' : 'Gỡ bản tin, theo tin của cảng'),
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
            ),
            const SizedBox(height: 8),
          ],
          OutlinedButton.icon(
            onPressed: () => _showUpdateSeaStatus(context),
            icon: const Icon(LucideIcons.pencil, size: 18),
            label: const Text('Cập nhật trạng thái'),
            style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => launchUrl(Uri.parse('https://cangsaky.com.vn/'), mode: LaunchMode.externalApplication),
            icon: const Icon(LucideIcons.externalLink, size: 18),
            label: const Text('Mở trang cảng Sa Kỳ'),
            style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
          ),
        ],
      ),
    );
  }

  /// Lịch tàu tự động đọc được lúc nào, có tới ngày nào.
  String? _portLine() {
    final s = _schedule;
    final at = DateTime.tryParse(s?.scrapedAt ?? '')?.toUtc();
    if (s == null || at == null) return null;
    final vn = at.add(const Duration(hours: 7));
    final time = '${'${vn.hour}'.padLeft(2, '0')}:${'${vn.minute}'.padLeft(2, '0')} ngày ${vn.day}/${vn.month}';
    final last = s.days.isEmpty ? '' : ', có tới ngày ${s.days.last.shownDate}';
    final old = DateTime.now().toUtc().difference(at).inHours >= 3
        ? ' Từ đó tới giờ máy chủ chưa đọc lại được trang cảng, nên app giữ lịch này.'
        : '';
    return 'Lịch tàu đọc được lúc $time$last.$old';
  }

  Future<void> _followPort() async {
    setState(() => _following = true);
    try {
      await FirestoreRest.setDoc('status/sea', FerryService.followPort.toJson(), await _auth.idToken());
      FerryService.setAdminSea(FerryService.followPort);
      await _loadData();
    } on FirebaseRestException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.messageVi)));
    } finally {
      if (mounted) setState(() => _following = false);
    }
  }

  void _showUpdateSeaStatus(BuildContext context) {
    final current = _schedule?.seaStatus;
    var selectedLevel = current?.level ?? SeaLevel.ok;
    final msgCtrl = TextEditingController(text: current?.message ?? '');
    final detailCtrl = TextEditingController(text: current?.detail ?? '');
    final resumeCtrl =
        TextEditingController(text: current?.resumeEstimate ?? '');
    var saving = false;
    String? error;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          Future<void> save() async {
            final msg = msgCtrl.text.trim();
            if (msg.isEmpty) {
              setSheetState(() => error = 'Nhập thông báo ngắn cho khách.');
              return;
            }
            setSheetState(() {
              saving = true;
              error = null;
            });
            final sea = SeaStatus(
              level: selectedLevel,
              message: msg,
              detail: detailCtrl.text.trim(),
              updatedAt: DateTime.now().toUtc().toIso8601String(),
              resumeEstimate: selectedLevel == SeaLevel.suspended &&
                      resumeCtrl.text.trim().isNotEmpty
                  ? resumeCtrl.text.trim()
                  : null,
            );
            try {
              final token = await _auth.idToken();
              await FirestoreRest.setDoc(
                'status/sea',
                // Ai cũng đọc được bản tin này: không ghi email admin vào.
                sea.toJson(),
                token,
              );
              FerryService.setAdminSea(sea);
              if (ctx.mounted) Navigator.pop(ctx);
              if (!mounted) return;
              ScaffoldMessenger.of(this.context).showSnackBar(
                const SnackBar(
                  content: Text('Đã đăng bản tin. Khách sẽ thấy khi mở app.'),
                  backgroundColor: AppColors.green,
                ),
              );
              setState(() => _schedule = _schedule?.withSeaStatus(sea));
            } on FirebaseRestException catch (e) {
              setSheetState(() {
                saving = false;
                error = e.messageVi;
              });
            }
          }

          return Padding(
            padding: EdgeInsets.fromLTRB(
                20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Cập nhật trạng thái biển',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 16),
                  const Text('Trạng thái',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: SeaLevel.values.map((level) {
                      final selected = level == selectedLevel;
                      final (label, color) = switch (level) {
                        SeaLevel.ok => ('Biển êm', AppColors.green),
                        SeaLevel.warning => (
                            'Cảnh báo',
                            AppColors.amber
                          ),
                        SeaLevel.suspended => ('Tạm dừng', AppColors.red),
                      };
                      return ChoiceChip(
                        label: Text(label),
                        selected: selected,
                        selectedColor: color.withValues(alpha: 0.15),
                        labelStyle: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          color: selected ? color : AppColors.text,
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.normal,
                        ),
                        side: BorderSide(
                            color: selected ? color : AppColors.border),
                        onSelected: (_) => setSheetState(() {
                          if (level != selectedLevel) {
                            // Xoá nội dung cũ chưa sửa để không đăng nhầm chữ của trạng thái trước.
                            if (msgCtrl.text == (current?.message ?? '')) {
                              msgCtrl.clear();
                            }
                            if (detailCtrl.text == (current?.detail ?? '')) {
                              detailCtrl.clear();
                            }
                          }
                          selectedLevel = level;
                        }),
                      );
                    }).toList(),
                  ),
                  if (selectedLevel == SeaLevel.suspended)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text('Chỉ chọn Tạm dừng khi cảng Sa Kỳ đã thông báo.',
                          style: TextStyle(fontSize: 13, height: 1.45, color: AppColors.red)),
                    ),
                  const SizedBox(height: 16),
                  const Text('Thông báo ngắn',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: msgCtrl,
                    maxLength: 120,
                    decoration: InputDecoration(
                      hintText: switch (selectedLevel) {
                        SeaLevel.ok => 'VD: Biển êm, tàu chạy bình thường',
                        SeaLevel.warning => 'VD: Sóng lớn, tàu có thể đổi giờ',
                        SeaLevel.suspended => 'VD: Cảng Sa Kỳ báo không xuất tàu',
                      },
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text('Chi tiết (không bắt buộc)',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: detailCtrl,
                    maxLines: 3,
                    maxLength: 500,
                    decoration: const InputDecoration(
                        hintText: 'Thêm thông tin cho du khách'),
                  ),
                  if (selectedLevel == SeaLevel.suspended) ...[
                    const SizedBox(height: 4),
                    const Text('Dự kiến chạy lại (không bắt buộc)',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: resumeCtrl,
                      maxLength: 80,
                      decoration: const InputDecoration(
                          hintText: 'VD: Sáng 16/12, chờ thông báo của cảng'),
                    ),
                  ],
                  if (error != null) ...[
                    const SizedBox(height: 8),
                    Text(error!,
                        style: const TextStyle(
                            color: AppColors.red, fontSize: 13)),
                  ],
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: saving ? null : save,
                      child: saving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Text('Đăng bản tin'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Mọi cơ sở dịch vụ, gom theo loại. Chạm vào một loại để mở danh sách và sửa.
class _ServicesCard extends StatelessWidget {
  const _ServicesCard();

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Places.instance,
        builder: (context, _) {
          final all = allPlaces;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Cơ sở dịch vụ (${all.length})', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              Container(
                decoration: AppCard.box,
                child: Column(
                  children: [
                    for (final (i, c) in placeCategories.indexed) ...[
                      if (i > 0) const Divider(height: 1, indent: 68),
                      _row(context, ServiceKind.of(c)!, all.where((p) => p.category == c).toList()),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: () => context.push('/admin/places'),
                icon: const Icon(LucideIcons.pencil, size: 18),
                label: const Text('Xem và sửa tất cả cơ sở'),
              ),
              if (Account.instance.isOwner) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => context.push('/admin/partners'),
                  icon: const Icon(LucideIcons.store, size: 20),
                  label: ValueListenableBuilder(
                    valueListenable: PartnerAdmin.waiting,
                    builder: (_, waiting, __) =>
                        Text(waiting == 0 ? 'Duyệt và quản lý chủ cơ sở' : 'Duyệt cơ sở, $waiting đang chờ'),
                  ),
                  style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
                ),
              ],
            ],
          );
        },
      );

  Widget _row(BuildContext context, ServiceKind kind, List<Place> places) {
    final work = places.where(needsWork).length;
    return Pressable(
      onTap: () => context.push('/admin/places?loai=${kind.name}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(
          children: [
            IconTile(kind.icon, size: 40, color: kind.color, background: kind.background),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(kind.label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  Text(
                    places.isEmpty ? 'Chưa có nơi nào' : '${places.length} nơi${work == 0 ? '' : ', $work nơi cần bổ sung'}',
                    style: TextStyle(fontSize: 13, height: 1.4, color: work == 0 ? AppColors.muted : AppColors.amber),
                  ),
                ],
              ),
            ),
            const Icon(LucideIcons.chevronRight, size: 18, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}
