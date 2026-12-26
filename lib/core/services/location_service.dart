import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'language.dart';

class LocationService {
  /// Chờ GPS tối đa chừng này rồi báo không lấy được, để nút bấm không quay mãi.
  /// Phải tự đếm giờ: geolocator_web 4.1 đổi nhầm đơn vị của timeLimit, 30 giây thành hơn 8 giờ.
  static const patience = Duration(seconds: 30);

  /// Lần đầu còn phải chờ khách trả lời câu hỏi xin quyền.
  static const patienceAsking = Duration(seconds: 60);

  /// Câu báo chung khi không lấy được vị trí. Nêu đủ ba nguyên nhân, vì app không phân biệt chắc được.
  static String get problem => say('Chưa lấy được vị trí. Hãy bật định vị, cho phép app dùng vị trí và ra chỗ thoáng rồi thử lại.',
      'Could not get your location. Turn on location, allow the app to use it, move into the open and try again.');

  static Future<LatLng?> getCurrentPosition() async {
    final p = await getPosition();
    return p == null ? null : LatLng(p.latitude, p.longitude);
  }

  /// Vị trí nếu khách đã cho phép từ trước. Không hiện câu hỏi xin quyền.
  static Future<LatLng?> ifAllowed() async {
    final p = await positionIfAllowed();
    return p == null ? null : LatLng(p.latitude, p.longitude);
  }

  /// Như [ifAllowed], kèm sai số.
  static Future<Position?> positionIfAllowed() async {
    final permission = await Geolocator.checkPermission();
    final allowed = permission == LocationPermission.whileInUse || permission == LocationPermission.always;
    return allowed ? getPosition() : null;
  }

  /// Vị trí kèm sai số. Null nếu máy tắt định vị hoặc người dùng không cho phép.
  /// Chờ quá lâu thì ném [TimeoutException].
  static Future<Position?> getPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission().timeout(patienceAsking);
      if (permission == LocationPermission.denied) return null;
    }
    if (permission == LocationPermission.deniedForever) return null;

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        // Không có mạng hỗ trợ, GPS cần lâu hơn để bắt vệ tinh.
        timeLimit: patience,
      ),
    ).timeout(patience);
  }

  /// Vị trí mới mỗi khi khách đi được vài mét. Gọi sau khi [getPosition] đã được cho phép.
  static Stream<Position> watch() => Geolocator.getPositionStream(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 4),
      );
}
