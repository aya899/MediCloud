import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Home/presentation/view%20model/medical_report_requests_model.dart';

part 'medical_report_requests_state.dart';

class MedicalReportRequestsCubit extends Cubit<MedicalReportRequestsState> {
  MedicalReportRequestsCubit() : super(MedicalReportRequestsInitial());

  final _supabase = Supabase.instance.client;
  String? _lastStatus;

  Future<void> fetchRequests({String? status}) async {
    _lastStatus = status;
    emit(MedicalReportRequestsLoading());
    try {
      final response = await _supabase.rpc(
        'get_hospital_report_requests',
        params: {'p_status': status},
      );

      final List<dynamic> data = response['requests'] as List<dynamic>;

      // 🔍 مراقبة الداتا للتأكد إن الباك إند بيبعت الحقل صح
      if (data.isNotEmpty) {
        print("📥 RPC Item Data: ${data.first}");
        print("🔗 PDF Link in Raw JSON: ${data.first['report_pdf_url']}");
      }

      final requests =
          data.map((json) => MedicalReportRequestModel.fromJson(json)).toList();

      emit(MedicalReportRequestsSuccess(requests));
    } catch (e) {
      print("❌ Fetch Error: $e");
      emit(MedicalReportRequestsFailure(e.toString()));
    }
  }

  Future<void> respondToRequest({
    required int requestId,
    required String action,
    String? reason,
  }) async {
    final currentState = state;
    List<MedicalReportRequestModel> currentList =
        (currentState is MedicalReportRequestsSuccess)
            ? currentState.requests
            : [];

    emit(MedicalReportActionLoading(requestId));

    try {
      final String? token = _supabase.auth.currentSession?.accessToken;

      await _supabase.functions.invoke(
        'respond-medical-report',
        body: {
          'requestId': requestId.toString(),
          'action': action,
          if (action == 'rejected' && reason != null) 'rejectionReason': reason,
        },
        headers: {'Authorization': 'Bearer $token'},
      );

      await fetchRequests(status: _lastStatus);
    } catch (e) {
      print("❌ Action Error: $e");
      emit(MedicalReportRequestsFailure("Action failed: ${e.toString()}"));
      emit(MedicalReportRequestsSuccess(currentList));
    }
  }
}
