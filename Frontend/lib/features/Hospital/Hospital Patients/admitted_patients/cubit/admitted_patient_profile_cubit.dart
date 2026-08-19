import 'package:bloc/bloc.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Doctors/presentation/view%20model/hospital_patient_profile_model.dart';
import 'package:meta/meta.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'admitted_patient_profile_state.dart';

class AdmittedPatientProfileCubit extends Cubit<AdmittedPatientProfileState> {
  AdmittedPatientProfileCubit() : super(AdmittedPatientProfileInitial());

  final _supabase = Supabase.instance.client;

  Future<void> fetchPatientFullProfile(String patientId) async {
    emit(AdmittedPatientProfileLoading());
    try {
      // نداء الـ RPC الخاصة بالبروفايل الكامل للمريض
      final response = await _supabase.rpc(
        'get_hospital_patient_full_profile',
        params: {'p_patient_id': patientId},
      );

      if (response['success'] == true) {
        // تحويل الـ JSON اللي راجع لموديل المريض
        final patientModel = HospitalPatientProfileModel.fromJson(
          response['profile'],
        );
        emit(AdmittedPatientProfileSuccess(patientModel));
      } else {
        emit(
          AdmittedPatientProfileFailure(
            response['error'] ?? 'Failed to load profile',
          ),
        );
      }
    } catch (e) {
      emit(AdmittedPatientProfileFailure(e.toString()));
    }
  }
}
