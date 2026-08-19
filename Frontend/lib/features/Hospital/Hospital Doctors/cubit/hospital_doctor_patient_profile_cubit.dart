import 'package:bloc/bloc.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Doctors/presentation/view%20model/hospital_patient_profile_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:meta/meta.dart';

part 'hospital_doctor_patient_profile_state.dart';

class HospitalDoctorPatientProfileCubit
    extends Cubit<HospitalDoctorPatientProfileState> {
  HospitalDoctorPatientProfileCubit()
    : super(HospitalDoctorPatientProfileInitial());

  final _supabase = Supabase.instance.client;

  Future<void> fetchPatientProfile({required String patientId}) async {
    if (patientId.isEmpty) {
      emit(HospitalDoctorPatientProfileFailure("Patient ID cannot be empty"));
      return;
    }

    emit(HospitalDoctorPatientProfileLoading());
    try {
      // ✅ نداء الـ RPC الجديد اللي بيجيب الـ Profile كامل
      final response = await _supabase.rpc(
        'get_hospital_patient_profile',
        params: {'p_patient_id': patientId},
      );

      if (response['success'] == true) {
        final profileData = response['profile'] as Map<String, dynamic>;

        if (!isClosed) {
          emit(
            HospitalDoctorPatientProfileSuccess(
              HospitalPatientProfileModel.fromJson(profileData),
            ),
          );
        }
      } else {
        if (!isClosed) {
          emit(
            HospitalDoctorPatientProfileFailure(
              response['error'] ?? "Failed to fetch profile",
            ),
          );
        }
      }
    } catch (e) {
      if (!isClosed) {
        emit(HospitalDoctorPatientProfileFailure(e.toString()));
      }
    }
  }
}
