part of 'patient_profile_appearance_cubit.dart';

@immutable
sealed class PatientProfileAppearanceState {}

final class PatientProfileAppearanceInitial extends PatientProfileAppearanceState {}

final class PatientProfileAppearanceLoading extends PatientProfileAppearanceState {}

final class PatientProfileAppearanceUpdating extends PatientProfileAppearanceState {
  final PatientProfileAppearanceModel patient;
  PatientProfileAppearanceUpdating(this.patient);
}

final class PatientProfileAppearanceSuccess extends PatientProfileAppearanceState {
  final PatientProfileAppearanceModel patient;
  PatientProfileAppearanceSuccess(this.patient);
}

final class PatientProfileAppearanceFailure extends PatientProfileAppearanceState {
  final String errMessage;
  PatientProfileAppearanceFailure(this.errMessage);
}