import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // 👈 ضفنا دي عشان نستخدم Supabase.instance
import 'package:medi_cloud_app/features/Patient/Patient%20Requests/Data/models/request_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Requests/Data/repos/requests_repo.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Requests/Presentation/view_model/requests_state.dart';

class RequestsCubit extends Cubit<RequestsState> {
  final RequestsRepo _repo;

  RequestsCubit(this._repo) : super(RequestsInitial());

  // ==========================================
  // 1. DATA FETCHING LOGIC
  // ==========================================

  /// جلب جميع الطلبات (مستشفيات ودكاترة)
  Future<void> fetchAllRequests() async {
    // 👈 1. الحارس: نتأكد إن فيه مستخدم مسجل دخول الأول
    final currentUser = Supabase.instance.client.auth.currentUser;
    
    // لو مفيش مستخدم (اليوزر لسه في شاشة الـ Login)، اخرج فوراً
    if (currentUser == null) {
      // Emit empty success so the UI is never stuck on loading
      emit(RequestsLoaded(hospitalRequests: [], doctorRequests: []));
      return;
    }

    emit(RequestsLoading());

    // 2. Fetch each list independently so one failure doesn't block the other
    List<PatientRequestModel> hospitalRequests = [];
    List<PatientRequestModel> doctorRequests = [];

    try {
      hospitalRequests = await _repo.getHospitalRequests();
    } catch (_) {
      // If hospital requests fail (e.g., no rows), use empty list
    }

    try {
      doctorRequests = await _repo.getDoctorRequests();
    } catch (_) {
      // If doctor requests fail (e.g., no rows), use empty list
    }

    if (isClosed) return;
    emit(
      RequestsLoaded(
        hospitalRequests: hospitalRequests,
        doctorRequests: doctorRequests,
      ),
    );
  }

  // ==========================================
  // 2. REQUEST MANAGEMENT LOGIC
  // ==========================================

  /// إلغاء طلب معين
  Future<void> cancelPatientRequest({
    required String table,
    required String requestId,
  }) async {
    final currentState = state;
    if (currentState is RequestsLoaded) {
      emit(RequestCancelLoading(
        hospitalRequests: currentState.hospitalRequests,
        doctorRequests: currentState.doctorRequests,
      ));
    } else {
      emit(RequestCancelLoading(hospitalRequests: [], doctorRequests: []));
    }
    try {
      await _repo.cancelRequest(table, requestId);

      if (isClosed) return;
      emit(RequestCancelSuccess('Request canceled successfully.'));

      // تحديث القائمة بعد الإلغاء
      await fetchAllRequests();
    } catch (e) {
      if (isClosed) return;
      emit(RequestsError('Failed to cancel request: ${e.toString()}'));
    }
  }

  // ==========================================
  // 3. SEND REQUEST LOGIC 
  // ==========================================

  /// إرسال طلب متابعة لدكتور جديد
  Future<void> sendDoctorRequest({required String doctorId}) async {
    try {
      await _repo.sendDoctorFollowUpRequest(doctorId);

      if (isClosed) return;
      emit(RequestSendSuccess('Your request has been sent successfully'));

      // تحديث البيانات عشان الطلب الجديد يظهر فوراً
      await fetchAllRequests();
      
    } catch (e) {
      if (isClosed) return;
      emit(RequestsError('Failed to send follow-up request: ${e.toString()}'));
    }
  }
}