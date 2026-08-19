part of 'hospital_home_cubit.dart';

abstract class HospitalHomeState {}

class HospitalHomeInitial extends HospitalHomeState {}

class HospitalHomeLoading extends HospitalHomeState {}

class HospitalHomeLoaded extends HospitalHomeState {
  final List<LabResultModel> labResults;
  final List<JoiningRequestModel> joiningRequests;
  final List<MedicalReportModel> medicalReports;

  HospitalHomeLoaded({
    required this.labResults,
    required this.joiningRequests,
    required this.medicalReports,
  });
}

class HospitalHomeError extends HospitalHomeState {
  final String message;
  HospitalHomeError(this.message);
}

// ---------- Dummy Data Models ----------

class LabResultModel {
  final String patientName;
  final String testType;
  final String date;

  LabResultModel({
    required this.patientName,
    required this.testType,
    required this.date,
  });
}

class JoiningRequestModel {
  final String patientName;
  final String requestDate;
  final String status;

  JoiningRequestModel({
    required this.patientName,
    required this.requestDate,
    required this.status,
  });
}

class MedicalReportModel {
  final String patientName;
  final String reportType;
  final String requestDate;

  MedicalReportModel({
    required this.patientName,
    required this.reportType,
    required this.requestDate,
  });
}
