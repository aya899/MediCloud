part of 'hospital_doctor_patient_profile_cubit.dart';

@immutable
sealed class HospitalDoctorPatientProfileState {}

final class HospitalDoctorPatientProfileInitial
    extends HospitalDoctorPatientProfileState {}

final class HospitalDoctorPatientProfileLoading
    extends HospitalDoctorPatientProfileState {}

final class HospitalDoctorPatientProfileSuccess
    extends HospitalDoctorPatientProfileState {
  final HospitalPatientProfileModel patient; // الموديل الخاص بالمريض
  HospitalDoctorPatientProfileSuccess(this.patient);
}

final class HospitalDoctorPatientProfileFailure
    extends HospitalDoctorPatientProfileState {
  final String errMessage;
  HospitalDoctorPatientProfileFailure(this.errMessage);
}
