import 'package:medi_cloud_app/features/Patient/Patient%20Home/Data/models/patient_home_model.dart';

// ══════════════════════════════════════════════════════════════
// Patient Home States
// ══════════════════════════════════════════════════════════════

abstract class PatientHomeState {}

/// Initial state — before any data fetch
class PatientHomeInitial extends PatientHomeState {}

/// Loading spinner while fetching home data
class PatientHomeLoading extends PatientHomeState {}

/// Home data loaded successfully — the `model.state` string drives the UI
class PatientHomeLoaded extends PatientHomeState {
  final PatientHomeModel model;
  PatientHomeLoaded(this.model);
}

/// Error while fetching home data
class PatientHomeError extends PatientHomeState {
  final String message;
  PatientHomeError(this.message);
}

/// An action (select/cancel) is in progress — show loading indicator on button
class PatientHomeActionLoading extends PatientHomeState {
  final PatientHomeModel model; // keep showing UI while action runs
  PatientHomeActionLoading(this.model);
}

/// An action completed — triggers SnackBar then re-fetches home
class PatientHomeActionSuccess extends PatientHomeState {
  final String message;
  PatientHomeActionSuccess(this.message);
}
