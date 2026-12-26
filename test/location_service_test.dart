import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:lyson_go/core/services/location_service.dart';

/// Máy cho phép định vị nhưng không bắt được vệ tinh: câu hỏi vị trí không bao giờ có trả lời.
class _NoFix extends GeolocatorPlatform {
  LocationPermission permission = LocationPermission.whileInUse;
  int asked = 0;

  @override
  Future<bool> isLocationServiceEnabled() async => true;
  @override
  Future<LocationPermission> checkPermission() async => permission;
  @override
  Future<LocationPermission> requestPermission() {
    asked++;
    return Completer<LocationPermission>().future;
  }

  @override
  Future<Position> getCurrentPosition({LocationSettings? locationSettings}) => Completer<Position>().future;
}

void main() {
  late _NoFix gps;
  late GeolocatorPlatform before;
  setUp(() {
    before = GeolocatorPlatform.instance;
    GeolocatorPlatform.instance = gps = _NoFix();
  });
  tearDown(() => GeolocatorPlatform.instance = before);

  testWidgets('không bắt được vệ tinh: sau 30 giây báo hết giờ, nút bấm không quay mãi', (tester) async {
    Object? error;
    unawaited(LocationService.getCurrentPosition().then<void>((_) {}, onError: (Object e) => error = e));
    await tester.pump(const Duration(seconds: 29));
    expect(error, isNull);
    await tester.pump(const Duration(seconds: 2));
    expect(error, isA<TimeoutException>());
  });

  testWidgets('chưa cho phép: chờ khách trả lời 1 phút; xem ngầm thì không bao giờ hỏi', (tester) async {
    gps.permission = LocationPermission.denied;
    expect(await LocationService.ifAllowed(), isNull);
    expect(await LocationService.positionIfAllowed(), isNull);
    expect(gps.asked, 0);

    Object? error;
    unawaited(LocationService.getPosition().then<void>((_) {}, onError: (Object e) => error = e));
    await tester.pump(const Duration(seconds: 59));
    expect(gps.asked, 1);
    expect(error, isNull);
    await tester.pump(const Duration(seconds: 2));
    expect(error, isA<TimeoutException>());
  });
}
