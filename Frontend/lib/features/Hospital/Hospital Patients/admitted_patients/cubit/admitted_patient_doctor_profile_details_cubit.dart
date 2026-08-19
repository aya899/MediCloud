import 'package:bloc/bloc.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Doctors/presentation/view%20model/hospital_doctor_profile_model.dart';
import 'package:meta/meta.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'admitted_patient_doctor_profile_details_state.dart';

class AdmittedPatientDoctorProfileDetailsCubit
    extends Cubit<AdmittedPatientDoctorProfileDetailsState> {
  AdmittedPatientDoctorProfileDetailsCubit()
    : super(AdmittedPatientDoctorProfileDetailsInitial());

  final _supabase = Supabase.instance.client;

  Future<void> fetchDoctorProfile({required String doctorId}) async {
    // التحقق من صحة الـ ID قبل الإرسال
    if (doctorId.isEmpty || doctorId == "null") {
      emit(
        AdmittedPatientDoctorProfileDetailsFailure(
          "Invalid Doctor ID provided.",
        ),
      );
      return;
    }

    emit(AdmittedPatientDoctorProfileDetailsLoading());
    try {
      final response = await _supabase.rpc(
        'get_hospital_doctor_profile',
        params: {'p_doctor_id': doctorId},
      );

      if (response['success'] == true) {
        // الـ SQL بتاعك بيرجع الأوبجكت جوه مفتاح 'doctor'
        final doctorModel = HospitalDoctorProfileModel.fromJson(
          response['doctor'],
        );
        emit(AdmittedPatientDoctorProfileDetailsSuccess(doctorModel));
      } else {
        emit(
          AdmittedPatientDoctorProfileDetailsFailure(
            response['error'] ?? 'Doctor not found.',
          ),
        );
      }
    } catch (e) {
      emit(AdmittedPatientDoctorProfileDetailsFailure(e.toString()));
    }
  }
}
