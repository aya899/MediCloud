import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/insurance_claim_model.dart';

class HospitalInsuranceRepo {
  final _supabase = Supabase.instance.client;

  Future<Map<String, dynamic>> fetchClaims({
    String? status,
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final response = await _supabase.rpc(
        'get_hospital_insurance_claims',
        params: {
          'p_status': status,
          'p_limit': limit,
          'p_offset': offset,
        },
      );

      if (response['success'] != true) {
        throw Exception(response['error'] ?? 'Failed to fetch claims');
      }

      final claims = (response['claims'] as List)
          .map((json) => InsuranceClaimModel.fromJson(json))
          .toList();

      return {
        'claims': claims,
        'total': response['total'],
        'summary': response['summary'],
      };
    } catch (e) {
      throw Exception('Failed to fetch insurance claims: $e');
    }
  }

  Future<void> reviewClaim({
    required String claimId,
    required String decision,
    String? reason,
  }) async {
    try {
      final response = await _supabase.rpc(
        'review_insurance_claim',
        params: {
          'p_claim_id': claimId,
          'p_decision': decision,
          'p_reason': reason,
        },
      );

      if (response['success'] != true) {
        throw Exception(response['error'] ?? 'Review submission failed');
      }
    } catch (e) {
      throw Exception('Failed to submit claim review: $e');
    }
  }
}