import 'package:medi_cloud_app/features/Patient/Patient%20Requests/Data/models/request_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
// Import required models
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Data/models/hospital_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Data/models/lab_result_model.dart';

class HospitalRepo {
  final _supabase = Supabase.instance.client;

  // 1. Fetch all available hospitals
  Future<List<HospitalModel>> getAvailableHospitals() async {
    try {
      final response = await _supabase.rpc('get_available_hospitals');
      List<dynamic> data = response as List<dynamic>;
      return data.map((json) => HospitalModel.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to fetch hospitals: $e');
    }
  }


  // 3. Assign patient to a hospital
Future<Map<String, dynamic>> selectHospital(String hospitalId) async { // 👈 لازم ترجع Map مش void
  try {
    final response = await _supabase.rpc(
      'select_hospital',
      params: {'p_hospital_id': hospitalId},
    );

    if (response['success'] == true) {
      return response; // 👈 بنرجع الرد بالكامل عشان الكيوبت يشوفه
    } else {
      throw Exception(response['error'] ?? 'Unknown error');
    }
  } catch (e) {
    throw Exception(e.toString());
  }
}

// جلب المستشفيات التي تم قبول المريض بها
  Future<List<PatientRequestModel>> getMyApprovedHospitals() async {
    final userId = _supabase.auth.currentUser?.id;
    final response = await _supabase
        .from('hospital_join_requests')
        .select('*, hospitals(*)') // بنجيب كل بيانات المستشفى عشان نعرضها في الكارت
        .eq('patient_id', userId!)
        .eq('status', 'approved') // 👈 السر كله في السطر ده
        .order('reviewed_at', ascending: false);

    return (response as List).map((e) => PatientRequestModel.fromJson(e)).toList();
  }

  // 4. Fetch Patient Lab Results (Test Results)
  Future<List<LabResultModel>> fetchLabResults() async {
    try {
      final response = await _supabase.rpc(
        'get_my_medical_documents',
        params: {'p_doc_type': 'lab_result'},
      );

      if (response == null) {
        return [];
      }

      // The RPC returns { "success": true, "documents": [...] } OR just the list?
      // User says: "The RPC returns a JSON array of documents under the `documents` key."
      final Map<String, dynamic> responseData = response as Map<String, dynamic>;

      if (responseData['documents'] != null) {
        final List<dynamic> data = responseData['documents'] as List<dynamic>;
        return data
            .map((json) => LabResultModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      throw Exception('Failed to fetch lab results: $e');
    }
  }
}