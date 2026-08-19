import 'dart:io'; // 👈 مكانها الصحيح في الأعلى
import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // 👈 مكانها الصحيح في الأعلى
import 'package:medi_cloud_app/features/Doctor/Doctor%20Auth/data/doctor_auth_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'doctor_profile_appearance_state.dart';

class DoctorProfileAppearanceCubit extends Cubit<DoctorProfileAppearanceState> {
  DoctorProfileAppearanceCubit() : super(DoctorProfileAppearanceInitial());

  final _supabase = Supabase.instance.client;
  bool isEditing = false;

  // --- 1. جلب البيانات ---
  Future<void> fetchDoctorProfile() async {
    if (isClosed) return;
    emit(DoctorProfileAppearanceLoading());
    try {
      final response = await _supabase.rpc('get_doctor_profile');
      if (response['success'] == true) {
        final doctor = DoctorAuthModel.fromJson(response['profile']);
        emit(DoctorProfileAppearanceSuccess(doctor));
      } else {
        emit(
          DoctorProfileAppearanceFailure(
            response['error'] ?? "Failed to load profile",
          ),
        );
      }
    } catch (e) {
      if (!isClosed) emit(DoctorProfileAppearanceFailure(e.toString()));
    }
  }

  // --- 2. إدارة وضع التعديل ---
  void toggleEditing() {
    isEditing = !isEditing;
    _refreshCurrentState();
  }

  void cancelEditing() {
    isEditing = false;
    _refreshCurrentState();
  }

  void _refreshCurrentState() {
    if (state is DoctorProfileAppearanceSuccess) {
      emit(
        DoctorProfileAppearanceSuccess(
          (state as DoctorProfileAppearanceSuccess).doctor,
        ),
      );
    }
  }

  // --- 3. تحديث البيانات النصية ---
  Future<void> updateDoctorProfile({
    required String fullName,
    required String phone,
  }) async {
    DoctorAuthModel? currentDoctor;
    if (state is DoctorProfileAppearanceSuccess) {
      currentDoctor = (state as DoctorProfileAppearanceSuccess).doctor;
    }
    if (currentDoctor == null) return;

    emit(DoctorProfileAppearanceUpdating(currentDoctor));

    try {
      List<String> parts = fullName.trim().split(' ');
      String fName = parts[0];
      String lName = parts.length > 1 ? parts.sublist(1).join(' ') : '';

      final response = await _supabase.rpc(
        'update_doctor_profile',
        params: {
          'p_first_name': fName,
          'p_last_name': lName,
          'p_phone_number': phone,
          'p_photo_url': currentDoctor.photoUrl,
        },
      );

      if (response['success'] == true) {
        isEditing = false;
        final updatedDoctor = DoctorAuthModel.fromJson(response['profile']);
        emit(DoctorProfileAppearanceSuccess(updatedDoctor));
      } else {
        throw Exception(response['error']);
      }
    } catch (e) {
      emit(DoctorProfileAppearanceFailure(e.toString()));
      emit(DoctorProfileAppearanceSuccess(currentDoctor));
    }
  }

  // --- 4. رفع وتحديث صورة البروفايل ---
  Future<void> uploadProfileImage() async {
    final ImagePicker picker = ImagePicker(); // تأكد من وجود النوع ImagePicker
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 50,
    );

    if (image == null) return;

    // بنحاول نجيب بيانات الدكتور الحالية عشان لو حصل لودينج الشاشة متفضاش
    DoctorAuthModel? currentDoctor;
    if (state is DoctorProfileAppearanceSuccess) {
      currentDoctor = (state as DoctorProfileAppearanceSuccess).doctor;
    }

    emit(DoctorProfileAppearanceLoading());

    try {
      final user = _supabase.auth.currentUser;
      final file = File(image.path);
      final fileExt = image.path.split('.').last;
      final fileName =
          '${user!.id}_${DateTime.now().millisecondsSinceEpoch}.$fileExt';
      final filePath = 'doctor_photos/$fileName';

      // 1. رفع الصورة للـ Storage (تأكد أن الـ bucket اسمه assets)
      await _supabase.storage.from('assets').upload(filePath, file);

      // 2. الحصول على الرابط العام
      final String publicUrl = _supabase.storage
          .from('assets')
          .getPublicUrl(filePath);

      // 3. تحديث الداتابيز بالرابط الجديد من خلال الـ RPC
      final response = await _supabase.rpc(
        'update_doctor_profile',
        params: {'p_photo_url': publicUrl},
      );

      if (response['success'] == true) {
        // إعادة جلب البيانات لتحديث الـ UI بالصورة الجديدة
        await fetchDoctorProfile();
      } else {
        throw Exception(response['error'] ?? "Failed to update database");
      }
    } catch (e) {
      emit(DoctorProfileAppearanceFailure("Upload failed: ${e.toString()}"));
      // لو فشل الرفع بنرجع الحالة للـ Success بالداتا القديمة عشان ميفضلش واقف على ايرور
      if (currentDoctor != null)
        emit(DoctorProfileAppearanceSuccess(currentDoctor));
    }
  }
}
