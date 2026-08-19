import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Data/repos/patient_home_repo.dart';

abstract class CriticalAlertState {}

class CriticalAlertInitial extends CriticalAlertState {}

class CriticalAlertLoading extends CriticalAlertState {}

class CriticalAlertDetected extends CriticalAlertState {
  final String sessionId;
  final String readingId;
  final int heartRate;
  final int bloodOxygen;

  CriticalAlertDetected({
    required this.sessionId,
    required this.readingId,
    required this.heartRate,
    required this.bloodOxygen,
  });
}

class CriticalAlertDeclinedSuccess extends CriticalAlertState {}

class CriticalAlertError extends CriticalAlertState {
  final String message;
  CriticalAlertError(this.message);
}

class CriticalAlertCubit extends Cubit<CriticalAlertState> {
  final PatientHomeRepo _repo;
  final _supabase = Supabase.instance.client;
  RealtimeChannel? _alertChannel;

  CriticalAlertCubit(this._repo) : super(CriticalAlertInitial()) {
    _initAlertSubscription();
  }

  void _initAlertSubscription() {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    _alertChannel?.unsubscribe();

    // 📡 Stream from 'emergency_alerts' table using RealtimeChannel for instant updates
    _alertChannel = _supabase
        .channel('public:emergency_alerts')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'emergency_alerts',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'patient_id',
            value: user.id,
          ),
          callback: (payload) {
            // ──────────────────────────────────────────────────────
            // GUARD 1: State Guard — Do NOT interrupt active sessions.
            // If the user is already inside an emergency flow (dialog/chatbot),
            // ignore this Supabase event entirely to prevent ghost popups.
            // ──────────────────────────────────────────────────────
            if (state is CriticalAlertDetected) {
              debugPrint(
                '🛡️ CriticalAlertCubit: Ignoring new alert — '
                'user is already in an active emergency session.',
              );
              return;
            }

            final newRecord = payload.newRecord;

            if (newRecord['severity'] == 'critical') {
              // ──────────────────────────────────────────────────────
              // GUARD 2: Vitals Parsing Guard — Reject 0/null readings.
              // Safely extract heart_rate & spO2 from both the top-level
              // record AND the nested trigger_value map. If both end up
              // as 0 or null, this is a ghost/system update — abort.
              // ──────────────────────────────────────────────────────
              final triggerValue =
                  (newRecord['trigger_value'] as Map<String, dynamic>?) ?? {};

              // Try top-level keys first (backend's preferred format),
              // then fall back to trigger_value nested keys.
              final rawHr = newRecord['heart_rate']
                  ?? triggerValue['heart_rate']
                  ?? triggerValue['heartRate'];

              final rawSpo2 = newRecord['spO2']
                  ?? newRecord['spo2']
                  ?? newRecord['blood_oxygen']
                  ?? triggerValue['blood_oxygen']
                  ?? triggerValue['bloodOxygen']
                  ?? triggerValue['spO2'];

              final int heartRate = (rawHr is num) ? rawHr.toInt() : 0;
              final int bloodOxygen = (rawSpo2 is num) ? rawSpo2.toInt() : 0;

              // Reject if BOTH vitals are zero/missing — no real data to show.
              if (heartRate <= 0 && bloodOxygen <= 0) {
                debugPrint(
                  '🛡️ CriticalAlertCubit: Ignoring alert with empty vitals '
                  '(hr=$heartRate, spo2=$bloodOxygen). Likely a ghost update.',
                );
                return;
              }

              emit(CriticalAlertDetected(
                sessionId: newRecord['session_id'].toString(),
                readingId: newRecord['reading_id'].toString(),
                heartRate: heartRate,
                bloodOxygen: bloodOxygen,
              ));
            }
          },
        )
        .subscribe();
  }

  Future<void> processHeartReading(int hr, int spo2) async {
    emit(CriticalAlertLoading());
    try {
      await _repo.ingestHeartReading(
        heartRate: hr,
        bloodOxygen: spo2,
      );

      // The stream will handle the UI update if a critical alert was generated.
      // We only emit initial here to clear any loading states.
      emit(CriticalAlertInitial());
    } catch (e) {
      emit(CriticalAlertError(e.toString()));
    }
  }

  Future<void> declineAlert(String readingId) async {
    emit(CriticalAlertLoading());
    try {
      await _repo.declineChatbotRecommendation(readingId);
      emit(CriticalAlertDeclinedSuccess());
      // Small delay then reset to initial to prepare for next potential alert
      await Future.delayed(const Duration(seconds: 1));
      emit(CriticalAlertInitial());
    } catch (e) {
      emit(CriticalAlertError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _alertChannel?.unsubscribe();
    return super.close();
  }
}
