import 'dart:developer';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:medi_cloud_app/Core/notifications/patient/data/models/patient_notification_model.dart';

class NotificationRepo {
  final _supabase = Supabase.instance.client;

  Future<List<PatientNotificationModel>> fetchNotifications() async {
    log('NotificationRepo: fetchNotifications() started');
    try {
      final uid = _supabase.auth.currentUser?.id;
      if (uid == null) {
        throw Exception("User is not authenticated");
      }

      final response = await _supabase.rpc(
        'get_my_notifications',
        params: {'p_limit': 30},
      );

      log('NotificationRepo: raw response length = ${(response as List).length}');
      print('SUPABASE RAW DATA: $response'); // Critical explicit log

      return response
          .map((e) => PatientNotificationModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      log('NotificationRepo PostgrestException: ${e.message}, ${e.details}, ${e.hint}');
      print('SUPABASE RLS/DB ERROR: ${e.message}');
      throw Exception('Database Error: ${e.message}');
    } catch (e) {
       log('NotificationRepo Catch Error: $e');
       throw Exception(e.toString());
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _supabase.rpc('mark_all_notifications_read');
    } catch (e) {
      log('NotificationRepo Catch Error (markAllAsRead): $e');
    }
  }
}
