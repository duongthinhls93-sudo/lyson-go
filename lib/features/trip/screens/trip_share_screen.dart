import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../core/theme/app_theme.dart';
import '../data/trip_plan.dart';
import '../data/trip_share.dart';
import 'trip_edit_screen.dart' show dayLabel;

const _body = TextStyle(fontSize: 15, height: 1.5);
const _small = TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted);

Future<void> copyText(BuildContext context, String text, String done) async {
  var ok = true;
  try {
    await Clipboard.setData(ClipboardData(text: text));
  } catch (_) {
    ok = false; // Trình duyệt không cho chép.
  }
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(ok ? done : 'Trình duyệt không cho chép. Bạn thử lại sau.')));
}

/// Mã QR chứa lịch chuyến đi để cả nhóm có cùng một lịch.
class TripShareScreen extends StatelessWidget {
  const TripShareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final plan = TripStore.instance.plan;
    return Scaffold(
      appBar: AppBar(title: const Text('Gửi lịch cho nhóm')),
      body: plan == null
          ? const Center(child: Text('Bạn chưa lập chuyến đi nào.', style: _body))
          : ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              children: [
                const Text('Bạn cùng đi mở Lý Sơn Go, bấm Quét QR rồi đưa máy vào mã này.', style: _body),
                const SizedBox(height: 18),
                Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 320),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: QrImageView(
                        data: tripShareUrl(plan),
                        padding: EdgeInsets.zero,
                        errorCorrectionLevel: QrErrorCorrectLevel.L,
                        semanticsLabel: 'Mã QR chứa lịch chuyến đi',
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                OutlinedButton.icon(
                  onPressed: () => copyText(context, tripShareUrl(plan), 'Đã chép đường dẫn. Dán vào nhóm Zalo để gửi.'),
                  icon: const Icon(LucideIcons.copy, size: 18),
                  label: const Text('Chép đường dẫn'),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Mã gồm ngày đi, số người, chuyến tàu và nơi muốn đến. '
                  'Ngân sách, tiền ăn và ghi chú vé không gửi theo.\n'
                  'Sau này bạn sửa lịch thì gửi lại mã mới.',
                  style: _small,
                ),
              ],
            ),
    );
  }
}

/// Mở từ mã QR hoặc đường dẫn: xem trước rồi mới lưu vào máy.
class TripJoinScreen extends StatelessWidget {
  final String code;
  const TripJoinScreen({super.key, required this.code});

  @override
  Widget build(BuildContext context) {
    final plan = tripFromCode(code);
    final old = TripStore.instance.plan;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch được gửi'),
        leading: context.canPop()
            ? null
            : IconButton(
                tooltip: 'Về Trang chủ',
                icon: const Icon(LucideIcons.house),
                onPressed: () => context.go('/home'),
              ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: plan == null
            ? const [
                Text('Mã này không đọc được. Bạn nhờ người gửi mở lại chuyến đi và gửi mã mới.', style: _body),
              ]
            : [
                Text(
                  plan.days == 1 ? 'Đi về trong ngày' : '${plan.days} ngày ${plan.nights} đêm, ${plan.people} người',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                Text('Ra đảo: ${dayLabel(plan.start)}', style: _body),
                Text(_leg('Tàu đi', plan.out), style: _body),
                Text(_leg('Tàu về', plan.back), style: _body),
                if (plan.interests.isNotEmpty)
                  Text('Muốn xem: ${plan.interests.map((i) => i.label).join(', ')}', style: _body),
                const SizedBox(height: 14),
                const Text('Giờ tàu do người gửi chọn. Cần kiểm tra lại với cảng Sa Kỳ trước khi đi.', style: _small),
                if (old != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.alertBg,
                      border: Border.all(color: AppColors.alertBorder),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      'Máy này đang có chuyến đi ngày ${old.start.day}/${old.start.month}. '
                      'Lưu lịch mới sẽ thay chuyến đó. Ghi chú vé và ngân sách của bạn vẫn giữ.',
                      style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.redText),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    TripStore.instance.save(plan.keepingPrivate(old));
                    context.pushReplacement('/trip');
                  },
                  child: Text(old == null ? 'Lưu vào máy tôi' : 'Thay bằng lịch này'),
                ),
              ],
      ),
    );
  }

  static String _leg(String label, FerryLeg? l) =>
      l == null ? '$label: chưa chọn' : '$label: ${l.depart}, ${l.boat}';
}
