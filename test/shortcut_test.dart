import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lyson_go/core/data/service_kinds.dart';
import 'package:lyson_go/features/booking/screens/booking_screen.dart';
import 'package:lyson_go/features/home/widgets/shortcut_grid.dart';

void main() {
  test('Mỗi chức năng một tên, một hình riêng', () {
    expect(ServiceKind.values.map((k) => k.label).toSet().length, ServiceKind.values.length);
    expect(ServiceKind.values.map((k) => k.icon).toSet().length, ServiceKind.values.length);
  });

  testWidgets('Tám nút ở Trang chủ mở đúng chỗ, không tràn trên máy 320', (tester) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const target = {
      'Lịch tàu': '/ferry', 'Lưu trú': '/booking', 'Ăn uống': '/booking', 'Thuê xe': '/booking',
      'Tour': '/booking', 'Quét QR': '/scan', 'Cẩm nang': '/handbook', 'Hỏi trợ lý': '/chat',
    };
    const segment = {'Lưu trú': 'stay', 'Ăn uống': 'eat', 'Thuê xe': 'bike', 'Tour': 'tour'};
    for (final scale in [1.0, 2.0]) {
      for (final MapEntry(key: label, value: path) in target.entries) {
        BookingScreen.requestedSegment.value = null;
        final router = GoRouter(routes: [
          GoRoute(
            path: '/',
            builder: (_, __) => const Scaffold(body: Padding(padding: EdgeInsets.all(20), child: ShortcutGrid())),
          ),
          for (final p in target.values.toSet()) GoRoute(path: p, builder: (_, __) => Text('trang $p')),
        ]);
        await tester.pumpWidget(MaterialApp.router(
          key: UniqueKey(),
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(find.text('trang $path'), findsOneWidget, reason: label);
        expect(BookingScreen.requestedSegment.value, segment[label], reason: label);
      }
    }
    BookingScreen.requestedSegment.value = null;
  });
}
