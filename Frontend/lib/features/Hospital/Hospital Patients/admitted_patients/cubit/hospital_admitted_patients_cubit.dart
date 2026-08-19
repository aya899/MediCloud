import 'package:bloc/bloc.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Doctors/presentation/view%20model/hospital_patient_profile_model.dart';
import 'package:meta/meta.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'hospital_admitted_patients_state.dart';

class HospitalAdmittedPatientsCubit
    extends Cubit<HospitalAdmittedPatientsState> {
  HospitalAdmittedPatientsCubit() : super(HospitalAdmittedPatientsInitial());

  final _supabase = Supabase.instance.client;

  Future<void> fetchHospitalPatients({String? search}) async {
    emit(HospitalAdmittedPatientsLoading());
    try {
      // نداء الـ RPC اللي كتبناه في الـ SQL
      final response = await _supabase.rpc(
        'get_hospital_patients',
        params: {'p_search': search, 'p_limit': 50, 'p_offset': 0},
      );

      if (response['success'] == true) {
        final List data = response['patients'];
        final patients =
            data
                .map((json) => HospitalPatientProfileModel.fromJson(json))
                .toList();
        emit(HospitalAdmittedPatientsSuccess(patients));
      } else {
        emit(
          HospitalAdmittedPatientsFailure(response['error'] ?? 'Unknown error'),
        );
      }
    } catch (e) {
      emit(HospitalAdmittedPatientsFailure(e.toString()));
    }
  }
}
