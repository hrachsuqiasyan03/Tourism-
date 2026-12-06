import 'package:latlong2/latlong.dart';

import 'api_client.dart';

class RouteResult {
  const RouteResult({
    required this.geometry,
    required this.distanceMeters,
    required this.durationSeconds,
  });

  final List<LatLng> geometry;
  final double distanceMeters;
  final double durationSeconds;
}

class RoutingService {
  RoutingService._();

  static Future<RouteResult> getArmeniaDrivingRoute(
    LatLng start,
    LatLng end,
  ) => getDrivingRoute([start, end]);

  static Future<RouteResult> getDrivingRoute(List<LatLng> waypoints) async {
    if (waypoints.length < 2 || waypoints.length > 25) {
      throw ArgumentError('Between 2 and 25 waypoints are required.');
    }
    final result = await ApiClient.instance.post('/routes', {
      'waypoints': waypoints
          .map((point) => {'lat': point.latitude, 'lng': point.longitude})
          .toList(),
    }) as Map<String, dynamic>;
    final rawGeometry = result['geometry'];
    final distance = result['distanceMeters'];
    final duration = result['durationSeconds'];
    if (rawGeometry is! List ||
        rawGeometry.length < 2 ||
        distance is! num ||
        duration is! num ||
        !distance.isFinite ||
        !duration.isFinite ||
        distance < 0 ||
        duration < 0) {
      throw const FormatException('The server returned an invalid route.');
    }
    final geometry = rawGeometry.map((point) {
      if (point is! Map ||
          point['lat'] is! num ||
          point['lng'] is! num ||
          !(point['lat'] as num).isFinite ||
          !(point['lng'] as num).isFinite) {
        throw const FormatException('The server returned invalid coordinates.');
      }
      return LatLng(
        (point['lat'] as num).toDouble(),
        (point['lng'] as num).toDouble(),
      );
    }).toList();
    return RouteResult(
      geometry: geometry,
      distanceMeters: distance.toDouble(),
      durationSeconds: duration.toDouble(),
    );
  }
}
