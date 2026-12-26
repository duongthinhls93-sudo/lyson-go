import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/account.dart';
import '../../../core/services/firebase_rest.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/widgets/login_form.dart' show looksLikeEmail;
import '../../../core/widgets/home_leading.dart';
import '../widgets/admin_access.dart';

/// Chủ app thêm hoặc gỡ người cùng quản trị.
class AdminPeopleScreen extends StatefulWidget {
  const AdminPeopleScreen({super.key});

  @override
  State<AdminPeopleScreen> createState() => _AdminPeopleScreenState();
}

class _AdminPeopleScreenState extends State<AdminPeopleScreen> {
  final _email = TextEditingController();
  List<String>? _people;
  bool _failed = false;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    Map<String, Object?>? docs;
    try {
      docs = await FirestoreRest.list('admins', idToken: await Account.instance.idToken());
    } on FirebaseRestException catch (_) {}
    if (!mounted) return;
    setState(() {
      _failed = docs == null;
      if (docs != null) _people = docs.keys.toList()..sort();
    });
  }

  Future<void> _change(Future<void> Function(String token) action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action(await Account.instance.idToken());
      await _load();
    } on FirebaseRestException catch (e) {
      if (mounted) setState(() => _error = e.messageVi);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  static String _path(String email) => 'admins/${Uri.encodeComponent(email)}';

  void _add() {
    final email = _email.text.trim().toLowerCase();
    if (!looksLikeEmail(email)) return setState(() => _error = 'Nhập đúng địa chỉ email.');
    if (email == Account.instance.email.toLowerCase()) {
      return setState(() => _error = 'Bạn là chủ app, đã có đủ quyền.');
    }
    _change((token) async {
      await FirestoreRest.setDoc(_path(email), {'added_at': DateTime.now().toUtc().toIso8601String()}, token);
      _email.clear();
    });
  }

  Future<void> _remove(String email) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Gỡ quyền quản trị?'),
        content: Text('$email sẽ không đăng bản tin và sửa bản đồ được nữa. Tài khoản của họ vẫn còn.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Thôi')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            child: const Text('Gỡ quyền'),
          ),
        ],
      ),
    );
    if (yes == true) await _change((token) => FirestoreRest.deleteDoc(_path(email), token));
  }

  @override
  Widget build(BuildContext context) {
    final people = _people;
    return Scaffold(
      appBar: AppBar(leading: homeLeading(context, to: '/admin'), title: const Text('Người quản trị')),
      body: !Account.instance.isOwner
          ? const AdminOnly(owner: true)
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Người phụ đăng được bản tin biển và sửa điểm trên bản đồ. Họ không thêm được người khác.',
                  style: TextStyle(fontSize: 14, height: 1.5, color: AppColors.muted),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  onSubmitted: (_) => _add(),
                  decoration: InputDecoration(labelText: 'Email người phụ', errorText: _error),
                ),
                const SizedBox(height: 12),
                ElevatedButton(onPressed: _busy ? null : _add, child: Text(_busy ? 'Đang lưu' : 'Thêm người phụ')),
                const SizedBox(height: 8),
                const Text(
                  'Người đó cần tạo tài khoản trong app bằng đúng email này và xác minh email. Sau đó mở tab Cá nhân là thấy Bảng quản trị.',
                  style: TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted),
                ),
                const SizedBox(height: 20),
                if (_failed)
                  TextButton(onPressed: _load, child: const Text('Chưa tải được danh sách. Bấm để thử lại'))
                else if (people == null)
                  const Center(child: CircularProgressIndicator(strokeWidth: 2))
                else if (people.isEmpty)
                  const Text('Chưa có người phụ nào.', style: TextStyle(fontSize: 15))
                else
                  for (final email in people)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(LucideIcons.userRound, color: AppColors.teal, size: 22),
                      title: Text(email, style: const TextStyle(fontSize: 15)),
                      trailing: TextButton(
                        onPressed: _busy ? null : () => _remove(email),
                        style: TextButton.styleFrom(foregroundColor: AppColors.red),
                        child: const Text('Gỡ'),
                      ),
                    ),
              ],
            ),
    );
  }
}
