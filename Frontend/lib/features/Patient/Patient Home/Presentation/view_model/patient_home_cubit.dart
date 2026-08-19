import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Data/models/patient_home_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Data/repos/patient_home_repo.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/view_model/patient_home_state.dart';

class PatientHomeCubit extends Cubit<PatientHomeState> {
  final PatientHomeRepo _repo;
  StreamSubscription<LatestReading?>? _vitalsSubscription;

  PatientHomeCubit(this._repo) : super(PatientHomeInitial());

  // ═══════════════════════════════════════════════════════════
  // 1. FETCH HOME (RPC)
  // ═══════════════════════════════════════════════════════════

  Future<void> fetchHome() async {
    if (state is! PatientHomeLoaded && state is! PatientHomeActionLoading) {
      emit(PatientHomeLoading());
    }

    try {
      final model = await _repo.getPatientHome();
      debugPrint('🏠 [HomeCubit] fetchHome SUCCESS — state: ${model.state}');
      emit(PatientHomeLoaded(model));

      // ── After every successful fetch, (re)start the vitals stream ──
      _startVitalsStream();
    } catch (e) {
      debugPrint('❌ [HomeCubit] fetchHome ERROR — $e');
      emit(PatientHomeError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 2. REAL-TIME VITALS STREAM
  // ═══════════════════════════════════════════════════════════

  void _startVitalsStream() {
    // Cancel any previous subscription to avoid duplicate listeners
    _vitalsSubscription?.cancel();
    _vitalsSubscription = null;

    final currentState = state;
    if (currentState is! PatientHomeLoaded) {
      debugPrint('⚠️ [HomeCubit] _startVitalsStream — state is not Loaded. Skipping.');
      return;
    }

    final patientId = Supabase.instance.client.auth.currentUser?.id;
    if (patientId == null) {
      debugPrint('⚠️ [HomeCubit] No authenticated user. Cannot start vitals stream.');
      return;
    }

    debugPrint('📡 [HomeCubit] Starting vitals stream for patient: $patientId');

    _vitalsSubscription = _repo.streamLatestVitals(patientId).listen(
      (newReading) {
        debugPrint(
          '💓 [HomeCubit] Stream event received! '
          'HR=${newReading?.heartRate}, '
          'SpO2=${newReading?.bloodOxygen}, '
          'status=${newReading?.readingStatus}',
        );

        final s = state;
        if (s is PatientHomeLoaded && newReading != null) {
          final updatedModel = s.model.copyWith(latestReading: newReading);
          debugPrint('🔄 [HomeCubit] Emitting NEW PatientHomeLoaded with updated vitals');
          emit(PatientHomeLoaded(updatedModel));
        }
      },
      onError: (error) {
        debugPrint('❌ [HomeCubit] Vitals stream error: $error');
      },
      onDone: () {
        debugPrint('🔌 [HomeCubit] Vitals stream closed.');
      },
    );
  }

  // ═══════════════════════════════════════════════════════════
  // 3. USER ACTIONS
  // ═══════════════════════════════════════════════════════════

  Future<void> selectHospital(String hospitalId) async {
    final currentModel = _getCurrentModel();
    if (currentModel == null) return;
    emit(PatientHomeActionLoading(currentModel));

    try {
      await _repo.selectHospital(hospitalId);
      emit(PatientHomeActionSuccess('Hospital request sent successfully'));
      await fetchHome();
    } catch (e) {
      emit(PatientHomeError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> selectDoctor(String doctorId) async {
    final currentModel = _getCurrentModel();
    if (currentModel == null) return;
    emit(PatientHomeActionLoading(currentModel));

    try {
      await _repo.selectDoctor(doctorId);
      emit(PatientHomeActionSuccess('Doctor request sent successfully'));
      await fetchHome();
    } catch (e) {
      emit(PatientHomeError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> cancelRequest({
    required String requestId,
    required String requestType,
  }) async {
    final currentModel = _getCurrentModel();
    if (currentModel == null) return;
    emit(PatientHomeActionLoading(currentModel));

    try {
      await _repo.cancelRequest(requestId: requestId, requestType: requestType);
      emit(PatientHomeActionSuccess('Request cancelled'));
      await fetchHome();
    } catch (e) {
      emit(PatientHomeError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> leaveHospital() async {
    final currentModel = _getCurrentModel();
    if (currentModel == null) return;
    emit(PatientHomeActionLoading(currentModel));

    try {
      await _repo.leaveHospital();
      emit(PatientHomeActionSuccess('Left hospital successfully'));
      await fetchHome();
    } catch (e) {
      emit(PatientHomeError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> leaveDoctor() async {
    final currentModel = _getCurrentModel();
    if (currentModel == null) return;
    emit(PatientHomeActionLoading(currentModel));

    try {
      await _repo.leaveDoctor();
      emit(PatientHomeActionSuccess('Left doctor successfully'));
      await fetchHome();
    } catch (e) {
      emit(PatientHomeError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> declineChatbotRecommendation(String readingId) async {
    final currentModel = _getCurrentModel();
    if (currentModel == null) return;

    try {
      await _repo.declineChatbotRecommendation(readingId);
      debugPrint('✅ [HomeCubit] Chatbot recommendation declined');
      await fetchHome();
    } catch (e) {
      debugPrint('❌ [HomeCubit] declineChatbot error: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════════════════════════

  PatientHomeModel? _getCurrentModel() {
    final s = state;
    if (s is PatientHomeLoaded) return s.model;
    if (s is PatientHomeActionLoading) return s.model;
    return null;
  }

  // ═══════════════════════════════════════════════════════════
  // CLEANUP
  // ═══════════════════════════════════════════════════════════

  @override
  Future<void> close() {
    debugPrint('🧹 [HomeCubit] Closing — cancelling vitals subscription');
    _vitalsSubscription?.cancel();
    return super.close();
  }
}
