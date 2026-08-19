import 'dart:developer';
import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Data/data_model/doctor_patient_model.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Data/data_model/patient_profile_model.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Data/data_model/patient_access_model.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Data/data_model/lab_result_model.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Data/data_model/care_plan_model.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Data/data_model/medical_report_response_model.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Data/data_model/care_plan_upload_response_model.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Data/data_model/heart_insight_model.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Data/data_model/symptom_summary_model.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Data/data_model/session_history_model.dart';

/// Repository for all Doctor-Patient management Supabase RPCs.
class DoctorPatientsRepo {
  final _supabase = Supabase.instance.client;

  // ───────────────────────── 1. Patient List ─────────────────────────

  /// Fetches the doctor's assigned patients with optional search & pagination.
  Future<DoctorPatientsResponse> getDoctorPatients({
    String? search,
    int limit = 20,
    int offset = 0,
  }) async {
    log('DoctorPatientsRepo: getDoctorPatients(search=$search, limit=$limit, offset=$offset)');
    try {
      final response = await _supabase.rpc(
        'get_doctor_patients',
        params: {
          'p_search': search,
          'p_limit': limit,
          'p_offset': offset,
        },
      );
      log('DoctorPatientsRepo: getDoctorPatients response received');
      return DoctorPatientsResponse.fromJson(response as Map<String, dynamic>);
    } on PostgrestException catch (e) {
      log('DoctorPatientsRepo PostgrestException: ${e.message}');
      throw Exception('Database Error: ${e.message}');
    } catch (e) {
      log('DoctorPatientsRepo error: $e');
      throw Exception(e.toString());
    }
  }

  // ───────────────────────── 2. Patient Profile ─────────────────────────

  /// Fetches the full profile of a patient assigned to this doctor.
  Future<PatientProfileModel> getPatientProfile(String patientId) async {
    log('DoctorPatientsRepo: getPatientProfile($patientId)');
    try {
      final response = await _supabase.rpc(
        'get_patient_profile_for_doctor',
        params: {'p_patient_id': patientId},
      );
      final data = response as Map<String, dynamic>;
      if (data['success'] != true) {
        throw Exception(data['error']?.toString() ?? 'Failed to load profile');
      }
      return PatientProfileModel.fromJson(
          data['profile'] as Map<String, dynamic>);
    } on PostgrestException catch (e) {
      log('DoctorPatientsRepo PostgrestException: ${e.message}');
      throw Exception('Database Error: ${e.message}');
    } catch (e) {
      log('DoctorPatientsRepo getPatientProfile error: $e');
      throw Exception(e.toString());
    }
  }

  // ───────────────────────── 3. Medical Report ─────────────────────────

  /// Requests a medical report for the given patient.
  Future<MedicalReportResponse> requestMedicalReport(String patientId) async {
    log('DoctorPatientsRepo: requestMedicalReport($patientId)');
    try {
      final response = await _supabase.rpc(
        'request_medical_report_by_doctor',
        params: {'p_patient_id': patientId},
      );
      return MedicalReportResponse.fromJson(response as Map<String, dynamic>);
    } on PostgrestException catch (e) {
      log('DoctorPatientsRepo PostgrestException: ${e.message}');
      throw Exception('Database Error: ${e.message}');
    } catch (e) {
      log('DoctorPatientsRepo requestMedicalReport error: $e');
      throw Exception(e.toString());
    }
  }

  // ───────────────────────── 4. Care Plan Upload ─────────────────────────

  /// Uploads a PDF to Supabase Storage and then calls `add_care_plan` RPC.
  Future<CarePlanUploadResponse> uploadCarePlan({
    required String patientId,
    required File pdfFile,
  }) async {
    const String bucketName = 'care_plans';
    log('DoctorPatientsRepo: uploadCarePlan($patientId)');

    try {
      // 1. Pre-checks
      final user = _supabase.auth.currentUser;
      if (user == null) {
        throw Exception('Authentication required.');
      }

      if (!await pdfFile.exists()) {
        throw Exception('The selected PDF file could not be found.');
      }

      // 2. Upload to Storage
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.pdf';
      final path = '${user.id}/$patientId/$fileName';
      log('DoctorPatientsRepo: Uploading to bucket=$bucketName, path=$path');

      try {
        await _supabase.storage.from(bucketName).upload(
              path,
              pdfFile,
              fileOptions:
                  const FileOptions(cacheControl: '3600', upsert: false),
            );
      } on StorageException catch (se) {
        log('DoctorPatientsRepo Storage Error: ${se.message}');
        throw Exception('Storage Error: ${se.message}');
      }

      // 3. Generate public URL
      final String publicUrl =
          _supabase.storage.from(bucketName).getPublicUrl(path);
      log('DoctorPatientsRepo: URL generated -> $publicUrl');

      // 4. Call RPC
      final response = await _supabase.rpc(
        'add_care_plan',
        params: {
          'p_patient_id': patientId,
          'p_pdf_url': publicUrl,
        },
      );
      return CarePlanUploadResponse.fromJson(
          response as Map<String, dynamic>);
    } on PostgrestException catch (e) {
      log('DoctorPatientsRepo PostgrestException: ${e.message}');
      throw Exception('Database Error: ${e.message}');
    } catch (e) {
      log('DoctorPatientsRepo uploadCarePlan error: $e');
      rethrow;
    }
  }

  // ───────────────────────── 5. Access Check ─────────────────────────

  /// Checks whether the doctor currently has access to patient insights.
  Future<PatientAccessResult> checkPatientAccess(String patientId) async {
    log('DoctorPatientsRepo: checkPatientAccess($patientId)');
    try {
      final response = await _supabase.rpc(
        'check_patient_access',
        params: {'p_patient_id': patientId},
      );
      return PatientAccessResult.fromJson(response as Map<String, dynamic>);
    } on PostgrestException catch (e) {
      log('DoctorPatientsRepo PostgrestException: ${e.message}');
      throw Exception('Database Error: ${e.message}');
    } catch (e) {
      log('DoctorPatientsRepo checkPatientAccess error: $e');
      throw Exception(e.toString());
    }
  }

  // ───────────────────────── 6. PIN Verification ─────────────────────────

  /// Verifies the patient's 6-digit OTP PIN.
  Future<PinVerifyResult> verifyPatientPin({
    required String patientId,
    required String pin,
  }) async {
    log('DoctorPatientsRepo: verifyPatientPin($patientId)');
    try {
      final response = await _supabase.rpc(
        'verify_patient_pin',
        params: {
          'p_id': patientId,
          'entered_pin': pin,
        },
      );
      return PinVerifyResult.fromJson(response as Map<String, dynamic>);
    } on PostgrestException catch (e) {
      log('DoctorPatientsRepo PostgrestException: ${e.message}');
      throw Exception('Database Error: ${e.message}');
    } catch (e) {
      log('DoctorPatientsRepo verifyPatientPin error: $e');
      throw Exception(e.toString());
    }
  }

  // ───────────────────────── 7. Lab Results ─────────────────────────

  /// Fetches paginated lab results for a patient.
  Future<LabResultsResponse> getLabResults({
    required String patientId,
    String? category,
    int limit = 20,
    int offset = 0,
  }) async {
    log('DoctorPatientsRepo: getLabResults($patientId)');
    try {
      final response = await _supabase.rpc(
        'get_patient_lab_results',
        params: {
          'p_patient_id': patientId,
          'p_category': category,
          'p_limit': limit,
          'p_offset': offset,
        },
      );
      return LabResultsResponse.fromJson(response as Map<String, dynamic>);
    } on PostgrestException catch (e) {
      log('DoctorPatientsRepo PostgrestException: ${e.message}');
      throw Exception('Database Error: ${e.message}');
    } catch (e) {
      log('DoctorPatientsRepo getLabResults error: $e');
      throw Exception(e.toString());
    }
  }

  // ───────────────────────── 8. Care Plans ─────────────────────────

  /// Fetches paginated care plans for a patient.
  Future<CarePlansResponse> getCarePlans({
    required String patientId,
    int limit = 20,
    int offset = 0,
  }) async {
    log('DoctorPatientsRepo: getCarePlans($patientId)');
    try {
      final response = await _supabase.rpc(
        'get_patient_care_plans',
        params: {
          'p_patient_id': patientId,
          'p_limit': limit,
          'p_offset': offset,
        },
      );
      return CarePlansResponse.fromJson(response as Map<String, dynamic>);
    } on PostgrestException catch (e) {
      log('DoctorPatientsRepo PostgrestException: ${e.message}');
      throw Exception('Database Error: ${e.message}');
    } catch (e) {
      log('DoctorPatientsRepo getCarePlans error: $e');
      throw Exception(e.toString());
    }
  }

  // ───────────────────────── 9. Heart Insights ─────────────────────────

  /// Fetches heart insights data for a given time range.
  /// Returns a TABLE (List<dynamic>) — NOT a JSON object.
  Future<List<HeartInsightModel>> getHeartInsights({
    required String patientId,
    required String range,
    String? selectedDate,
  }) async {
    log('DoctorPatientsRepo: getHeartInsights($patientId, range=$range)');
    try {
      final response = await _supabase.rpc(
        'get_patient_heart_insights_dynamic',
        params: {
          'p_patient_id': patientId,
          'p_range': range,
          'p_selected_date': selectedDate,
        },
      );
      // TABLE response → List<dynamic>
      final list = response as List<dynamic>? ?? [];
      return list
          .map((e) => HeartInsightModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      log('DoctorPatientsRepo PostgrestException: ${e.message}');
      throw Exception(e.message);
    } catch (e) {
      log('DoctorPatientsRepo getHeartInsights error: $e');
      throw Exception(e.toString());
    }
  }

  // ───────────────────────── 10. Symptom Summary ─────────────────────────

  /// Fetches patient symptom summary.
  /// Returns a TABLE (List<dynamic>) — NOT a JSON object.
  Future<List<SymptomSummaryModel>> getSymptomSummary({
    required String patientId,
  }) async {
    log('DoctorPatientsRepo: getSymptomSummary($patientId)');
    try {
      final response = await _supabase.rpc(
        'get_patient_symptom_summary',
        params: {'p_patient_id': patientId},
      );
      // TABLE response → List<dynamic>
      final list = response as List<dynamic>? ?? [];
      return list
          .map((e) => SymptomSummaryModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      log('DoctorPatientsRepo PostgrestException: ${e.message}');
      throw Exception(e.message);
    } catch (e) {
      log('DoctorPatientsRepo getSymptomSummary error: $e');
      throw Exception(e.toString());
    }
  }

  // ───────────────────────── 11. Session History ─────────────────────────

  /// Fetches paginated session history for a patient.
  /// Returns a JSON object: { success, total, sessions[] }.
  Future<SessionHistoryResponse> getSessionHistory({
    required String patientId,
    int limit = 20,
    int offset = 0,
  }) async {
    log('DoctorPatientsRepo: getSessionHistory($patientId)');
    try {
      final response = await _supabase.rpc(
        'get_patient_session_history',
        params: {
          'p_patient_id': patientId,
          'p_limit': limit,
          'p_offset': offset,
        },
      );
      return SessionHistoryResponse.fromJson(
          response as Map<String, dynamic>);
    } on PostgrestException catch (e) {
      log('DoctorPatientsRepo PostgrestException: ${e.message}');
      throw Exception(e.message);
    } catch (e) {
      log('DoctorPatientsRepo getSessionHistory error: $e');
      throw Exception(e.toString());
    }
  }
}

