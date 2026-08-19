part of 'admitted_patient_insurance_details_cubit.dart';

@immutable
sealed class AdmittedPatientInsuranceDetailsState {}

final class AdmittedPatientInsuranceDetailsInitial
    extends AdmittedPatientInsuranceDetailsState {}

final class AdmittedPatientInsuranceDetailsLoading
    extends AdmittedPatientInsuranceDetailsState {}

final class AdmittedPatientInsuranceDetailsSuccess
    extends AdmittedPatientInsuranceDetailsState {
  final AdmittedPatientsInsuranceModel insurance;
  AdmittedPatientInsuranceDetailsSuccess(this.insurance);
}

final class AdmittedPatientInsuranceDetailsFailure
    extends AdmittedPatientInsuranceDetailsState {
  final String errMessage;
  AdmittedPatientInsuranceDetailsFailure(this.errMessage);
}
