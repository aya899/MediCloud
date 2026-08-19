import 'package:bloc/bloc.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Requests/Presentation/view%20model/doctor_follow_up_request_model.dart';
import 'package:meta/meta.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'doctor_follow_up_state.dart';

class DoctorFollowUpCubit extends Cubit<DoctorFollowUpState> {
  DoctorFollowUpCubit() : super(DoctorFollowUpInitial());

  final _supabase = Supabase.instance.client;

  Future<void> fetchPendingRequests() async {
    emit(DoctorFollowUpLoading());
    try {
      final response = await _supabase.rpc('get_doctor_pending_requests');

      if (response['success'] == true) {
        final List<dynamic> pendingData =
            response['pending_requests'] as List<dynamic>? ?? [];
        final pendingRequests =
            pendingData
                .map(
                  (e) => DoctorFollowUpRequestModel.fromJson(
                    e as Map<String, dynamic>,
                  ),
                )
                .toList();

        final List<dynamic> historyData =
            response['all_requests'] as List<dynamic>? ?? [];
        final historyRequests =
            historyData
                .map(
                  (e) => DoctorHistoryRequestModel.fromJson(
                    e as Map<String, dynamic>,
                  ),
                )
                .toList();

        final int totalApproved =
            (response['total_patients'] as num?)?.toInt() ?? 0;

        emit(
          DoctorFollowUpSuccess(
            pendingRequests: pendingRequests,
            historyRequests: historyRequests,
            totalApprovedPatients: totalApproved,
          ),
        );
      } else {
        emit(
          DoctorFollowUpFailure(
            response['error'] ?? "Failed to fetch requests",
          ),
        );
      }
    } catch (e) {
      emit(DoctorFollowUpFailure(e.toString()));
    }
  }

  Future<void> fetchPatientDetails({required String requestId}) async {
    emit(DoctorFollowUpLoading());
    try {
      final response = await _supabase.rpc(
        'get_patient_from_request',
        params: {'p_request_id': requestId},
      );

      if (response['success'] == true) {
        emit(
          PatientDetailsSuccess(response['patient'] as Map<String, dynamic>),
        );
      } else {
        emit(DoctorFollowUpFailure(response['error'] ?? "Patient not found"));
      }
    } catch (e) {
      emit(DoctorFollowUpFailure(e.toString()));
    }
  }

  // 3. اتخاذ قرار (Approve / Reject)
  Future<void> reviewRequest({
    required String requestId,
    required String decision,
  }) async {
    emit(DoctorActionLoading());
    try {
      final response = await _supabase.rpc(
        'review_doctor_request',
        params: {'p_request_id': requestId, 'p_decision': decision},
      );

      if (response['success'] == true) {
        if (!isClosed) {
          emit(
            DoctorActionSuccess(
              message: response['message'] ?? "Request $decision successfully",
              decision: decision,
            ),
          );
        }
        // ❌ شيلنا سطر await fetchPendingRequests(); من هنا خالص
      } else {
        if (!isClosed)
          emit(DoctorFollowUpFailure(response['error'] ?? "Action failed"));
      }
    } catch (e) {
      if (!isClosed)
        emit(
          DoctorFollowUpFailure(e.toString()),
        ); // ✅ ضفنا الحماية هنا عشان الكراش
    }
  }
}
