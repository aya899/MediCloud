import 'package:bloc/bloc.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/admitted_patients/presentation/view_model/admitted_patient_insurance_details_model.dart';
import 'package:meta/meta.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'admitted_patient_insurance_details_state.dart';

class AdmittedPatientInsuranceDetailsCubit
    extends Cubit<AdmittedPatientInsuranceDetailsState> {
  AdmittedPatientInsuranceDetailsCubit()
    : super(AdmittedPatientInsuranceDetailsInitial());

  final _supabase = Supabase.instance.client;

  Future<void> fetchInsuranceDetails(String patientId) async {
    emit(AdmittedPatientInsuranceDetailsLoading());
    try {
      final response = await _supabase.rpc(
        'get_patient_insurance_details',
        params: {'p_patient_id': patientId},
      );

      if (response['success'] == true) {
        final model = AdmittedPatientsInsuranceModel.fromJson(
          response['insurance'],
        );
        emit(AdmittedPatientInsuranceDetailsSuccess(model));
      } else {
        emit(
          AdmittedPatientInsuranceDetailsFailure(
            response['error'] ?? 'Error fetching insurance',
          ),
        );
      }
    } catch (e) {
      emit(AdmittedPatientInsuranceDetailsFailure(e.toString()));
    }
  }
}
