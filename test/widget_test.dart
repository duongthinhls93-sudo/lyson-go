import 'package:flutter_test/flutter_test.dart';
import 'package:lyson_go/main.dart';

void main() {
  testWidgets('App renders without errors', (WidgetTester tester) async {
    await tester.pumpWidget(const LySonGoApp());
    expect(find.text('Khám phá Lý Sơn'), findsOneWidget);
  });
}
