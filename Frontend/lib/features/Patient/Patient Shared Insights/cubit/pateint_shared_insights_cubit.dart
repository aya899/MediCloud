// lib/features/Patient/Patient Shared Insights/view model/pateint_shared_insights_cubit.dart

import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'pateint_shared_insights_state.dart';

class PateintSharedInsightsCubit extends Cubit<PateintSharedInsightsState> {
  PateintSharedInsightsCubit() : super(PateintSharedInsightsInitial());

  final _supabase = Supabase.instance.client;

  // 1. جلب قائمة التقارير (بدون الجداول لسرعة التحميل)
  Future<void> fetchMyInsights() async {
    log("--- Starting Fetch My Insights Inbox ---");
    emit(PateintSharedInsightsLoading());
    try {
      final response = await _supabase.rpc('get_my_shared_results');
      log("Inbox Response: $response");

      if (response['success'] == true) {
        final List reports = response['shares'] ?? [];
        emit(PateintSharedInsightsSuccess(reports: reports));
      } else {
        emit(
          PateintSharedInsightsFailure(
            error: response['message'] ?? "No Insights found",
          ),
        );
      }
    } catch (e) {
      log("Error in Inbox: $e");
      emit(PateintSharedInsightsFailure(error: e.toString()));
    }
  }

  // 2. ميثود جديدة لجلب تفاصيل تقرير واحد (الجدول)
  Future<Map<String, dynamic>?> fetchSingleReport(String shareId) async {
    try {
      log("📡 Calling RPC: get_shared_query_result with ID: $shareId");

      // 👈 التعديل هنا: الاسم الصحيح هو get_shared_query_result
      final response = await _supabase.rpc(
        'get_shared_query_result',
        params: {'p_share_id': shareId},
      );

      log("Detailed Response: $response");

      if (response['success'] == true) {
        return Map<String, dynamic>.from(response);
      }
      return null;
    } catch (e) {
      log("🔥 Error: $e");
      return null;
    }
  }

  // 🚀 1. تعريف ماب للكاش لحفظ التوكنز النشطة لكل تقرير (shareId -> sessionData)
  final Map<String, Map<String, dynamic>> _secureTokensCache = {};

  // 3. تفعيل التقرير وتوليد الـ QR Code لمدة 30 دقيقة (معدلة للكاش)
  Future<Map<String, dynamic>?> activateReportSession(String shareId) async {
    try {
      // 🚀 2. التحقق أولاً هل التوكن موجود في الكاش ومفتوح قبل كده؟
      if (_secureTokensCache.containsKey(shareId)) {
        final cachedData = _secureTokensCache[shareId]!;
        final DateTime expiresAt =
            DateTime.parse(cachedData['expires_at']).toLocal();

        // لو التوكن لسه مخلصش وفعال، نرجعه فوراً من الكاش بدون الاتصال بالسيرفر
        if (expiresAt.isAfter(DateTime.now())) {
          log(
            "🎯 Token found in local memory cache and is still active. Reusing it.",
          );
          return cachedData;
        } else {
          // لو وقته خلص جوه الكاش بننظفه
          _secureTokensCache.remove(shareId);
        }
      }

      // 🚀 3. لو مش موجود في الكاش أو وقته انتهى، نكلم السيرفر لأول مرة
      log("📡 Activating new secure session for share: $shareId");

      final response = await _supabase.rpc(
        'generate_share_token',
        params: {'p_share_id': shareId},
      );

      if (response['success'] == true) {
        log("✅ Session activated successfully from Server!");

        final sessionData = {
          'raw_token': response['raw_token'],
          'expires_at': response['expires_at'],
        };

        // 🚀 4. حفظ البيانات في الكاش المحلي قبل تمريرها للـ UI
        _secureTokensCache[shareId] = sessionData;

        return sessionData;
      } else {
        log("❌ Failed to activate: ${response['message']}");
        return null;
      }
    } catch (e) {
      log("🔥 Error activating session: $e");
      return null;
    }
  }

  // دالة لفحص الكاش بدون ما نكلم السيرفر
  Map<String, dynamic>? getCachedSession(String shareId) {
    if (_secureTokensCache.containsKey(shareId)) {
      final cachedData = _secureTokensCache[shareId]!;
      final DateTime expiresAt =
          DateTime.parse(cachedData['expires_at']).toLocal();

      if (expiresAt.isAfter(DateTime.now())) {
        return cachedData; // التوكن لسه شغال
      } else {
        _secureTokensCache.remove(shareId); // التوكن خلص، نمسحه
      }
    }
    return null;
  }
}
