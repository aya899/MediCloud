import 'package:bloc/bloc.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Doctors/presentation/view%20model/hospital_doctor_patient_model.dart';
import 'package:meta/meta.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'hospital_doctor_patient_state.dart';

class HospitalDoctorPatientCubit extends Cubit<HospitalDoctorPatientState> {
  HospitalDoctorPatientCubit() : super(HospitalDoctorPatientInitial());

  final _supabase = Supabase.instance.client;

  Future<void> fetchPatientsForDoctor({required String doctorId}) async {
    emit(HospitalDoctorPatientLoading());
    try {
      final response = await _supabase.rpc(
        'get_doctor_patients_for_hospital',
        params: {'p_doctor_id': doctorId},
      );

      if (response['success'] == true) {
        final List data = response['patients'] as List;
        final patients =
            data
                .map(
                  (e) => HospitalDoctorPatientModel.fromJson(
                    e as Map<String, dynamic>,
                  ),
                )
                .toList();

        if (!isClosed) emit(HospitalDoctorPatientSuccess(patients));
      } else {
        if (!isClosed)
          emit(
            HospitalDoctorPatientFailure(
              response['error'] ?? "Failed to load patients",
            ),
          );
      }
    } catch (e) {
      if (!isClosed) emit(HospitalDoctorPatientFailure(e.toString()));
    }
  }
}
