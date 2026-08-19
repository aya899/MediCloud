import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Data/models/patient_home_model.dart';

class PatientHomeRepo {
  final _supabase = Supabase.instance.client;
  RealtimeChannel? _vitalsChannel;

  // ==========================================
  // 1. FETCH HOME DATA (State Machine)
  // ==========================================

  /// Calls get_patient_home() RPC — returns the full state-machine JSON
  Future<PatientHomeModel> getPatientHome() async {
    try {
      final response = await _supabase.rpc('get_patient_home');

      if (response is Map<String, dynamic>) {
        if (response['success'] == false) {
          throw Exception(response['error'] ?? 'Failed to load home data');
        }
        return PatientHomeModel.fromJson(response);
      }

      throw Exception('Unexpected response format');
    } catch (e) {
      throw Exception('Failed to fetch home data: $e');
    }
  }

  // ==========================================
  // 2. SELECT HOSPITAL (Submit join request)
  // ==========================================

  Future<Map<String, dynamic>> selectHospital(String hospitalId) async {
    try {
      final response = await _supabase.rpc(
        'select_hospital',
        params: {'p_hospital_id': hospitalId},
      );

      if (response is Map<String, dynamic>) {
        if (response['success'] == true) {
          return response;
        } else {
          throw Exception(response['error'] ?? 'Unknown error');
        }
      }

      throw Exception('Unexpected response format');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // ==========================================
  // 3. SELECT DOCTOR (Submit follow-up request)
  // ==========================================

  Future<Map<String, dynamic>> selectDoctor(String doctorId) async {
    try {
      final response = await _supabase.rpc(
        'select_doctor',
        params: {'p_doctor_id': doctorId},
      );

      if (response is Map<String, dynamic>) {
        if (response['success'] == true) {
          return response;
        } else {
          throw Exception(response['error'] ?? 'Unknown error');
        }
      }

      throw Exception('Unexpected response format');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // ==========================================
  // 4. LEAVE HOSPITAL
  // ==========================================

  Future<Map<String, dynamic>> leaveHospital() async {
    try {
      final response = await _supabase.rpc('leave_hospital');

      if (response is Map<String, dynamic>) {
        if (response['success'] == true) {
          return response;
        } else {
          throw Exception(response['error'] ?? 'Failed to leave hospital');
        }
      }

      throw Exception('Unexpected response format');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // ==========================================
  // 5. LEAVE DOCTOR
  // ==========================================

  Future<Map<String, dynamic>> leaveDoctor() async {
    try {
      final response = await _supabase.rpc('leave_doctor');

      if (response is Map<String, dynamic>) {
        if (response['success'] == true) {
          return response;
        } else {
          throw Exception(response['error'] ?? 'Failed to leave doctor');
        }
      }

      throw Exception('Unexpected response format');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // ==========================================
  // 6. CANCEL REQUEST (Hospital or Doctor)
  // ==========================================

  Future<Map<String, dynamic>> cancelRequest({
    required String requestId,
    required String requestType, // 'hospital' or 'doctor'
  }) async {
    try {
      final response = await _supabase.rpc(
        'cancel_join_requests',
        params: {
          'p_request_id': requestId,
          'p_request_type': requestType,
        },
      );

      if (response is Map<String, dynamic>) {
        if (response['success'] == true) {
          return response;
        } else {
          throw Exception(response['error'] ?? 'Failed to cancel request');
        }
      }

      throw Exception('Unexpected response format');
    } catch (e) {
      throw Exception(e.toString());
    }
  }
  // ==========================================
  // 7. INGEST HEART READING
  // ==========================================

  Future<Map<String, dynamic>> ingestHeartReading({
    required int heartRate,
    required int bloodOxygen,
  }) async {
    try {
      final response = await _supabase.rpc(
        'ingest_heart_reading',
        params: {
          'p_heart_rate': heartRate,
          'p_blood_oxygen': bloodOxygen,
        },
      );

      if (response is Map<String, dynamic>) {
        return response;
      }

      throw Exception('Unexpected response format');
    } catch (e) {
      throw Exception('Heart reading ingestion failed: $e');
    }
  }

  // ==========================================
  // 7b. STREAM LATEST VITALS (Real-Time)
  // ==========================================

  /// Returns a **real-time stream** of the patient's latest vital reading.
  ///
  /// Uses Supabase's `.stream()` API which:
  ///   • Emits the **initial snapshot** immediately (no separate Future needed)
  ///   • Auto-pushes every INSERT / UPDATE / DELETE on the filtered rows
  ///
  /// The stream is filtered by `patient_id`, ordered by `created_at DESC`,
  /// and limited to 1 row — so only the most recent reading is ever emitted.
  ///
  /// Returns `null` when no readings exist for this patient.
  Stream<LatestReading?> streamLatestVitals(String patientId) {
    late final StreamController<LatestReading?> controller;

    controller = StreamController<LatestReading?>(
      onListen: () {
        // Ensure proper cleanup of any existing channel before creating a new one
        _vitalsChannel?.unsubscribe();
        if (_vitalsChannel != null) {
          _supabase.removeChannel(_vitalsChannel!);
        }

        _vitalsChannel = _supabase
            .channel('public:heart_health_vitals')
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'heart_health_readings',
              // ══ NO SERVER-SIDE FILTER — filtering is done client-side below ══
              callback: (payload) {
                try {
                  debugPrint('🔥 [Repo] RAW PAYLOAD eventType=${payload.eventType}');
                  debugPrint('🔥 [Repo] RAW PAYLOAD newRecord=${payload.newRecord}');

                  // Ignore DELETE events
                  if (payload.eventType == PostgresChangeEvent.delete) {
                    debugPrint('⏭️ [Repo] Skipping DELETE event');
                    return;
                  }

                  final row = payload.newRecord;

                  // ══ Client-side filter: only process this patient's readings ══
                  if (row['patient_id']?.toString() != patientId) {
                    debugPrint('⏭️ [Repo] Skipping — different patient_id: ${row['patient_id']}');
                    return;
                  }

                  final newReading = LatestReading(
                    heartRate: row['heart_rate'] as num?,
                    bloodOxygen: row['blood_oxygen'] as num?,
                    readingStatus: row['reading_status'] as String? ?? 'normal',
                    isAcknowledged: row['is_acknowledged'] == true ||
                        row['is_acknowledged'] == 'true',
                    recordedAt: row['created_at'] != null
                        ? DateTime.tryParse(row['created_at'].toString())
                        : null,
                  );

                  debugPrint('✅ [Repo] Parsed reading — HR=${newReading.heartRate}, SpO2=${newReading.bloodOxygen}');

                  if (!controller.isClosed) {
                    controller.add(newReading);
                  }
                } catch (e) {
                  debugPrint('❌ [Repo] Error parsing real-time vital: $e');
                  if (!controller.isClosed) {
                    controller.addError('Error parsing real-time vital: $e');
                  }
                }
              },
            );

        // Subscribe and log the channel status
        _vitalsChannel?.subscribe((status, [error]) {
          debugPrint('📡 [Repo] Realtime channel status: $status, error: $error');
        });
      },
      onCancel: () {
        debugPrint('🔌 [Repo] Stream cancelled — unsubscribing channel');
        _vitalsChannel?.unsubscribe();
        if (_vitalsChannel != null) {
          _supabase.removeChannel(_vitalsChannel!);
        }
        controller.close();
      },
    );

    return controller.stream;
  }

  // ==========================================
  // 8. DECLINE CHATBOT RECOMMENDATION
  // ==========================================

  Future<Map<String, dynamic>> declineChatbotRecommendation(String readingId) async {
    try {
      final response = await _supabase.rpc(
        'decline_chatbot_recommendation',
        params: {'p_reading_id': readingId},
      );

      if (response is Map<String, dynamic>) {
        if (response['success'] == true) {
          return response;
        } else {
          throw Exception(response['error'] ?? 'Unknown error');
        }
      }

      throw Exception('Unexpected response format');
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
