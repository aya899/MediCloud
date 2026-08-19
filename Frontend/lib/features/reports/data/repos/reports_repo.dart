import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/system_report_model.dart';
import '../../../reports/presentation/view_model/system_reports_cubit.dart';

/// Repository responsible for fetching system-generated reports
/// from the `get_all_system_reports_json` Supabase RPC function.
class ReportsRepo {
  final _supabase = Supabase.instance.client;

  /// Fetches system reports filtered by the current user's role and ID.
  ///
  /// - Passes the role name as `p_recipient_role`.
  /// - For [UserRole.hospital]: resolve the `hospital_id` (TEXT, e.g.
  ///   "AINSHAMS-SPEC") from the `hospitals` table using the current auth
  ///   user, then pass it as `p_recipient_id`.
  /// - For [UserRole.patient] / [UserRole.doctor]: pass the Supabase auth
  ///   user UUID as `p_recipient_id`.
  Future<List<SystemReportModel>> fetchSystemReports({
    required UserRole role,
    required String currentUserId,
  }) async {
    // ── Build RPC params based on role ──
    final params = <String, dynamic>{
      'p_recipient_role': role.name,
    };

    if (role == UserRole.hospital) {
      // Hospital auth_id (UUID) → resolve to hospital_id (TEXT)
      final hospitalRow = await _supabase
          .from('hospitals')
          .select('hospital_id')
          .eq('auth_id', currentUserId)
          .maybeSingle();

      final hospitalId = hospitalRow?['hospital_id']?.toString() ?? '';
      params['p_recipient_id'] = hospitalId;
    } else {
      // Patient / Doctor — use the auth UUID directly
      params['p_recipient_id'] = currentUserId;
    }

    final response = await _supabase.rpc(
      'get_all_system_reports_json',
      params: params,
    );

    // The RPC may return a List directly or wrap it in an object.
    // Handle both shapes defensively.
    final List<dynamic> data;
    if (response is List) {
      data = response;
    } else if (response is Map && response['reports'] is List) {
      data = response['reports'] as List;
    } else {
      throw Exception('Unexpected response format from get_all_system_reports_json');
    }

    final reports = data
        .map((json) => SystemReportModel.fromJson(json as Map<String, dynamic>))
        .toList();

    // Sort by report_date descending (newest first)
    reports.sort((a, b) => b.reportDate.compareTo(a.reportDate));

    return reports;
  }
}
