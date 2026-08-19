// lib/features/Hospital/presentation/view_model/hospital_shared_insights_cubit.dart

import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'hospital_shared_insights_state.dart';

class HospitalSharedInsightsCubit extends Cubit<HospitalSharedInsightsState> {
  HospitalSharedInsightsCubit() : super(HospitalSharedInsightsInitial());

  final _supabase = Supabase.instance.client;

  // جلب قائمة التقارير المرسلة للمستشفى
  Future<void> fetchHospitalInbox() async {
    emit(HospitalSharedInsightsLoading());
    try {
      // استدعاء الفانكشن من سوبابيز
      final response = await _supabase.rpc('get_my_shared_results');

      log("📡 Hospital Inbox Response: $response");

      if (response['success'] == true) {
        // 🛠️ تأمين استلام البيانات: نستخدم 'shares' كما هو موضح في الـ Logs
        final List<dynamic> reportsData = response['shares'] ?? [];
        
        emit(HospitalSharedInsightsSuccess(
          reports: List<Map<String, dynamic>>.from(reportsData),
        ));
      } else {
        emit(HospitalSharedInsightsFailure(
          error: response['message'] ?? "Failed to fetch hospital reports",
        ));
      }
    } catch (e) {
      log("🔥 Hospital Inbox Error: $e");
      emit(HospitalSharedInsightsFailure(error: "Connection error: ${e.toString()}"));
    }
  }

  // جلب محتوى التقرير (بيانات الجدول)
  Future<Map<String, dynamic>?> fetchReportDetails(String shareId) async {
    try {
      final response = await _supabase.rpc(
        'get_shared_query_result',
        params: {'p_share_id': shareId},
      );
      
      if (response['success'] == true) {
        return Map<String, dynamic>.from(response);
      }
      return null;
    } catch (e) {
      log("🔥 Error fetching hospital report content: $e");
      return null;
    }
  }
}