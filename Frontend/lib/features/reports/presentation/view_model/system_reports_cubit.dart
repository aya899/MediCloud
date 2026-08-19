import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/models/system_report_model.dart';
import '../../data/repos/reports_repo.dart';
import 'system_reports_state.dart';

// ─────────────────────────────────────────────────────────────
// Role Enum
// ─────────────────────────────────────────────────────────────

/// Enum representing the three user roles in the MediCloud system.
/// Used to filter which report types each role is allowed to see.
enum UserRole { patient, doctor, hospital }

// ─────────────────────────────────────────────────────────────
// Role → Allowed Report Types Mapping
// ─────────────────────────────────────────────────────────────

/// The strict, hardcoded mapping of which `report_type` values each
/// role is permitted to view. These lists come directly from the
/// system design specification.
const Map<UserRole, List<String>> _roleReportTypes = {
  UserRole.patient: [
    'daily_vitals_summary',
    'emergency_alert_report',
    'chatbot_session_summary',
    'lab_result_notification',
    'insurance_claim_status_report',
  ],
  UserRole.doctor: [
    'emergency_alert_report',
    'chatbot_session_summary',
    'care_plan_acknowledgement_report',
    'lab_result_notification',
    'doctor_emergency_case_log',
  ],
  UserRole.hospital: [
    'emergency_alert_report',
    'insurance_claim_status_report',
    'hospital_daily_operations_report',
    'hospital_emergency_log',
  ],
};

// ─────────────────────────────────────────────────────────────
// Cubit
// ─────────────────────────────────────────────────────────────

class SystemReportsCubit extends Cubit<SystemReportsState> {
  final ReportsRepo repo;
  final UserRole role;

  SystemReportsCubit(this.repo, {required this.role})
      : super(SystemReportsInitial());

  // ── Fetch ─────────────────────────────────────────────────

  /// Loads reports from the backend filtered by the current user's
  /// role and authenticated ID.
  Future<void> fetchReports() async {
    emit(SystemReportsLoading());
    try {
      // Get the current authenticated user's ID
      final currentUserId =
          Supabase.instance.client.auth.currentUser?.id ?? '';

      if (currentUserId.isEmpty) {
        emit(SystemReportsError('User is not authenticated.'));
        return;
      }

      final reports = await repo.fetchSystemReports(
        role: role,
        currentUserId: currentUserId,
      );
      emit(SystemReportsLoaded(reports));
    } catch (e) {
      emit(SystemReportsError(e.toString()));
    }
  }

  // ── Filtering ─────────────────────────────────────────────

  /// Returns only the reports whose `report_type` is allowed for
  /// the cubit's configured [role].
  ///
  /// Must be called when the state is [SystemReportsLoaded].
  /// Returns an empty list otherwise.
  List<SystemReportModel> getReportsForRole() {
    final currentState = state;
    if (currentState is! SystemReportsLoaded) return [];

    final allowedTypes = _roleReportTypes[role] ?? [];
    return currentState.allReports
        .where((r) => allowedTypes.contains(r.reportType))
        .toList();
  }

  /// Groups a list of reports by their `report_type`, ensuring ALL
  /// predefined categories for the given [role] are present — even
  /// those with 0 reports.
  ///
  /// Returns a `Map` where:
  /// - **Key** = the raw `report_type` string (e.g. `"patient_progress"`)
  /// - **Value** = the list of reports of that type, sorted by date DESC
  static Map<String, List<SystemReportModel>> groupReportsByType(
    List<SystemReportModel> reports, {
    required UserRole role,
  }) {
    // 1. Pre-populate ALL predefined categories with empty lists
    final allowedTypes = _roleReportTypes[role] ?? [];
    final Map<String, List<SystemReportModel>> grouped = {
      for (final type in allowedTypes) type: [],
    };

    // 2. Add actual reports into their corresponding bucket
    for (final report in reports) {
      if (grouped.containsKey(report.reportType)) {
        grouped[report.reportType]!.add(report);
      }
    }

    // 3. Sort each group by date descending (newest first)
    for (final list in grouped.values) {
      list.sort((a, b) => b.reportDate.compareTo(a.reportDate));
    }

    return grouped;
  }
}
