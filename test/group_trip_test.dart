import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/features/home/screens/search_screen.dart';
import 'package:lyson_go/features/trip/data/trip_money.dart';
import 'package:lyson_go/features/trip/data/trip_plan.dart';
import 'package:lyson_go/features/trip/data/trip_share.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _code(Object data) => base64Url.encode(utf8.encode(jsonEncode(data)));

void main() {
  const out = FerryLeg(depart: '7:30', arrive: '08:15', boat: 'Siêu Tốc Hòa Bình', price: '180.000đ');
  final plan = TripPlan(
    start: DateTime(2026, 12, 25), days: 3, people: 6, interests: const {Interest.sea, Interest.photo},
    vehicle: Vehicle.electric, budget: 9000000, foodPerDay: 250000, out: out, note: 'Mã vé ABC123', skipped: const {'toi'}, //
  );

  test('Gửi rồi nhận cho cùng một lịch, không kèm chuyện riêng', () {
    final url = tripShareUrl(plan);
    final code = tripCodeFromQr(' $url ')!;
    final raw = utf8.decode(base64Url.decode(base64Url.normalize(code)));
    expect(raw, isNot(contains('ABC123')));
    expect(raw, isNot(contains('9000000')));
    expect(raw, isNot(contains('250000')));
    final got = tripFromCode(code)!;
    expect(got.toJson(), {...plan.toJson(), 'budget': null, 'food': null, 'note': ''});
    // Mã đi qua địa chỉ trang vẫn nguyên vẹn.
    expect(Uri.parse(Uri.parse(url).fragment).queryParameters['d'], code);
    expect(url.length, lessThan(600));
    final kept = got.keepingPrivate(plan);
    expect([kept.note, kept.budget, kept.foodPerDay], ['Mã vé ABC123', 9000000, 250000]);
  });

  test('Mã lạ hoặc bị sửa thì từ chối', () {
    expect(tripCodeFromQr('https://example.com/#/trip/join?d=abc'), isNull);
    expect(tripCodeFromQr(null), isNull);
    List<Object?> data({Object? v = 1, Object? start = '2026-12-25', Object? days = 2, Object? people = 2, Object? leg}) =>
        [v, start, days, people, ['sea', 'lạ'], 'motorbike', leg, null, ['toi', 'lạ']];
    final ok = tripFromCode(_code(data()))!;
    expect([ok.interests, ok.skipped], [{Interest.sea}, {'toi'}]);
    for (final bad in [
      data(v: 2),
      data(start: '2026-02-31'),
      data(start: 'mai'),
      data(days: 0),
      data(days: 99),
      data(people: -1),
      data(people: 1000),
      data(leg: ['99:99', '08:00', 'Tàu', '']),
      data(leg: ['07:00', '08:00', 'T' * 61, '']),
      data(leg: ['07:00']),
      <Object>[],
      {'a': 1},
    ]) {
      expect(tripFromCode(_code(bad)), isNull, reason: '$bad');
    }
    for (final bad in ['', '!!!', 'abcd', 'A' * 3000]) {
      expect(tripFromCode(bad), isNull);
    }
  });

  test('Chia tiền: ví dụ tính tay', () {
    const names = ['An', 'Bình', 'Chi'];
    final b = balances(names, const [
      Expense(what: 'Ăn', amount: 300000, payer: 'An', sharers: {'An', 'Bình', 'Chi'}),
      Expense(what: 'Xăng', amount: 60000, payer: 'Bình', sharers: {'Bình', 'Chi'}),
    ]);
    expect(b, {'An': 200000, 'Bình': -70000, 'Chi': -130000});
    expect(settle(b), [(from: 'Chi', to: 'An', amount: 130000), (from: 'Bình', to: 'An', amount: 70000)]);
  });

  test('Chia tiền: mọi nhóm đều về 0, không lệch đồng nào', () {
    final r = Random(7);
    for (var round = 0; round < 500; round++) {
      final names = [for (var i = 0; i < 2 + r.nextInt(9); i++) 'N$i'];
      final expenses = [
        for (var i = 0; i < r.nextInt(12); i++)
          Expense(
            what: '$i',
            amount: 1 + r.nextInt(5000000),
            payer: names[r.nextInt(names.length)],
            sharers: {names[r.nextInt(names.length)], for (final n in names) if (r.nextBool()) n},
          ),
      ];
      final b = balances(names, expenses);
      expect(b.values.fold(0, (a, v) => a + v), 0);
      final transfers = settle(b);
      expect(transfers.length, lessThan(names.length));
      for (final t in transfers) {
        expect(t.amount, greaterThan(0));
        b[t.from] = b[t.from]! + t.amount;
        b[t.to] = b[t.to]! - t.amount;
      }
      expect(b.values.toSet(), {0});
    }
  });

  test('Sổ chi tiêu còn nguyên khi mở lại app, không xoá được người đang có khoản chi', () async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
    final book = TripMoney.instance..clear();
    expect([book.addMember(' An '), book.addMember('Bình'), book.addMember('an'), book.addMember(' ')],
        [true, true, false, false]);
    book.addMember('Chi');
    book.addExpense(const Expense(what: 'Vé', amount: 100001, payer: 'An', sharers: {'An', 'Bình'}));
    await Future<void>.delayed(Duration.zero);
    book.reload();
    expect(book.members, ['An', 'Bình', 'Chi']);
    expect(book.total, 100001);
    book.removeMember('Bình');
    book.removeMember('Chi');
    expect(book.members, ['An', 'Bình']);
    expect(book.summary(), contains('Bình chuyển An 50.000đ'));
    book.clear();
  });

  test('Tìm đặc sản có dấu và không dấu', () {
    for (final q in ['tỏi', 'dac san', 'hành tím', 'rong bien']) {
      expect(matchesSpecialty(q), isTrue, reason: q);
    }
    for (final q in ['homestay', 'chùa', '']) {
      expect(matchesSpecialty(q), isFalse, reason: q);
    }
  });
}
