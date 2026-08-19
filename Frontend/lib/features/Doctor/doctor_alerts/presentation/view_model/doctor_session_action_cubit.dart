import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/doctor_session_details_model.dart';
import '../../data/repos/doctor_alerts_repo.dart';

abstract class DoctorSessionActionState {}

class DoctorSessionActionInitial extends DoctorSessionActionState {}
class DoctorSessionActionLoading extends DoctorSessionActionState {}
class DoctorSessionActionDetailsLoaded extends DoctorSessionActionState {
  final DoctorSessionDetailsModel session;
  DoctorSessionActionDetailsLoaded(this.session);
}
class DoctorSessionActionSubmitting extends DoctorSessionActionState {
  final DoctorSessionDetailsModel? session; // keep context if we need it
  DoctorSessionActionSubmitting({this.session});
}
class DoctorSessionActionSuccess extends DoctorSessionActionState {
  final String message;
  DoctorSessionActionSuccess(this.message);
}
class DoctorSessionActionFailure extends DoctorSessionActionState {
  final String error;
  DoctorSessionActionFailure(this.error);
}

class DoctorSessionActionCubit extends Cubit<DoctorSessionActionState> {
  final DoctorAlertsRepo repo;
  DoctorSessionDetailsModel? _currentSession;
  int? _readingId;

  DoctorSessionActionCubit(this.repo) : super(DoctorSessionActionInitial());

  Future<void> fetchSessionDetails({String? sessionId, int? readingId}) async {
    if (isClosed) return;
    _readingId = readingId;
    emit(DoctorSessionActionLoading());
    try {
      _currentSession = await repo.getSessionDetails(
        sessionId: sessionId,
        readingId: readingId,
      );
      emit(DoctorSessionActionDetailsLoaded(_currentSession!));
    } catch (e) {
      if (!isClosed) emit(DoctorSessionActionFailure(e.toString()));
    }
  }

  Future<void> submitDecision(String sessionId, String decision, String patientId, String? notes) async {
    if (isClosed) return;
    emit(DoctorSessionActionSubmitting(session: _currentSession));
    try {
      await repo.submitDecision(
        sessionId: sessionId.isNotEmpty ? sessionId : null,
        readingId: _readingId ?? _currentSession?.linkedReadingId,
        decision: decision,
        patientId: patientId,
        notes: notes,
      );
      emit(DoctorSessionActionSuccess('Decision saved successfully.'));
    } catch (e) {
      if (!isClosed) emit(DoctorSessionActionFailure(e.toString())); // emit failure
      if (_currentSession != null) emit(DoctorSessionActionDetailsLoaded(_currentSession!)); // return to old state
    }
  }

  Future<void> submitChatNotes(String sessionId, String? notes) async {
    if (isClosed) return;
    emit(DoctorSessionActionSubmitting(session: _currentSession));
    try {
      await repo.submitChatNotes(sessionId, notes);
      emit(DoctorSessionActionSuccess('Session completed successfully.'));
    } catch (e) {
      if (!isClosed) emit(DoctorSessionActionFailure(e.toString()));
      if (_currentSession != null) emit(DoctorSessionActionDetailsLoaded(_currentSession!));
    }
  }
}
