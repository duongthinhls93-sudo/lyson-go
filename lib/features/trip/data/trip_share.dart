import 'dart:convert';
import 'planner.dart';
import 'trip_plan.dart';

/// Địa chỉ trong mã QR của chuyến đi. Toàn bộ lịch nằm ngay trong địa chỉ,
/// không cần máy chủ và không gửi dữ liệu đi đâu.
const tripShareBase = 'https://duongthinhls93-sudo.github.io/lyson-go/#/trip/join?d=';

/// Không gửi ngân sách, tiền ăn và ghi chú vé: đó là chuyện riêng của người lập.
String tripShareUrl(TripPlan p) {
  List<String>? leg(FerryLeg? l) => l == null ? null : [l.depart, l.arrive, l.boat, l.price];
  final data = [
    1, p.startIso, p.days, p.people, //
    [for (final i in p.interests) i.name], p.vehicle.name, leg(p.out), leg(p.back), p.skipped.toList(),
    if (p.places.isNotEmpty) p.places.take(maxSharedPlaces).toList(),
  ];
  return '$tripShareBase${base64Url.encode(utf8.encode(jsonEncode(data))).replaceAll('=', '')}';
}

/// Phần dữ liệu trong mã QR, hoặc null nếu mã không phải chuyến đi của Lý Sơn Go.
String? tripCodeFromQr(String? raw) {
  final text = raw?.trim() ?? '';
  return text.startsWith(tripShareBase) ? text.substring(tripShareBase.length) : null;
}

/// Nhiều nơi quá thì mã QR dày, máy khó quét.
const maxSharedPlaces = 20;

/// Đọc chuyến đi người khác gửi. Mã có thể bị sửa, nên giá trị lạ đều bị từ chối.
TripPlan? tripFromCode(String code) {
  if (code.isEmpty || code.length > 2000) return null;
  try {
    final j = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(code)))) as List;
    final start = DateTime.parse(j[1] as String);
    final days = j[2] as int, people = j[3] as int;
    if (j[0] != 1 || isoDate(start) != j[1]) return null;
    if (days < 1 || days > TripPlan.maxDays || people < 1 || people > TripPlan.maxPeople) return null;
    return TripPlan(
      start: start,
      days: days,
      people: people,
      interests: {
        for (final name in j[4] as List)
          if (Interest.values.asNameMap()[name] case final i?) i,
      },
      vehicle: Vehicle.values.asNameMap()[j[5]] ?? Vehicle.motorbike,
      out: _leg(j[6]),
      back: _leg(j[7]),
      skipped: {
        for (final id in j[8] as List)
          if (activities.containsKey(id)) id as String,
      },
      places: {
        for (final id in (j.length > 9 ? j[9] as List : const []).take(maxSharedPlaces))
          if (id is String && RegExp(r'^[A-Za-z0-9_]{1,40}$').hasMatch(id)) id,
      },
    );
  } catch (_) {
    return null;
  }
}

FerryLeg? _leg(Object? raw) {
  if (raw == null) return null;
  final [depart as String, arrive as String, boat as String, price as String] = raw as List;
  final time = RegExp(r'^([01]?\d|2[0-3]):[0-5]\d$');
  if (!time.hasMatch(depart) || !time.hasMatch(arrive) || boat.length > 60 || price.length > 30) {
    throw const FormatException('chuyến tàu không hợp lệ');
  }
  return FerryLeg(depart: depart, arrive: arrive, boat: boat, price: price);
}
