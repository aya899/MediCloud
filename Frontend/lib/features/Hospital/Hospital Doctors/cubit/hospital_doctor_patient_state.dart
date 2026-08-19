part of 'hospital_doctor_patient_cubit.dart';

@immutable
sealed class HospitalDoctorPatientState {}

final class HospitalDoctorPatientInitial extends HospitalDoctorPatientState {}

final class HospitalDoctorPatientLoading extends HospitalDoctorPatientState {}

final class HospitalDoctorPatientSuccess extends HospitalDoctorPatientState {
  final List<HospitalDoctorPatientModel> patients;
  HospitalDoctorPatientSuccess(this.patients);
}

final class HospitalDoctorPatientFailure extends HospitalDoctorPatientState {
  final String errMessage;
  HospitalDoctorPatientFailure(this.errMessage);
}