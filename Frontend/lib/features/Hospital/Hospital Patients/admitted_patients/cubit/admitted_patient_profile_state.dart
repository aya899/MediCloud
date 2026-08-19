part of 'admitted_patient_profile_cubit.dart';

@immutable
sealed class AdmittedPatientProfileState {}

final class AdmittedPatientProfileInitial extends AdmittedPatientProfileState {}

final class AdmittedPatientProfileLoading extends AdmittedPatientProfileState {}

final class AdmittedPatientProfileSuccess extends AdmittedPatientProfileState {
  final HospitalPatientProfileModel profile;
  AdmittedPatientProfileSuccess(this.profile);
}

final class AdmittedPatientProfileFailure extends AdmittedPatientProfileState {
  final String errMessage;
  AdmittedPatientProfileFailure(this.errMessage);
}
