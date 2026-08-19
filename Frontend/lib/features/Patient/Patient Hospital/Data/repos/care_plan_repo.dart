import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Data/models/care_plan_summary_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Data/models/care_plan_detail_model.dart';

class CarePlanRepo {
  final SupabaseClient _supabaseClient;

  CarePlanRepo({SupabaseClient? supabaseClient})
      : _supabaseClient = supabaseClient ?? Supabase.instance.client;

  Future<List<CarePlanSummaryModel>> fetchCarePlans() async {
    try {
      final response = await _supabaseClient.rpc('get_my_care_plans');
      
      if (response == null) {
        return [];
      }
      
      final Map<String, dynamic> responseData = response as Map<String, dynamic>;
      
      if (responseData['success'] == true && responseData['care_plans'] != null) {
        final List<dynamic> data = responseData['care_plans'] as List<dynamic>;
        return data.map((json) => CarePlanSummaryModel.fromJson(json as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      throw Exception("Failed to load care plans: ${e.toString()}");
    }
  }

  Future<CarePlanDetailModel> fetchCarePlanDetail(String planId) async {
    try {
      final response = await _supabaseClient.rpc('get_care_plan_detail', params: {'p_plan_id': planId});
      
      if (response == null) {
        throw Exception("Care plan not found");
      }
      
      final Map<String, dynamic> responseData = response as Map<String, dynamic>;
      
      if (responseData['success'] == true && responseData['care_plan'] != null) {
        return CarePlanDetailModel.fromJson(responseData['care_plan'] as Map<String, dynamic>);
      }
      
      return CarePlanDetailModel.fromJson(responseData);
    } catch (e) {
      throw Exception("Failed to load care plan details: ${e.toString()}");
    }
  }

  Future<void> acknowledgeCarePlan(String planId) async {
    try {
      await _supabaseClient.rpc('acknowledge_care_plan', params: {'p_plan_id': planId});
    } catch (e) {
      throw Exception("Failed to acknowledge care plan: ${e.toString()}");
    }
  }
}
