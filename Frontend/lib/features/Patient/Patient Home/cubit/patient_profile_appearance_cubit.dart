import 'dart:io';
import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Data/models/patient_profile_appearance_model.dart';
import 'package:meta/meta.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:path/path.dart' as path;

part 'patient_profile_appearance_state.dart';

class PatientProfileAppearanceCubit
    extends Cubit<PatientProfileAppearanceState> {
  PatientProfileAppearanceCubit() : super(PatientProfileAppearanceInitial());

  final _supabase = Supabase.instance.client;
  bool isEditing = false;

  Future<void> fetchPatientProfile() async {
    emit(PatientProfileAppearanceLoading());
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      final response = await _supabase.rpc('get_patient_profile');

      if (response['success'] == true) {
        final patient = PatientProfileAppearanceModel.fromJson(
          response['patient'],
        ).copyWith(
          email: user.email,
          id: user.id, // 🚀 الحل هنا: بناخد الـ ID من الـ Auth بتاع Supabase مباشرة!
        );
        emit(PatientProfileAppearanceSuccess(patient));
      } else {
        emit(
          PatientProfileAppearanceFailure(response['error'] ?? "Unknown error"),
        );
      }
    } catch (e) {
      emit(PatientProfileAppearanceFailure(e.toString()));
    }
  }

  void toggleEditing() {
    isEditing = !isEditing;
    _refreshState();
  }

  void cancelEditing() {
    isEditing = false;
    _refreshState();
  }

  void _refreshState() {
    if (state is PatientProfileAppearanceSuccess) {
      emit(
        PatientProfileAppearanceSuccess(
          (state as PatientProfileAppearanceSuccess).patient,
        ),
      );
    }
  }

  // ✅ التحديث الشامل (تم إضافة emergencyPhone للباراميترز)
  Future<void> updatePatientProfile({
    required String fullName,
    required String phone,
    required String emergencyPhone,
    required int height,
    required int weight,
    required String bloodType,
    required bool hasDiabetes,
    required bool hasHypertension,
    required bool isSmoker,
  }) async {
    PatientProfileAppearanceModel? currentPatient;
    if (state is PatientProfileAppearanceSuccess) {
      currentPatient = (state as PatientProfileAppearanceSuccess).patient;
    }

    if (currentPatient == null) return;
    emit(PatientProfileAppearanceUpdating(currentPatient));

    try {
      List<String> parts = fullName.trim().split(' ');
      String firstName = parts[0];
      String lastName = parts.length > 1 ? parts.sublist(1).join(' ') : '';

      // 🔥 تأكد من أسماء الباراميترز هنا (مطابقة للـ SQL اللي إنت بعتهولي)
      final Map<String, dynamic> rpcParams = {
        'p_first_name': firstName,
        'p_last_name': lastName,
        'p_phone_number': phone,
        'p_height': height, // الـ SQL مستني INT
        'p_weight': weight, // الـ SQL مستني INT
        'p_blood_type': bloodType,
        'p_has_diabetes': hasDiabetes,
        'p_has_hypertension': hasHypertension,
        'p_is_smoker': isSmoker,
        // ملحوظة: الـ SQL اللي إنت بعته مش بياخد p_emergency_contact حالياً
      };

      print("🚀 Sending to RPC: $rpcParams"); // عشان تتأكد في الـ Debug Console

      final response = await _supabase.rpc(
        'update_patient_profile',
        params: rpcParams,
      );

      print("✅ RPC Response: $response");

      isEditing = false;
      await fetchPatientProfile(); // سحب الداتا الجديدة بعد التحديث
    } catch (e) {
      print("❌ Update Error: $e");
      emit(PatientProfileAppearanceFailure(e.toString()));
      emit(PatientProfileAppearanceSuccess(currentPatient));
    }
  }

  Future<void> updateProfileImage(File imageFile) async {
    if (state is! PatientProfileAppearanceSuccess) return;
    final currentPatient = (state as PatientProfileAppearanceSuccess).patient;

    try {
      emit(PatientProfileAppearanceUpdating(currentPatient));
      final String userId = _supabase.auth.currentUser!.id;
      final String fileExtension = path.extension(imageFile.path);
      final String fileName =
          "Patient-Photos/$userId/${DateTime.now().millisecondsSinceEpoch}$fileExtension";

      await _supabase.storage
          .from('assets')
          .upload(
            fileName,
            imageFile,
            fileOptions: const FileOptions(upsert: true),
          );
      final String imageUrl = _supabase.storage
          .from('assets')
          .getPublicUrl(fileName);

      await _supabase.rpc(
        'update_patient_profile',
        params: {'p_photo_url': imageUrl},
      );
      await fetchPatientProfile();
    } catch (e) {
      emit(PatientProfileAppearanceFailure(e.toString()));
      emit(PatientProfileAppearanceSuccess(currentPatient));
    }
  }
}
