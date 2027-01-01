import 'package:flutter/material.dart';
import 'core/l10n/flutter_texts.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/router/later_pages.dart';
import 'core/services/storage_service.dart';
import 'core/services/account.dart';
import 'core/services/app_refresh.dart';
import 'core/services/app_settings.dart';
import 'core/services/language.dart';
import 'core/services/push/push_service.dart';
import 'core/widgets/calm_motion.dart';
import 'features/account/data/account_sync.dart';
import 'features/around/data/around_me.dart';
import 'features/around/widgets/around_host.dart';
import 'features/booking/data/ferry_service.dart';
import 'features/booking/data/places.dart';
import 'features/map/data/map_points.dart';
import 'features/partner/data/partner_access.dart';
import 'features/reviews/data/reviews.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await StorageService.init();
    Account.instance.restore();
  } catch (_) {}
  AppRefresh.instance.start();
  // Sau khung hình đầu: script thông báo đẩy (tải 'defer') chắc chắn đã sẵn sàng.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    AppSettings.instance.refresh();
    PushService.instance.init();
    MapPoints.instance.refresh();
    Places.instance.refresh();
    Reviews.instance.refresh();
    PartnerAccess.instance.start();
    AccountSync.instance.start();
    Account.instance.refresh();
    AroundMe.instance.start();
    LaterPages.loadSoon([mapPages, morePages, listenPages, chatPages]);
  });
  // Đứng đầu danh sách: các thẻ tải lại ngay sau đó phải nhận lịch tàu mới, không phải bản trong bộ nhớ.
  AppRefresh.instance.tick.addListener(FerryService.clearCache);
  AppRefresh.instance.tick.addListener(AppSettings.instance.refresh);
  AppRefresh.instance.tick.addListener(MapPoints.instance.refresh);
  AppRefresh.instance.tick.addListener(Places.instance.refresh);
  AppRefresh.instance.tick.addListener(Reviews.instance.refresh);
  AppRefresh.instance.tick.addListener(AccountSync.instance.sync);
  AppRefresh.instance.tick.addListener(PartnerAdmin.count);
  runApp(const LySonGoApp());
}

class LySonGoApp extends StatefulWidget {
  const LySonGoApp({super.key});

  @override
  State<LySonGoApp> createState() => _LySonGoAppState();
}

class _LySonGoAppState extends State<LySonGoApp> {
  @override
  void initState() {
    super.initState();
    AppLanguage.changes.addListener(_languageChanged);
    // Chủ app bật tắt tính năng hoặc sửa liên hệ: mọi trang đang mở vẽ lại.
    AppSettings.instance.addListener(_languageChanged);
  }

  @override
  void dispose() {
    AppLanguage.changes.removeListener(_languageChanged);
    AppSettings.instance.removeListener(_languageChanged);
    super.dispose();
  }

  void _languageChanged() {
    setState(() {});
    AppLanguage.redraw(context);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Lý Sơn Go',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: appRouterConfig,
      builder: (_, child) => CalmMotion(child: AroundHost(router: appRouter, child: child!)),
      // Chữ có sẵn của Flutter (lịch chọn ngày, nút quay lại) cũng theo thứ tiếng khách chọn.
      locale: Locale(say('vi', 'en')),
      supportedLocales: const [Locale('vi'), Locale('en')],
      localizationsDelegates: flutterTexts,
    );
  }
}
