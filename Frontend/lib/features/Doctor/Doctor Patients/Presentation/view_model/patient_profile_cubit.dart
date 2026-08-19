import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Data/data_model/patient_profile_model.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Data/data_model/lab_result_model.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Data/data_model/care_plan_model.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Data/rebo/doctor_patients_repo.dart';

// ──────────────────────── States ────────────────────────

abstract class PatientProfileState {}

class PatientProfileInitial extends PatientProfileState {}

class PatientProfileLoading extends PatientProfileState {}

class PatientProfileSuccess extends PatientProfileState {
  final PatientProfileModel profile;
  final bool isReportPending;

  PatientProfileSuccess({
    required this.profile,
    this.isReportPending = false,
  });

  PatientProfileSuccess copyWith({
    PatientProfileModel? profile,
    bool? isReportPending,
  }) {
    return PatientProfileSuccess(
      profile: profile ?? this.profile,
      isReportPending: isReportPending ?? this.isReportPending,
    );
  }
}

class PatientProfileFailure extends PatientProfileState {
  final String errMessage;
  PatientProfileFailure(this.errMessage);
}

// ── Action sub-states (emitted temporarily, then restored to Success) ──

class MedicalReportRequesting extends PatientProfileState {}

class MedicalReportRequested extends PatientProfileState {
  final String message;
  MedicalReportRequested(this.message);
}

class MedicalReportFailed extends PatientProfileState {
  final String errMessage;
  MedicalReportFailed(this.errMessage);
}

class CarePlanUploading extends PatientProfileState {}

class CarePlanUploaded extends PatientProfileState {
  final String message;
  CarePlanUploaded(this.message);
}

class CarePlanUploadFailed extends PatientProfileState {
  final String errMessage;
  CarePlanUploadFailed(this.errMessage);
}

class LabResultsLoaded extends PatientProfileState {
  final List<LabResultModel> results;
  final int total;
  LabResultsLoaded({required this.results, required this.total});
}

class CarePlansLoaded extends PatientProfileState {
  final List<CarePlanModel> plans;
  final int total;
  CarePlansLoaded({required this.plans, required this.total});
}

// ──────────────────────── Cubit ────────────────────────

class PatientProfileCubit extends Cubit<PatientProfileState> {
  final DoctorPatientsRepo _repo;

  PatientProfileCubit(this._repo) : super(PatientProfileInitial());

  PatientProfileSuccess? _lastSuccess;

  /// Loads the full patient profile.
  Future<void> fetchProfile(String patientId) async {
    emit(PatientProfileLoading());
    try {
      final profile = await _repo.getPatientProfile(patientId);
      final hasPending = profile.summary.pendingReports > 0;
      _lastSuccess = PatientProfileSuccess(
        profile: profile,
        isReportPending: hasPending,
      );
      emit(_lastSuccess!);
    } catch (e) {
      emit(PatientProfileFailure(e.toString()));
    }
  }

  /// Requests a medical report — toggles button to "Pending" on success.
  Future<void> requestMedicalReport(String patientId) async {
    emit(MedicalReportRequesting());
    try {
      final response = await _repo.requestMedicalReport(patientId);
      if (response.success) {
        _lastSuccess = _lastSuccess?.copyWith(isReportPending: true);
        emit(MedicalReportRequested('Report requested successfully'));
        // Restore profile state so UI rebuilds with pending flag
        if (_lastSuccess != null) emit(_lastSuccess!);
      } else {
        emit(MedicalReportFailed(response.error ?? 'Request failed'));
        if (_lastSuccess != null) emit(_lastSuccess!);
      }
    } catch (e) {
      emit(MedicalReportFailed(e.toString()));
      if (_lastSuccess != null) emit(_lastSuccess!);
    }
  }

  /// Uploads a care plan PDF.
  Future<void> uploadCarePlan(String patientId, File pdfFile) async {
    emit(CarePlanUploading());
    try {
      final response = await _repo.uploadCarePlan(
        patientId: patientId,
        pdfFile: pdfFile,
      );
      if (response.success) {
        emit(CarePlanUploaded(response.message ?? 'Care plan uploaded'));
      } else {
        emit(CarePlanUploadFailed(response.error ?? 'Upload failed'));
      }
    } catch (e) {
      emit(CarePlanUploadFailed(e.toString()));
    }
  }

  /// Fetches lab results for the history sheet.
  Future<void> fetchLabResults(String patientId,
      {String? category, int limit = 20, int offset = 0}) async {
    try {
      final response = await _repo.getLabResults(
        patientId: patientId,
        category: category,
        limit: limit,
        offset: offset,
      );
      if (response.success) {
        emit(LabResultsLoaded(results: response.results, total: response.total));
      }
    } catch (_) {
      // Silently fail; the sheet will show empty state
    }
  }

  /// Fetches care plans for the history sheet.
  Future<void> fetchCarePlans(String patientId,
      {int limit = 20, int offset = 0}) async {
    try {
      final response = await _repo.getCarePlans(
        patientId: patientId,
        limit: limit,
        offset: offset,
      );
      if (response.success) {
        emit(CarePlansLoaded(plans: response.plans, total: response.total));
      }
    } catch (_) {
      // Silently fail; the sheet will show empty state
    }
  }
}
