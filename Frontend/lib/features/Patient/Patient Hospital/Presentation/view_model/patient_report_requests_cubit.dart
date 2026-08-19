import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Data/repos/patient_report_requests_repo.dart';
import 'patient_report_requests_state.dart';

class PatientReportRequestsCubit extends Cubit<PatientReportRequestsState> {
  final PatientReportRequestsRepo _repo;

  PatientReportRequestsCubit(this._repo) : super(PatientReportRequestsInitial());

  Future<void> fetchRequests() async {
    if (!isClosed) emit(PatientReportRequestsLoading());
    try {
      final requests = await _repo.fetchReportRequests();
      if (!isClosed) emit(PatientReportRequestsLoaded(requests));
    } catch (e) {
      print('PatientReportRequestsCubit fetch error: $e');
      if (!isClosed) emit(PatientReportRequestsError('Failed to load requests: ${e.toString()}'));
    }
  }

  Future<void> requestMedicalReport() async {
    if (!isClosed) emit(PatientReportActionLoading("Submitting request..."));
    try {
      await _repo.requestFullMedicalReport();
      if (!isClosed) emit(PatientReportActionSuccess("Report requested successfully."));
      if (!isClosed) await fetchRequests(); // Refresh list after action
    } catch (e) {
      if (!isClosed) emit(PatientReportRequestsError('Failed to request report: ${e.toString()}'));
      if (!isClosed) await fetchRequests(); // Refresh list to recover UI
    }
  }

  Future<void> cancelRequest(int requestId) async {
    if (!isClosed) emit(PatientReportActionLoading("Cancelling request..."));
    try {
      await _repo.cancelReportRequest(requestId);
      if (!isClosed) emit(PatientReportActionSuccess("Request cancelled successfully."));
      if (!isClosed) await fetchRequests(); // Refresh list after action
    } catch (e) {
      if (!isClosed) emit(PatientReportRequestsError('Failed to cancel request: ${e.toString()}'));
      if (!isClosed) await fetchRequests(); // Refresh list to recover UI
    }
  }

  Future<void> deleteRequest(int requestId) async {
    if (!isClosed) emit(PatientReportActionLoading("Deleting request..."));
    try {
      await _repo.deleteReportRequest(requestId);
      if (!isClosed) emit(PatientReportActionSuccess("Request deleted successfully."));
      if (!isClosed) await fetchRequests(); // Refresh list after action
    } catch (e) {
      if (!isClosed) emit(PatientReportRequestsError('Failed to delete request: ${e.toString()}'));
      if (!isClosed) await fetchRequests(); // Refresh list to recover UI
    }
  }
}
