import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/patient_report_request_model.dart';

class PatientReportRequestsRepo {
  final _supabase = Supabase.instance.client;

  Future<List<PatientReportRequestModel>> fetchReportRequests() async {
    final currentUserId = _supabase.auth.currentUser?.id;
    if (currentUserId == null) throw Exception('User not authenticated');

    final response = await _supabase.rpc('get_my_report_requests');

    print('Fetched patient report requests raw response: $response');

    final data = response as Map<String, dynamic>;

    if (data['success'] != true) {
      throw Exception('Failed to fetch report requests');
    }

    final List<dynamic> requestsJson =
        (data['requests'] as List<dynamic>?) ?? [];

    return requestsJson
        .map((json) =>
            PatientReportRequestModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<void> requestFullMedicalReport() async {
    await _supabase.rpc('request_medical_report');
  }

  Future<void> cancelReportRequest(int requestId) async {
    await _supabase.rpc('cancel_report_request', params: {'p_request_id': requestId});
  }

  Future<void> deleteReportRequest(int requestId) async {
    await _supabase.from('medical_report_requests').delete().eq('request_id', requestId);
  }
}
