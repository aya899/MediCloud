import 'dart:developer';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:medi_cloud_app/Core/notifications/hospital/data/models/hospital_notification_model.dart';

class HospitalNotificationRepo {
  final _supabase = Supabase.instance.client;

  Future<HospitalNotificationResponse> fetchNotifications({int limit = 50}) async {
    log('HospitalNotificationRepo: fetchNotifications() started');
    try {
      final response = await _supabase.rpc(
        'get_hospital_notifications',
        params: {'p_limit': limit},
      );

      log('HospitalNotificationRepo: response received');
      return HospitalNotificationResponse.fromJson(response as Map<String, dynamic>);
    } on PostgrestException catch (e) {
      log('HospitalNotificationRepo PostgrestException: ${e.message}');
      throw Exception('Database Error: ${e.message}');
    } catch (e) {
      log('HospitalNotificationRepo error: $e');
      throw Exception(e.toString());
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _supabase.rpc('mark_all_hospital_notifications_read');
    } catch (e) {
      log('HospitalNotificationRepo markAllAsRead error: $e');
    }
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await _supabase.rpc(
        'mark_hospital_notification_read',
        params: {'p_notification_id': notificationId},
      );
    } catch (e) {
      log('HospitalNotificationRepo markAsRead error: $e');
    }
  }
}
