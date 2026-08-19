part of 'admitted_patient_doctor_profile_details_cubit.dart';

@immutable
sealed class AdmittedPatientDoctorProfileDetailsState {}

final class AdmittedPatientDoctorProfileDetailsInitial
    extends AdmittedPatientDoctorProfileDetailsState {}

final class AdmittedPatientDoctorProfileDetailsLoading
    extends AdmittedPatientDoctorProfileDetailsState {}

final class AdmittedPatientDoctorProfileDetailsSuccess
    extends AdmittedPatientDoctorProfileDetailsState {
  final HospitalDoctorProfileModel profile;
  AdmittedPatientDoctorProfileDetailsSuccess(this.profile);
}

final class AdmittedPatientDoctorProfileDetailsFailure
    extends AdmittedPatientDoctorProfileDetailsState {
  final String errMessage;
  AdmittedPatientDoctorProfileDetailsFailure(this.errMessage);
}
