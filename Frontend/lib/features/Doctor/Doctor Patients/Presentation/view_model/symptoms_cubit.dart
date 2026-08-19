import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Data/data_model/symptom_summary_model.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Data/rebo/doctor_patients_repo.dart';

// ──────────────────────── States ────────────────────────

abstract class SymptomsState {}

class SymptomsInitial extends SymptomsState {}

class SymptomsLoading extends SymptomsState {}

class SymptomsSuccess extends SymptomsState {
  final List<SymptomSummaryModel> symptoms;
  SymptomsSuccess(this.symptoms);
}

class SymptomsFailure extends SymptomsState {
  final String errMessage;
  final bool isAccessExpired;
  SymptomsFailure(this.errMessage, {this.isAccessExpired = false});
}

// ──────────────────────── Cubit ────────────────────────

class SymptomsCubit extends Cubit<SymptomsState> {
  final DoctorPatientsRepo _repo;
  final String patientId;

  SymptomsCubit(this._repo, {required this.patientId})
      : super(SymptomsInitial());

  /// Fetches the patient's symptom summary.
  Future<void> fetchSymptoms() async {
    emit(SymptomsLoading());
    try {
      final symptoms = await _repo.getSymptomSummary(patientId: patientId);
      emit(SymptomsSuccess(symptoms));
    } catch (e) {
      final msg = e.toString();
      final accessExpired = msg.contains('PIN required');
      emit(SymptomsFailure(msg, isAccessExpired: accessExpired));
    }
  }
}
