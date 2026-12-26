import '../../../core/services/language.dart';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/utils/money.dart';

/// Một khoản đã chi: ai trả, chia cho những ai.
class Expense {
  final String what;
  final int amount;
  final String payer;
  final Set<String> sharers;
  const Expense({required this.what, required this.amount, required this.payer, required this.sharers});

  factory Expense.fromJson(Map<String, dynamic> j) => Expense(
        what: j['what'] as String,
        amount: j['amount'] as int,
        payer: j['payer'] as String,
        sharers: {...(j['sharers'] as List).cast<String>()},
      );

  Map<String, dynamic> toJson() => {'what': what, 'amount': amount, 'payer': payer, 'sharers': sharers.toList()};
}

typedef Transfer = ({String from, String to, int amount});

/// Số tiền mỗi người được nhận lại (dương) hoặc còn phải trả (âm). Tổng luôn bằng 0.
Map<String, int> balances(List<String> members, List<Expense> expenses) {
  final result = {for (final m in members) m: 0};
  for (final e in expenses) {
    final n = e.sharers.length;
    if (n == 0) continue;
    result[e.payer] = (result[e.payer] ?? 0) + e.amount;
    // Số lẻ không chia hết: vài người đầu trả thêm 1 đồng để tổng không lệch.
    for (final (i, m) in e.sharers.indexed) {
      result[m] = (result[m] ?? 0) - e.amount ~/ n - (i < e.amount % n ? 1 : 0);
    }
  }
  return result;
}

/// Ai chuyển cho ai để mọi người bằng nhau, nhiều nhất là số người trừ một lần chuyển.
List<Transfer> settle(Map<String, int> balances) {
  final left = Map.of(balances);
  final result = <Transfer>[];
  while (true) {
    final owing = left.entries.where((e) => e.value < 0).fold<MapEntry<String, int>?>(
        null, (a, b) => a == null || b.value < a.value ? b : a);
    if (owing == null) return result;
    final owed = left.entries.reduce((a, b) => b.value > a.value ? b : a);
    final amount = min(-owing.value, owed.value);
    if (amount <= 0) return result;
    result.add((from: owing.key, to: owed.key, amount: amount));
    left[owing.key] = owing.value + amount;
    left[owed.key] = owed.value - amount;
  }
}

/// Sổ chi tiêu của nhóm. Chỉ lưu trên máy này.
class TripMoney extends ChangeNotifier {
  TripMoney._();
  static final instance = TripMoney._();
  static const _key = 'trip_money_v1';

  bool _loaded = false;
  List<String> _members = [];
  List<Expense> _expenses = [];

  List<String> get members {
    _load();
    return List.unmodifiable(_members);
  }

  List<Expense> get expenses {
    _load();
    return List.unmodifiable(_expenses);
  }

  int get total => expenses.fold(0, (sum, e) => sum + e.amount);

  void _load() {
    if (_loaded) return;
    _loaded = true;
    try {
      final raw = StorageService.getString(_key);
      if (raw == null) return;
      final j = jsonDecode(raw) as Map<String, dynamic>;
      final members = (j['members'] as List).cast<String>().toList();
      final expenses = [for (final e in j['expenses'] as List) Expense.fromJson(e as Map<String, dynamic>)];
      _members = members;
      _expenses = expenses;
    } catch (_) {
      // Dữ liệu hỏng thì coi như sổ trống.
    }
  }

  void _save() {
    notifyListeners();
    StorageService.setString(
        _key, jsonEncode({'members': _members, 'expenses': [for (final e in _expenses) e.toJson()]}));
  }

  /// False nếu tên trống hoặc đã có trong nhóm.
  bool addMember(String name) {
    _load();
    final n = name.trim();
    if (n.isEmpty || _members.any((m) => m.toLowerCase() == n.toLowerCase())) return false;
    _members = [..._members, n];
    _save();
    return true;
  }

  /// Người đã có trong khoản chi thì không xoá được, nếu xoá sổ sẽ lệch.
  bool canRemove(String name) => expenses.every((e) => e.payer != name && !e.sharers.contains(name));

  void removeMember(String name) {
    if (!canRemove(name)) return;
    _members = [..._members]..remove(name);
    _save();
  }

  void addExpense(Expense e) {
    _load();
    _expenses = [..._expenses, e];
    _save();
  }

  void removeExpense(Expense e) {
    _load();
    _expenses = [..._expenses]..remove(e);
    _save();
  }

  void clear() {
    _loaded = true;
    _members = [];
    _expenses = [];
    notifyListeners();
    StorageService.remove(_key);
  }

  /// Bản chữ để dán vào nhóm chat.
  String summary() {
    final transfers = settle(balances(members, expenses));
    return [
      say('Chi tiêu chuyến Lý Sơn: ${vnd(total)}', 'Lý Sơn trip expenses: ${vnd(total)}'),
      for (final e in expenses)
        say('- ${e.what}: ${vnd(e.amount)}, ${e.payer} trả'
            '${e.sharers.length == members.length ? '' : ', chia cho ${e.sharers.join(', ')}'}', '- ${e.what}: ${vnd(e.amount)}, paid by ${e.payer}${e.sharers.length == members.length ? '' : ', shared by ${e.sharers.join(', ')}'}'),
      '',
      if (transfers.isEmpty) say('Không ai phải chuyển tiền.', 'Nobody owes anything.'),
      for (final t in transfers) say('${t.from} chuyển ${t.to} ${vnd(t.amount)}',
          '${t.from} pays ${t.to} ${vnd(t.amount)}'),
    ].join('\n');
  }

  /// Đọc lại từ máy, dùng khi kiểm thử.
  @visibleForTesting
  void reload() {
    _loaded = false;
    _members = [];
    _expenses = [];
  }
}
