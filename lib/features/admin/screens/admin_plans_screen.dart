import 'package:flutter/material.dart';
import '../../../core/services/account.dart';
import '../../../core/services/app_settings.dart';
import '../../../core/services/firebase_rest.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/home_leading.dart';
import '../widgets/admin_access.dart';

/// Một việc có thể làm thêm cho app. Mã [id] đừng đổi: lựa chọn của chủ app lưu theo mã này.
class AppPlan {
  final String id, title, why;

  /// Việc chủ app phải chuẩn bị, hoặc tiền phải trả.
  final String? needs;
  const AppPlan(this.id, this.title, this.why, {this.needs});
}

const appPlans = [
  AppPlan('ferry_hand', 'Nhập lịch tàu bằng tay',
      'Trang cảng hay hỏi mã xác minh nên máy chủ có lúc không đọc được. Khi đó bạn nhập giờ tàu ngay ở đây.'),
  AppPlan('share_page', 'Trang Lịch tàu hôm nay để gửi link',
      'Gửi vào Zalo, Facebook sẽ hiện kèm ảnh và giờ tàu. Khách mở nhanh, không cần tải cả app.'),
  AppPlan('pano_more', 'Ảnh 360° cho điểm khác', 'Hiện mới có núi Thới Lới.', needs: 'Bạn chụp ảnh toàn cảnh tại chỗ.'),
  AppPlan('landing', 'Trang giới thiệu app', 'Để giới thiệu với khách, cơ sở và chính quyền.'),
  AppPlan('instant_push', 'Thông báo gửi đi ngay', 'Không phải chờ tới 30 phút.',
      needs: 'Bạn chuyển Firebase sang gói trả theo lượng dùng, cần thẻ ngân hàng.'),
  AppPlan('android', 'App Android trên Google Play', 'Khách tìm và cài như app thường.',
      needs: 'Tài khoản nhà phát triển Google Play, có phí đăng ký.'),
  AppPlan('pay', 'Đặt chỗ và trả tiền trong app', 'Thuộc giai đoạn 3.',
      needs: 'Giấy tờ kinh doanh và thoả thuận với cơ sở.'),
];

/// Chủ app chọn việc nào làm tiếp, việc nào để sau.
class AdminPlansScreen extends StatefulWidget {
  const AdminPlansScreen({super.key});

  @override
  State<AdminPlansScreen> createState() => _AdminPlansScreenState();
}

class _AdminPlansScreenState extends State<AdminPlansScreen> {
  static const _choices = {'yes': 'Làm', 'later': 'Để sau', 'no': 'Không làm'};
  bool _busy = false;
  (String, String)? _error;

  @override
  void initState() {
    super.initState();
    AppSettings.instance.refresh();
  }

  Future<void> _choose(String id, String choice) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await AppSettings.instance.setPlan(id, choice, await Account.instance.idToken());
    } on FirebaseRestException catch (e) {
      _error = (id, e.messageVi);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(leading: homeLeading(context, to: '/admin'), title: const Text('Hướng phát triển')),
        body: !Account.instance.isOwner
            ? const AdminOnly(owner: true)
            : ListenableBuilder(
                listenable: AppSettings.instance,
                builder: (context, _) => ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: [
                    const Text(
                        'Chọn việc muốn làm, rồi nhắn Claude "làm tiếp". Làm xong, việc đó sẽ có nút bật tắt ở mục Bật tắt tính năng.',
                        style: TextStyle(fontSize: 14, height: 1.5, color: AppColors.textSecondary)),
                    for (final p in appPlans) ...[const SizedBox(height: 12), _card(p)],
                  ],
                ),
              ),
      );

  Widget _card(AppPlan p) {
    const text = TextStyle(fontSize: 14, height: 1.5, color: AppColors.textSecondary);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppCard.box,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(p.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(p.why, style: text),
          if (p.needs case final needs?) Text('Cần có: $needs', style: text),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final e in _choices.entries)
                ChoicePill(
                  label: e.value,
                  selected: AppSettings.instance.planOf(p.id) == e.key,
                  onTap: () => _choose(p.id, e.key),
                ),
            ],
          ),
          if (_error?.$1 == p.id)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_error!.$2, style: const TextStyle(fontSize: 13, color: AppColors.red)),
            ),
        ],
      ),
    );
  }
}
