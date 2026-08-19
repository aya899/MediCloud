import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

/// Fetched route data from OSRM.
class RouteResult {
  /// Ordered list of points forming the driving route.
  final List<LatLng> points;

  /// Total distance of the route in kilometres.
  final double distanceKm;

  /// Total estimated duration of the route in seconds.
  final double durationSeconds;

  const RouteResult({
    required this.points,
    required this.distanceKm,
    required this.durationSeconds,
  });
}

/// Lightweight service that fetches a driving route from the OSRM
/// public demo server and decodes the polyline geometry.
///
/// No API key required — ideal for presentation demos.
class RouteService {
  RouteService._();

  /// Maximum plausible ambulance driving distance (km).
  /// Any route exceeding this is rejected as garbage from OSRM.
  static const double _maxPlausibleDistanceKm = 500.0;

  // ──────────────────────────────────────────────────────────
  // PUBLIC API
  // ──────────────────────────────────────────────────────────

  /// Fetches the driving route between [origin] and [destination].
  ///
  /// Returns a [RouteResult] containing the decoded polyline, total
  /// distance (km), and estimated duration (seconds).
  static Future<RouteResult> fetchRoute(
    LatLng origin,
    LatLng destination,
  ) async {
    debugPrint(
      '🗺️ [RouteService] Input coords:\n'
      '   origin:      lat=${origin.latitude}, lng=${origin.longitude}\n'
      '   destination:  lat=${destination.latitude}, lng=${destination.longitude}',
    );

    // ── Validate coordinates ──────────────────────────────
    if (!_isValidCoordinate(origin) || !_isValidCoordinate(destination)) {
      debugPrint('🗺️ [RouteService] ⚠️ Invalid coordinates detected — using fallback');
      return _straightLineFallback(origin, destination);
    }

    // OSRM strictly expects: /route/v1/driving/lng,lat;lng,lat
    final url = Uri.parse(
      'https://router.project-osrm.org/route/v1/driving/'
      '${origin.longitude},${origin.latitude};'
      '${destination.longitude},${destination.latitude}'
      '?overview=full&geometries=geojson',
    );

    debugPrint('🗺️ [RouteService] Fetching route: $url');

    try {
      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode != 200) {
        throw Exception('OSRM returned status ${response.statusCode}');
      }

      final json = jsonDecode(response.body) as Map<String, dynamic>;

      // Check OSRM status code (e.g. "Ok", "NoRoute", etc.)
      final code = json['code'] as String?;
      if (code != 'Ok') {
        throw Exception('OSRM response code: $code');
      }

      final routes = json['routes'] as List<dynamic>?;

      if (routes == null || routes.isEmpty) {
        throw Exception('No routes found in OSRM response');
      }

      final route = routes.first as Map<String, dynamic>;
      final distanceMetres = (route['distance'] as num).toDouble();
      final durationSecs = (route['duration'] as num).toDouble();

      // GeoJSON geometry: { "type": "LineString", "coordinates": [[lng, lat], ...] }
      final geometry = route['geometry'] as Map<String, dynamic>;
      final coordinates = geometry['coordinates'] as List<dynamic>;

      final points = coordinates.map<LatLng>((coord) {
        final c = coord as List<dynamic>;
        // GeoJSON is [longitude, latitude] — LatLng constructor takes (latitude, longitude)
        return LatLng(
          (c[1] as num).toDouble(),
          (c[0] as num).toDouble(),
        );
      }).toList();

      debugPrint(
        '🗺️ [RouteService] GeoJSON decoded: '
        '${points.length} points, '
        'first=(${points.first.latitude}, ${points.first.longitude}), '
        'last=(${points.last.latitude}, ${points.last.longitude})',
      );

      // Sanity-check the OSRM distance
      final distanceKm = distanceMetres / 1000.0;
      if (distanceKm > _maxPlausibleDistanceKm || distanceKm.isNaN || distanceKm.isInfinite) {
        debugPrint(
          '🗺️ [RouteService] ⚠️ OSRM returned implausible distance: '
          '${distanceKm.toStringAsFixed(1)} km — using fallback',
        );
        return _straightLineFallback(origin, destination);
      }

      debugPrint(
        '🗺️ [RouteService] Route decoded: '
        '${points.length} points, '
        '${distanceKm.toStringAsFixed(1)} km, '
        '${(durationSecs / 60).toStringAsFixed(0)} min',
      );

      return RouteResult(
        points: points,
        distanceKm: distanceKm,
        durationSeconds: durationSecs,
      );
    } catch (e) {
      debugPrint('🗺️ [RouteService] ❌ Error: $e');
      // Fallback: return a straight-line route so the demo still works
      return _straightLineFallback(origin, destination);
    }
  }

  // ──────────────────────────────────────────────────────────
  // FALLBACK — straight line with interpolated points
  // ──────────────────────────────────────────────────────────

  static RouteResult _straightLineFallback(LatLng origin, LatLng destination) {
    debugPrint(
      '🗺️ [RouteService] Using straight-line fallback\n'
      '   origin:      lat=${origin.latitude}, lng=${origin.longitude}\n'
      '   destination:  lat=${destination.latitude}, lng=${destination.longitude}',
    );
    const steps = 60;
    final points = <LatLng>[];
    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      points.add(LatLng(
        origin.latitude + (destination.latitude - origin.latitude) * t,
        origin.longitude + (destination.longitude - origin.longitude) * t,
      ));
    }
    final distKm = _haversineKm(origin, destination);

    // Clamp to a reasonable max (Haversine should never exceed ~20,015 km)
    final clampedDist = distKm.clamp(0.0, _maxPlausibleDistanceKm);
    debugPrint('🗺️ [RouteService] Fallback distance: ${clampedDist.toStringAsFixed(1)} km');

    return RouteResult(
      points: points,
      distanceKm: clampedDist,
      durationSeconds: (clampedDist / 50) * 3600, // assume 50km/h
    );
  }

  /// Simple Haversine distance in kilometres.
  static double _haversineKm(LatLng a, LatLng b) {
    const R = 6371.0;
    final dLat = _deg2rad(b.latitude - a.latitude);
    final dLng = _deg2rad(b.longitude - a.longitude);
    final x = sin(dLat / 2) * sin(dLat / 2) +
        cos(_deg2rad(a.latitude)) *
            cos(_deg2rad(b.latitude)) *
            sin(dLng / 2) *
            sin(dLng / 2);
    return R * 2 * atan2(sqrt(x), sqrt(1 - x));
  }

  static double _deg2rad(double deg) => deg * (pi / 180);

  /// Returns `true` if the coordinate is within valid lat/lng ranges
  /// and is not at the null-island (0, 0) default.
  static bool _isValidCoordinate(LatLng coord) {
    if (coord.latitude == 0.0 && coord.longitude == 0.0) return false;
    if (coord.latitude.isNaN || coord.longitude.isNaN) return false;
    if (coord.latitude.isInfinite || coord.longitude.isInfinite) return false;
    if (coord.latitude.abs() > 90 || coord.longitude.abs() > 180) return false;
    return true;
  }
}
