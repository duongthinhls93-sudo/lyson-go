import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

enum RouteProfile { driving, walking, cycling }

class RouteResult {
  final List<LatLng> path;
  final double distanceMeters;
  final double durationSeconds;
  final bool isOsrm;

  const RouteResult({
    required this.path,
    required this.distanceMeters,
    required this.durationSeconds,
    this.isOsrm = false,
  });
}

class OsrmRouter {
  static const _baseUrl = 'https://router.project-osrm.org';

  static String _profileStr(RouteProfile profile) {
    switch (profile) {
      case RouteProfile.driving:
        return 'driving';
      case RouteProfile.walking:
        return 'foot';
      case RouteProfile.cycling:
        return 'bike';
    }
  }

  static Future<RouteResult?> findRoute(
    LatLng from,
    LatLng to, {
    RouteProfile profile = RouteProfile.driving,
  }) async {
    final profileStr = _profileStr(profile);
    final coords = '${from.longitude},${from.latitude};${to.longitude},${to.latitude}';
    final url = '$_baseUrl/route/v1/$profileStr/$coords'
        '?overview=full&geometries=geojson&steps=false';

    try {
      final resp = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 8));

      if (resp.statusCode != 200) return null;

      final data = json.decode(resp.body) as Map<String, dynamic>;
      if (data['code'] != 'Ok') return null;

      final routes = data['routes'] as List;
      if (routes.isEmpty) return null;

      final route = routes[0] as Map<String, dynamic>;
      final geometry = route['geometry'] as Map<String, dynamic>;
      final coordinates = geometry['coordinates'] as List;

      final path = coordinates.map<LatLng>((coord) {
        final c = coord as List;
        return LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble());
      }).toList();

      return RouteResult(
        path: path,
        distanceMeters: (route['distance'] as num).toDouble(),
        durationSeconds: (route['duration'] as num).toDouble(),
        isOsrm: true,
      );
    } catch (e) {
      debugPrint('OSRM routing failed: $e');
      return null;
    }
  }

  static String formatDuration(double seconds) {
    final minutes = (seconds / 60).round();
    if (minutes < 1) return '< 1 phút';
    if (minutes < 60) return '$minutes phút';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return m > 0 ? '${h}h${m}p' : '$h giờ';
  }
}
