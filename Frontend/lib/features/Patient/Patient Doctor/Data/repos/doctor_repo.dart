import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Doctor/Data/models/doctor_model.dart';

class DoctorRepo {
  final _supabase = Supabase.instance.client;

  // 1. جلب الدكاترة (كلهم لو مفيش ID، أو لمستشفى لو بعتنا ID)
  Future<List<DoctorModel>> getAvailableDoctors({String? hospitalId}) async {
    try {
      final response = await _supabase.rpc(
        'get_available_doctors',
        // لو في ID ابعته، لو مفيش ابعت Parameters فاضية عشان يجيب الكل
        params: hospitalId != null ? {'p_hospital_id': hospitalId} : {},
      );
      List<dynamic> data = response as List<dynamic>;
      return data.map((json) => DoctorModel.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to fetch doctors: $e');
    }
  }

  // 2. الفانكشن القديمة بتاعت اختيار الدكتور تفضل زي ما هي
  Future<void> selectDoctor(String doctorId) async {
    try {
      final response = await _supabase.rpc(
        'select_doctor',
        params: {'p_doctor_id': doctorId},
      );
      if (response['success'] == false) {
        throw Exception(response['error']);
      }
    } catch (e) {
      throw Exception('Failed to select doctor: $e');
    }
  }
}