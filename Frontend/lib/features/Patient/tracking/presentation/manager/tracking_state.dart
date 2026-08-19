import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:medi_cloud_app/features/Patient/tracking/data/models/tracking_data_model.dart';

// ══════════════════════════════════════════════════════════════
// Tracking States
// ══════════════════════════════════════════════════════════════

@immutable
abstract class TrackingState {}

/// Initial state — before any data fetch
class TrackingInitial extends TrackingState {}

/// Loading spinner while fetching tracking data
class TrackingLoading extends TrackingState {}

/// Tracking data loaded — ready for animation.
///
/// The Cubit emits this ONCE. The View layer then takes over
/// and drives the ambulance animation via [AnimationController].
class TrackingLoaded extends TrackingState {
  /// Static data from the backend (patient, hospital, ambulance info).
  final TrackingDataModel data;

  /// Full driving-route polyline (hospital → patient).
  /// Used for drawing the route AND for position interpolation.
  final List<LatLng> routePoints;

  /// Total trip distance in km (from backend, or Haversine fallback).
  final double totalDistanceKm;

  /// Total trip duration in seconds (from backend ETA, or speed-based fallback).
  final double totalDurationSecs;

  TrackingLoaded({
    required this.data,
    required this.routePoints,
    required this.totalDistanceKm,
    required this.totalDurationSecs,
  });
}

/// The visit has ended or the patient has been discharged
class TrackingVisitClosed extends TrackingState {}

/// Error state
class TrackingError extends TrackingState {
  final String message;
  TrackingError(this.message);
}
