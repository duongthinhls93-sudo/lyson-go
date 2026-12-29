import 'package:flutter/material.dart';
import '../../../core/services/account.dart';
import '../../../core/services/firebase_rest.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/money_field.dart';
import '../../booking/data/places.dart';
import '../../booking/data/sample_places.dart';
import '../data/partner_access.dart';

/// Giá lưu theo cùng kiểu với giá có sẵn: "400.000 – 600.000đ / đêm".
/// [low] và [high] đảo ngược hay bằng nhau đều được. Rỗng nếu chưa nhập giá.
String priceText(int? low, int? high, String unit) {
  final a = low ?? high, b = high ?? low;
  if (a == null || b == null) return '';
  String dots(int n) => '$n'.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => '.');
  return a == b ? '${dots(a)}đ / $unit' : '${dots(a < b ? a : b)} – ${dots(a < b ? b : a)}đ / $unit';
}

/// Cơ sở sửa giá, số điện thoại, giờ, giới thiệu. Tên và loại do chủ app giữ.
class PartnerEditScreen extends StatefulWidget {
  final Place place;
  const PartnerEditScreen({super.key, required this.place});

  @override
  State<PartnerEditScreen> createState() => _PartnerEditScreenState();
}

class _PartnerEditScreenState extends State<PartnerEditScreen> {
  late final Map<String, dynamic> _old = infoOf(widget.place);
  late final _range = priceRangeOf(widget.place.priceRange);
  late final _phone = TextEditingController(text: _old['phone'] as String);
  late final _low = TextEditingController(text: _money(_range?.low));
  late final _high = TextEditingController(text: _range?.high == _range?.low ? '' : _money(_range?.high));
  late final _hours = TextEditingController(text: _old['hours'] as String);
  late final _about = TextEditingController(text: _old['description'] as String);
  bool _busy = false;
  String? _error;

  static String _money(int? n) => n == null ? '' : const ThousandsFormatter().format('$n');

  @override
  void dispose() {
    for (final c in [_phone, _low, _high, _hours, _about]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final phone = _phone.text.trim().isEmpty ? '' : formatPhone(_phone.text);
    if (phone == null) return setState(() => _error = 'Nhập đúng số điện thoại, ví dụ 0912 345 678.');
    final low = MoneyField.read(_low), high = MoneyField.read(_high);
    if ([low, high].nonNulls.any((n) => n < 1000)) {
      return setState(() => _error = 'Giá ghi đủ số, ví dụ 250.000.');
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final navigator = Navigator.of(context), messenger = ScaffoldMessenger.of(context);
    // Tình trạng có thể vừa đổi ở trang trước, nên lấy bản mới nhất.
    final now = infoOf(placeById(widget.place.id) ?? widget.place);
    try {
      await Places.instance.saveInfo(
        widget.place.id,
        placeInfo(
          phone: phone,
          price: priceText(low, high, widget.place.priceUnit),
          hours: _hours.text.trim(),
          description: _about.text.trim(),
          status: now['status'] as String,
          statusAt: now['status_at'] as String,
        ),
        await Account.instance.idToken(),
      );
      navigator.pop();
      messenger.showSnackBar(
          const SnackBar(content: Text('Đã lưu. Khách mở app sẽ thấy.'), backgroundColor: AppColors.green));
    } on FirebaseRestException catch (e) {
      if (mounted) setState(() => _error = e.messageVi);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const label = TextStyle(fontSize: 14, fontWeight: FontWeight.w600);
    const hint = TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted);
    return Scaffold(
      appBar: AppBar(title: const Text('Sửa thông tin')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Text(widget.place.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            if (!widget.place.isUtility) ...[
              Text('Giá mỗi ${widget.place.priceUnit}', style: label),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: MoneyField(controller: _low, hint: 'Từ')),
                  const SizedBox(width: 10),
                  Expanded(child: MoneyField(controller: _high, hint: 'Đến')),
                ],
              ),
              const SizedBox(height: 6),
              const Text('Chỉ có một giá thì để trống ô thứ hai.', style: hint),
              const SizedBox(height: 18),
            ],
            const Text('Số điện thoại, Zalo cho khách', style: label),
            const SizedBox(height: 8),
            TextField(controller: _phone, keyboardType: TextInputType.phone),
            const SizedBox(height: 18),
            Text(widget.place.category == 'stay' ? 'Giờ nhận phòng' : 'Giờ mở cửa', style: label),
            const SizedBox(height: 8),
            TextField(
              controller: _hours,
              maxLength: 40,
              decoration: InputDecoration(
                hintText: switch (widget.place.category) {
                  'stay' => 'Nhận phòng từ 14:00',
                  'pharmacy' || 'fuel' => '06:00 – 21:00 hoặc 24/24',
                  _ => '07:00 – 21:00',
                },
              ),
            ),
            const SizedBox(height: 8),
            const Text('Giới thiệu', style: label),
            const SizedBox(height: 8),
            TextField(
              controller: _about,
              maxLength: 600,
              minLines: 4,
              maxLines: 10,
              textCapitalization: TextCapitalization.sentences,
            ),
            Text(
              switch (widget.place.category) {
                'pharmacy' => 'Ví dụ: có dược sĩ tư vấn, bán ngoài giờ khi gọi trước. Không ghi tên thuốc, công dụng hay giá thuốc.',
                'fuel' => 'Ví dụ: loại xăng dầu đang bán, có bơm lốp, có nhà vệ sinh. Không cần ghi giá.',
                _ => 'Ghi đúng những gì cơ sở đang có. Ô để trống thì khách không thấy.',
              },
              style: hint,
            ),
            if (_error case final error?) ...[
              const SizedBox(height: 12),
              Text(error, style: const TextStyle(fontSize: 14, color: AppColors.red)),
            ],
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _busy ? null : _save, child: Text(_busy ? 'Đang lưu' : 'Lưu')),
          ],
        ),
      ),
    );
  }
}
