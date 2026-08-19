import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/doctor_alert_model.dart';
import '../models/doctor_session_details_model.dart';

class DoctorAlertsRepo {
  final _supabase = Supabase.instance.client;

  // Static stream controller to notify UI of changes across different cubits/repo instances
  static final StreamController<void> _refreshController =
      StreamController<void>.broadcast();
  Stream<void> get refreshStream => _refreshController.stream;

  Future<int> getEmergencyBadgeCount() async {
    try {
      final res = await _supabase.rpc('get_emergency_badge_count');

      if (res is List && res.isNotEmpty) {
        final row = res.first as Map<String, dynamic>;
        if (row['success'] == true) {
          return int.tryParse(row['totalActive']?.toString() ?? '0') ?? 0;
        }
      }

      return 0;
    } catch (e) {
      debugPrint('⚠️ getEmergencyBadgeCount error: $e');
      return 0;
    }
  }

  Future<List<DoctorAlertModel>> getActiveEmergencies() async {
    final response = await _supabase
        .from('doctor_emergency_dashboard')
        .select()
        .order('started_at', ascending: false);

    return response.map((json) => DoctorAlertModel.fromJson(json)).toList();
  }

  Future<DoctorSessionDetailsModel> getSessionDetails({
    String? sessionId,
    int? readingId,
  }) async {
    final params = <String, dynamic>{};
    if (sessionId != null && sessionId.isNotEmpty) {
      params['p_session_id'] = sessionId;
    }
    if (readingId != null) {
      params['p_reading_id'] = readingId;
    }
    final res = await _supabase.rpc('get_session_details', params: params);
    if (res['success'] == true) {
      return DoctorSessionDetailsModel.fromJson(res['session']);
    }
    throw Exception(res['error'] ?? "Failed to fetch session details");
  }

  Future<void> submitDecision({
    String? sessionId,
    int? readingId,
    required String decision,
    required String patientId,
    String? notes,
  }) async {
    // 1. Hardcode mapping to ensure exact strings expected by backend
    // 'ER' or 'No ER' as mentioned in the exception message
    final String mappedDecision =
        decision.toLowerCase().contains('er') &&
                !decision.toLowerCase().contains('no')
            ? 'ER'
            : 'No ER';

    // 2. Submit decision to backend RPC
    final params = <String, dynamic>{
      'p_decision': mappedDecision,
      'p_notes': notes,
    };
    if (sessionId != null && sessionId.isNotEmpty) {
      params['p_session_id'] = sessionId;
    }
    if (readingId != null) {
      params['p_reading_id'] = readingId;
    }
    if (!params.containsKey('p_session_id') &&
        !params.containsKey('p_reading_id')) {
      throw Exception(
        'Cannot submit decision: no session id or reading id available.',
      );
    }

    final res = await _supabase.rpc('doctor_submit_decision', params: params);

    if (res['success'] != true) {
      throw Exception(res['error'] ?? 'Submission failed');
    }

    if (mappedDecision == 'ER' && res['tracking_token'] != null) {
      final token = res['tracking_token'];
      const String trackingBaseUrl = 'https://medicloud-live.vercel.app';
      final String liveUrl = '$trackingBaseUrl/track/$token';

      debugPrint('==================================================');
      debugPrint('🚑 LIVE TRACKING URL GENERATED:');
      debugPrint('🔗 $liveUrl');
      debugPrint('==================================================');

      try {
        Clipboard.setData(ClipboardData(text: liveUrl));
        debugPrint('📋 Copied to clipboard successfully!');
      } catch (e) {
        debugPrint('⚠️ Failed to copy to clipboard: $e');
      }
    }

    // 3. Fix notification logic: Always include a non-null message
    // This avoids Postgres null-constraint errors
    final String notificationMessage =
        (notes != null && notes.isNotEmpty)
            ? notes
            : 'Doctor updated your emergency status';

    try {
      await _supabase.from('patient_notifications').insert({
        'patient_id': patientId,
        'type': 'emergency',
        'message': notificationMessage,
        'time': DateTime.now().toIso8601String(),
        'is_read': false,
      });
    } catch (e) {
      // Log notification error but don't fail the whole action if notification fails
      print('Notification Error: $e');
    }

    // 4. Trigger UI refresh
    _refreshController.add(null);
  }

  Future<void> submitChatNotes(String sessionId, String? notes) async {
    final res = await _supabase.rpc(
      'doctor_submit_chat_notes',
      params: {'p_session_id': sessionId, 'p_notes': notes},
    );
    if (res['success'] != true) {
      throw Exception(res['error'] ?? 'Submission failed');
    }
  }
}
