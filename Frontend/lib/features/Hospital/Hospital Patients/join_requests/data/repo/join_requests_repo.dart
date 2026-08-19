import 'dart:developer' as dev;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/join_requests/data/models/join_request_model.dart';

class JoinRequestsRepo {
  final _supabase = Supabase.instance.client;

  Future<List<JoinRequestModel>> fetchPendingRequests() async {
    try {
      final response = await _supabase.rpc('get_hospital_pending_requests');

      // Handle Map response instead of direct List
      final Map<String, dynamic> result = response as Map<String, dynamic>;

      if (result['success'] == false) {
        throw Exception(result['error'] ?? 'Unknown error from server');
      }

      final List<dynamic> data = result['pending_requests'] ?? [];
      final List<JoinRequestModel> requests = [];

      for (var json in data) {
        try {
          if (json is Map<String, dynamic>) {
            requests.add(JoinRequestModel.fromJson(json));
          } else {
            dev.log('Skipping invalid JSON object: $json');
          }
        } catch (e) {
          dev.log('Error parsing JoinRequestModel: $e', error: e);
          continue; // Skip the bad record and continue
        }
      }

      return requests;
    } catch (e) {
      throw Exception('Failed to fetch pending requests: $e');
    }
  }

  Future<DetailedPatientProfile> fetchPatientRequestProfile(
    String requestId,
  ) async {
    dev.log('!!! JOIN REQUEST PROFILE CHECK: Started');

    try {
      final response = await _supabase.rpc(
        'get_patient_from_hospital_request',
        params: {'p_request_id': requestId},
      );

      final Map<String, dynamic> result = response as Map<String, dynamic>;

      if (result['success'] == false) {
        throw Exception(result['error'] ?? 'Unknown error from server');
      }

      return DetailedPatientProfile.fromJson(result['patient']);
    } catch (e) {
      dev.log('!!! ERROR DETECTED IN JOIN REQUEST: $e', error: e);
      throw Exception('Failed to fetch request profile: ${e.toString()}');
    }
  }

  Future<void> reviewPatientRequest({
    required String requestId,
    required String decision,
  }) async {
    try {
      final response = await _supabase.rpc(
        'review_hospital_request',
        params: {'p_request_id': requestId, 'p_decision': decision},
      );

      if (response != null && response['success'] == false) {
        throw Exception(
          response['error'] ?? 'Unknown error during request review.',
        );
      }
    } catch (e) {
      throw Exception('Failed to review patient request: $e');
    }
  }
}
