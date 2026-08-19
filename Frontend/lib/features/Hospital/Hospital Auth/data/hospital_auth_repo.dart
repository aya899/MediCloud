import 'package:medi_cloud_app/features/Hospital/Hospital%20Auth/data/hospital_auth_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HospitalAuthRepo {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<HospitalAuthModel> loginHospital({
    required String email,
    required String password,
  }) async {
    try {
      // 1. تسجيل الدخول
      final AuthResponse response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null) throw Exception("Login failed");

      // 2. جلب بيانات المستشفى من جدول hospitals بناءً على الـ auth_id
      final data = await _supabase
          .from('hospitals')
          .select()
          .eq('auth_id', response.user!.id)
          .single();

      return HospitalAuthModel.fromJson(data);
    } catch (e) {
      print("❌ Hospital Login Error: $e");
      throw Exception(e.toString().replaceFirst("Exception: ", ""));
    }
  }
}