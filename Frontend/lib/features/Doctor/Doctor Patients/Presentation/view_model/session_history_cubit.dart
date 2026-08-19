import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Data/data_model/session_history_model.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Data/rebo/doctor_patients_repo.dart';

// ──────────────────────── States ────────────────────────

abstract class SessionHistoryState {}

class SessionHistoryInitial extends SessionHistoryState {}

class SessionHistoryLoading extends SessionHistoryState {}

class SessionHistorySuccess extends SessionHistoryState {
  final List<SessionHistoryModel> sessions;
  final int total;
  final bool hasMore;

  SessionHistorySuccess({
    required this.sessions,
    required this.total,
    required this.hasMore,
  });
}

class SessionHistoryFailure extends SessionHistoryState {
  final String errMessage;
  final bool isAccessExpired;
  SessionHistoryFailure(this.errMessage, {this.isAccessExpired = false});
}

// ──────────────────────── Cubit ────────────────────────

class SessionHistoryCubit extends Cubit<SessionHistoryState> {
  final DoctorPatientsRepo _repo;
  final String patientId;

  SessionHistoryCubit(this._repo, {required this.patientId})
      : super(SessionHistoryInitial());

  static const int _pageSize = 20;
  int _currentOffset = 0;
  List<SessionHistoryModel> _allSessions = [];

  /// Initial load (resets offset).
  Future<void> fetchSessions() async {
    _currentOffset = 0;
    _allSessions = [];
    emit(SessionHistoryLoading());

    try {
      final response = await _repo.getSessionHistory(
        patientId: patientId,
        limit: _pageSize,
        offset: 0,
      );

      if (!response.success) {
        final msg = response.error ?? 'Failed to load session history';
        emit(SessionHistoryFailure(msg,
            isAccessExpired: msg.contains('PIN required')));
        return;
      }

      _allSessions = response.sessions;
      _currentOffset = _allSessions.length;

      emit(SessionHistorySuccess(
        sessions: _allSessions,
        total: response.total,
        hasMore: _allSessions.length < response.total,
      ));
    } catch (e) {
      final msg = e.toString();
      emit(SessionHistoryFailure(msg,
          isAccessExpired: msg.contains('PIN required')));
    }
  }

  /// Loads next page and appends.
  Future<void> loadMore() async {
    if (state is! SessionHistorySuccess) return;
    final current = state as SessionHistorySuccess;
    if (!current.hasMore) return;

    try {
      final response = await _repo.getSessionHistory(
        patientId: patientId,
        limit: _pageSize,
        offset: _currentOffset,
      );

      if (!response.success) return;

      _allSessions = [..._allSessions, ...response.sessions];
      _currentOffset = _allSessions.length;

      emit(SessionHistorySuccess(
        sessions: _allSessions,
        total: response.total,
        hasMore: _allSessions.length < response.total,
      ));
    } catch (_) {
      // Silently fail on pagination
    }
  }
}
