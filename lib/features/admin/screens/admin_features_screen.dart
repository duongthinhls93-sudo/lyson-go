import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/services/account.dart';
import '../../../core/services/app_settings.dart';
import '../../../core/services/firebase_rest.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/home_leading.dart';
import '../../../core/widgets/switch_card.dart';
import '../widgets/admin_access.dart';

/// Chủ app bật tắt từng tính năng. Máy khách đổi theo khi mở app.
class AdminFeaturesScreen extends StatefulWidget {
  const AdminFeaturesScreen({super.key});

  @override
  State<AdminFeaturesScreen> createState() => _AdminFeaturesScreenState();
}

class _AdminFeaturesScreenState extends State<AdminFeaturesScreen> {
  static const _about = <AppFeature, (IconData, String, String)>{
    AppFeature.ferryPush: (
      LucideIcons.bellRing,
      'Tin tàu tự động',
      'Tự gửi vào điện thoại khi cảng Sa Kỳ báo không xuất tàu, đổi lịch hoặc chạy lại.'
    ),
    AppFeature.seaPush: (
      LucideIcons.triangleAlert,
      'Tin dự báo có thể cấm tàu',
      'Mới. Tự gửi trước tối đa 3 ngày khi cả ba nguồn cùng thấy sóng lớn. Tin ghi rõ chưa phải thông báo của cảng. Mỗi ngày nhiều nhất một tin, từ 7 giờ sáng. Cần bật cả Dự báo biển động 3 ngày.'
    ),
    AppFeature.forecast: (
      LucideIcons.waves,
      'Dự báo biển động 3 ngày',
      'Hiện ở cuối Trang chủ, Lịch tàu, Chuyến đi và thẻ thời tiết. So ba nguồn dự báo sóng.'
    ),
    AppFeature.assistant: (LucideIcons.messageCircle, 'Trợ lý hỏi đáp', 'Tắt thì mọi nút Hỏi trợ lý ẩn đi.'),
    AppFeature.around: (
      LucideIcons.mapPin,
      'Báo khi gần điểm tham quan',
      'Khách tự bật trên máy của họ. Tắt ở đây thì không ai dùng được.'
    ),
    AppFeature.panorama: (
      LucideIcons.rotate3d,
      'Ảnh toàn cảnh 360°',
      'Nút xem ảnh xoay quanh ở Trang chủ và trang điểm đến.'
    ),
    AppFeature.signup: (
      LucideIcons.store,
      'Nhận đăng ký cơ sở mới',
      'Tắt thì cơ sở mới chưa gửi được yêu cầu. Cơ sở đã duyệt vẫn tự sửa bình thường.'
    ),
  };

  AppFeature? _saving;
  bool _wave = false;
  (AppFeature?, String)? _error;

  @override
  void initState() {
    super.initState();
    AppSettings.instance.refresh();
  }

  Future<void> _toggle(AppFeature f, bool on) async {
    if (f == AppFeature.ferryPush && !on) {
      final yes = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Tắt tin tàu tự động?'),
          content: const Text('Cảng báo không xuất tàu thì khách sẽ không nhận được tin nữa, cho tới khi bạn bật lại.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Thôi')),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: TextButton.styleFrom(foregroundColor: AppColors.red),
              child: const Text('Tắt'),
            ),
          ],
        ),
      );
      if (yes != true || !mounted) return;
    }
    setState(() {
      _saving = f;
      _error = null;
    });
    try {
      await AppSettings.instance.setFeature(f, on, await Account.instance.idToken());
    } on FirebaseRestException catch (e) {
      _error = (f, e.messageVi);
    } finally {
      if (mounted) setState(() => _saving = null);
    }
  }

  Future<void> _setWave(double m) async {
    setState(() {
      _wave = true;
      _error = null;
    });
    try {
      await AppSettings.instance.save({'rough_wave': '$m'}, await Account.instance.idToken());
    } on FirebaseRestException catch (e) {
      _error = (null, e.messageVi);
    } finally {
      if (mounted) setState(() => _wave = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(leading: homeLeading(context, to: '/admin'), title: const Text('Bật tắt tính năng')),
        body: !Account.instance.isOwner
            ? const AdminOnly(owner: true)
            : ListenableBuilder(
                listenable: AppSettings.instance,
                builder: (context, _) => ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: [
                    const Text('Đổi ở đây là đổi cho mọi khách, khi họ mở app.',
                        style: TextStyle(fontSize: 14, height: 1.5, color: AppColors.textSecondary)),
                    for (final MapEntry(key: f, value: (icon, title, text)) in _about.entries) ...[
                      const SizedBox(height: 12),
                      SwitchCard(
                        icon: icon,
                        title: title,
                        text: text,
                        value: featureOn(f),
                        busy: _saving == f,
                        onChanged: _saving == null ? (on) => _toggle(f, on) : null,
                        error: _error?.$1 == f ? _error!.$2 : null,
                      ),
                    ],
                    const SizedBox(height: 20),
                    const Text('Sóng cao từ mức nào thì báo biển động',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    const Text('Chỉ nhắc khách cẩn thận ở biển. App không dựa vào đây để nói tàu ngừng.',
                        style: TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final m in const [1.5, 2.0, 2.5, 3.0])
                          ChoicePill(
                            label: '${'$m'.replaceAll('.', ',')} m',
                            selected: AppSettings.instance.roughWave == m,
                            onTap: () {
                              if (!_wave) _setWave(m);
                            },
                          ),
                      ],
                    ),
                    if (_error case (null, final String why))
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(why, style: const TextStyle(fontSize: 13, color: AppColors.red)),
                      ),
                  ],
                ),
              ),
      );
}
