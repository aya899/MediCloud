import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Emergency%20Tracking/data/emergency_location_service.dart';

abstract class PatientEmergencyTrackingState {}

class PatientEmergencyTrackingInitial extends PatientEmergencyTrackingState {}

class LocationConsentRequired extends PatientEmergencyTrackingState {}

class SubmittingLocation extends PatientEmergencyTrackingState {}

class AmbulanceEnRoute extends PatientEmergencyTrackingState {
  final String eta;
  final String transportId;
  final String? trackingToken;
  AmbulanceEnRoute({required this.eta, required this.transportId, this.trackingToken});
}

class DispatchFailed extends PatientEmergencyTrackingState {
  final String message;
  DispatchFailed(this.message);
}

class PatientEmergencyTrackingCubit extends Cubit<PatientEmergencyTrackingState> {
  final EmergencyLocationService _locationService;

  PatientEmergencyTrackingCubit({EmergencyLocationService? locationService}) 
      : _locationService = locationService ?? EmergencyLocationService(),
        super(PatientEmergencyTrackingInitial()) {
    _initSubscription();
    checkPendingVisit();
  }

  final _supabase = Supabase.instance.client;
  RealtimeChannel? _trackingChannel;
  bool _dispatchHandled = false;

  Future<void> checkPendingVisit() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;
    try {
      final row = await _supabase
          .from('hospital_visits')
          .select('visit_id, status, eta_minutes')
          .eq('patient_id', user.id)
          .inFilter('status', ['awaiting_patient_location', 'ambulance_dispatched'])
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();
      if (row == null || isClosed) return;

      final status = row['status'] as String?;
      if (status == 'awaiting_patient_location') {
        if (state is! SubmittingLocation && state is! AmbulanceEnRoute) {
          emit(LocationConsentRequired());
        }
      } else if (status == 'ambulance_dispatched') {
        final etaMinutes = row['eta_minutes'];
        final eta = etaMinutes != null ? '$etaMinutes mins' : 'Calculating...';
        final visitId = row['visit_id'].toString();
        final token = await _fetchTrackingTokenTemporary(visitId);
        if (!isClosed) {
          emit(AmbulanceEnRoute(eta: eta, transportId: visitId, trackingToken: token));
        }
      }
    } catch (e) {
      debugPrint('🚨 checkPendingVisit failed: $e');
    }
  }

  void _initSubscription() {
    debugPrint('🚨 [EmergencyCubit] Initialized');
    final user = _supabase.auth.currentUser;
    if (user == null) {
      debugPrint('🚨 [EmergencyCubit] ❌ No authenticated user — subscription SKIPPED');
      return;
    }

    _trackingChannel?.unsubscribe();

    debugPrint('🚨 [EmergencyCubit] Attempting to subscribe to table...');
    _trackingChannel = _supabase
        .channel('public:hospital_visits_tracking')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'hospital_visits',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'patient_id',
            value: user.id,
          ),
          callback: (payload) async {
            debugPrint('🚨 [EmergencyCubit] PAYLOAD RECEIVED: ${payload.newRecord}');

            final record = payload.eventType == PostgresChangeEvent.delete
               ? payload.oldRecord
               : payload.newRecord;

            final status = record['status'] as String?;
            debugPrint('🚨 [EmergencyCubit] Parsed Status: $status');

            // BACKEND-TODO: confirm the exact status the backend sets after the doctor
            // presses "Send to ER" and BEFORE dispatch. Assumed: 'awaiting_patient_location'.
            if (status == 'awaiting_patient_location') {
              if (!isClosed && state is! SubmittingLocation && state is! AmbulanceEnRoute) {
                emit(LocationConsentRequired());
              }
              return;
            }

            if (status == 'ambulance_dispatched') {
              if (_dispatchHandled) return;
              _dispatchHandled = true;

              final etaMinutes = record['eta_minutes'];
              final eta = etaMinutes != null ? '$etaMinutes mins' : 'Calculating...';

              // Safely extract visit ID
              final rawId = record['id'] ?? record['visit_id'];
              if (rawId == null) {
                debugPrint('🚨 [EmergencyCubit] ❌ visit_id is null in payload — cannot fetch token');
                if (!isClosed) {
                  emit(AmbulanceEnRoute(eta: eta, transportId: 'unknown'));
                }
                return;
              }
              final visitId = rawId.toString();

              // Fetch tracking token via isolated temporary method.
              // BACKEND-TODO: create get_patient_dispatch_status RPC (or a patient-safe
              // view) returning {status, eta, tracking_token} filtered by auth.uid().
              // Once that RPC exists, replace _fetchTrackingToken with a single RPC call.
              final trackingToken = await _fetchTrackingTokenTemporary(visitId);

              if (isClosed) return;
              debugPrint('🚨 [EmergencyCubit] Emitting AmbulanceEnRoute State! Token: $trackingToken');
              emit(AmbulanceEnRoute(eta: eta, transportId: visitId, trackingToken: trackingToken));
            }
          },
        )
        .subscribe((status, [error]) {
           if (status == RealtimeSubscribeStatus.subscribed) {
             debugPrint('🚨 [EmergencyCubit] Channel SUBSCRIBED successfully!');
           }
        });
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // TEMPORARY: Direct read of ambulance_dispatches to get tracking_token.
  //
  // BACKEND-TODO: create get_patient_dispatch_status RPC (or a patient-safe view)
  // returning {status, eta, tracking_token} filtered by auth.uid(). When that RPC
  // exists, delete this method and replace the call above with a single RPC call.
  //
  // This is intentionally isolated here so the swap is one-line later.
  // ─────────────────────────────────────────────────────────────────────────────
  Future<String?> _fetchTrackingTokenTemporary(String visitId) async {
    for (int attempt = 1; attempt <= 3; attempt++) {
      try {
        if (attempt > 1) {
          await Future.delayed(Duration(seconds: attempt)); // 2s, 3s backoff
        }
        final dispatchRow = await _supabase
            .from('ambulance_dispatches')
            .select('tracking_token')
            .eq('visit_id', visitId)
            .maybeSingle();

        final token = dispatchRow?['tracking_token']?.toString();
        if (token != null) {
          debugPrint('🚨 [EmergencyCubit] ✅ Got tracking_token on attempt $attempt: $token');
          return token;
        }
        debugPrint('🚨 [EmergencyCubit] ⏳ Attempt $attempt: dispatch row not found yet');
      } catch (e) {
        debugPrint('🚨 [EmergencyCubit] ⚠️ Attempt $attempt failed: $e');
      }
    }
    return null;
  }

  Future<void> provideLocationConsent() async {
    emit(SubmittingLocation());
    final loc = await _locationService.fetchLocation();
    try {
      final res = await _supabase.rpc('update_patient_location',
          params: {'p_lat': loc.lat, 'p_lng': loc.lng});
      final map = res is Map ? Map<String, dynamic>.from(res) : <String, dynamic>{};

      if (map['success'] == true && map['dispatched'] == true) {
        if (_dispatchHandled) return;
        _dispatchHandled = true;
        emit(AmbulanceEnRoute(
          eta: 'Calculating...', // realtime/ tracking page will refine ETA
          transportId: map['visit_id']?.toString() ?? 'unknown',
          trackingToken: map['tracking_token']?.toString(),
        ));
      } else if (map['success'] == false) {
        emit(DispatchFailed(map['error']?.toString() ?? 'Dispatch failed'));
      }
      // If the RPC didn't dispatch (e.g. no pending visit), the realtime
      // handler remains the fallback — do nothing here.
    } catch (e) {
      debugPrint('🚨 location submit failed: $e');
      emit(DispatchFailed('Could not reach the server. Please try again.'));
    }
  }

  @override
  Future<void> close() {
    _trackingChannel?.unsubscribe();
    return super.close();
  }
}
