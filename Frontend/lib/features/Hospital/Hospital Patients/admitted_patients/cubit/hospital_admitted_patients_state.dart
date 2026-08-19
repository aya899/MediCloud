part of 'hospital_admitted_patients_cubit.dart';

@immutable
sealed class HospitalAdmittedPatientsState {}

final class HospitalAdmittedPatientsInitial
    extends HospitalAdmittedPatientsState {}

final class HospitalAdmittedPatientsLoading
    extends HospitalAdmittedPatientsState {}

final class HospitalAdmittedPatientsSuccess
    extends HospitalAdmittedPatientsState {
  final List<HospitalPatientProfileModel>
  patients; // لستة الموديلات اللي عملناها
  HospitalAdmittedPatientsSuccess(this.patients);
}

final class HospitalAdmittedPatientsFailure
    extends HospitalAdmittedPatientsState {
  final String errMessage;
  HospitalAdmittedPatientsFailure(this.errMessage);
}
