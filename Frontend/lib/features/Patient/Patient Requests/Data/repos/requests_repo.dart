import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/request_model.dart'; 

class RequestsRepo {
  final _supabase = Supabase.instance.client;

  Future<List<PatientRequestModel>> getHospitalRequests() async {
    final response = await _supabase
        .from('hospital_join_requests')
        .select('*, hospitals(*)') 
        .eq('patient_id', _supabase.auth.currentUser!.id)
        .neq('status', 'canceled') 
        .order('created_at', ascending: false); 
    
    return (response as List).map((json) => PatientRequestModel.fromJson(json)).toList();
  }

  Future<List<PatientRequestModel>> getDoctorRequests() async {
    final response = await _supabase
        .from('doctor_followup_requests')
        .select('*, doctors(*)') 
        .eq('patient_id', _supabase.auth.currentUser!.id)
        .neq('status', 'canceled')
        .order('created_at', ascending: false);
    
    return (response as List).map((json) => PatientRequestModel.fromJson(json)).toList();
  }

  Future<void> cancelRequest(String requestType, String requestId) async {
    final response = await _supabase.rpc(
      'cancel_join_requests',
      params: {
        'p_request_id': requestId,
        'p_request_type': requestType, 
      }
    );

    if (response != null && response['success'] == false) {
      throw Exception(response['error'] ?? 'Failed to cancel request');
    }
  }

  Future<void> sendDoctorFollowUpRequest(String doctorId) async {
    final response = await _supabase.rpc(
      'select_doctor', 
      params: {
        'p_doctor_id': doctorId,
      }
    );

    if (response != null && response['success'] == false) {
      throw Exception(response['error'] ?? 'Failed to send request');
    }
  }
}