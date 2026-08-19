import 'dart:developer';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:medi_cloud_app/Core/notifications/doctor/data/models/doctor_notification_model.dart';

class DoctorNotificationRepo {
  final _supabase = Supabase.instance.client;

  Future<DoctorNotificationResponse> fetchNotifications({int limit = 50, int offset = 0}) async {
    log('DoctorNotificationRepo: fetchNotifications() started');
    try {
      final response = await _supabase.rpc(
        'get_doctor_notifications',
        params: {
          'p_limit': limit,
          'p_offset': offset,
        },
      );

      log('DoctorNotificationRepo: response received');
      return DoctorNotificationResponse.fromJson(response as Map<String, dynamic>);
    } on PostgrestException catch (e) {
      log('DoctorNotificationRepo PostgrestException: ${e.message}');
      throw Exception('Database Error: ${e.message}');
    } catch (e) {
      log('DoctorNotificationRepo error: $e');
      throw Exception(e.toString());
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _supabase.rpc(
        'read_doctor_notification',
      );
    } catch (e) {
      log('DoctorNotificationRepo markAllAsRead error: $e');
    }
  }
}
