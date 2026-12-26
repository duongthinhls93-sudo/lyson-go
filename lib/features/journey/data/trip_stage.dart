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

/// Khách đang ở chặng nào của chuyến đi. Tab Hành trình xếp nội dung theo chặng này.
enum TripStage {
  explore('Chưa lên kế hoạch', 'Not planned yet', LucideIcons.compass),
  planned('Sắp ra đảo', 'Getting ready', LucideIcons.luggage),
  onIsland('Đang ở Lý Sơn', 'On Lý Sơn', LucideIcons.palmtree),
  leaving('Sắp rời đảo', 'Leaving soon', LucideIcons.ship),
  done('Đã về', 'Back home', LucideIcons.bookHeart);

  const TripStage(this.label, this.english, this.icon);
  final String label;
  final String english;
  final IconData icon;

  String get title => say(label, english);

  /// Chặng này có gì, để khách biết trước khi chọn.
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

/// Về rồi bao nhiêu ngày thì tab Hành trình trở lại như lúc chưa lên kế hoạch.
const doneDays = 14;

DateTime _at(DateTime day, int minutes) => DateTime(day.year, day.month, day.day, minutes ~/ 60, minutes % 60);

/// Số ngày từ [now] tới ngày [day]: 0 là hôm nay, âm là đã qua.
int daysUntil(DateTime day, DateTime now) =>
    DateTime.utc(day.year, day.month, day.day).difference(DateTime.utc(now.year, now.month, now.day)).inDays;

TripStage _byPlan(TripPlan? p, DateTime now) {
  if (p == null) return TripStage.explore;
  final back = p.back;
  final leave = minutesOf(back?.depart ?? '');
  // Chưa chọn tàu về thì coi như còn ở đảo tới hết ngày cuối.
  final home = leave == null ? _at(p.end, 24 * 60) : _at(p.end, minutesOf(back!.arrive) ?? leave);
  if (now.isBefore(_at(p.start, minutesOf(p.out?.arrive ?? '') ?? assumedArrival))) return TripStage.planned;
  if (!now.isBefore(home)) return daysUntil(p.end, now) > -doneDays ? TripStage.done : TripStage.explore;
  final boat = _at(p.end, leave ?? assumedDeparture);
  return now.isBefore(boat.subtract(const Duration(hours: leavingHours))) ? TripStage.onIsland : TripStage.leaving;
}

/// Chặng theo lịch chuyến đi, chỉnh lại theo vị trí nếu khách cho phép.
/// [onIsland] null là không biết khách đang ở đâu.
TripStage stageFor(TripPlan? p, DateTime now, {bool? onIsland}) {
  final stage = _byPlan(p, now);
  if (onIsland == true) {
    return switch (stage) {
      // Tàu về bị hoãn: khách vẫn ở đảo sau giờ tàu chạy.
      TripStage.done when daysUntil(p!.end, now) == 0 => TripStage.leaving,
      TripStage.explore || TripStage.planned || TripStage.done => TripStage.onIsland,
      _ => stage,
    };
  }
  if (onIsland == false) {
    return switch (stage) {
      // Tàu ra đảo trễ, hoặc khách về sớm.
      TripStage.onIsland => daysUntil(p!.start, now) == 0 ? TripStage.planned : TripStage.done,
      TripStage.leaving => TripStage.done,
      _ => stage,
    };
  }
  return stage;
}

/// Lựa chọn của khách cho tab Hành trình. Chỉ lưu trên máy; vị trí không lưu và không gửi đi đâu.
class TripStageStore extends ChangeNotifier {
  TripStageStore._();
  static final instance = TripStageStore._();
  static const _key = 'home_stage_v1';

  /// Khách tự chọn thì giữ tối đa bấy nhiêu ngày, bằng chuyến đi dài nhất.
  static const _keep = Duration(days: TripPlan.maxDays);

  bool _loaded = false;
  TripStage? _chosen;
  TripStage? _planThen;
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
      final stages = TripStage.values.asNameMap();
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
  TripStage? chosen(TripPlan? p, DateTime now) {
    _load();
    final at = _chosenAt;
    if (_chosen == null || at == null || _planThen != stageFor(p, now)) return null;
    return now.difference(at).abs() < _keep ? _chosen : null;
  }

  TripStage current(TripPlan? p, DateTime now) => chosen(p, now) ?? automatic(p, now);

  TripStage automatic(TripPlan? p, DateTime now) {
    final at = byLocation ? here : null;
    return stageFor(p, now, onIsland: at == null ? null : MapConfig.contains(at));
  }

  /// [stage] null là trở lại tự động.
  void choose(TripStage? stage, TripPlan? p, DateTime now) {
    _load();
    _chosen = stage;
    _planThen = stage == null ? null : stageFor(p, now);
    _chosenAt = stage == null ? null : now;
    _save();
  }

  /// Xoá mọi lựa chọn khỏi máy.
  void clear() {
    _loaded = true;
    _chosen = _planThen = null;
    _chosenAt = null;
    _byLocation = false;
    here = null;
    StorageService.remove(_key);
    notifyListeners();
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
