import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/services/account.dart';
import '../../../core/services/firebase_rest.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/empty_view.dart';

/// Hiện thay cho trang quản trị khi người mở chưa đăng nhập, hoặc không có quyền.
class AdminOnly extends StatelessWidget {
  /// Trang chỉ dành cho chủ app, người phụ không xem được.
  final bool owner;
  const AdminOnly({super.key, this.owner = false});

  @override
  Widget build(BuildContext context) {
    final signedIn = Account.instance.isSignedIn;
    return Center(
      child: SingleChildScrollView(
        child: EmptyView(
          icon: LucideIcons.lock,
          title: owner ? 'Chỉ chủ app xem được trang này' : 'Chỉ quản trị xem được trang này',
          text: signedIn ? 'Tài khoản đang đăng nhập chưa có quyền này.' : 'Hãy đăng nhập tài khoản quản trị.',
          action: signedIn ? 'Mở Bảng quản trị' : 'Đăng nhập quản trị',
          onAction: () => context.go('/admin'),
        ),
      ),
    );
  }
}

/// Đã đăng nhập nhưng không phải chủ app, cũng chưa được thêm vào.
class NoAdminAccess extends StatefulWidget {
  const NoAdminAccess({super.key});

  @override
  State<NoAdminAccess> createState() => _NoAdminAccessState();
}

class _NoAdminAccessState extends State<NoAdminAccess> {
  bool _busy = false;
  String? _note;

  Future<void> _run(Future<String?> Function() action) async {
    setState(() {
      _busy = true;
      _note = null;
    });
    String? note;
    try {
      note = await action();
    } on FirebaseRestException catch (e) {
      note = e.messageVi;
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _note = note;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = Account.instance;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text('Tài khoản này chưa có quyền quản trị', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Text(
          account.isVerified
              ? 'Nhờ chủ app thêm email ${account.email}, rồi bấm Kiểm tra lại.'
              : 'Cần hai việc: chủ app thêm email ${account.email}, và bạn bấm vào đường link trong thư xác minh.',
          style: const TextStyle(fontSize: 15, height: 1.5),
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: _busy
              ? null
              : () => _run(() async {
                    await account.refresh();
                    return 'Vẫn chưa có quyền.';
                  }),
          child: const Text('Kiểm tra lại'),
        ),
        if (!account.isVerified) ...[
          const SizedBox(height: 8),
          TextButton(
            onPressed: _busy
                ? null
                : () => _run(() async {
                      await account.sendVerification();
                      return 'Đã gửi thư. Không thấy thì xem mục Thư rác.';
                    }),
            child: const Text('Gửi lại thư xác minh'),
          ),
        ],
        if (_note case final note?) ...[
          const SizedBox(height: 12),
          Text(note, style: const TextStyle(fontSize: 14, color: AppColors.muted)),
        ],
      ],
    );
  }
}

/// Điền email chủ app vào quy tắc mẫu. Chỉ làm trên máy, không gửi email đi đâu.
String rulesFor(String template, String ownerEmail) => template.replaceFirst("'EMAIL-ADMIN'", "'$ownerEmail'");

/// Hiện khi Firebase còn dùng quy tắc bảo mật cũ. App không tự đổi được, chủ app phải dán.
class UpdateRulesCard extends StatefulWidget {
  const UpdateRulesCard({super.key});

  @override
  State<UpdateRulesCard> createState() => _UpdateRulesCardState();
}

class _UpdateRulesCardState extends State<UpdateRulesCard> {
  static final _console =
      Uri.parse('https://console.firebase.google.com/project/${FirebaseConfig.projectId}/firestore/rules');
  String? _template;
  bool _copied = false;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    // Tải trước: Safari chỉ cho chép ngay trong lúc bấm nút.
    rootBundle.loadString('docs/firestore.rules').then((t) {
      if (mounted) setState(() => _template = t);
    });
  }

  Future<void> _copy() async {
    try {
      await Clipboard.setData(ClipboardData(text: rulesFor(_template!, Account.instance.email)));
      if (mounted) setState(() => _copied = true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Máy không cho chép. Thử lại trên trình duyệt Chrome.')));
      }
    }
  }

  Future<void> _check() async {
    setState(() => _checking = true);
    await Account.instance.refresh();
    if (!mounted) return;
    setState(() => _checking = false);
    final a = Account.instance;
    if ([a.rulesReady, a.partnersReady, a.cardsReady, a.alertsReady, a.reviewsReady, a.kindsReady, a.editsReady, a.settingsReady].contains(false)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Firebase vẫn dùng quy tắc cũ. Đợi một phút rồi thử lại.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    const step = TextStyle(fontSize: 14, height: 1.5);
    final missing = [
      if (Account.instance.cardsReady == false) 'ảnh cơ sở và dấu đã xác minh',
      if (Account.instance.alertsReady == false) 'tin báo khi có cơ sở gửi yêu cầu',
      if (Account.instance.reviewsReady == false) 'đánh giá của khách đã đến',
      if (Account.instance.kindsReady == false) 'đăng ký cho tiệm thuốc tây và cây xăng',
      if (Account.instance.editsReady == false) 'sửa địa chỉ, điểm nổi bật và bỏ cơ sở có sẵn',
      if (Account.instance.settingsReady == false) 'gửi thông báo, ghi liên hệ, giờ ca nô và bật tắt tính năng',
    ].join(', ');
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.amberBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Cần cập nhật quy tắc bảo mật',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.amber)),
          const SizedBox(height: 6),
          Text(
            missing.isEmpty
                ? 'Firebase đang dùng quy tắc cũ. Làm ba bước dưới đây để app lưu được đủ.'
                : 'App vừa có thêm $missing. Làm ba bước dưới đây thì mới dùng được.',
            style: step,
          ),
          const SizedBox(height: 10),
          Text('1. Chép quy tắc. Chủ app sẽ là ${Account.instance.email}.', style: step),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _template == null ? null : _copy,
            child: Text(_copied ? 'Đã chép, bấm để chép lại' : 'Chép quy tắc'),
          ),
          const SizedBox(height: 10),
          const Text('2. Mở Firebase, xoá hết chữ cũ trong ô quy tắc, dán vào rồi bấm Publish.', style: step),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => launchUrl(_console, mode: LaunchMode.externalApplication),
            child: const Text('Mở Firebase'),
          ),
          const SizedBox(height: 10),
          const Text('3. Quay lại đây.', style: step),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: _checking ? null : _check,
            child: Text(_checking ? 'Đang kiểm tra' : 'Kiểm tra lại'),
          ),
        ],
      ),
    );
  }
}
