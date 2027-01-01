import 'dart:async';
import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:geolocator/geolocator.dart' show Position;
import 'package:latlong2/latlong.dart';
import '../../../core/services/app_settings.dart';
import '../../../core/services/here.dart';
import '../../../core/services/language.dart';
import '../../../core/services/location_service.dart';
import '../../../core/services/push/push_platform.dart'
    if (dart.library.js_interop) '../../../core/services/push/push_platform_web.dart' as platform;
import '../../../core/services/storage_service.dart';
import '../../passport/data/passport.dart' show formatMeters;
import '../../sights/data/nearby_sights.dart';
import '../../sights/data/sights.dart';

enum AroundState { off, searching, blocked, away, quiet, near }

/// Tự nhận biết khách đang ở gần điểm tham quan nào, và báo khi tới nơi.
///
/// Chỉ chạy khi app đang mở trên màn hình: trình duyệt không cho biết vị trí lúc
/// tắt màn hình hay đóng app. Vị trí nằm trong bộ nhớ, không lưu và không gửi đi đâu;
/// thông báo do chính máy này hiện ra nên mất mạng vẫn có.
class AroundMe extends ChangeNotifier with WidgetsBindingObserver {
  AroundMe._();
  static final instance = AroundMe._();
  static const _key = 'around_me_v1';

  /// Bao lâu xem lại vị trí một lần. Đi xe máy 40 km/giờ thì 30 giây được hơn 300 m,
  /// vẫn kịp trước khi ra khỏi vùng của một điểm (đường kính 500 m).
  static const every = Duration(seconds: 30);

  /// Khách chưa ra đảo hoặc chưa cho phép: hỏi thưa hơn để đỡ tốn pin.
  static const everyAway = Duration(minutes: 10);

  /// Nơi đã báo rồi thì chừng này sau mới báo lại, để khách ở trọ gần đó không bị làm phiền.
  static const quietFor = Duration(days: 7);

  /// Hai lần báo cách nhau ít nhất chừng này.
  static const gap = Duration(minutes: 2);

  /// Sai số lớn hơn mức này (mét) thì chưa đủ chắc để nói khách đang ở đâu.
  static const maxError = 150;

  bool _loaded = false, _on = false, _asked = false, _blocked = false;
  bool _checking = false, _visible = true, _watching = false;
  final _told = <String, DateTime>{};
  DateTime? _last;
  Timer? _timer;
  (Sight, double)? _near;

  bool busy = false;

  /// Nơi vừa tới, để hiện thẻ trong app. Null là không có gì để hiện.
  final arrival = ValueNotifier<(Sight, double)?>(null);

  /// Trang đang mở, ví dụ "/sight/sight_tovo". Đang xem đúng nơi đó thì không báo nữa.
  String Function() openPage = () => '';

  @visibleForTesting
  Future<Position?> Function() locate = LocationService.getPosition;

  /// Như [locate] nhưng không hiện câu hỏi xin quyền.
  @visibleForTesting
  Future<Position?> Function() locateQuietly = LocationService.positionIfAllowed;
  @visibleForTesting
  DateTime Function() now = DateTime.now;

  bool get isOn {
    _load();
    return _on && featureOn(AppFeature.around);
  }

  AroundState get state {
    if (!isOn) return AroundState.off;
    if (_blocked) return AroundState.blocked;
    if (_near != null) return AroundState.near;
    if (Here.instance.position == null) return AroundState.searching;
    return Here.instance.onIsland == null ? AroundState.away : AroundState.quiet;
  }

  /// Điểm khách đang ở gần, kèm số mét.
  (Sight, double)? get near => _near;

  /// Máy cho hiện thông báo hay không. Không cho thì chỉ có thẻ trong app.
  bool get canNotify => platform.noticeStatus() == 'granted';
  bool get cannotEverNotify => platform.noticeStatus() == 'unsupported';

  /// Khách đang ở đảo mà chưa biết có chức năng này: mời một lần.
  bool get shouldInvite {
    _load();
    return featureOn(AppFeature.around) && !_on && !_asked && Here.instance.onIsland != null;
  }

  void _load() {
    if (_loaded) return;
    _loaded = true;
    try {
      final j = jsonDecode(StorageService.getString(_key) ?? '{}') as Map<String, dynamic>;
      _on = j['on'] == true;
      _asked = _on || j['asked'] == true;
      for (final e in ((j['told'] as Map<String, dynamic>?) ?? const {}).entries) {
        if (DateTime.tryParse('${e.value}') case final at?) _told[e.key] = at;
      }
    } catch (_) {
      // Dữ liệu hỏng thì coi như chưa bật.
    }
  }

  void _save() => StorageService.setString(
      _key,
      jsonEncode({
        'on': _on,
        'asked': _asked,
        'told': {for (final e in _told.entries) e.key: e.value.toIso8601String()},
      }));

  /// Gọi khi mở app.
  void start() {
    _load();
    if (isOn) {
      _watch();
      _check();
    } else if (!_asked) {
      // Chỉ xem khi khách đã cho phép vị trí từ trước; không tự hỏi quyền.
      Here.instance.refresh();
    }
  }

  void _watch() {
    if (_watching) return;
    _watching = true;
    WidgetsBinding.instance.addObserver(this);
  }

  /// Bật. Trả về null nếu xong, hoặc câu báo lỗi.
  Future<String?> enable() async {
    _load();
    busy = true;
    notifyListeners();
    try {
      // Hỏi quyền thông báo trước: iPhone chỉ cho hỏi ngay lúc khách vừa bấm.
      await platform.noticeEnable();
      Position? p;
      try {
        p = await locate();
        if (p == null) {
          return say('Chưa dùng được vị trí. Hãy bật định vị, cho phép app dùng vị trí rồi thử lại.',
              'Could not use your location. Turn on location, allow the app to use it, then try again.');
        }
      } catch (_) {
        // Đã cho phép nhưng chưa bắt được vệ tinh: cứ bật, app sẽ tìm tiếp.
      }
      _on = _asked = true;
      _blocked = false;
      _told.clear();
      _last = null;
      _save();
      _watch();
      if (p != null) found(LatLng(p.latitude, p.longitude), p.accuracy);
      _schedule();
      return null;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  void disable() {
    _load();
    _on = false;
    _timer?.cancel();
    _near = null;
    arrival.value = null;
    _save();
    notifyListeners();
  }

  /// Tắt và quên những nơi đã báo.
  void forget() {
    _told.clear();
    _last = null;
    disable();
  }

  /// Khách không cần: không mời nữa. Vẫn bật được ở trang Thông báo.
  void decline() {
    _load();
    _asked = true;
    _save();
    notifyListeners();
  }

  /// Khách đang mở trang xem hoặc trang nghe của nơi này.
  bool isOpen(String? sightId) =>
      sightId != null && const ['/sight/', '/listen/'].any((page) => openPage() == '$page$sightId');

  void closeArrival() => arrival.value = null;

  void _schedule() {
    _timer?.cancel();
    if (!isOn || !_visible) return;
    final slow = _blocked || state == AroundState.away;
    _timer = Timer(slow ? everyAway : every, _check);
  }

  Future<void> _check() async {
    if (!isOn || _checking) return;
    _checking = true;
    _timer?.cancel();
    try {
      // Khách đã từ chối thì không hỏi lại quyền, chỉ xem khách có bật lại trong cài đặt không.
      final p = await (_blocked ? locateQuietly : locate)();
      if (!isOn) return;
      _blocked = p == null;
      if (p != null) {
        found(LatLng(p.latitude, p.longitude), p.accuracy);
      } else {
        _near = null;
        notifyListeners();
      }
    } catch (_) {
      // Chưa bắt được vệ tinh, lần sau tìm tiếp.
    } finally {
      _checking = false;
      _schedule();
    }
  }

  /// Có vị trí mới. [error] là sai số, tính bằng mét.
  @visibleForTesting
  void found(LatLng at, double error) {
    if (error > maxError) return;
    Here.instance.moved(at);
    _near = Here.instance.onIsland == null ? null : sightAround(at);
    if (_near case final hit?) {
      _tell(hit);
    } else {
      arrival.value = null;
    }
    notifyListeners();
  }

  void _tell((Sight, double) hit) {
    final (sight, meters) = hit;
    final at = now();
    final before = _told[sight.id];
    if (before != null && at.difference(before).abs() < quietFor) {
      // Đã sang nơi khác thì cất thẻ của nơi cũ.
      if (arrival.value != null && arrival.value!.$1.id != sight.id) arrival.value = null;
      return;
    }
    if (_last != null && at.difference(_last!).abs() < gap) return;
    _told[sight.id] = _last = at;
    _save();
    if (isOpen(sight.id)) return;
    arrival.value = hit;
    platform.notice(arrivalTitle(sight), arrivalText(sight, meters), '#/sight/${sight.id}');
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden || state == AppLifecycleState.paused) {
      _visible = false;
      _timer?.cancel();
    } else if (state == AppLifecycleState.resumed) {
      _visible = true;
      // Vừa mở lại app: xem ngay, không chờ hết nhịp.
      if (_timer?.isActive != true) _check();
    }
  }

  @visibleForTesting
  void debugReset() {
    _timer?.cancel();
    if (_watching) WidgetsBinding.instance.removeObserver(this);
    _loaded = _on = _asked = _blocked = _checking = _watching = busy = false;
    _visible = true;
    _told.clear();
    _last = null;
    _near = null;
    arrival.value = null;
    openPage = () => '';
    locate = LocationService.getPosition;
    locateQuietly = LocationService.positionIfAllowed;
    now = DateTime.now;
  }
}

/// Khoảng cách làm tròn 10 m, vì định vị của điện thoại không chính xác hơn.
String roughMeters(double m) => formatMeters(m < 10 ? 10 : (m / 10).round() * 10);

String arrivalTitle(Sight s) => s.id == 'sight_daobe'
    ? say('Bạn đang ở ${s.name}', 'You are on ${s.english.name}')
    : say('Bạn đang ở gần ${s.name}', 'You are near ${s.english.name}');

String arrivalText(Sight s, double meters) => [
      if (s.id != 'sight_daobe') say('Cách khoảng ${roughMeters(meters)}.', 'About ${roughMeters(meters)} away.'),
      s.notice == null
          ? say('Chạm để xem và nghe thuyết minh.', 'Tap to read and listen.')
          : say('Có lưu ý an toàn, chạm để đọc trước khi vào.', 'There is a safety notice. Tap to read it first.'),
    ].join(' ');
