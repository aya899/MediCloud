import '../../Data/models/patient_report_request_model.dart';

abstract class PatientReportRequestsState {}

class PatientReportRequestsInitial extends PatientReportRequestsState {}

class PatientReportRequestsLoading extends PatientReportRequestsState {}

class PatientReportRequestsLoaded extends PatientReportRequestsState {
  final List<PatientReportRequestModel> requests;

  PatientReportRequestsLoaded(this.requests);
}

class PatientReportRequestsError extends PatientReportRequestsState {
  final String message;

  PatientReportRequestsError(this.message);
}

class PatientReportActionLoading extends PatientReportRequestsState {
  final String message;

  PatientReportActionLoading(this.message);
}

class PatientReportActionSuccess extends PatientReportRequestsState {
  final String message;

  PatientReportActionSuccess(this.message);
}
