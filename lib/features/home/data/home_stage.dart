import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/widgets.dart' show IconData;
import '../../../core/services/language.dart';
import '../../../core/services/location_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/utils/sun_times.dart';
import '../../map/data/map_data.dart';
import '../../trip/data/planner.dart';
import '../../trip/data/trip_plan.dart';

/// Khách đang ở chặng nào của chuyến đi. Trang chủ xếp nội dung theo chặng này.
enum HomeStage {
  explore('Chưa lên kế hoạch', 'Not planned yet', LucideIcons.compass),
  planned('Sắp ra đảo', 'Getting ready', LucideIcons.luggage),
  onIsland('Đang ở Lý Sơn', 'On Lý Sơn', LucideIcons.palmtree),
  leaving('Sắp rời đảo', 'Leaving soon', LucideIcons.ship),
  done('Đã về', 'Back home', LucideIcons.bookHeart);

  const HomeStage(this.label, this.english, this.icon);
  final String label;
  final String english;
  final IconData icon;

  String get title => say(label, english);

  /// Trang chủ của chặng này có gì, để khách biết trước khi chọn.
  String get about => switch (this) {
        explore => say('Điểm đến, lịch tàu, dự toán', 'Places, ferry times, costs'),
        planned => say('Đếm ngược, kiểm tra tàu, đồ cần mang', 'Countdown, ferry check, packing list'),
        onIsland => say('Lịch hôm nay, chỗ gần bạn, ăn uống', 'Today\'s plan, places near you, food'),
        leaving => say('Giờ tàu về, trả xe, mua đặc sản', 'Ferry back, returning the bike, gifts'),
        done => say('Nhật ký, ảnh kỷ niệm', 'Trip diary, souvenir photo'),
      };
}

/// Trước giờ tàu về chừng này thì chuyển sang chặng rời đảo.
const leavingHours = 4;

/// Về rồi bao nhiêu ngày thì Trang chủ trở lại như lúc chưa lên kế hoạch.
const doneDays = 14;

DateTime _at(DateTime day, int minutes) => DateTime(day.year, day.month, day.day, minutes ~/ 60, minutes % 60);

/// Số ngày từ [now] tới ngày [day]: 0 là hôm nay, âm là đã qua.
int daysUntil(DateTime day, DateTime now) =>
    DateTime.utc(day.year, day.month, day.day).difference(DateTime.utc(now.year, now.month, now.day)).inDays;

HomeStage _byPlan(TripPlan? p, DateTime now) {
  if (p == null) return HomeStage.explore;
  final back = p.back;
  final leave = minutesOf(back?.depart ?? '');
  // Chưa chọn tàu về thì coi như còn ở đảo tới hết ngày cuối.
  final home = leave == null ? _at(p.end, 24 * 60) : _at(p.end, minutesOf(back!.arrive) ?? leave);
  if (now.isBefore(_at(p.start, minutesOf(p.out?.arrive ?? '') ?? assumedArrival))) return HomeStage.planned;
  if (!now.isBefore(home)) return daysUntil(p.end, now) > -doneDays ? HomeStage.done : HomeStage.explore;
  final boat = _at(p.end, leave ?? assumedDeparture);
  return now.isBefore(boat.subtract(const Duration(hours: leavingHours))) ? HomeStage.onIsland : HomeStage.leaving;
}

/// Chặng theo lịch chuyến đi, chỉnh lại theo vị trí nếu khách cho phép.
/// [onIsland] null là không biết khách đang ở đâu.
HomeStage stageFor(TripPlan? p, DateTime now, {bool? onIsland}) {
  final stage = _byPlan(p, now);
  if (onIsland == true) {
    return switch (stage) {
      // Tàu về bị hoãn: khách vẫn ở đảo sau giờ tàu chạy.
      HomeStage.done when daysUntil(p!.end, now) == 0 => HomeStage.leaving,
      HomeStage.explore || HomeStage.planned || HomeStage.done => HomeStage.onIsland,
      _ => stage,
    };
  }
  if (onIsland == false) {
    return switch (stage) {
      // Tàu ra đảo trễ, hoặc khách về sớm.
      HomeStage.onIsland => daysUntil(p!.start, now) == 0 ? HomeStage.planned : HomeStage.done,
      HomeStage.leaving => HomeStage.done,
      _ => stage,
    };
  }
  return stage;
}

/// Lựa chọn của khách cho Trang chủ. Chỉ lưu trên máy; vị trí không lưu và không gửi đi đâu.
class HomeStageStore extends ChangeNotifier {
  HomeStageStore._();
  static final instance = HomeStageStore._();
  static const _key = 'home_stage_v1';

  /// Khách tự chọn thì giữ tối đa bấy nhiêu ngày, bằng chuyến đi dài nhất.
  static const _keep = Duration(days: TripPlan.maxDays);

  bool _loaded = false;
  HomeStage? _chosen;
  HomeStage? _planThen;
  DateTime? _chosenAt;
  bool _byLocation = false;

  /// Vị trí lần gần nhất, chỉ nằm trong bộ nhớ khi app đang mở.
  LatLng? here;

  bool get byLocation {
    _load();
    return _byLocation;
  }

  void _load() {
    if (_loaded) return;
    _loaded = true;
    try {
      final j = jsonDecode(StorageService.getString(_key) ?? '{}') as Map<String, dynamic>;
      _byLocation = j['by_location'] == true;
      final stages = HomeStage.values.asNameMap();
      _chosen = stages[j['stage']];
      _planThen = stages[j['plan']];
      _chosenAt = DateTime.tryParse('${j['at']}');
    } catch (_) {
      // Dữ liệu hỏng thì trở lại tự động.
    }
  }

  void _save() {
    notifyListeners();
    StorageService.setString(
        _key,
        jsonEncode({
          'by_location': _byLocation,
          if (_chosen != null) ...{'stage': _chosen!.name, 'plan': _planThen?.name, 'at': _chosenAt?.toIso8601String()},
        }));
  }

  /// Chặng khách tự chọn, còn hiệu lực. Chuyến đi sang chặng mới thì lựa chọn cũ hết hiệu lực.
  HomeStage? chosen(TripPlan? p, DateTime now) {
    _load();
    final at = _chosenAt;
    if (_chosen == null || at == null || _planThen != stageFor(p, now)) return null;
    return now.difference(at).abs() < _keep ? _chosen : null;
  }

  HomeStage current(TripPlan? p, DateTime now) => chosen(p, now) ?? automatic(p, now);

  HomeStage automatic(TripPlan? p, DateTime now) {
    final at = byLocation ? here : null;
    return stageFor(p, now, onIsland: at == null ? null : MapConfig.contains(at));
  }

  /// [stage] null là trở lại tự động.
  void choose(HomeStage? stage, TripPlan? p, DateTime now) {
    _load();
    _chosen = stage;
    _planThen = stage == null ? null : stageFor(p, now);
    _chosenAt = stage == null ? null : now;
    _save();
  }

  void forgetLocation() {
    _load();
    _byLocation = false;
    here = null;
    _save();
  }

  /// Khách bật "dùng vị trí". False nếu máy không cho hoặc không bắt được.
  Future<bool> useLocation({Future<LatLng?> Function() locate = LocationService.getCurrentPosition}) async {
    _load();
    LatLng? at;
    try {
      at = await locate();
    } catch (_) {
      // Hết giờ chờ GPS.
    }
    if (at == null) return false;
    here = at;
    _byLocation = true;
    _save();
    return true;
  }

  /// Xem lại vị trí lúc mở app. Không bao giờ tự hỏi quyền.
  Future<void> refresh({Future<LatLng?> Function() locate = LocationService.ifAllowed}) async {
    if (!byLocation) return;
    LatLng? at;
    try {
      at = await locate();
    } catch (_) {
      // Không biết khách ở đâu thì theo lịch chuyến đi.
    }
    if (!byLocation || at == here) return;
    here = at;
    notifyListeners();
  }

  @visibleForTesting
  void reload() {
    _loaded = _byLocation = false;
    _chosen = _planThen = null;
    _chosenAt = null;
    here = null;
  }
}
