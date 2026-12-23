import 'package:latlong2/latlong.dart';
import '../../../core/services/language.dart';
import '../../../core/data/contacts.dart';
import '../../../core/utils/sun_times.dart';
import '../../booking/data/ferry_service.dart';
import '../../map/data/map_data.dart';
import '../../map/data/road_network.dart';
import 'trip_fit.dart';
import 'trip_plan.dart';

/// Có mặt ở cảng trước giờ tàu chạy, phút. Khớp với lịch app xếp cho khách.
const portLeadMinutes = 60;

/// Thời gian dự phòng khi ra cảng: trả xe, hỏi đường.
const spareMinutes = 10;

/// Giờ Việt Nam hiện tại, dù điện thoại đặt múi giờ khác.
DateTime vnNow() {
  final t = DateTime.now().toUtc().add(const Duration(hours: 7));
  return DateTime(t.year, t.month, t.day, t.hour, t.minute);
}

/// Một chuyến tàu của khách và giờ phải có mặt ở cảng. Mọi giờ là giờ Việt Nam.
class Departure {
  final FerryLeg leg;
  final DateTime boatAt;
  final LegState state;

  /// Chuyến ra đảo, đi từ cảng Sa Kỳ.
  final bool outbound;

  const Departure({required this.leg, required this.boatAt, required this.state, this.outbound = false});

  /// Từ một chuyến trong lịch tàu. Null khi đã tới giờ có mặt ở cảng hoặc giờ tàu không đọc được.
  static Departure? ofTrip(FerryTrip trip, String date, DateTime now) {
    final day = DateTime.tryParse(date), at = minutesOf(trip.depart);
    if (day == null || at == null) return null;
    final d = Departure(
      leg: FerryLeg.of(trip),
      boatAt: DateTime(day.year, day.month, day.day, at ~/ 60, at % 60),
      state: LegState.ok,
      outbound: trip.from == 'Sa Kỳ',
    );
    return now.isBefore(d.portAt) ? d : null;
  }

  String get portName => outbound ? say('cảng Sa Kỳ', 'Sa Kỳ port') : say('cảng Bến Đình', 'Bến Đình port');
  String get _place => outbound ? PortInfo.saKyAddress : PortInfo.benDinhAddress;

  DateTime get portAt => boatAt.subtract(const Duration(minutes: portLeadMinutes));

  /// Cảng báo ngừng tàu hoặc bỏ chuyến: phải hỏi cảng trước khi ra.
  bool get blocked => state == LegState.suspended || state == LegState.changed;

  /// Số ngày tính từ hôm nay: 0 là hôm nay, 1 là ngày mai.
  int daysFrom(DateTime now) =>
      DateTime.utc(boatAt.year, boatAt.month, boatAt.day).difference(DateTime.utc(now.year, now.month, now.day)).inDays;

  /// Giờ nên bắt đầu đi, làm tròn xuống 5 phút cho dễ nhớ.
  DateTime leaveAt(Duration travel) {
    final t = portAt.subtract(travel + const Duration(minutes: spareMinutes));
    return DateTime(t.year, t.month, t.day, t.hour, t.minute ~/ 5 * 5);
  }
}

/// Null khi khách chưa chọn tàu về, tàu đã chạy, hoặc giờ hai chuyến không khớp nhau.
Departure? departureOf(TripPlan? plan, FerrySchedule? schedule, DateTime now) {
  final leg = plan?.back;
  final at = minutesOf(leg?.depart ?? '');
  if (plan == null || leg == null || at == null || !timesFit(plan)) return null;
  final boatAt = DateTime(plan.end.year, plan.end.month, plan.end.day, at ~/ 60, at % 60);
  if (!now.isBefore(boatAt)) return null;
  return Departure(
    leg: leg,
    boatAt: boatAt,
    state: checkLeg(schedule, isoDate(plan.end), leg, outbound: false, today: isoDate(now)),
  );
}

enum Whereabouts { mainIsland, smallIsland, offIsland }

/// Đường từ chỗ khách tới cảng Bến Đình. [travel] null khi phải đi tàu, ca nô trước.
({Whereabouts where, Duration? travel}) wayToPort(LatLng from) {
  if (MapConfig.contains(from) && MapConfig.onSmallIsland(from)) return (where: Whereabouts.smallIsland, travel: null);
  final port = builtInPoints.firstWhere((p) => p.id == portPointId).position;
  final route = MapConfig.contains(from) ? OfflineRouter.findRoute(from, port) : null;
  return route == null
      ? (where: Whereabouts.offIsland, travel: null)
      : (where: Whereabouts.mainIsland, travel: route.time);
}

const portPointId = 'sight_cang';

/// "2 giờ 05 phút", "45 phút".
String spell(Duration d) {
  final m = d.inMinutes;
  if (m < 60) return say('$m phút', '$m min');
  return m % 60 == 0 ? say('${m ~/ 60} giờ',
      '${m ~/ 60} h') : say('${m ~/ 60} giờ ${(m % 60).toString().padLeft(2, '0')} phút',
      '${m ~/ 60} h ${(m % 60).toString().padLeft(2, '0')} min');
}

/// Thời gian tham quan, làm tròn xuống 5 phút vì chỉ là ước tính.
String visitText(TripPlan p) => spell(Duration(minutes: visitOf(p) ~/ 5 * 5));

String hm(DateTime t) => clock(t.hour * 60 + t.minute);

String _title(Departure d) =>
    say('Có mặt ở ${d.portName}, tàu ${d.leg.depart}', 'Be at ${d.portName}, ferry ${d.leg.depart}');

String _location(Departure d) => '${d.portName[0].toUpperCase()}${d.portName.substring(1)}, ${d._place}';

String _details(Departure d) {
  final way = d.outbound ? 'Sa Kỳ → Lý Sơn' : 'Lý Sơn → Sa Kỳ';
  return say(
    'Tàu ${d.leg.boat}, $way, chạy lúc ${d.leg.depart}. Cần kiểm tra lại với cảng Sa Kỳ trước khi đi: '
        '${PortInfo.saKyPhoneLabel}. Cảng Bến Đình: ${PortInfo.benDinhPhoneLabel}.',
    'Ferry ${d.leg.boat}, $way, departs ${d.leg.depart}. Please check with Sa Kỳ port before you travel: '
        '${PortInfo.saKyPhoneLabel}. Bến Đình port: ${PortInfo.benDinhPhoneLabel}.',
  );
}

/// Giờ quốc tế (UTC) theo dạng của file lịch: 20261223T070000Z.
String _utc(DateTime vn) {
  final u = DateTime.utc(vn.year, vn.month, vn.day, vn.hour, vn.minute).subtract(const Duration(hours: 7));
  return '${u.toIso8601String().substring(0, 19).replaceAll(RegExp('[-:]'), '')}Z';
}

/// File lịch (.ics) có chuông trước giờ có mặt ở cảng 60 và 30 phút.
String calendarFile(Departure d, {required DateTime createdUtc}) {
  String esc(String s) => s.replaceAllMapped(RegExp(r'[\\;,]'), (m) => '\\${m[0]}').replaceAll('\n', r'\n');
  final stamp = '${createdUtc.toIso8601String().substring(0, 19).replaceAll(RegExp('[-:]'), '')}Z';
  return [
    'BEGIN:VCALENDAR',
    'VERSION:2.0',
    'PRODID:-//Ly Son Go//VI',
    'BEGIN:VEVENT',
    // Mã theo ngày: thêm lại sau khi đổi tàu thì lịch có thể ghi đè nhắc cũ.
    'UID:lysongo-${d.outbound ? 'di' : 've'}-${isoDate(d.boatAt)}',
    'DTSTAMP:$stamp',
    'DTSTART:${_utc(d.portAt)}',
    'DTEND:${_utc(d.boatAt)}',
    'SUMMARY:${esc(_title(d))}',
    'LOCATION:${esc(_location(d))}',
    'DESCRIPTION:${esc(_details(d))}',
    for (final before in [60, 30]) ...[
      'BEGIN:VALARM',
      'ACTION:DISPLAY',
      'DESCRIPTION:${esc(_title(d))}',
      'TRIGGER:-PT${before}M',
      'END:VALARM',
    ],
    'END:VEVENT',
    'END:VCALENDAR',
    '',
  ].map(_fold).join('\r\n');
}

/// Chuẩn file lịch: mỗi dòng tối đa 75 byte, phần dư xuống dòng và lùi một dấu cách.
String _fold(String line) {
  final out = StringBuffer();
  var bytes = 0;
  for (final r in line.runes) {
    final size = r < 0x80 ? 1 : r < 0x800 ? 2 : r < 0x10000 ? 3 : 4;
    if (bytes + size > 73) {
      out.write('\r\n ');
      bytes = 1;
    }
    out.writeCharCode(r);
    bytes += size;
  }
  return out.toString();
}

Uri googleCalendarLink(Departure d) => Uri.https('calendar.google.com', '/calendar/render', {
      'action': 'TEMPLATE',
      'text': _title(d),
      'dates': '${_utc(d.portAt)}/${_utc(d.boatAt)}',
      'details': _details(d),
      'location': _location(d),
    });
