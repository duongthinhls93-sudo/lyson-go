import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/pressable.dart';
import '../data/trip_plan.dart';

const _weekdays = ['Thứ Hai', 'Thứ Ba', 'Thứ Tư', 'Thứ Năm', 'Thứ Sáu', 'Thứ Bảy', 'Chủ nhật'];

String dayLabel(DateTime d) => '${_weekdays[d.weekday - 1]}, ${d.day}/${d.month}/${d.year}';

DateTime vnToday() {
  final t = DateTime.now().toUtc().add(const Duration(hours: 7));
  return DateTime(t.year, t.month, t.day);
}

/// Nhập ngày đi, số người, sở thích để app xếp lịch.
class TripEditScreen extends StatefulWidget {
  /// Giá trị trợ lý điền sẵn: days, budget, interest.
  final Map<String, String> query;
  const TripEditScreen({super.key, this.query = const {}});

  @override
  State<TripEditScreen> createState() => _TripEditScreenState();
}

class _TripEditScreenState extends State<TripEditScreen> {
  static const _maxDays = 5, _maxPeople = 20;

  final _old = TripStore.instance.plan;
  late DateTime _start = _firstStart();
  late int _days = (int.tryParse(widget.query['days'] ?? '') ?? _old?.days ?? 2).clamp(1, _maxDays);
  late int _people = _old?.people ?? 2;
  late final Set<Interest> _interests = {
    ...?_old?.interests,
    if (Interest.values.asNameMap()[widget.query['interest']] case final i?) i,
  };
  late Vehicle _vehicle = _old?.vehicle ?? Vehicle.motorbike;
  late final _budget = _money(int.tryParse(widget.query['budget'] ?? '') ?? _old?.budget);
  late final _food = _money(_old?.foodPerDay);

  /// Ngày đi cũ, hoặc ngày mai nếu chưa có hay đã qua.
  DateTime _firstStart() {
    final today = vnToday();
    final old = _old?.start;
    return old != null && !old.isBefore(today) ? old : DateTime(today.year, today.month, today.day + 1);
  }

  static TextEditingController _money(int? v) =>
      TextEditingController(text: v == null ? '' : const _Thousands().format('$v'));

  static int? _read(TextEditingController c) {
    final n = int.tryParse(c.text.replaceAll('.', ''));
    return n == 0 ? null : n;
  }

  @override
  void dispose() {
    _budget.dispose();
    _food.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = vnToday();
    final picked = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: today,
      lastDate: DateTime(today.year + 1, today.month, today.day),
      helpText: 'Chọn ngày ra đảo',
    );
    if (picked != null && mounted) setState(() => _start = picked);
  }

  void _save() {
    final draft = TripPlan(start: _start, days: _days);
    // Đổi ngày thì chuyến tàu cũ không còn đúng, khách chọn lại.
    final keepOut = _old != null && _old.startIso == draft.startIso;
    final keepBack = _old != null && _old.endIso == draft.endIso;
    TripStore.instance.save(TripPlan(
      start: _start,
      days: _days,
      people: _people,
      interests: _interests,
      vehicle: _vehicle,
      budget: _read(_budget),
      foodPerDay: _read(_food),
      out: keepOut ? _old.out : null,
      back: keepBack ? _old.back : null,
      note: _old?.note ?? '',
      skipped: _old?.skipped ?? const {},
    ));
    // Sửa từ trang chuyến đi thì quay lại đó, còn lại mở trang chuyến đi.
    if (_old != null && context.canPop() && widget.query.isEmpty) {
      context.pop();
    } else {
      context.pushReplacement('/trip');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_old == null ? 'Lập chuyến đi' : 'Sửa chuyến đi')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          const _Label('Ngày ra đảo'),
          Pressable(
            onTap: _pickDate,
            child: Container(
              constraints: const BoxConstraints(minHeight: 52),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(LucideIcons.calendarDays, size: 20, color: AppColors.teal),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(dayLabel(_start), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  ),
                  const Text('Đổi', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.teal)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          _Stepper(
            label: 'Số ngày',
            value: _days,
            text: _days == 1 ? 'Đi về trong ngày' : '$_days ngày ${_days - 1} đêm',
            max: _maxDays,
            onChanged: (v) => setState(() => _days = v),
          ),
          const SizedBox(height: 10),
          _Stepper(
            label: 'Số người',
            value: _people,
            text: '$_people người',
            max: _maxPeople,
            onChanged: (v) => setState(() => _people = v),
          ),
          const _Label('Bạn thích gì?', hint: 'Chọn một hoặc nhiều mục'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final i in Interest.values)
                ChoicePill(
                  label: i.label,
                  selected: _interests.contains(i),
                  onTap: () => setState(() => _interests.remove(i) || _interests.add(i)),
                ),
            ],
          ),
          const _Label('Đi lại trên đảo'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final v in Vehicle.values)
                ChoicePill(label: v.label, selected: _vehicle == v, onTap: () => setState(() => _vehicle = v)),
            ],
          ),
          const _Label('Ngân sách cả nhóm', hint: 'Không bắt buộc'),
          _MoneyField(controller: _budget, hint: 'Ví dụ 4.000.000'),
          const _Label('Tiền ăn mỗi người mỗi ngày', hint: 'Không bắt buộc. App chưa có giá trung bình nên bạn tự ước tính.'),
          _MoneyField(controller: _food, hint: 'Nhập số tiền'),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
          child: ElevatedButton(onPressed: _save, child: Text(_old == null ? 'Xếp lịch cho tôi' : 'Lưu và xếp lại lịch')),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  final String? hint;
  const _Label(this.text, {this.hint});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            if (hint != null)
              Text(hint!, style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted)),
          ],
        ),
      );
}

class _Stepper extends StatelessWidget {
  final String label;
  final String text;
  final int value;
  final int max;
  final ValueChanged<int> onChanged;
  const _Stepper({
    required this.label,
    required this.text,
    required this.value,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Bớt ${label.toLowerCase()}',
            onPressed: value > 1 ? () => onChanged(value - 1) : null,
            icon: const Icon(LucideIcons.circleMinus),
            color: AppColors.teal,
          ),
          IconButton(
            tooltip: 'Thêm ${label.toLowerCase()}',
            onPressed: value < max ? () => onChanged(value + 1) : null,
            icon: const Icon(LucideIcons.circlePlus),
            color: AppColors.teal,
          ),
        ],
      ),
    );
  }
}

class _MoneyField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  const _MoneyField({required this.controller, required this.hint});

  @override
  Widget build(BuildContext context) {
    const side = BorderSide(color: AppColors.border);
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(9), const _Thousands()],
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w400, color: AppColors.muted),
        suffixText: 'đ',
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: side),
      ),
    );
  }
}

/// Tự chấm hàng nghìn khi gõ: 4000000 → 4.000.000.
class _Thousands extends TextInputFormatter {
  const _Thousands();

  String format(String digits) =>
      digits.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => '.');

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = format(newValue.text);
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}
