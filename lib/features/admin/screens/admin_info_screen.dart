import 'package:flutter/material.dart';
import '../../../core/services/account.dart';
import '../../../core/services/app_settings.dart';
import '../../../core/services/firebase_rest.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/home_leading.dart';
import '../../trip/data/trip_stay.dart' show boatTimes;
import '../widgets/admin_access.dart';

/// "50000", "50.000đ", "50k" thành "50.000đ". Rỗng khi để trống, null khi không đọc được.
String? fareOf(String raw) {
  final s = raw.trim().toLowerCase();
  if (s.isEmpty) return '';
  final m = RegExp(r'^(\d{1,3}(?:[.,]\d{3})+|\d+)\s*(k|nghìn|ngàn|đ|đồng|vnd)?$').firstMatch(s);
  if (m == null) return null;
  final n = int.parse(m[1]!.replaceAll(RegExp('[.,]'), '')) * (const ['k', 'nghìn', 'ngàn'].contains(m[2]) ? 1000 : 1);
  if (n < 1000 || n > 5000000) return null;
  return '${'$n'.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => '.')}đ';
}

/// "7h30, 9 giờ" thành "07:30, 09:00".
String timesText(String raw) =>
    boatTimes(raw).map((t) => '${'${t ~/ 60}'.padLeft(2, '0')}:${'${t % 60}'.padLeft(2, '0')}').join(', ');

/// Chủ app ghi tên, liên hệ, phí, giờ và giá ca nô. Khách thấy ngay, không cần làm lại app.
class AdminInfoScreen extends StatefulWidget {
  const AdminInfoScreen({super.key});

  @override
  State<AdminInfoScreen> createState() => _AdminInfoScreenState();
}

class _AdminInfoScreenState extends State<AdminInfoScreen> {
  static const _fields = [
    'owner_name',
    'owner_contact',
    'partner_fee',
    'boat_out',
    'boat_back',
    'boat_fare',
    'boat_return'
  ];
  final _text = {for (final f in _fields) f: TextEditingController(text: AppSettings.instance.get(f))};
  final _errors = <String, String>{};
  bool _busy = false;
  String? _note;

  @override
  void initState() {
    super.initState();
    // Máy khác vừa sửa thì lấy bản mới, trừ ô đang gõ dở.
    final before = {for (final f in _fields) f: _text[f]!.text};
    AppSettings.instance.refresh().then((_) {
      if (!mounted) return;
      for (final f in _fields) {
        if (_text[f]!.text == before[f]) _text[f]!.text = AppSettings.instance.get(f);
      }
    });
  }

  @override
  void dispose() {
    for (final c in _text.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final v = {for (final f in _fields) f: _text[f]!.text.trim()};
    _errors.clear();
    for (final f in ['boat_out', 'boat_back']) {
      final times = timesText(v[f]!);
      if (v[f]!.isNotEmpty && times.isEmpty) {
        _errors[f] = 'Ghi giờ như 07:30, 09:00';
      } else {
        v[f] = times;
      }
    }
    if (_errors.isEmpty && v['boat_out']!.isEmpty != v['boat_back']!.isEmpty) {
      _errors[v['boat_out']!.isEmpty ? 'boat_out' : 'boat_back'] = 'Cần giờ của cả hai chiều';
    }
    for (final f in ['boat_fare', 'boat_return']) {
      final fare = fareOf(v[f]!);
      fare == null ? _errors[f] = 'Ghi giá như 50.000' : v[f] = fare;
    }
    setState(() => _note = null);
    if (_errors.isNotEmpty) return;
    setState(() => _busy = true);
    try {
      await AppSettings.instance.save(v, await Account.instance.idToken());
      for (final f in _fields) {
        _text[f]!.text = v[f]!;
      }
      _note = 'Đã lưu. Khách thấy khi mở app.';
    } on FirebaseRestException catch (e) {
      _note = e.messageVi;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _field(String key, String label, {String? help, int? max, int lines = 1}) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: TextField(
          controller: _text[key],
          maxLength: max,
          minLines: 1,
          maxLines: lines,
          decoration: InputDecoration(labelText: label, helperText: help, helperMaxLines: 3, errorText: _errors[key]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    const title = TextStyle(fontSize: 16, fontWeight: FontWeight.w700);
    return Scaffold(
      appBar: AppBar(leading: homeLeading(context, to: '/admin'), title: const Text('Liên hệ, phí, ca nô')),
      body: !Account.instance.isOwner
          ? const AdminOnly(owner: true)
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                const Text('Ô nào để trống thì app nói là chưa có.',
                    style: TextStyle(fontSize: 14, height: 1.5, color: AppColors.textSecondary)),
                const SizedBox(height: 16),
                const Text('Người phụ trách app', style: title),
                _field('owner_name', 'Tên hiện công khai', max: 60),
                _field('owner_contact', 'Zalo hoặc email hiện công khai',
                    max: 120,
                    help: 'Ai mở app cũng thấy ở trang Quyền riêng tư. Trợ lý cũng trả lời bằng thông tin này.'),
                const SizedBox(height: 20),
                const Text('Cơ sở dịch vụ', style: title),
                _field('partner_fee', 'Phí đưa cơ sở lên app',
                    max: 160, lines: 3, help: 'Ví dụ: Hiện không thu phí. Hiện ở trang Dành cho cơ sở dịch vụ.'),
                const SizedBox(height: 20),
                const Text('Ca nô Đảo Lớn, Đảo Bé', style: title),
                _field('boat_out', 'Giờ rời Đảo Lớn', help: 'Ghi mọi chuyến, cách nhau bằng dấu phẩy: 07:30, 09:00'),
                _field('boat_back', 'Giờ rời Đảo Bé'),
                _field('boat_fare', 'Giá một lượt, một người'),
                _field('boat_return', 'Giá khứ hồi, một người', help: 'Để trống thì app tính bằng hai lượt.'),
                const SizedBox(height: 8),
                const Text('Lịch chuyến đi, chi phí và trợ lý dùng giờ và giá này. App vẫn nhắc khách hỏi lại ở bến.',
                    style: TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted)),
                const SizedBox(height: 20),
                ElevatedButton(onPressed: _busy ? null : _save, child: Text(_busy ? 'Đang lưu' : 'Lưu')),
                if (_errors.isNotEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: Text('Chưa lưu. Xem lại ô báo đỏ.', style: TextStyle(fontSize: 14, color: AppColors.red)),
                  ),
                if (_note case final note?)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(note, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                  ),
              ],
            ),
    );
  }
}
