part of 'medical_report_requests_cubit.dart';

@immutable
sealed class MedicalReportRequestsState {}

final class MedicalReportRequestsInitial extends MedicalReportRequestsState {}

final class MedicalReportRequestsLoading extends MedicalReportRequestsState {}

final class MedicalReportRequestsSuccess extends MedicalReportRequestsState {
  final List<MedicalReportRequestModel> requests;
  MedicalReportRequestsSuccess(this.requests);
}

final class MedicalReportRequestsFailure extends MedicalReportRequestsState {
  final String errMessage;
  MedicalReportRequestsFailure(this.errMessage);
}

final class MedicalReportActionLoading extends MedicalReportRequestsState {
  final int requestId;
  MedicalReportActionLoading(this.requestId);
}
