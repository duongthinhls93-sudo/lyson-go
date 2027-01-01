import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lyson_go/core/l10n/flutter_texts.dart';
import 'package:lyson_go/core/router/app_router.dart';
import 'package:lyson_go/core/router/later_pages.dart';
import 'package:lyson_go/core/theme/app_theme.dart';

void main() {
  Future<void> show(WidgetTester t, LaterPages group) =>
      t.pumpWidget(MaterialApp(home: LaterPage(group, (_) => const Text('đã mở'))));

  testWidgets('trang tải sau: đang tải thì chờ, tải xong tự hiện, lần sau hiện ngay', (t) async {
    final group = LaterPages(() => Future.delayed(const Duration(seconds: 1)), () => {});
    await show(t, group);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await t.pump(const Duration(seconds: 1));
    await t.pump();
    expect(find.text('đã mở'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await show(t, group);
    expect(find.text('đã mở'), findsOneWidget);
  });

  testWidgets('mất mạng: báo lỗi, bấm tải lại thì mở được; tải sẵn bị lỗi không làm hỏng app', (t) async {
    var online = false;
    final group = LaterPages(() async => online ? null : throw 'mất mạng', () => {});
    final soon = LaterPages.loadSoon([group]);
    await t.pump(const Duration(seconds: 2));
    await soon;
    await show(t, group);
    await t.pump();
    expect(find.text('Chưa mở được trang này'), findsOneWidget);
    online = true;
    await t.tap(find.text('Tải lại'));
    await t.pump();
    await t.pump();
    expect(find.text('đã mở'), findsOneWidget);
  });

  test('mọi địa chỉ đều có trang, và không file nào kéo trang tải sau về gói đầu', () async {
    await Future.wait(laterPages.map((g) => g.load()));
    final router = File('lib/core/router/app_router.dart').readAsStringSync();
    final used = {for (final m in RegExp(r"_(?:later|make)\('([^']+)', (\w+)").allMatches(router)) m[1]!: m[2]!};
    final groups = {
      'mapPages': mapPages,
      'morePages': morePages,
      'listenPages': listenPages,
      'chatPages': chatPages,
      'ownerPages': ownerPages
    };
    expect(used.length, greaterThan(30));
    used.forEach((path, group) {
      if (!path.contains(r'$')) expect(groups[group]!.at(path), isNotNull, reason: path);
    });
    final routes = [for (final r in appRouter.configuration.routes.whereType<GoRoute>()) r.path];
    for (final p in routes.where((p) => p.startsWith('/passport/'))) {
      expect(morePages.at(p), isNotNull);
    }

    // Đi theo các dòng import từ main.dart, trừ import kiểu deferred: không được gặp trang tải sau.
    final later = {
      for (final f in Directory('lib/core/router/pages').listSync().whereType<File>())
        for (final m in RegExp("import '(.*?screen.*?)'").allMatches(f.readAsStringSync())) f.uri.resolve(m[1]!).path,
    };
    expect(later.length, greaterThan(30));
    final seen = <String>{}, next = [File('lib/main.dart').uri];
    while (next.isNotEmpty) {
      final at = next.removeLast();
      if (!seen.add(at.path)) continue;
      for (final m in RegExp(r"^(?:import|export) '([^']+\.dart)'([^;]*);", multiLine: true)
          .allMatches(File.fromUri(at).readAsStringSync())) {
        if (m[1]!.contains(':') || m[2]!.contains('deferred')) continue;
        next.add(at.resolve(m[1]!));
      }
    }
    expect(seen.length, greaterThan(60));
    expect(later.intersection(seen), isEmpty);
    expect(seen.where((f) => f.contains('/chat/') || f.endsWith('guide_texts.g.dart')), isEmpty);
  });

  test('chữ có sẵn của Flutter giống hệt bản đầy đủ, ở cả hai thứ tiếng', () async {
    final day = DateTime(2027, 1, 2, 7, 5);
    for (final l in const [Locale('vi'), Locale('en')]) {
      final full = await GlobalMaterialLocalizations.delegate.load(l);
      final fullC = await GlobalCupertinoLocalizations.delegate.load(l);
      final ours = {for (final d in flutterTexts) d.type: await d.load(l)};
      final m = ours[MaterialLocalizations] as MaterialLocalizations,
          c = ours[CupertinoLocalizations] as CupertinoLocalizations;
      List<String> all(MaterialLocalizations m) => [
            m.formatFullDate(day), m.formatMediumDate(day), m.formatShortDate(day), m.formatCompactDate(day),
            m.formatMonthYear(day),
            m.formatYear(day), m.formatShortMonthDay(day), m.formatDecimal(1234567),
            m.formatTimeOfDay(const TimeOfDay(hour: 15, minute: 5)),
            m.okButtonLabel, m.cancelButtonLabel, m.backButtonTooltip, m.copyButtonLabel, ...m.narrowWeekdays,
            '${m.firstDayOfWeekIndex}', //
          ];
      expect(all(m), all(full));
      List<String> allC(CupertinoLocalizations c) => [
            c.datePickerMediumDate(day),
            c.datePickerYear(2027),
            c.datePickerHour(7),
            c.datePickerMinute(5),
            c.copyButtonLabel,
            c.pasteButtonLabel
          ];
      expect(allC(c), allC(fullC));
      expect((ours[WidgetsLocalizations] as WidgetsLocalizations).textDirection, TextDirection.ltr);
    }
  });

  test('bảng màu ghi sẵn đúng bằng bảng màu tính từ màu chính', () {
    expect(
        appColorScheme,
        ColorScheme.fromSeed(
            seedColor: AppColors.teal, primary: AppColors.teal, error: AppColors.red, surface: AppColors.ground));
  });
}
