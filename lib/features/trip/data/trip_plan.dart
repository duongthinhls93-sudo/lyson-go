import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../core/services/language.dart';
import '../../../core/services/storage_service.dart';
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

  /// Mã các cơ sở khách đã thêm: chỗ ở, quán ăn, tour, thuê xe.
  final Set<String> places;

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
    this.places = const {},
  });

  int get nights => days - 1;

  DateTime get end => DateTime(start.year, start.month, start.day + days - 1);
  String get startIso => isoDate(start);
  String get endIso => isoDate(end);

  TripPlan withLeg({required bool outbound, required FerryLeg? leg}) =>
      _copy(out: outbound ? leg : out, back: outbound ? back : leg);

  TripPlan withLegs(FerryLeg? out, FerryLeg? back) => _copy(out: out, back: back);

  /// Đổi số ngày. Ngày về khác đi nên tàu về phải chọn lại.
  TripPlan withDays(int value) => _copy(out: out, back: value == days ? back : null, days: value);

  TripPlan withNote(String value) => _copy(out: out, back: back, note: value);

  TripPlan withSkipped(Set<String> value) => _copy(out: out, back: back, skipped: value);

  TripPlan withPlaces(Set<String> value) => _copy(out: out, back: back, places: value);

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
        places: places,
      );

  TripPlan _copy({
    required FerryLeg? out,
    required FerryLeg? back,
    String? note,
    Set<String>? skipped,
    Set<String>? places,
    int? days,
  }) =>
      TripPlan(
        start: start,
        days: days ?? this.days,
        people: people,
        interests: interests,
        vehicle: vehicle,
        budget: budget,
        foodPerDay: foodPerDay,
        out: out,
        back: back,
        note: note ?? this.note,
        skipped: skipped ?? this.skipped,
        places: places ?? this.places,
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
      places: {...(j['places'] as List? ?? const []).cast<String>()},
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
        if (places.isNotEmpty) 'places': places.toList(),
      };
}

/// Chuyến đi đang chuẩn bị. Lưu trên máy; khách đăng nhập thì có thêm bản sao trong tài khoản.
class TripStore extends ChangeNotifier {
  TripStore._();
  static final instance = TripStore._();
  static const _key = 'my_trip_v1', _waitingKey = 'trip_waiting_v1';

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

  /// Chuyến cũ đã qua thì không nhận thêm nơi mới nữa.
  static bool isOver(TripPlan p) =>
      p.endIso.compareTo(isoDate(DateTime.now().toUtc().add(const Duration(hours: 7)))) < 0;

  TripPlan? get _open => switch (plan) { final p? when !isOver(p) => p, _ => null };

  /// Nơi khách thêm trước khi lập chuyến đi. Lập xong thì chuyển vào chuyến.
  Set<String> get _waiting =>
      {...(StorageService.getString(_waitingKey) ?? '').split(',').where((s) => s.isNotEmpty)};

  bool get hasOpenTrip => _open != null;
  Set<String> get placeIds => _open?.places ?? _waiting;

  /// Thêm hoặc bỏ một cơ sở. Chưa lập chuyến thì giữ lại chờ.
  void togglePlace(String id) {
    final ids = {...placeIds};
    if (!ids.remove(id)) ids.add(id);
    if (_open case final p?) return save(p.withPlaces(ids));
    _keepWaiting(ids);
    notifyListeners();
  }

  void _keepWaiting(Set<String> ids) {
    if (ids.isEmpty) {
      StorageService.remove(_waitingKey);
    } else {
      StorageService.setString(_waitingKey, ids.join(','));
    }
  }

  void save(TripPlan plan) {
    if (_open == null && !isOver(plan) && _waiting.isNotEmpty) {
      plan = plan.withPlaces({...plan.places, ..._waiting});
      _keepWaiting(const {});
    }
    _loaded = true;
    _plan = plan;
    notifyListeners();
    StorageService.setString(_key, jsonEncode(plan.toJson()));
  }

  /// Xoá chuyến đi. Nơi khách thêm sau khi chuyến cũ đã qua vẫn được giữ chờ chuyến mới,
  /// trừ khi [everything] (đăng xuất, gỡ hết khỏi máy).
  void clear({bool everything = false}) {
    _loaded = true;
    _plan = null;
    StorageService.remove(_key);
    if (everything) _keepWaiting(const {});
    notifyListeners();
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

  /// Tàu của khách đã tới giờ chạy, không so với lịch cảng nữa.
  left,

  /// Như [left], nhưng cảng báo ngày này không xuất tàu. Có khi khách đã đi chuyến sáng rồi cảng
  /// mới báo ngừng, nên chỉ nhắc, không kết luận là chuyến đi hỏng.
  leftStopped,
  suspended,

  /// Tàu đang ngừng, cảng chưa chắc ngày chạy lại: chuyến này có thể không chạy.
  unsure,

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
  final day = schedule?.dayOf(date), stop = schedule?.stopOn(date, today: today) ?? FerryStop.none;
  if (stop == FerryStop.stopped) return LegState.suspended;
  if (day == null) return LegState.notPosted;
  final trips = legTrips(day, outbound: outbound);
  if (trips.isEmpty) return leg == null ? LegState.notPosted : LegState.changed;
  final same = leg == null ? null : trips.where(leg.matches).firstOrNull;
  if (leg != null && same == null) return LegState.changed;
  if (stop == FerryStop.unsure) return LegState.unsure;
  if (same == null) return LegState.open;
  return same.seats == 0 ? LegState.soldOut : LegState.ok;
}

/// Câu nhắc ngắn khi chuyến tàu đang vướng tin của cảng. Rỗng nếu không có gì.
String legAlert(LegState state) => switch (state) {
      LegState.suspended || LegState.leftStopped => say('Cảng báo không xuất tàu ngày này.', 'The port says no ferries on this day.'),
      LegState.unsure => say('Tàu đang ngừng, chuyến này có thể không chạy.', 'Ferries have stopped, so this one may not run.'),
      LegState.changed => say('Chuyến này không còn trong lịch cảng.', 'This ferry is no longer in the port schedule.'),
      _ => '',
    };

List<FerryTrip> legTrips(FerryDay day, {required bool outbound}) =>
    day.ferries.where((f) => f.from == (outbound ? 'Sa Kỳ' : 'Lý Sơn')).toList()
      ..sort((a, b) => a.depart.padLeft(5, '0').compareTo(b.depart.padLeft(5, '0')));
