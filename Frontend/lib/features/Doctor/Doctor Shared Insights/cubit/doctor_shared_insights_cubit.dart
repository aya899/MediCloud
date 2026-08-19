// lib/features/Doctor/presentation/view_model/doctor_shared_insights_cubit.dart

import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'doctor_shared_insights_state.dart';

class DoctorSharedInsightsCubit extends Cubit<DoctorSharedInsightsState> {
  DoctorSharedInsightsCubit() : super(DoctorSharedInsightsInitial());

  final _supabase = Supabase.instance.client;

  // 1. جلب قائمة التقارير المرسلة للطبيب (Inbox)
  Future<void> fetchDoctorInbox() async {
    emit(DoctorSharedInsightsLoading());
    try {
      final response = await _supabase.rpc('get_my_shared_results');

      log("📡 Doctor Inbox Response: $response");

      if (response['success'] == true) {
        // ✅ التعديل هنا: نستخدم 'shares' بدل 'data' ونستخدم ?? [] للأمان
        final List<dynamic> reportsData = response['shares'] ?? [];

        emit(
          DoctorSharedInsightsSuccess(
            reports: List<Map<String, dynamic>>.from(reportsData),
          ),
        );
      } else {
        emit(
          DoctorSharedInsightsFailure(
            error: response['message'] ?? "Failed to fetch shared reports",
          ),
        );
      }
    } catch (e) {
      log("🔥 Doctor Inbox Error: $e");
      emit(DoctorSharedInsightsFailure(error: e.toString()));
    }
  }

  // 2. جلب محتوى التقرير (بيانات الجدول)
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
      log("🔥 Error fetching report content: $e");
      return null;
    }
  }
}
