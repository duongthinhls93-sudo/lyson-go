import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/money_field.dart';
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

/// Phần khách cần để đặt chỗ: giá, số điện thoại, giờ, giới thiệu.
/// Chủ cơ sở và quản trị dùng chung một bộ ô nhập và một cách kiểm tra.
class PlaceInfoInput {
  /// Null khi thêm cơ sở mới.
  final Place? place;
  final TextEditingController phone, low, high, hours, about;
  final String _low, _high;

  PlaceInfoInput._(this.place, Map<String, dynamic> old, this._low, this._high)
      : phone = TextEditingController(text: old['phone'] as String),
        low = TextEditingController(text: _low),
        high = TextEditingController(text: _high),
        hours = TextEditingController(text: old['hours'] as String),
        about = TextEditingController(text: old['description'] as String);

  factory PlaceInfoInput(Place? place) {
    final range = place == null ? null : priceRangeOf(place.priceRange);
    String money(int? n) => n == null ? '' : const ThousandsFormatter().format('$n');
    return PlaceInfoInput._(
      place,
      place == null ? placeInfo() : infoOf(place),
      money(range?.low),
      range?.high == range?.low ? '' : money(range?.high),
    );
  }

  /// Đơn vị tính giá. Đổi loại cơ sở thì theo loại mới.
  String unitFor(String category) =>
      place != null && place!.category == category ? place!.priceUnit : Place.unitOf(category);

  /// Lời báo khi có ô ghi sai. Null nếu lưu được.
  String? problem(String category) {
    if (phone.text.trim().isNotEmpty) {
      if (phoneProblem(phone.text) case final wrong?) return wrong;
    }
    if (utilityCategories.contains(category)) return null;
    return [MoneyField.read(low), MoneyField.read(high)].nonNulls.any((n) => n < 1000) ? 'Giá ghi đủ số, ví dụ 250.000.' : null;
  }

  /// Các mục đã nhập, theo tên mục trong place_info. Gọi sau khi [problem] báo không có gì sai.
  Map<String, String> read(String category) => {
        'phone': phone.text.trim().isEmpty ? '' : formatPhone(phone.text) ?? phone.text.trim(),
        'price': _price(category),
        'hours': hours.text.trim(),
        'description': about.text.trim(),
      };

  String _price(String category) {
    if (utilityCategories.contains(category)) return '';
    final p = place;
    // Không đụng tới ô giá thì giữ nguyên chữ cũ, kể cả giá không ghi đơn vị.
    if (p != null && p.category == category && p.hasPrice && low.text == _low && high.text == _high) return p.priceRange;
    return priceText(MoneyField.read(low), MoneyField.read(high), unitFor(category));
  }

  Listenable get changes => Listenable.merge([phone, low, high, hours, about]);

  void dispose() {
    for (final c in [phone, low, high, hours, about]) {
      c.dispose();
    }
  }
}

class PlaceInfoFields extends StatelessWidget {
  final PlaceInfoInput input;
  final String category;
  const PlaceInfoFields(this.input, {super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    const label = TextStyle(fontSize: 14, fontWeight: FontWeight.w600);
    const hint = TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!utilityCategories.contains(category)) ...[
          Text('Giá mỗi ${input.unitFor(category)}', style: label),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: MoneyField(controller: input.low, hint: 'Từ')),
              const SizedBox(width: 10),
              Expanded(child: MoneyField(controller: input.high, hint: 'Đến')),
            ],
          ),
          const SizedBox(height: 6),
          const Text('Chỉ có một giá thì để trống ô thứ hai.', style: hint),
          const SizedBox(height: 18),
        ],
        const Text('Số điện thoại, Zalo cho khách', style: label),
        const SizedBox(height: 8),
        TextField(controller: input.phone, keyboardType: TextInputType.phone),
        const SizedBox(height: 18),
        Text(category == 'stay' ? 'Giờ nhận phòng' : 'Giờ mở cửa', style: label),
        const SizedBox(height: 8),
        TextField(
          controller: input.hours,
          maxLength: 40,
          decoration: InputDecoration(
            hintText: switch (category) {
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
          controller: input.about,
          maxLength: 600,
          minLines: 4,
          maxLines: 10,
          textCapitalization: TextCapitalization.sentences,
        ),
        Text(
          switch (category) {
            'pharmacy' => 'Ví dụ: có dược sĩ tư vấn, bán ngoài giờ khi gọi trước. Không ghi tên thuốc, công dụng hay giá thuốc.',
            'fuel' => 'Ví dụ: loại xăng dầu đang bán, có bơm lốp, có nhà vệ sinh. Không cần ghi giá.',
            _ => 'Ghi đúng những gì cơ sở đang có. Ô để trống thì khách không thấy.',
          },
          style: hint,
        ),
      ],
    );
  }
}
