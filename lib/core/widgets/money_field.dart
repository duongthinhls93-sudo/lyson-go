import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/language.dart';
import '../theme/app_theme.dart';

/// Ô nhập tiền, tự chấm hàng nghìn.
class MoneyField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  const MoneyField({super.key, required this.controller, required this.hint});

  /// Số tiền đang gõ, null khi để trống hoặc bằng 0.
  static int? read(TextEditingController c) {
    final n = int.tryParse(c.text.replaceAll(RegExp('[.,]'), ''));
    return n == 0 ? null : n;
  }

  @override
  Widget build(BuildContext context) {
    const side = BorderSide(color: AppColors.border);
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(9), const ThousandsFormatter()],
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w400, color: AppColors.muted),
        suffixText: say('đ', 'VND'),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: side),
      ),
    );
  }
}

/// Tự chấm hàng nghìn khi gõ: 4000000 → 4.000.000.
class ThousandsFormatter extends TextInputFormatter {
  const ThousandsFormatter();

  String format(String digits) =>
      digits.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => say('.', ','));

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = format(newValue.text);
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}
