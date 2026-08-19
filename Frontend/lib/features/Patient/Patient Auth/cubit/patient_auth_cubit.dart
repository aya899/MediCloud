import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/data/repo/patient_auth_repo.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/view%20models/patient_model.dart';

part 'patient_auth_state.dart';

class PatientAuthCubit extends Cubit<PatientAuthState> {
  final PatientAuthRepo patientAuthRepo;
  PatientAuthCubit(this.patientAuthRepo) : super(PatientAuthInitial());

  // --- 1. الـ Controllers ---
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController nationalIdController = TextEditingController();
  final TextEditingController motherNameController = TextEditingController();

  // ✅ الكنترولرز الخاصة ببيانات القريب
  final TextEditingController relativeNameController = TextEditingController();
  final TextEditingController emergencyPhone1Controller =
      TextEditingController();
  final TextEditingController emergencyPhone2Controller =
      TextEditingController();

  final TextEditingController birthDateController = TextEditingController();
  final TextEditingController heightController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController relativeEmailController = TextEditingController();

  // --- 2. البيانات الإضافية ---
  String? gender;
  String? birthDate;
  double? height;
  double? weight;
  String? bloodType;

  // ✅ إضافة "Consumes Alcohol" للقائمة
  Map<String, bool> healthConditions = {
    "Diabetes": false,
    "Hypertension": false,
    "Smoker": false,
    "Consumes Alcohol": false,
  };

  // --- 3. منطق التسجيل (Register) بالـ RPC ---
  Future<void> registerPatient() async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      emit(PatientAuthFailure("Please fill in email and password."));
      return;
    }

    emit(PatientAuthLoading());
    try {
      // ✅ تجميع بيانات القريب وأرقام الطوارئ في نص واحد ليتوافق مع الـ Model
      String emergencyInfo =
          "Relative: ${relativeNameController.text.trim()} | Phone 1: ${emergencyPhone1Controller.text.trim()} | Phone 2: ${emergencyPhone2Controller.text.trim()}";

      final patient = PatientModel(
        fullName:
            "${firstNameController.text} ${lastNameController.text}".trim(),
        phoneNumber: phoneController.text.trim(),
        gender: gender ?? "Not Specified",
        birthDate: birthDate ?? birthDateController.text,
        height: double.tryParse(heightController.text) ?? height ?? 0.0,
        weight: double.tryParse(weightController.text) ?? weight ?? 0.0,
        bloodType: bloodType ?? "Unknown",
        healthConditions: healthConditions,
        nationalId: nationalIdController.text.trim(),
        motherName: motherNameController.text.trim(),
        emergencyContactInfo: emergencyInfo,
        relativeEmail: relativeEmailController.text.trim(),
      );

      await patientAuthRepo.registerPatient(
        email: emailController.text.trim(),
        password: passwordController.text,
        patientData: patient,
      );

      emit(PatientAuthSuccess());
    } catch (e) {
      _handleAuthError(e);
    }
  }

  // --- 4. منطق تسجيل الدخول (Login) ---
  Future<void> loginPatient() async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      emit(PatientAuthFailure("Email and password are required."));
      return;
    }

    emit(PatientAuthLoading());
    try {
      await patientAuthRepo.loginPatient(
        email: emailController.text.trim(),
        password: passwordController.text,
      );
      emit(PatientAuthSuccess());
    } catch (e) {
      _handleAuthError(e);
    }
  }

  // --- 5. هندلة أخطاء الـ Auth والـ RPC ---
  void _handleAuthError(dynamic e) {
    if (isClosed) return;

    String errorMessage = e.toString();

    if (errorMessage.contains("user_already_exists")) {
      errorMessage = "This email is already registered.";
    } else if (errorMessage.contains("Invalid login credentials")) {
      errorMessage = "Wrong email or password.";
    } else if (errorMessage.contains("network_error")) {
      errorMessage = "No internet connection.";
    } else if (errorMessage.contains("Exception:")) {
      errorMessage = errorMessage.replaceFirst("Exception: ", "");
    }

    emit(PatientAuthFailure(errorMessage));
  }

  // --- 6. تنظيف الذاكرة ---
  @override
  Future<void> close() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    nationalIdController.dispose();
    motherNameController.dispose();
    relativeNameController.dispose();
    emergencyPhone1Controller.dispose();
    emergencyPhone2Controller.dispose();
    birthDateController.dispose();
    heightController.dispose();
    weightController.dispose();
    relativeEmailController.dispose();
    return super.close();
  }
}
