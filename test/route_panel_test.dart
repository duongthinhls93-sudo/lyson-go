import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:lyson_go/core/theme/app_theme.dart';
import 'package:lyson_go/features/map/data/map_data.dart';
import 'package:lyson_go/features/map/data/road_network.dart';
import 'package:lyson_go/features/map/widgets/route_panel.dart';

void main() {
  final hang = builtInPoints.firstWhere((p) => p.id == 'sight_chuahang');
  final cang = builtInPoints.firstWhere((p) => p.id == 'sight_cang').position;

  Widget panel({
    IslandRoute? route,
    double straight = 2400,
    double accuracy = 10,
    TravelMode mode = TravelMode.bike,
    ValueChanged<TravelMode>? onMode,
    double scale = 1,
  }) =>
      MaterialApp(
        theme: AppTheme.light,
        builder: (context, c) =>
            MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: c!),
        home: Scaffold(
          body: SingleChildScrollView(
            child: RoutePanel(
              point: hang,
              route: route,
              straight: straight,
              accuracy: accuracy,
              mode: mode,
              following: false,
              onMode: onMode ?? (_) {},
              onClose: () {},
              onGoogleMaps: () {},
              onFollow: () {},
              onRetry: () {},
            ),
          ),
        ),
      );

  for (final scale in [1.0, 1.6]) {
    testWidgets('đường đi, đổi cách đi, GPS yếu, tới nơi, chữ ${scale}x', (tester) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final route = OfflineRouter.findRoute(cang, hang.position)!;
      TravelMode? picked;
      await tester.pumpWidget(panel(route: route, onMode: (m) => picked = m, accuracy: 200, scale: scale));
      expect(find.textContaining(' km', findRichText: true), findsWidgets);
      expect(find.textContaining('lệch khoảng 200 m'), findsOneWidget);
      await tester.tap(find.text('Đi bộ'));
      expect(picked, TravelMode.walk);

      await tester.pumpWidget(panel(route: route, straight: 12, scale: scale));
      expect(find.text('Bạn đã tới nơi.'), findsOneWidget);

      await tester.pumpWidget(panel(straight: 29800, scale: scale));
      expect(find.textContaining('cần đi tàu hoặc ca nô'), findsOneWidget);
      expect(find.text('Cập nhật'), findsOneWidget);
      expect(find.text('Đi theo tôi'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('báo đoạn cuối phải đi bộ', (tester) async {
    const a = LatLng(15.38, 109.12), b = LatLng(15.381, 109.12);
    const route = IslandRoute(TravelMode.bike, [
      (points: [LatLng(15.37, 109.12), a], offRoad: false),
      (points: [a, b], offRoad: true),
    ]);
    await tester.pumpWidget(panel(route: route));
    expect(find.textContaining('đi bộ khoảng 111 m'), findsOneWidget);
  });
}
