import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../core/services/language.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/utils/sun_times.dart';
import '../../booking/data/ferry_service.dart';

enum Interest {
  sea('Biển, san hô'),
  nature('Núi lửa, hang đá'),
  culture('Lịch sử, văn hoá'),
  photo('Chụp ảnh'),
  family('Có trẻ nhỏ');

  final String label;
  const Interest(this.label);
  String get title => tr(label);
}

enum Vehicle {
  motorbike('Thuê xe máy'),
  electric('Xe điện có tài xế');

  final String label;
  const Vehicle(this.label);
  String get title => tr(label);
}

/// Chuyến tàu khách đã chọn, giữ lại để so với lịch mới của cảng.
class FerryLeg {
  final String depart;
  final String arrive;
  final String boat;
  final String price;

  const FerryLeg({required this.depart, required this.arrive, required this.boat, required this.price});

  factory FerryLeg.of(FerryTrip t) => FerryLeg(depart: t.depart, arrive: t.arrive, boat: t.boat, price: t.price);

  factory FerryLeg.fromJson(Map<String, dynamic> j) => FerryLeg(
        depart: j['depart'] as String,
        arrive: j['arrive'] as String,
        boat: j['boat'] as String? ?? '',
        price: j['price'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {'depart': depart, 'arrive': arrive, 'boat': boat, 'price': price};

  bool matches(FerryTrip t) => t.depart == depart && t.boat == boat;
}

String isoDate(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class TripPlan {
  static const maxDays = 5, maxPeople = 20;

  /// Ngày ra đảo.
  final DateTime start;
  final int days;
  final int people;
  final Set<Interest> interests;
  final Vehicle vehicle;

  /// Ngân sách cả nhóm và tiền ăn mỗi người mỗi ngày, do khách tự nhập.
  final int? budget;
  final int? foodPerDay;
  final FerryLeg? out;
  final FerryLeg? back;

  /// Mã vé hoặc điều cần nhớ.
  final String note;

  /// Hoạt động khách đã bỏ khỏi lịch trình.
  final Set<String> skipped;

  const TripPlan({
    required this.start,
    this.days = 2,
    this.people = 2,
    this.interests = const {},
    this.vehicle = Vehicle.motorbike,
    this.budget,
    this.foodPerDay,
    this.out,
    this.back,
    this.note = '',
    this.skipped = const {},
  });

  int get nights => days - 1;

  /// Đi về trong ngày mà tàu về rời đảo trước khi kịp tham quan.
  bool get tooShort {
    final arrive = minutesOf(out?.arrive ?? ''), leave = minutesOf(back?.depart ?? '');
    return days == 1 && arrive != null && leave != null && leave - arrive < 120;
  }
  DateTime get end => DateTime(start.year, start.month, start.day + days - 1);
  String get startIso => isoDate(start);
  String get endIso => isoDate(end);

  TripPlan withLeg({required bool outbound, required FerryLeg? leg}) =>
      _copy(out: outbound ? leg : out, back: outbound ? back : leg);

  TripPlan withNote(String value) => _copy(out: out, back: back, note: value);

  TripPlan withSkipped(Set<String> value) => _copy(out: out, back: back, skipped: value);

  /// Lịch người khác gửi, giữ lại ngân sách và ghi chú vé của chính máy này.
  TripPlan keepingPrivate(TripPlan? mine) => TripPlan(
        start: start,
        days: days,
        people: people,
        interests: interests,
        vehicle: vehicle,
        budget: mine?.budget,
        foodPerDay: mine?.foodPerDay,
        out: out,
        back: back,
        note: mine?.note ?? '',
        skipped: skipped,
      );

  TripPlan _copy({required FerryLeg? out, required FerryLeg? back, String? note, Set<String>? skipped}) => TripPlan(
        start: start,
        days: days,
        people: people,
        interests: interests,
        vehicle: vehicle,
        budget: budget,
        foodPerDay: foodPerDay,
        out: out,
        back: back,
        note: note ?? this.note,
        skipped: skipped ?? this.skipped,
      );

  factory TripPlan.fromJson(Map<String, dynamic> j) {
    FerryLeg? leg(String key) => j[key] == null ? null : FerryLeg.fromJson(j[key] as Map<String, dynamic>);
    return TripPlan(
      start: DateTime.parse(j['start'] as String),
      days: j['days'] as int,
      people: j['people'] as int,
      interests: {
        for (final name in j['interests'] as List)
          if (Interest.values.asNameMap()[name] case final i?) i,
      },
      vehicle: Vehicle.values.asNameMap()[j['vehicle']] ?? Vehicle.motorbike,
      budget: j['budget'] as int?,
      foodPerDay: j['food'] as int?,
      out: leg('out'),
      back: leg('back'),
      note: j['note'] as String? ?? '',
      skipped: {...(j['skipped'] as List? ?? const []).cast<String>()},
    );
  }

  Map<String, dynamic> toJson() => {
        'start': startIso,
        'days': days,
        'people': people,
        'interests': [for (final i in interests) i.name],
        'vehicle': vehicle.name,
        'budget': budget,
        'food': foodPerDay,
        'out': out?.toJson(),
        'back': back?.toJson(),
        'note': note,
        'skipped': skipped.toList(),
      };
}

/// Chuyến đi đang chuẩn bị. Lưu trên máy; khách đăng nhập thì có thêm bản sao trong tài khoản.
class TripStore extends ChangeNotifier {
  TripStore._();
  static final instance = TripStore._();
  static const _key = 'my_trip_v1';

  bool _loaded = false;
  TripPlan? _plan;

  TripPlan? get plan {
    if (!_loaded) {
      _loaded = true;
      try {
        final raw = StorageService.getString(_key);
        if (raw != null) _plan = TripPlan.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        // Dữ liệu cũ hỏng thì coi như chưa có chuyến đi.
      }
    }
    return _plan;
  }

  void save(TripPlan plan) {
    _loaded = true;
    _plan = plan;
    notifyListeners();
    StorageService.setString(_key, jsonEncode(plan.toJson()));
  }

  void clear() {
    _loaded = true;
    _plan = null;
    notifyListeners();
    StorageService.remove(_key);
  }

  /// Đọc lại từ máy, dùng khi kiểm thử.
  @visibleForTesting
  void reload() {
    _loaded = false;
    _plan = null;
  }
}

enum LegState {
  /// Cảng chưa đăng lịch ngày này.
  notPosted,

  /// Ngày đi đã qua.
  past,
  suspended,

  /// Có lịch, khách chưa chọn chuyến.
  open,
  ok,
  soldOut,

  /// Chuyến đã chọn không còn trong lịch cảng.
  changed,
}

/// So chuyến khách đã chọn với lịch mới nhất của cảng.
LegState checkLeg(FerrySchedule? schedule, String date, FerryLeg? leg, {required bool outbound, required String today}) {
  if (date.compareTo(today) < 0) return LegState.past;
  final day = schedule?.days.where((d) => d.date == date).firstOrNull;
  if (date == today && (schedule?.seaStatus.isSuspended ?? false)) return LegState.suspended;
  if (day == null) return LegState.notPosted;
  if (day.suspended) return LegState.suspended;
  final trips = legTrips(day, outbound: outbound);
  if (trips.isEmpty) return leg == null ? LegState.notPosted : LegState.changed;
  if (leg == null) return LegState.open;
  final same = trips.where(leg.matches).firstOrNull;
  if (same == null) return LegState.changed;
  return same.seats == 0 ? LegState.soldOut : LegState.ok;
}

List<FerryTrip> legTrips(FerryDay day, {required bool outbound}) =>
    day.ferries.where((f) => f.from == (outbound ? 'Sa Kỳ' : 'Lý Sơn')).toList()
      ..sort((a, b) => a.depart.padLeft(5, '0').compareTo(b.depart.padLeft(5, '0')));
