import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

/// Fetches the patient's GPS coordinates.
/// Runs ONLY as a reaction to the doctor's ER dispatch request —
/// this is NOT a patient-initiated alert. Never throws; returns
/// (null, null) on any failure so the emergency flow is never blocked.
class EmergencyLocationService {
  Future<({double? lat, double? lng})> fetchLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return Future.error('Location services are disabled.');
      }

      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
        if (perm == LocationPermission.denied) {
          return Future.error('Location permissions are denied.');
        }
      }

      if (perm == LocationPermission.deniedForever) {
        return Future.error('Location permissions are permanently denied. Please enable them in app settings.');
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12), // cold GPS / emulator needs more time
        ),
      );
      return (lat: pos.latitude, lng: pos.longitude);
    } catch (e) {
      debugPrint('📍 [EmergencyLocation] fetch failed: $e');
      return (lat: null, lng: null);
    }
  }
}
