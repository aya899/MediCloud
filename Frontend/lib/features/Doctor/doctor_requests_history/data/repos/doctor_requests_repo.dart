import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/doctor_medical_request_model.dart';

class DoctorRequestsRepo {
  final _supabase = Supabase.instance.client;

  Future<DoctorMedicalRequestsResponse> getRequests({
    String? status,
    int limit = 10,
    int offset = 0,
  }) async {
    final res = await _supabase.rpc('get_doctor_medical_report_requests', params: {
      'p_status': status,
      'p_limit': limit,
      'p_offset': offset,
    });

    if (res['success'] == true) {
      return DoctorMedicalRequestsResponse.fromJson(res);
    }
    throw Exception(res['error'] ?? 'Failed to fetch requests');
  }

  Future<void> cancelRequest(int requestId) async {
    final res = await _supabase.rpc('cancel_doctor_medical_report_request', params: {
      'p_request_id': requestId,
    });

    if (res['success'] != true) {
      throw Exception(res['error'] ?? 'Failed to cancel the request');
    }
  }
}
