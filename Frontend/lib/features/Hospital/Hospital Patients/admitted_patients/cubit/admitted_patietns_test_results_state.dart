
// --- States ---
abstract class AdmittedPatientLabResultsState {}

class LabResultsInitial extends AdmittedPatientLabResultsState {}

class LabResultsLoading extends AdmittedPatientLabResultsState {}

class LabResultsSuccess extends AdmittedPatientLabResultsState {
  final List<dynamic> results;
  LabResultsSuccess(this.results);
}

class LabResultsFailure extends AdmittedPatientLabResultsState {
  final String errMessage;
  LabResultsFailure(this.errMessage);
}
