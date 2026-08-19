import 'package:supabase_flutter/supabase_flutter.dart';

class SecurityPinRepo {
  final SupabaseClient _supabaseClient;

  SecurityPinRepo({SupabaseClient? supabaseClient})
      : _supabaseClient = supabaseClient ?? Supabase.instance.client;

  Future<Map<String, dynamic>> generateSecurityPin() async {
    try {
      final response = await _supabaseClient.rpc('generate_patient_pin');
      
      if (response == null) {
        throw Exception("Failed to generate PIN: No response from server");
      }
      
      // Response is expected to be { "success": true, "pin": "123456", "expires_at": "2026-05-04T12:00:00.000Z" }
      return Map<String, dynamic>.from(response as Map);
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
