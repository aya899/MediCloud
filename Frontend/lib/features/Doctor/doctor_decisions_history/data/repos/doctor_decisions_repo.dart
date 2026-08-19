import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/doctor_decision_history_model.dart';

class DoctorDecisionsRepo {
  final _supabase = Supabase.instance.client;

  Future<DoctorDecisionResponse> getDecisionHistory({
    String? decision,
    int limit = 10,
    int offset = 0,
  }) async {
    final res = await _supabase.rpc('get_doctor_decision_history', params: {
      'p_decision': decision,
      'p_limit': limit,
      'p_offset': offset
    });

    if (res['success'] == true) {
      return DoctorDecisionResponse.fromJson(res);
    }
    throw Exception(res['error'] ?? 'Failed to fetch decisions');
  }
}
