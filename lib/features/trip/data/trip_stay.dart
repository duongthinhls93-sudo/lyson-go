import 'dart:math' as math;
import '../../../core/services/language.dart';
import '../../../core/utils/sun_times.dart';
import '../../booking/data/places.dart';
import '../../booking/data/sample_places.dart';
import 'trip_fit.dart';
import 'trip_plan.dart';

/// Giờ nhận phòng tạm tính khi nơi ở chưa ghi giờ, hoặc khách chưa chọn nơi ở.
const usualCheckIn = 14 * 60;

/// Nhận phòng, cất đồ.
const checkInMinutes = 30;

/// Ra bến, chờ và đi ca nô giữa Đảo Lớn và Đảo Bé. Riêng đoạn trên biển khoảng 30 phút.
const boatMinutes = 45;

/// App chưa có giờ chạy ca nô. Chỉ xếp chặng ca nô bắt đầu trong khoảng này, và luôn nhắc khách
/// hỏi lại ở bến. Có giờ thật thì sửa ở đây.
const firstBoat = 7 * 60, lastBoat = 15 * 60;

/// Giá ca nô đi lẻ, một người một lượt, ví dụ "50.000đ". Để trống khi chưa hỏi được: app ghi "Chưa tính".
const boatFare = '';

/// Giờ nhận phòng đọc từ "Nhận phòng từ 14:00", "14h", "24/24". Null nếu không đọc được.
int? checkInMinute(String hours) {
  final s = hours.toLowerCase().trim();
  if (RegExp(r'24\s*/\s*(24|7)').hasMatch(s)) return 0;
  const time = r'(\d{1,2})\s*(?:(?:giờ|[:hg])\s*(\d{2})?)?';
  final m = RegExp('nhận phòng\\D{0,15}$time').firstMatch(s) ?? (s.contains('trả phòng') ? null : RegExp(time).firstMatch(s));
  if (m == null) return null;
  var hour = int.parse(m[1]!);
  if (hour < 12 && s.substring(m.end).trimLeft().startsWith('chiều')) hour += 12;
  final minute = int.parse(m[2] ?? '0');
  return hour < 6 || hour > 23 || minute > 59 ? null : hour * 60 + minute;
}

/// Giờ nhận phòng ở các nơi khách đã chọn trên một đảo. Chọn nhiều nơi thì lấy giờ muộn nhất.
/// [known] sai khi phải tạm tính.
({int at, bool known}) checkInOf(TripPlan p, {required bool small}) {
  final times = [for (final s in staysOn(p, small: small)) checkInMinute(s.hours)];
  return times.isEmpty || times.contains(null)
      ? (at: [usualCheckIn, ...times.nonNulls].reduce(math.max), known: false)
      : (at: times.nonNulls.reduce(math.max), known: true);
}

/// Chỗ ở khách đã chọn trên Đảo Bé hoặc Đảo Lớn.
List<Place> staysOn(TripPlan p, {required bool small}) =>
    pickedPlaces(p.places, 'stay').where((s) => placeOnSmallIsland(s) == small).toList();

/// Quán ăn, tour khách đã chọn trên Đảo Bé: không ngủ lại thì vẫn phải đi ca nô sang.
List<Place> visitsOnSmallIsland(TripPlan p) =>
    pickedPlaces(p.places).where((x) => x.category != 'stay' && placeOnSmallIsland(x)).toList();

/// Tới đảo đủ sớm để còn ca nô sang Đảo Bé. Chưa chọn tàu thì coi là kịp.
bool boatOutFits(TripPlan p) => switch (minutesOf(p.out?.arrive ?? '')) {
      null => true,
      final at => at + settleMinutes <= lastBoat,
    };

/// Tàu về đủ muộn để đi ca nô từ Đảo Bé về trong sáng hôm đó.
bool boatBackFits(TripPlan p) => switch (minutesOf(p.back?.depart ?? '')) {
      null => true,
      final at => at - portMinutes - boatMinutes >= firstBoat,
    };

/// Mỗi đêm của chuyến đi có ngủ ở Đảo Bé không, theo chỗ ở khách đã chọn.
/// Chọn chỗ ở trên cả hai đảo thì tính một đêm ở Đảo Bé, ưu tiên đêm cuối ngủ Đảo Lớn để kịp tàu về.
List<bool> nightsOnSmallIsland(TripPlan p) {
  final n = p.nights;
  if (n == 0) return const [];
  final some = staysOn(p, small: true).isNotEmpty, main = staysOn(p, small: false).isNotEmpty;
  if (!some || !main) return List.filled(n, some);
  final night = n >= 3
      ? n - 2
      : n == 2 && boatOutFits(p)
          ? 0
          : n == 2 && boatBackFits(p)
              ? 1
              : -1;
  return [for (var i = 0; i < n; i++) i == night];
}

/// Số chặng ca nô trong ngày thứ [day] (tính từ 0): sang Đảo Bé hoặc về Đảo Lớn để ngủ, để ra tàu.
int boatsOn(List<bool> nights, int day) {
  bool at(int i) => i >= 0 && i < nights.length && nights[i];
  return at(day - 1) == at(day) ? 0 : 1;
}

/// Khách chọn chỗ ở trên cả hai đảo: nói rõ lịch đang tính ngủ ở đâu.
String? bothIslandsNote(TripPlan p) {
  if (p.nights == 0 || staysOn(p, small: true).isEmpty || staysOn(p, small: false).isEmpty) return null;
  final night = nightsOnSmallIsland(p).indexOf(true) + 1;
  return night == 0
      ? say('Bạn chọn chỗ ở trên cả hai đảo. Lịch đang tính ngủ ở Đảo Lớn, nên bỏ bớt một nơi cho đúng ý bạn.',
          'You chose places to stay on both islands. The plan has you sleeping on the main island, so remove one to match what you want.')
      : say('Bạn chọn chỗ ở trên cả hai đảo. Lịch đang tính đêm thứ $night ngủ ở Đảo Bé, các đêm khác ở Đảo Lớn.',
          'You chose places to stay on both islands. The plan has night $night on Đảo Bé and the other nights on the main island.');
}
