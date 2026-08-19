import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import 'package:medi_cloud_app/features/Patient/tracking/data/models/tracking_data_model.dart';
import 'package:medi_cloud_app/features/Patient/tracking/data/repos/route_service.dart';
import 'package:medi_cloud_app/features/Patient/tracking/data/repos/tracking_repo.dart';
import 'package:medi_cloud_app/features/Patient/tracking/presentation/manager/tracking_state.dart';

/// Cubit that drives the public ambulance tracking page.
///
/// Architecture (v2 — Animation-driven):
///   1. `loadTracking()` → fetch initial data via Supabase RPC
///   2. If `is_active == false` → emit [TrackingVisitClosed]
///   3. If active → fetch the OSRM driving route (hospital → patient)
///   4. Emit ONE [TrackingLoaded] with the route + trip metrics
///   5. The **View layer** takes over — it owns the AnimationController
///      that drives 60fps smooth animation along the polyline.
///
/// This Cubit has ZERO timers. It is a pure data loader.
class TrackingCubit extends Cubit<TrackingState> {
  final TrackingRepo _repo;
  final String token;

  TrackingCubit(this._repo, {required this.token}) : super(TrackingInitial());

  /// Average ambulance speed for ETA fallback (km/h).
  static const double _avgSpeedKmh = 50.0;

  // ==========================================
  // PUBLIC API — Load everything in one shot
  // ==========================================

  Future<void> loadTracking() async {
    emit(TrackingLoading());
    try {
      final data = await _repo.getInitialData(token);

      if (!data.isActive) {
        emit(TrackingVisitClosed());
        return;
      }

      await _fetchRouteAndEmit(data);
    } catch (e) {
      emit(TrackingError(_cleanError(e.toString())));
    }
  }

  // ==========================================
  // ROUTE FETCHING + SINGLE EMIT
  // ==========================================

  Future<void> _fetchRouteAndEmit(TrackingDataModel data) async {
    final amb = data.ambulance;

    debugPrint(
      '🚑 [TrackingCubit] Coordinates from RPC:\n'
      '   hospital:  lat=${amb.hospitalLat}, lng=${amb.hospitalLng}\n'
      '   patient:   lat=${amb.patientLat}, lng=${amb.patientLng}',
    );

    final hospitalPos = LatLng(amb.hospitalLat, amb.hospitalLng);
    final patientPos = LatLng(amb.patientLat, amb.patientLng);

    // ── Backend = Source of Truth for metrics ──────────
    final backendDistKm = amb.distanceRemainingKm;
    final backendEtaMin = amb.etaMinutes;

    debugPrint(
      '🚑 [TrackingCubit] Backend metrics: '
      'distance=${backendDistKm.toStringAsFixed(2)} km, '
      'eta=$backendEtaMin min',
    );

    // ── Haversine as sanity fallback ──────────────────
    final haversineKm = _haversineKm(hospitalPos, patientPos);

    // ── Fetch OSRM route ─────────────────────────────
    List<LatLng> routePoints;
    try {
      final routeResult = await RouteService.fetchRoute(hospitalPos, patientPos);

      // Reject if OSRM distance is wildly off (> 5× Haversine)
      if (haversineKm > 0 && routeResult.distanceKm > haversineKm * 5) {
        debugPrint(
          '🚑 [TrackingCubit] ⚠️ OSRM distance '
          '(${routeResult.distanceKm.toStringAsFixed(1)} km) exceeds '
          '5× Haversine — using straight-line fallback',
        );
        routePoints = _buildDensePolyline(hospitalPos, patientPos);
      } else {
        routePoints = routeResult.points;
      }
    } catch (e) {
      debugPrint('🚑 [TrackingCubit] Route fetch failed: $e — straight-line fallback');
      routePoints = _buildDensePolyline(hospitalPos, patientPos);
    }

    // Guard: degenerate routes
    if (routePoints.length < 2) {
      routePoints = _buildDensePolyline(hospitalPos, patientPos);
    }

    // ── Compute trip totals ──────────────────────────
    final totalDistKm = backendDistKm > 0
        ? backendDistKm
        : (haversineKm > 0 ? haversineKm : 1.0);

    final totalDurationSecs = backendEtaMin > 0
        ? backendEtaMin * 60.0
        : (totalDistKm / _avgSpeedKmh) * 3600.0;

    debugPrint(
      '🚑 [TrackingCubit] ✅ Route ready: '
      '${routePoints.length} pts, '
      '${totalDistKm.toStringAsFixed(1)} km, '
      '${(totalDurationSecs / 60).toStringAsFixed(0)} min',
    );

    if (isClosed) return;

    // ── Single emission — View takes over from here ──
    emit(TrackingLoaded(
      data: data,
      routePoints: routePoints,
      totalDistanceKm: totalDistKm,
      totalDurationSecs: totalDurationSecs,
    ));
  }

  // ==========================================
  // HELPERS
  // ==========================================

  /// Builds a dense straight-line polyline with 200 interpolated points.
  /// More points = smoother animation even on the fallback path.
  List<LatLng> _buildDensePolyline(LatLng origin, LatLng destination) {
    const steps = 200;
    return List.generate(steps + 1, (i) {
      final t = i / steps;
      return LatLng(
        origin.latitude + (destination.latitude - origin.latitude) * t,
        origin.longitude + (destination.longitude - origin.longitude) * t,
      );
    });
  }

  /// Haversine distance in kilometres.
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

  String _cleanError(String error) {
    return error
        .replaceAll('Exception: ', '')
        .replaceAll('Exception:', '')
        .trim();
  }
}
