import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/view%20models/patient_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PatientAuthRepo {
  final SupabaseClient _supabase = Supabase.instance.client;

  // --- 1. تسجيل مريض جديد باستخدام الـ RPC ---
  Future<void> registerPatient({
    required String email,
    required String password,
    required PatientModel patientData,
  }) async {
    try {
      // الخطوة الأولى: إنشاء الحساب في الـ Auth
      // سوبابيز بتعمل Log in تلقائي بعد الـ SignUp وده ضروري عشان auth.uid() في الـ SQL تشتغل
      final AuthResponse response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'role': 'patient',
        }, // 👈 دي بتخلي الـ Role تتخزن جوه بيانات اليوزر في الـ Auth
      );

      final String? userId = response.user?.id;
      // ⏱️ ضيف السطر ده: استراحة لمدة ثانية عشان الـ Trigger يلحق يخلص
      await Future.delayed(const Duration(seconds: 1));

      if (userId != null) {
        // الخطوة الثانية: تجهيز البيانات بالأسامي اللي الـ RPC مستنياها (p_first_name, إلخ)
        final Map<String, dynamic> rpcParams = patientData.toRpcJson();

        print("🚀 Calling RPC 'register_patient' with: $rpcParams");

        // تنفيذ الـ RPC
        // استقبلنا النتيجة كـ dynamic عشان نتفادى مشاكل الـ Casting
        final dynamic res = await _supabase.rpc(
          'register_patient',
          params: rpcParams,
        );

        // فحص الـ Response اللي راجع من الـ SQL (Success: true/false)
        // بنعمل Cast للـ res كـ Map عشان Dart يفهم إننا بنقرأ Keys
        if (res != null && res is Map) {
          if (res['success'] == false) {
            // لو الـ SQL رجع success: false بنرمي الـ Error اللي هو كاتبها
            throw Exception(res['error'] ?? 'Failed to update patient profile');
          }
        }

        print("✅ Registration & Profile Update Success!");
      } else {
        throw Exception("Failed to create user account (User ID is null).");
      }
    } catch (e) {
      print("❌ Error in Repo (Register): $e");
      // بنرمي الـ Error عشان الـ Cubit يستقبله ويطلعه في الـ UI
      throw Exception(e.toString());
    }
  }

  // --- 2. تسجيل الدخول (Login) ---
  Future<PatientModel> loginPatient({
    required String email,
    required String password,
  }) async {
    try {
      // تسجيل الدخول
      final AuthResponse res = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final String? userId = res.user?.id;

      if (userId != null) {
        // جلب البيانات من جدول patients بناءً على الـ ID
        final data =
            await _supabase.from('patients').select().eq('id', userId).single();

        // تحويل البيانات الـ JSON لـ Model المريض
        return PatientModel.fromJson(data);
      } else {
        throw Exception('User ID not found after login.');
      }
    } catch (e) {
      print("❌ Login Error: $e");
      throw Exception(e.toString());
    }
  }
}
