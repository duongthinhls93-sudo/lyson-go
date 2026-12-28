import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lyson_go/core/data/app_address.dart';
import 'package:lyson_go/core/services/language.dart';
import 'package:lyson_go/core/services/storage_service.dart';
import 'package:lyson_go/features/home/widgets/new_address_card.dart';
import 'package:lyson_go/features/reviews/data/visits.dart';
import 'package:lyson_go/features/trip/data/trip_share.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
  });
  tearDown(() {
    NewAddressCard.debugOld = null;
    AppLanguage.useEnglish(false);
  });

  test('mã QR và đường dẫn cũ, mới đều dùng được; địa chỉ lạ thì không', () {
    for (final home in [appAddress, oldAppAddress]) {
      expect(tripCodeFromQr(' $home#/trip/join?d=abc '), 'abc');
      expect(reviewFromQr('$home#/review/h1?ma=ABCD234567'), ('h1', 'ABCD234567'));
    }
    expect(tripShareBase, startsWith(appAddress));
    expect(reviewUrl('h1', 'ABCD234567'), '$appAddress#/review/h1?ma=ABCD234567');
    for (final bad in ['https://lyson-go.web.app.example.com/#/trip/join?d=abc', 'http://lyson-go.web.app/#/trip/join?d=abc', '', null]) {
      expect(tripCodeFromQr(bad), isNull, reason: '$bad');
    }
  });

  testWidgets('chỉ trang ở địa chỉ cũ mới mời chuyển; máy nhỏ, chữ to không tràn', (tester) async {
    addTearDown(tester.view.reset);
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(320, 900);
    Future<void> show() => tester.pumpWidget(MaterialApp(
          key: UniqueKey(),
          home: const MediaQuery(
            data: MediaQueryData(size: Size(320, 900), textScaler: TextScaler.linear(2)),
            child: Scaffold(body: SingleChildScrollView(child: NewAddressCard())),
          ),
        ));
    await show();
    expect(find.byType(FilledButton), findsNothing);
    NewAddressCard.debugOld = true;
    for (final (english, button) in [(false, 'Mở địa chỉ mới'), (true, 'Open the new address')]) {
      AppLanguage.useEnglish(english);
      await show();
      expect(tester.takeException(), isNull);
      expect(find.text(button), findsOneWidget);
      expect(find.textContaining('lyson-go.web.app'), findsOneWidget);
    }
  });
}
