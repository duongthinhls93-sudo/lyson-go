import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class LocationService {
  static Future<LatLng?> getCurrentPosition() async {
    final p = await getPosition();
    return p == null ? null : LatLng(p.latitude, p.longitude);
  }

  /// Vị trí nếu khách đã cho phép từ trước. Không hiện câu hỏi xin quyền.
  static Future<LatLng?> ifAllowed() async {
    final permission = await Geolocator.checkPermission();
    final allowed = permission == LocationPermission.whileInUse || permission == LocationPermission.always;
    return allowed ? getCurrentPosition() : null;
  }

  /// Vị trí kèm sai số. Null nếu máy tắt định vị hoặc người dùng không cho phép.
  static Future<Position?> getPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return null;
    }
    if (permission == LocationPermission.deniedForever) return null;

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        // Không có mạng hỗ trợ, GPS cần lâu hơn để bắt vệ tinh.
        timeLimit: Duration(seconds: 30),
      ),
    );
  }

  /// Vị trí mới mỗi khi khách đi được vài mét. Gọi sau khi [getPosition] đã được cho phép.
  static Stream<Position> watch() => Geolocator.getPositionStream(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 4),
      );
}
