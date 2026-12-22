import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/firebase_rest.dart';
import '../../../core/theme/app_theme.dart';
import '../../booking/data/ferry_service.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final _auth = AdminAuth.instance;
  FerrySchedule? _schedule;

  @override
  void initState() {
    super.initState();
    _auth.addListener(_onAuth);
    _auth.restore();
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

  Future<void> _loadData() async {
    final s = await FerryService.load(forceRefresh: true);
    if (mounted) setState(() => _schedule = s);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/account'),
        ),
        title: const Text('Quản trị'),
        actions: [
          if (_auth.isSignedIn)
            TextButton(
                onPressed: _auth.signOut, child: const Text('Đăng xuất')),
        ],
      ),
      body: SafeArea(
        child: _auth.isSignedIn
            ? ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildHeader(),
                  const SizedBox(height: 20),
                  _sectionTitle('Trạng thái biển'),
                  const SizedBox(height: 4),
                  Text(
                    'Bản tin đăng ở đây hiện ngay cho mọi khách trên trang chủ và trang lịch tàu.',
                    style: TextStyle(fontSize: 13, color: AppColors.muted),
                  ),
                  const SizedBox(height: 10),
                  _buildSeaStatusCard(),
                  const SizedBox(height: 20),
                  _sectionTitle('Bản đồ'),
                  const SizedBox(height: 4),
                  const Text(
                    'Thêm ATM, nhà thuốc, quán ăn, chỗ ở. Sửa vị trí, số điện thoại, giờ mở cửa.',
                    style: TextStyle(fontSize: 13, color: AppColors.muted),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () => context.push('/admin/map'),
                    icon: const Icon(Icons.add_location_alt_outlined, size: 20),
                    label: const Text('Quản lý điểm trên bản đồ'),
                    style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
                  ),
                ],
              )
            : const _AdminLogin(),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.teal, Color(0xFF0A5A63)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(24),
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.admin_panel_settings,
                color: Colors.white, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Quản trị viên Lý Sơn Go',
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Colors.white),
                ),
                const SizedBox(height: 2),
                Text(
                  _auth.email ?? '',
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
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    final (bg, fg, icon, label) = switch (sea.level) {
      SeaLevel.ok => (
          AppColors.greenBg,
          AppColors.green,
          Icons.check_circle,
          sea.message.isEmpty ? 'Biển êm' : sea.message
        ),
      SeaLevel.warning => (
          AppColors.amberBg,
          AppColors.amber,
          Icons.warning_amber,
          'Cảnh báo — ${sea.message}'
        ),
      SeaLevel.suspended => (
          AppColors.redBg,
          AppColors.red,
          Icons.dangerous,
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
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton.icon(
              onPressed: () => _showUpdateSeaStatus(context),
              icon: const Icon(Icons.edit, size: 18),
              label: const Text('Cập nhật trạng thái'),
            ),
          ),
        ],
      ),
    );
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
                        SeaLevel.suspended => 'VD: Tàu tạm dừng do biển động',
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

class _AdminLogin extends StatefulWidget {
  const _AdminLogin();

  @override
  State<_AdminLogin> createState() => _AdminLoginState();
}

class _AdminLoginState extends State<_AdminLogin> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  bool _hide = true;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _error = 'Nhập email và mật khẩu.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await AdminAuth.instance.signIn(_email.text, _password.text);
    } on FirebaseRestException catch (e) {
      if (mounted) setState(() => _error = e.messageVi);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: AppColors.tealLight,
                borderRadius: BorderRadius.circular(32)),
            child: const Icon(Icons.admin_panel_settings,
                color: AppColors.teal, size: 32),
          ),
        ),
        const SizedBox(height: 16),
        const Text('Đăng nhập quản trị',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text(
          'Dành cho quản trị viên Lý Sơn Go. Dùng tài khoản đã tạo trong Firebase.',
          style: TextStyle(fontSize: 14, color: AppColors.muted),
        ),
        const SizedBox(height: 24),
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          decoration: const InputDecoration(labelText: 'Email'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _password,
          obscureText: _hide,
          autofillHints: const [AutofillHints.password],
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            labelText: 'Mật khẩu',
            suffixIcon: IconButton(
              icon: Icon(_hide
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined),
              onPressed: () => setState(() => _hide = !_hide),
            ),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(_error!,
              style: const TextStyle(color: AppColors.red, fontSize: 13)),
        ],
        const SizedBox(height: 20),
        SizedBox(
          height: 52,
          child: ElevatedButton(
            onPressed: _loading ? null : _submit,
            child: _loading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                : const Text('Đăng nhập'),
          ),
        ),
      ],
    );
  }
}
