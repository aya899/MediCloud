import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/admitted_patients/cubit/admitted_patietns_test_results_state.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdmittedPatientLabResultsCubit
    extends Cubit<AdmittedPatientLabResultsState> {
  AdmittedPatientLabResultsCubit() : super(LabResultsInitial());

  final _supabase = Supabase.instance.client;

  Future<void> fetchLabResults(String patientId) async {
    // 🚀 أول حاجة نتأكد إن الـ Cubit لسه مفتوح
    if (isClosed) return;

    emit(LabResultsLoading());
    try {
      final response = await _supabase.rpc(
        'get_patient_lab_results_hospital',
        params: {'p_patient_id': patientId},
      );

      // 🚀 تاني حاجة نتأكد قبل الـ emit النهائي
      if (isClosed) return;

      if (response['success'] == true) {
        emit(LabResultsSuccess(response['results']));
      } else {
        emit(LabResultsFailure(response['error'] ?? 'No results found'));
      }
    } catch (e) {
      // 🚀 تالت حاجة نتأكد قبل الـ emit في حالة الإيرور
      if (isClosed) return;
      emit(LabResultsFailure(e.toString()));
    }
  }
}
