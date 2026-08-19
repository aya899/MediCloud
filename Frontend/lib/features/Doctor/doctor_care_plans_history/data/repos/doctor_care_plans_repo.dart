import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/doctor_care_plan_model.dart';

class DoctorCarePlansRepo {
  final _supabase = Supabase.instance.client;

  Future<DoctorCarePlansResponse> getCarePlansHistory({
    String? patientId,
    int limit = 20,
    int offset = 0,
  }) async {
    final res = await _supabase.rpc('get_doctor_care_plans_history', params: {
      'p_patient_id': patientId,
      'p_limit': limit,
      'p_offset': offset,
    });

    if (res['success'] == true) {
      return DoctorCarePlansResponse.fromJson(res);
    }
    throw Exception(res['error'] ?? 'Failed to fetch care plans');
  }
}
