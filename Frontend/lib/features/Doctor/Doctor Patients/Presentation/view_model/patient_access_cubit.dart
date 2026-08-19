import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Data/rebo/doctor_patients_repo.dart';

// ──────────────────────── States ────────────────────────

abstract class PatientAccessState {}

class AccessInitial extends PatientAccessState {}

class AccessChecking extends PatientAccessState {}

class AccessGranted extends PatientAccessState {}

class AccessDenied extends PatientAccessState {
  final String message;
  AccessDenied(this.message);
}

class PinVerifying extends PatientAccessState {}

class PinSuccess extends PatientAccessState {
  final String? expiresAt;
  PinSuccess({this.expiresAt});
}

class PinFailed extends PatientAccessState {
  final String error;
  final int remainingAttempts;
  PinFailed({required this.error, required this.remainingAttempts});
}

class PinLocked extends PatientAccessState {}

class AccessError extends PatientAccessState {
  final String errMessage;
  AccessError(this.errMessage);
}

// ──────────────────────── Cubit ────────────────────────

class PatientAccessCubit extends Cubit<PatientAccessState> {
  final DoctorPatientsRepo _repo;

  PatientAccessCubit(this._repo) : super(AccessInitial());

  /// Checks if the doctor currently has access to patient insights.
  /// Emits [AccessGranted] or [AccessDenied].
  Future<void> checkAccess(String patientId) async {
    emit(AccessChecking());
    try {
      final result = await _repo.checkPatientAccess(patientId);
      if (result.hasAccess) {
        emit(AccessGranted());
      } else {
        emit(AccessDenied(
          result.message ?? 'PIN required to view patient insights',
        ));
      }
    } catch (e) {
      emit(AccessError(e.toString()));
    }
  }

  /// Verifies the patient-provided PIN.
  /// Handles lockout after 5 failed attempts.
  Future<void> verifyPin(String patientId, String pin) async {
    emit(PinVerifying());
    try {
      final result = await _repo.verifyPatientPin(
        patientId: patientId,
        pin: pin,
      );

      if (result.success) {
        emit(PinSuccess(expiresAt: result.expiresAt));
      } else if (result.locked) {
        emit(PinLocked());
      } else {
        emit(PinFailed(
          error: result.error ?? 'Incorrect PIN',
          remainingAttempts: result.remainingAttempts,
        ));
      }
    } catch (e) {
      emit(AccessError(e.toString()));
    }
  }
}
