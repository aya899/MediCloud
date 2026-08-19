part of 'hospital_doctor_profile_cubit.dart';

@immutable
sealed class HospitalDoctorProfileState {}

final class HospitalDoctorProfileInitial extends HospitalDoctorProfileState {}

final class HospitalDoctorProfileLoading extends HospitalDoctorProfileState {}

final class HospitalDoctorProfileSuccess extends HospitalDoctorProfileState {
  final HospitalDoctorProfileModel profile; // الموديل اللي عملناه

  HospitalDoctorProfileSuccess(this.profile);
}

final class HospitalDoctorProfileFailure extends HospitalDoctorProfileState {
  final String errMessage;

  HospitalDoctorProfileFailure(this.errMessage);
}
