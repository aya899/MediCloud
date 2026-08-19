import 'package:supabase_flutter/supabase_flutter.dart';
import 'doctor_auth_model.dart';

class DoctorAuthRepo {
  final SupabaseClient _supabase = Supabase.instance.client;

  // --- 1. تسجيل دكتور جديد بالترتيب الصحيح (Auth ثم Verification) ---
  Future<void> registerDoctor({
    required String email,
    required String password,
    required DoctorAuthModel doctorData,
  }) async {
    try {
      // ✅ الخطوة الأولى: إنشاء الحساب في Supabase Auth
      // سوبابيز هنا بيشفر الباسورد بنظامه الخاص عشان الـ Login يشتغل صح
      final AuthResponse authResponse = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {'role': 'doctor'}, // بنعرف الـ Metadata إن ده دكتور
      );

      final String? userId = authResponse.user?.id;

      if (userId == null) {
        throw Exception("Failed to create auth account.");
      }

      // ✅ الخطوة الثانية: نداء الـ RPC للتحقق من النقابة والمستشفى
      // بنبعت الـ userId اللي لسه مخلوق للـ SQL
      final dynamic res = await _supabase.rpc(
        'register_doctor_with_verification',
        params: {
          'p_auth_id': userId, // الـ ID اللي راجع من الـ Auth
          'p_first_name': doctorData.firstName,
          'p_last_name': doctorData.lastName,
          'p_syndicate_num': doctorData.syndicateNumber,
          'p_hospital_id': doctorData.hospitalId,
          'p_gender': doctorData.gender.toLowerCase(),
          'p_birth_date': doctorData.birthDate,
          'p_phone': doctorData.phoneNumber,
        },
      );

      print("📩 [DEBUG] RPC Response: $res");

      // ✅ الخطوة الثالثة: التعامل مع رد الـ SQL
      if (res != null && res['success'] == false) {
        // لو الـ SQL رجع فشل، هو أوتوماتيك مسح اليوزر من الـ Auth (بناءً على الـ Trigger اللي عملناه)
        // فإحنا بس هنعرض رسالة الخطأ للمستخدم
        throw Exception(res['message'] ?? 'Verification failed');
      }

      // لو نجح، الـ Session كدة كدة بدأت مع الـ signUp
      print("✅ Doctor registered and verified successfully");
    } catch (e) {
      print("❌ Error in Doctor Repo (Register): $e");
      // بنرمي الـ Exception عشان الـ Cubit يستقبله ويعرضه في الـ UI
      throw Exception(e.toString().replaceFirst("Exception: ", ""));
    }
  }

  // --- 2. تسجيل الدخول (Login) ---
  Future<void> loginDoctor({
    required String email,
    required String password,
  }) async {
    try {
      final AuthResponse response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        // التحقق من أن المستخدم مسجل في جدول الدكاترة (وليس مريضاً)
        final dynamic res = await _supabase.rpc('get_doctor_profile');

        if (res == null || res['success'] == false) {
          await _supabase.auth.signOut();
          throw Exception(
            "Access Denied: This account is not a registered doctor.",
          );
        }
      }
    } catch (e) {
      print("❌ Error in Doctor Repo (Login): $e");
      await _supabase.auth.signOut();
      throw Exception(e.toString().replaceFirst("Exception: ", ""));
    }
  }
}
