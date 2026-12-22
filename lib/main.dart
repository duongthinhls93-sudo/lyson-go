import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/services/storage_service.dart';
import 'core/services/firebase_rest.dart';
import 'core/services/app_refresh.dart';
import 'core/services/push/push_service.dart';
import 'features/map/data/map_points.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await StorageService.init();
    await AdminAuth.instance.restore();
  } catch (_) {}
  AppRefresh.instance.start();
  // Sau khung hình đầu: script thông báo đẩy (tải 'defer') chắc chắn đã sẵn sàng.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    PushService.instance.init();
    MapPoints.instance.refresh();
  });
  AppRefresh.instance.tick.addListener(MapPoints.instance.refresh);
  runApp(const LySonGoApp());
}

class LySonGoApp extends StatelessWidget {
  const LySonGoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Lý Sơn Go',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: appRouter,
      // Chữ có sẵn của Flutter (lịch chọn ngày, nút quay lại) cũng là tiếng Việt.
      locale: const Locale('vi'),
      supportedLocales: const [Locale('vi')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
