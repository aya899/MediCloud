import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/tracking/data/models/tracking_data_model.dart';
import 'package:medi_cloud_app/features/Patient/tracking/presentation/manager/tracking_cubit.dart';
import 'package:medi_cloud_app/features/Patient/tracking/presentation/manager/tracking_state.dart';

class TrackingView extends StatelessWidget {
  final String token;
  const TrackingView({super.key, required this.token});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      body: BlocBuilder<TrackingCubit, TrackingState>(
        builder: (context, state) {
          if (state is TrackingLoading || state is TrackingInitial) {
            return const _LoadingScreen();
          }
          if (state is TrackingVisitClosed) return const _VisitClosedScreen();
          if (state is TrackingError) {
            return _ErrorScreen(
              message: state.message,
              onRetry: () => context.read<TrackingCubit>().loadTracking(),
            );
          }
          if (state is TrackingLoaded) {
            return _TrackingBody(
              data: state.data,
              routePoints: state.routePoints,
              totalDistanceKm: state.totalDistanceKm,
              totalDurationSecs: state.totalDurationSecs,
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// LOADING
// ══════════════════════════════════════════════════════════════
class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: kPrimaryColor),
          const SizedBox(height: 24),
          Text('Loading tracking data...', style: Styles.textStyle16.copyWith(color: kGreyColor)),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// VISIT CLOSED
// ══════════════════════════════════════════════════════════════
class _VisitClosedScreen extends StatelessWidget {
  const _VisitClosedScreen();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100, height: 100,
              decoration: BoxDecoration(
                color: kPrimaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(50),
              ),
              child: const Icon(Icons.check_circle_outline_rounded, size: 56, color: kPrimaryColor),
            ),
            const SizedBox(height: 32),
            Text('Visit Ended', style: Styles.textStyle24Bold.copyWith(color: kShadePrimaryColor)),
            const SizedBox(height: 12),
            Text(
              'This visit has ended or the patient has been discharged.',
              style: Styles.textStyle16.copyWith(color: kGreyColor, height: 1.5),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// ERROR
// ══════════════════════════════════════════════════════════════
class _ErrorScreen extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorScreen({required this.message, required this.onRetry});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off_rounded, size: 64, color: kGreyColor.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            Text(message, style: Styles.textStyle14.copyWith(color: kGreyColor), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(backgroundColor: kPrimaryColor),
              child: const Text('Retry', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// MAIN TRACKING BODY — AnimationController-driven
// ══════════════════════════════════════════════════════════════
class _TrackingBody extends StatefulWidget {
  final TrackingDataModel data;
  final List<LatLng> routePoints;
  final double totalDistanceKm;
  final double totalDurationSecs;

  const _TrackingBody({
    required this.data,
    required this.routePoints,
    required this.totalDistanceKm,
    required this.totalDurationSecs,
  });

  @override
  State<_TrackingBody> createState() => _TrackingBodyState();
}

class _TrackingBodyState extends State<_TrackingBody> with SingleTickerProviderStateMixin {
  late final MapController _mapController;
  late final AnimationController _anim;
  bool _initialFitDone = false;

  // Pre-computed cumulative segment distances for fast interpolation
  late List<double> _cumulativeDistances;
  late double _totalPolylineLength;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _precomputeDistances();

    // Clamp duration: min 15s (for very short trips), max 120s
    final durationSecs = widget.totalDurationSecs.clamp(15.0, 120.0);

    _anim = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: (durationSecs * 1000).round()),
    );

    // Start animation after first frame so the map is ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _anim.forward();
    });
  }

  void _precomputeDistances() {
    final pts = widget.routePoints;
    _cumulativeDistances = [0.0];
    for (int i = 1; i < pts.length; i++) {
      _cumulativeDistances.add(
        _cumulativeDistances.last + _haversineM(pts[i - 1], pts[i]),
      );
    }
    _totalPolylineLength = _cumulativeDistances.last;
    if (_totalPolylineLength == 0) _totalPolylineLength = 1.0;
  }

  /// Interpolate position along polyline at fraction t ∈ [0, 1].
  LatLng _interpolatePosition(double t) {
    final targetDist = t * _totalPolylineLength;
    final pts = widget.routePoints;

    // Binary search for the segment containing targetDist
    int lo = 0, hi = _cumulativeDistances.length - 1;
    while (lo < hi - 1) {
      final mid = (lo + hi) ~/ 2;
      if (_cumulativeDistances[mid] <= targetDist) {
        lo = mid;
      } else {
        hi = mid;
      }
    }

    final segStart = _cumulativeDistances[lo];
    final segEnd = _cumulativeDistances[hi];
    final segLen = segEnd - segStart;
    final segT = segLen > 0 ? ((targetDist - segStart) / segLen).clamp(0.0, 1.0) : 0.0;

    final a = pts[lo];
    final b = pts[hi.clamp(0, pts.length - 1)];
    return LatLng(
      a.latitude + (b.latitude - a.latitude) * segT,
      a.longitude + (b.longitude - a.longitude) * segT,
    );
  }

  /// Get the index of the last fully-passed waypoint at fraction t.
  int _currentSegmentIndex(double t) {
    final targetDist = t * _totalPolylineLength;
    for (int i = _cumulativeDistances.length - 1; i >= 0; i--) {
      if (_cumulativeDistances[i] <= targetDist) return i;
    }
    return 0;
  }

  /// Compute bearing in radians from point a to point b.
  double _bearing(LatLng a, LatLng b) {
    final dLng = _deg2rad(b.longitude - a.longitude);
    final lat1 = _deg2rad(a.latitude);
    final lat2 = _deg2rad(b.latitude);
    final y = sin(dLng) * cos(lat2);
    final x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLng);
    return atan2(y, x);
  }

  bool _isValidLatLng(LatLng c) {
    if (c.latitude == 0.0 && c.longitude == 0.0) return false;
    if (c.latitude.isNaN || c.longitude.isNaN) return false;
    if (c.latitude.abs() > 90 || c.longitude.abs() > 180) return false;
    return true;
  }

  void _initialFit() {
    if (_initialFitDone) return;
    _initialFitDone = true;
    final amb = widget.data.ambulance;
    final points = [
      LatLng(amb.hospitalLat, amb.hospitalLng),
      LatLng(amb.patientLat, amb.patientLng),
    ].where(_isValidLatLng).toList();

    if (widget.routePoints.isNotEmpty) {
      final rp = widget.routePoints;
      points.addAll([rp.first, rp[rp.length ~/ 2], rp.last].where(_isValidLatLng));
    }
    if (points.length < 2) return;
    try {
      _mapController.fitCamera(CameraFit.coordinates(
        coordinates: points,
        padding: const EdgeInsets.fromLTRB(60, 100, 60, 280),
      ));
    } catch (_) {}
  }

  /// Auto-frame: fit ambulance + patient in view.
  void _autoFrame(LatLng ambulancePos) {
    final amb = widget.data.ambulance;
    final patientPos = LatLng(amb.patientLat, amb.patientLng);
    if (!_isValidLatLng(ambulancePos) || !_isValidLatLng(patientPos)) return;
    try {
      _mapController.fitCamera(CameraFit.coordinates(
        coordinates: [ambulancePos, patientPos],
        padding: const EdgeInsets.fromLTRB(80, 120, 80, 300),
      ));
    } catch (_) {}
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final amb = widget.data.ambulance;
    final patientPos = LatLng(amb.patientLat, amb.patientLng);
    final hospitalPos = LatLng(amb.hospitalLat, amb.hospitalLng);

    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) {
        final t = _anim.value; // 0.0 → 1.0
        final arrived = t >= 1.0;

        // ── Interpolate ambulance position ──
        final ambulancePos = _interpolatePosition(t);

        // ── Bearing for rotation ──
        final lookAheadT = (t + 0.01).clamp(0.0, 1.0);
        final nextPos = _interpolatePosition(lookAheadT);
        final bearingRad = _bearing(ambulancePos, nextPos);

        // ── Derive metrics ──
        final remainingKm = widget.totalDistanceKm * (1.0 - t);
        final remainingMin = ((widget.totalDurationSecs * (1.0 - t)) / 60.0).ceil();
        final etaMin = arrived ? 0 : max(1, remainingMin);
        final phase = arrived ? 'arrived_at_patient' : 'en_route_to_patient';

        // ── Split polyline into traveled / remaining ──
        final segIdx = _currentSegmentIndex(t);
        final traveledPts = widget.routePoints.sublist(0, segIdx + 1)..add(ambulancePos);
        final remainingPts = [ambulancePos, ...widget.routePoints.sublist(segIdx + 1)];

        // ── Auto-frame camera every ~2% of progress ──
        // We use a post-frame callback to avoid calling during build
        if (!arrived && (t * 100).round() % 5 == 0) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _autoFrame(ambulancePos);
          });
        }

        return Stack(
          children: [
            // ═══ MAP ═══
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: hospitalPos,
                initialZoom: 14,
                onMapReady: _initialFit,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.medicloud.app',
                ),
                // Traveled (faded)
                if (traveledPts.length >= 2)
                  PolylineLayer(polylines: [
                    Polyline(points: traveledPts, strokeWidth: 5, color: kPrimaryColor.withValues(alpha: 0.3)),
                  ]),
                // Remaining (solid)
                if (remainingPts.length >= 2)
                  PolylineLayer(polylines: [
                    Polyline(points: remainingPts, strokeWidth: 5, color: kPrimaryColor),
                  ]),
                // Markers
                MarkerLayer(markers: [
                  Marker(
                    point: patientPos, width: 44, height: 44,
                    child: const _MapMarker(icon: Icons.person_pin_circle_rounded, color: Color(0xFFE53935), label: 'Patient'),
                  ),
                  Marker(
                    point: hospitalPos, width: 44, height: 44,
                    child: const _MapMarker(icon: Icons.local_hospital_rounded, color: Color(0xFF1E88E5), label: 'Hospital'),
                  ),
                  Marker(
                    point: ambulancePos, width: 56, height: 56,
                    child: Transform.rotate(
                      angle: bearingRad,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(color: kPrimaryColor.withValues(alpha: 0.45), blurRadius: 14, spreadRadius: 3),
                          ],
                        ),
                        child: const Center(child: Text('🚑', style: TextStyle(fontSize: 30))),
                      ),
                    ),
                  ),
                ]),
              ],
            ),

            // ═══ TOP BAR ═══
            Positioned(
              top: 0, left: 0, right: 0,
              child: IgnorePointer(
                child: Container(
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 8,
                    left: 20, right: 20, bottom: 12,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter, end: Alignment.bottomCenter,
                      colors: [Colors.white, Colors.white.withValues(alpha: 0.0)],
                    ),
                  ),
                  child: Row(children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: kPrimaryColor, borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.local_hospital_rounded, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Text('MediCloud Tracking', style: Styles.textStyle18Bold.copyWith(color: kShadePrimaryColor)),
                  ]),
                ),
              ),
            ),

            // ═══ BOTTOM PANEL ═══
            Positioned(
              bottom: 0, left: 0, right: 0,
              child: _BottomInfoPanel(
                data: widget.data,
                etaMinutes: etaMin,
                distanceKm: remainingKm,
                phase: phase,
              ),
            ),
          ],
        );
      },
    );
  }

  static double _haversineM(LatLng a, LatLng b) {
    const R = 6371000.0;
    final dLat = _deg2rad(b.latitude - a.latitude);
    final dLng = _deg2rad(b.longitude - a.longitude);
    final x = sin(dLat / 2) * sin(dLat / 2) +
        cos(_deg2rad(a.latitude)) * cos(_deg2rad(b.latitude)) *
            sin(dLng / 2) * sin(dLng / 2);
    return R * 2 * atan2(sqrt(x), sqrt(1 - x));
  }

  static double _deg2rad(double deg) => deg * (pi / 180);
}

// ══════════════════════════════════════════════════════════════
// MAP MARKER
// ══════════════════════════════════════════════════════════════
class _MapMarker extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  const _MapMarker({required this.icon, required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 8, spreadRadius: 1)],
        ),
        child: Center(child: Icon(icon, color: color, size: 28)),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// BOTTOM INFO PANEL
// ══════════════════════════════════════════════════════════════
class _BottomInfoPanel extends StatelessWidget {
  final TrackingDataModel data;
  final int etaMinutes;
  final double distanceKm;
  final String phase;
  const _BottomInfoPanel({required this.data, required this.etaMinutes, required this.distanceKm, required this.phase});

  @override
  Widget build(BuildContext context) {
    final phaseLabel = _phaseToLabel(phase);
    final phaseColor = _phaseToColor(phase);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 20, offset: const Offset(0, -4))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(width: 40, height: 4, decoration: BoxDecoration(color: kGreyColor.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          // ETA Hero
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(children: [
              Container(
                width: 64, height: 64,
                decoration: BoxDecoration(color: kPrimaryColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(32)),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('$etaMinutes', style: Styles.textStyle24Bold.copyWith(color: kPrimaryColor, height: 1)),
                    Text('min', style: Styles.textStyle12.copyWith(color: kPrimaryColor)),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    etaMinutes <= 1 ? 'Arriving now' : 'Arriving in $etaMinutes mins',
                    style: Styles.textStyle20Bold.copyWith(color: kShadePrimaryColor),
                  ),
                  const SizedBox(height: 4),
                  Text('${distanceKm.toStringAsFixed(1)} km remaining', style: Styles.textStyle14.copyWith(color: kGreyColor)),
                ],
              )),
            ]),
          ),
          const SizedBox(height: 16),
          // Phase Badge
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              decoration: BoxDecoration(color: phaseColor.withValues(alpha: 0.1), borderRadius: AppDecorations.borderRadius12),
              child: Row(children: [
                Icon(_phaseToIcon(phase), color: phaseColor, size: 20),
                const SizedBox(width: 10),
                Text(phaseLabel, style: Styles.textStyle14Bold.copyWith(color: phaseColor)),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          Divider(height: 1, thickness: 1, color: kGreyColor.withValues(alpha: 0.1)),
          const SizedBox(height: 16),
          // Patient & Hospital
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(children: [
              Expanded(child: _InfoTile(icon: Icons.person_rounded, iconColor: const Color(0xFFE53935), title: 'Patient', subtitle: data.patientFirstName)),
              const SizedBox(width: 16),
              Expanded(child: _InfoTile(icon: Icons.local_hospital_rounded, iconColor: const Color(0xFF1E88E5), title: 'Hospital', subtitle: data.hospital.name)),
            ]),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 20),
        ],
      ),
    );
  }

  String _phaseToLabel(String p) {
    switch (p) {
      case 'dispatched': return 'Ambulance dispatched';
      case 'en_route_to_patient': return 'Ambulance is heading to patient';
      case 'arrived_at_patient': return 'Ambulance arrived at patient';
      case 'transporting': return 'Patient is being transported';
      case 'en_route_to_hospital': return 'Patient on the way to hospital';
      case 'arrived_at_hospital': return 'Arrived at hospital';
      case 'completed': return 'Trip completed';
      default: return p.replaceAll('_', ' ');
    }
  }

  Color _phaseToColor(String p) {
    switch (p) {
      case 'dispatched': return const Color(0xFF5C6BC0);
      case 'en_route_to_patient': return const Color(0xFFF57C00);
      case 'arrived_at_patient': return const Color(0xFF43A047);
      case 'transporting': return const Color(0xFFF57C00);
      case 'en_route_to_hospital': return kPrimaryColor;
      case 'arrived_at_hospital': return const Color(0xFF43A047);
      case 'completed': return const Color(0xFF43A047);
      default: return kGreyColor;
    }
  }

  IconData _phaseToIcon(String p) {
    switch (p) {
      case 'dispatched': return Icons.notification_important_rounded;
      case 'en_route_to_patient': return Icons.directions_car_rounded;
      case 'arrived_at_patient': return Icons.place_rounded;
      case 'transporting': return Icons.local_shipping_rounded;
      case 'en_route_to_hospital': return Icons.local_shipping_rounded;
      case 'arrived_at_hospital': return Icons.check_circle_rounded;
      case 'completed': return Icons.verified_rounded;
      default: return Icons.info_outline_rounded;
    }
  }
}

// ══════════════════════════════════════════════════════════════
// INFO TILE
// ══════════════════════════════════════════════════════════════
class _InfoTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  const _InfoTile({required this.icon, required this.iconColor, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: kBackgroundColor, borderRadius: AppDecorations.borderRadius12),
      child: Row(children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(color: iconColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(18)),
          child: Icon(icon, color: iconColor, size: 18),
        ),
        const SizedBox(width: 10),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Styles.textStyle12.copyWith(color: kGreyColor)),
            const SizedBox(height: 2),
            Text(subtitle, style: Styles.textStyle14Bold.copyWith(color: kShadePrimaryColor), maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        )),
      ]),
    );
  }
}
