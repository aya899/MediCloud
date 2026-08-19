import 'package:bloc/bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Auth/data/doctor_auth_model.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Auth/data/doctor_auth_repo.dart';
import 'package:meta/meta.dart';

part 'doctor_auth_state.dart';

class DoctorAuthCubit extends Cubit<DoctorAuthState> {
  final DoctorAuthRepo doctorRepo;
  DoctorAuthCubit(this.doctorRepo) : super(DoctorAuthInitial());

  // --- Controllers (تم توحيد الأسامي مع الـ UI) ---
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final phoneController = TextEditingController();
  final nationalIdController = TextEditingController();

  // دول اللي بنستخدمهم في Step 3
  final syndicateNumberController = TextEditingController();
  final hospitalIdController = TextEditingController();

  // --- Additional Data ---
  String? gender;
  String? birthDate;

  // --- Register Doctor Logic ---
  Future<void> registerDoctor() async {
    emit(DoctorAuthLoading());
    try {
      // تجميع البيانات في الموديل
      final doctor = DoctorAuthModel(
        firstName: firstNameController.text.trim(),
        lastName: lastNameController.text.trim(),
        email: emailController.text.trim(),
        syndicateNumber: syndicateNumberController.text.trim(),
        hospitalId: hospitalIdController.text.trim(), // الكود (HOSP-001)
        gender: gender ?? 'male',
        birthDate:
            (birthDate == null || birthDate!.isEmpty)
                ? '1990-01-01'
                : birthDate!,
        phoneNumber: phoneController.text.trim(),
      );

      await doctorRepo.registerDoctor(
        email: emailController.text.trim(),
        password: passwordController.text,
        doctorData: doctor,
      );

      emit(DoctorAuthSuccess());
    } catch (e) {
      emit(DoctorAuthFailure(e.toString()));
    }
  }

  // --- Login Doctor Logic ---
  Future<void> loginDoctor({
    required String email,
    required String password,
  }) async {
    emit(DoctorAuthLoading());
    try {
      await doctorRepo.loginDoctor(email: email, password: password);
      emit(DoctorAuthSuccess());
    } catch (e) {
      emit(DoctorAuthFailure(e.toString().replaceFirst("Exception: ", "")));
    }
  }

  @override
  Future<void> close() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    phoneController.dispose();
    nationalIdController.dispose();
    syndicateNumberController.dispose();
    hospitalIdController.dispose();
    return super.close();
  }
}
