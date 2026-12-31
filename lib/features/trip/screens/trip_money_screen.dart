import '../../../core/services/language.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/money_field.dart';
import '../../../core/widgets/section_title.dart';
import '../data/trip_money.dart';
import 'trip_share_screen.dart' show copyText;
import '../../../core/widgets/home_leading.dart';

const _small = TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted);
const _box = AppCard.box;

InputDecoration _input(String hint) => InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w400, color: AppColors.muted),
    );

/// Sổ chi tiêu chung: ghi ai trả khoản nào, app tính ai chuyển cho ai.
class TripMoneyScreen extends StatefulWidget {
  const TripMoneyScreen({super.key});

  @override
  State<TripMoneyScreen> createState() => _TripMoneyScreenState();
}

class _TripMoneyScreenState extends State<TripMoneyScreen> {
  final _book = TripMoney.instance;
  final _name = TextEditingController();
  final _nameFocus = FocusNode();
  String? _nameError;

  @override
  void dispose() {
    _name.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  void _addMember() {
    if (_name.text.trim().isEmpty) {
      setState(() => _nameError = say('Bạn nhập tên trước.', 'Enter a name first.'));
      return _nameFocus.requestFocus();
    }
    final ok = _book.addMember(_name.text);
    setState(() => _nameError = ok ? null : say('Nhóm đã có tên này. Bạn thêm chữ để phân biệt.',
        'Your group already has this name. Add something to tell them apart.'));
    if (ok) _name.clear();
    _nameFocus.requestFocus();
  }

  Future<void> _clear() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(say('Xoá sổ chi tiêu?', 'Delete all expenses?')),
        content: Text(say('Tên cả nhóm và mọi khoản đã ghi sẽ mất.',
            'The names and everything you have entered will be lost.')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(say('Giữ lại', 'Keep'))),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            child: Text(say('Xoá', 'Delete')),
          ),
        ],
      ),
    );
    if (yes == true) _book.clear();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _book,
      builder: (context, _) {
        final members = _book.members, expenses = _book.expenses;
        return Scaffold(
          appBar: AppBar(
            leading: homeLeading(context),
            title: Text(say('Chia tiền', 'Split costs')),
            actions: [
              if (members.isNotEmpty)
                IconButton(tooltip: say('Xoá sổ',
                    'Delete all expenses'), onPressed: _clear, icon: const Icon(LucideIcons.trash2, size: 20)),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
            children: [
              SectionTitle(say('Nhóm có ai', 'Who is in the group')),
              const SizedBox(height: 10),
              if (members.isNotEmpty) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final m in members)
                      InputChip(
                        label: Text(m, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                        backgroundColor: AppColors.tealLight,
                        disabledColor: AppColors.tealLight,
                        side: BorderSide.none,
                        deleteIcon: const Icon(LucideIcons.x, size: 16),
                        deleteButtonTooltipMessage: say('Bỏ $m', 'Remove $m'),
                        onDeleted: _book.canRemove(m) ? () => _book.removeMember(m) : null,
                      ),
                  ],
                ),
                const SizedBox(height: 10),
              ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _name,
                      focusNode: _nameFocus,
                      maxLength: 20,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _addMember(),
                      onChanged: (_) {
                        if (_nameError != null) setState(() => _nameError = null);
                      },
                      style: const TextStyle(fontSize: 15),
                      decoration: _input(say('Tên một người',
                          "A person's name")).copyWith(counterText: '', errorText: _nameError, errorMaxLines: 3),
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton(
                    onPressed: _addMember,
                    style: OutlinedButton.styleFrom(minimumSize: const Size(72, 52)),
                    child: Text(say('Thêm', 'Add')),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SectionTitle(say('Đã chi', 'Spent so far')),
              const SizedBox(height: 10),
              if (members.length < 2)
                Text(say('Thêm ít nhất hai người để bắt đầu ghi.',
                    'Add at least two people to start.'), style: TextStyle(fontSize: 14.5, height: 1.5))
              else ...[
                if (expenses.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
                    decoration: _box,
                    child: Column(
                      children: [
                        for (final (i, e) in expenses.indexed) ...[
                          if (i > 0) const Divider(height: 1, endIndent: 10, color: AppColors.borderLight),
                          _ExpenseRow(e, everyone: members.length, onDelete: () => _book.removeExpense(e)),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(say('Tổng ${vnd(_book.total)}',
                      'Total ${vnd(_book.total)}'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                ],
                ElevatedButton.icon(
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    useSafeArea: true,
                    showDragHandle: true,
                    backgroundColor: AppColors.surface,
                    builder: (_) => const ExpenseForm(),
                  ),
                  icon: const Icon(LucideIcons.plus, size: 18),
                  label: Text(say('Ghi khoản chi', 'Add an expense')),
                ),
              ],
              if (expenses.isNotEmpty) ...[
                const SizedBox(height: 24),
                SectionTitle(say('Ai chuyển cho ai', 'Who pays whom')),
                const SizedBox(height: 10),
                _Transfers(settle(balances(members, expenses))),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => copyText(context, _book.summary(), say('Đã chép. Dán vào nhóm Zalo để gửi.',
                      'Copied. Paste it into your group chat.')),
                  icon: const Icon(LucideIcons.copy, size: 18),
                  label: Text(say('Chép bảng chia tiền', 'Copy the summary')),
                ),
              ],
              const SizedBox(height: 16),
              Text(say('Sổ chỉ lưu trên điện thoại này. Một người ghi cho cả nhóm.',
                  'This is saved on this phone only. One person writes for the whole group.'), style: _small),
            ],
          ),
        );
      },
    );
  }
}

class _ExpenseRow extends StatelessWidget {
  final Expense expense;
  final int everyone;
  final VoidCallback onDelete;
  const _ExpenseRow(this.expense, {required this.everyone, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final e = expense;
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(e.what, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                Text(
                  say('${e.payer} trả ${vnd(e.amount)}, '
                  '${e.sharers.length == everyone ? 'chia đều' : 'chia cho ${e.sharers.join(', ')}'}', '${e.payer} paid ${vnd(e.amount)}, ${e.sharers.length == everyone ? 'split equally' : 'shared by ${e.sharers.join(', ')}'}'),
                  style: _small,
                ),
              ],
            ),
          ),
        ),
        IconButton(
          tooltip: say('Xoá ${e.what}', 'Delete ${e.what}'),
          onPressed: onDelete,
          icon: const Icon(LucideIcons.x, size: 17, color: AppColors.muted),
        ),
      ],
    );
  }
}

class _Transfers extends StatelessWidget {
  final List<Transfer> transfers;
  const _Transfers(this.transfers);

  @override
  Widget build(BuildContext context) {
    if (transfers.isEmpty) {
      return Text(say('Không ai phải chuyển tiền.', 'Nobody owes anything.'), style: TextStyle(fontSize: 14.5));
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: _box,
      child: Column(
        children: [
          for (final t in transfers)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Expanded(child: Text(say('${t.from} chuyển ${t.to}',
                      '${t.from} pays ${t.to}'), style: const TextStyle(fontSize: 15, height: 1.4))),
                  const SizedBox(width: 10),
                  Text(vnd(t.amount),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.teal)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class ExpenseForm extends StatefulWidget {
  const ExpenseForm({super.key});

  @override
  State<ExpenseForm> createState() => _ExpenseFormState();
}

class _ExpenseFormState extends State<ExpenseForm> {
  final _what = TextEditingController(), _amount = TextEditingController();
  final _members = TripMoney.instance.members;
  late String _payer = _members.first;
  late final Set<String> _sharers = {..._members};
  String? _error;

  @override
  void dispose() {
    _what.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    final amount = MoneyField.read(_amount), what = _what.text.trim();
    final error = what.isEmpty
        ? say('Bạn ghi khoản này là gì.', 'Say what this expense was for.')
        : amount == null
            ? say('Bạn nhập số tiền.', 'Enter the amount.')
            : _sharers.isEmpty
                ? say('Bạn chọn ít nhất một người chịu khoản này.', 'Choose at least one person to share this.')
                : null;
    if (error != null) return setState(() => _error = error);
    TripMoney.instance.addExpense(Expense(
      what: what,
      amount: amount!,
      payer: _payer,
      sharers: {for (final m in _members) if (_sharers.contains(m)) m},
    ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    Widget label(String t) => Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 8),
          child: Text(t, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        );
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(18, 0, 18, 18 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _what,
            maxLength: 40,
            textCapitalization: TextCapitalization.sentences,
            style: const TextStyle(fontSize: 15),
            decoration: _input(say('Chi cho việc gì, ví dụ Ăn trưa',
                'What was it for, e.g. Lunch')).copyWith(counterText: ''),
          ),
          const SizedBox(height: 10),
          MoneyField(controller: _amount, hint: say('Số tiền', 'Amount')),
          label(say('Ai trả', 'Who paid')),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final m in _members)
                ChoicePill(label: m, selected: _payer == m, onTap: () => setState(() => _payer = m)),
            ],
          ),
          label(say('Chia cho', 'Split between')),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final m in _members)
                ChoicePill(
                  label: m,
                  selected: _sharers.contains(m),
                  onTap: () => setState(() => _sharers.remove(m) || _sharers.add(m)),
                ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 14),
            Semantics(
              liveRegion: true,
              child: Text(_error!,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.redText)),
            ),
          ],
          const SizedBox(height: 18),
          ElevatedButton(onPressed: _save, child: Text(say('Lưu khoản chi', 'Save expense'))),
        ],
      ),
    );
  }
}
